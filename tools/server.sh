#!/bin/bash
# Spieltests auf der Google-VM "rust-build" (8 Kerne) statt auf dem eigenen Rechner.
#   bash tools/server.sh einrichten          einmalig: Godot 4.4.1 fuer Linux auf die VM (62 MB, github.com/godotengine)
#   bash tools/server.sh                     alle Bewegungstests
#   bash tools/server.sh 'BEFEHL'            z. B. '"$GODOT" --headless --fixed-fps 60 --path . -s tools/play.gd -- rundkurs'
#   bash tools/server.sh an 20:00          VM starten und bis zu dieser Uhrzeit anlassen (schaltet sich selbst ab)
#   bash tools/server.sh stand | stopp       laeuft die VM? / VM von Hand stoppen
# Hochgeladen wird der aktuelle Arbeitsstand, auch nicht committete Dateien, aber keine Bilder, Auftraege und Prototypen.
# Logs landen in .tmp/server/<Lauf>/. Die VM kostet nur Rechenzeit, solange sie laeuft (rund 0,27 $/Stunde).
# Ohne "an" stoppt sie nach dem letzten Lauf, spaetestens nach 90 Minuten schaltet sie sich selbst ab.
# Bildraten von dort sagen nichts ueber den Zielrechner aus.
set -u
cd "$(dirname "$0")/.." || exit 1
VM=rust-build
Z=(--project=freegpumission --zone=us-central1-a --quiet)
VER=4.4.1-stable
RAUS='Using private SSH key|^Updating project ssh|^Waiting for'

sh_vm() { gcloud compute ssh "$VM" "${Z[@]}" --command "$1" < /dev/null 2>&1 | grep -vE "$RAUS"; return "${PIPESTATUS[0]}"; }
stand() { gcloud compute instances describe "$VM" "${Z[@]}" --format="value(status)" | tr -d '\r'; }
GESTARTET=0

hoch() {
	if [ "$(stand)" != RUNNING ]; then
		echo "Starte $VM ..."
		gcloud compute instances start "$VM" "${Z[@]}" > /dev/null 2>&1 || { echo "VM startet nicht"; exit 1; }
		GESTARTET=1
	fi
	local i
	for i in $(seq 24); do sh_vm true > /dev/null && break; sleep 5; done
	sh_vm true > /dev/null || { echo "VM nicht per SSH erreichbar"; runter; exit 1; }
	# Sicherheitsnetz, nur wenn dieses Skript die VM gestartet hat
	[ $GESTARTET = 1 ] && sh_vm 'mkdir -p ~/cargocrawler/laeufe; touch ~/cargocrawler/gestartet; sudo shutdown -P +90' > /dev/null
}

# Stoppt nur, wenn die VM von hier gestartet wurde und dort niemand mehr testet oder baut
runter() {
	[ "$(stand)" = RUNNING ] || return
	local a
	a=$(sh_vm 'if [ "$(cat ~/cargocrawler/bis 2>/dev/null || echo 0)" -gt "$(date +%s)" ]; then echo FENSTER; exit; fi; b=$(awk "/btime/{print \$2}" /proc/stat); m=$(stat -c %Y ~/cargocrawler/gestartet 2>/dev/null || echo 0); if [ "$m" -lt "$b" ]; then echo FREMD; elif ls ~/cargocrawler/laeufe/*/laeuft >/dev/null 2>&1 || pgrep -x "cargo|rustc" >/dev/null; then echo BELEGT; else echo FREI; fi' | tr -d '\r' | tail -1)
	case "$a" in
		FREI) gcloud compute instances stop "$VM" "${Z[@]}" > /dev/null 2>&1; echo "VM: $(stand)";;
		FENSTER) echo "VM laeuft weiter bis zur eingestellten Uhrzeit.";;
		BELEGT) echo "VM laeuft weiter, dort arbeitet noch jemand.";;
		FREMD) echo "VM laeuft weiter, sie wurde nicht von hier gestartet.";;
		*) echo "ACHTUNG: Zustand unklar, bitte pruefen: bash tools/server.sh stand";;
	esac
}

