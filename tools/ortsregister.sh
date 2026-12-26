#!/bin/bash
# Ortsregister nachziehen, ein Ort nach dem anderen:
#   bash tools/ortsregister.sh              zaehlt nur Orte, deren Plan oder Preise sich geaendert haben
#   bash tools/ortsregister.sh pruefen      sagt in Sekunden, was veraltet ist (Ende mit 1), zaehlt nichts
#   bash tools/ortsregister.sh skripte      zaehlt auch Orte, bei denen sich nur gemeinsame Bauskripte geaendert haben
#   bash tools/ortsregister.sh alle         zaehlt alles neu
#   bash tools/ortsregister.sh tanker labor nur diese
cd "$(dirname "$0")/.." || exit 1
. tools/env.sh
lauf() { timeout 180 "$GODOT" --headless --path . -s tools/ortsregister.gd -- "$@" 2>&1 | tr -d '\r'; }
liste=$(lauf liste | grep '^ORT ')
[ -n "$liste" ] || { sleep 15; liste=$(lauf liste | grep '^ORT '); } # vielleicht speichert gerade jemand
[ -n "$liste" ] || { echo "FEHLER: Liste der Orte nicht lesbar, tools/ortsregister.gd oder main.gd laedt nicht"; exit 1; }
nur=$(echo "$liste" | awk '$3 == "skript" {print $2}' | xargs)
[ -n "$nur" ] && [ "$1" != skripte ] && [ "$1" != alle ] && echo "Hinweis: Bauskripte seit der Zählung geändert, Zahlen meist gleich ($nur). Nachzählen: skripte"
if [ "$1" = pruefen ]; then
	alt=$(echo "$liste" | awk '$3 == "alt" {print $2}' | xargs)
	[ -z "$alt" ] && { echo "Ortsregister ist aktuell"; exit 0; }
	echo "Veraltet: $alt"
	exit 1
fi
if [ "$1" = alle ]; then orte=$(echo "$liste" | awk '{print $2}')
elif [ "$1" = skripte ]; then orte=$(echo "$liste" | awk '$3 != "frisch" {print $2}')
elif [ $# -gt 0 ]; then orte="$*"
else orte=$(echo "$liste" | awk '$3 == "alt" {print $2}'); fi
[ -z "$orte" ] && echo "Ortsregister ist aktuell"
r=0
for o in $orte; do
	art=$(echo "$liste" | awk -v o="$o" '$2 == o {print $4}')
	[ -n "$art" ] || { echo "FEHLER: Ort $o gibt es nicht"; r=1; continue; }
	if [ "$art" = plan ]; then aus=$(lauf ort=pruefschiff plan=$o); else aus=$(lauf ort=$o); fi
	echo "$aus" | grep -E "Module|FEHLER|ok  |SCRIPT"
	echo "$aus" | grep -q "^  ok  " && ! echo "$aus" | grep -qE "FEHLER|SCRIPT ERROR" || { echo "  FEHLER  $o nicht sauber gezählt"; r=1; }
done
exit $r