case "${1:-}" in
stand) stand; exit;;
an)
	T=$(date -d "today ${2:?Uhrzeit fehlt, z. B. 20:00}" +%s) || exit 1
	[ "$T" -le "$(date +%s)" ] && T=$(date -d "tomorrow $2" +%s)
	hoch
	M=$(( (T - $(date +%s)) / 60 ))
	sh_vm "mkdir -p ~/cargocrawler/laeufe; touch ~/cargocrawler/gestartet; echo $T > ~/cargocrawler/bis; sudo shutdown -c 2>/dev/null; sudo shutdown -P +$M 2>&1" || { echo "ACHTUNG: Abschaltzeit nicht gesetzt"; exit 1; }
	echo "VM: $(stand), schaltet sich ab um $(date -d "@$T" '+%d.%m. %H:%M')"; exit;;
stopp) gcloud compute instances stop "$VM" "${Z[@]}"; stand; exit;;
einrichten)
	hoch; trap runter EXIT
	sh_vm "set -e; mkdir -p ~/cargocrawler/laeufe ~/cargocrawler/godot; cd ~/cargocrawler/godot
f=Godot_v${VER}_linux.x86_64; u=https://github.com/godotengine/godot/releases/download/$VER
if [ ! -x \$f ]; then
 curl -fsSLO \$u/\$f.zip; curl -fsSLO \$u/SHA512-SUMS.txt
 grep \" \$f.zip\\\$\" SHA512-SUMS.txt | sha512sum -c -
 python3 -m zipfile -e \$f.zip . && chmod +x \$f && rm \$f.zip
fi
d=~/cargocrawler/appdata/craft-anything/engines/godot; mkdir -p \$d
ln -sf ~/cargocrawler/godot/\$f \$d/Godot_v${VER}_win64_console.exe
./\$f --headless --version; nproc; free -g | sed -n 2p"
	exit;;
esac

ID=$(date +%m%d-%H%M%S)-$$
mkdir -p ".tmp/server/$ID"
printf '%s\n' "${1:-bash tools/tests.sh}" > ".tmp/server/$ID/befehl.sh"
tar czf ".tmp/server/$ID.tgz" --exclude=./.git --exclude=./.godot --exclude=./.tmp --exclude=./.claude --exclude=./shots \
	--exclude=./web --exclude=./docs --exclude=./auftraege --exclude='*.dng' . || { [ $? -gt 1 ] && exit 1; }
hoch; trap runter EXIT
echo "Lade Arbeitsstand hoch ($(du -h ".tmp/server/$ID.tgz" | cut -f1)) ..."
sh_vm "test -x ~/cargocrawler/godot/Godot_v${VER}_linux.x86_64" || { echo "Zuerst: bash tools/server.sh einrichten"; exit 1; }
sh_vm "mkdir -p ~/cargocrawler/laeufe/$ID/p/.tmp && touch ~/cargocrawler/laeufe/$ID/laeuft"
(cd .tmp/server && gcloud compute scp "$ID.tgz" "$ID/befehl.sh" "$VM:cargocrawler/laeufe/$ID/" "${Z[@]}" > /dev/null 2>&1) || { sh_vm "rm -rf ~/cargocrawler/laeufe/$ID"; echo "Hochladen fehlgeschlagen"; exit 1; }
rm ".tmp/server/$ID.tgz"
sh_vm "L=~/cargocrawler/laeufe/$ID; cd \$L/p && tar xzf ../$ID.tgz && rm ../$ID.tgz
export APPDATA=~/cargocrawler/appdata; . tools/env.sh
[ -d ~/cargocrawler/cache ] && cp -r ~/cargocrawler/cache .godot
timeout 600 \"\$GODOT\" --headless --path . --import > .tmp/import.log 2>&1 || echo 'Import mit Fehler, siehe import.log'
rm -rf ~/cargocrawler/cache.$ID; cp -r .godot ~/cargocrawler/cache.$ID && rm -rf ~/cargocrawler/cache && mv ~/cargocrawler/cache.$ID ~/cargocrawler/cache
timeout 3600 bash ../befehl.sh 2>&1 | tee .tmp/ausgabe.log; r=\${PIPESTATUS[0]}
tar czf ../logs.tgz -C .tmp .; exit \$r"
R=$?
(cd ".tmp/server/$ID" && gcloud compute scp "$VM:cargocrawler/laeufe/$ID/logs.tgz" . "${Z[@]}" > /dev/null 2>&1 && tar xzf logs.tgz && rm logs.tgz) || echo "Logs konnten nicht geholt werden"
sh_vm "rm -rf ~/cargocrawler/laeufe/$ID"
echo "Ergebnis: $R, Logs: .tmp/server/$ID/"
exit $R
