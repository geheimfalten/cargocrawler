#!/bin/bash
# Alle Messungen des Orbit-Prototyps ohne Fenster, vier gleichzeitig. Aufruf im Projektordner, am besten auf dem Testserver:
#   bash tools/server.sh 'bash proto/messen.sh'            alles
#   bash tools/server.sh 'bash proto/messen.sh "klemm" "schnitt wrack"'
. tools/env.sh
export GODOT
eins() {
	local n; n=$(echo "$1" | tr ' ' '_')
	if [ "${1%% *}" = uhr ]; then
		timeout 1500 "$GODOT" --headless --path . -s proto/uhrprobe.gd -- ${1#uhr } > ".tmp/orbit_$n.log" 2>&1
	else
		timeout 1200 "$GODOT" --headless --fixed-fps 60 --path . -s proto/probe.gd -- $1 > ".tmp/orbit_$n.log" 2>&1
	fi
	echo "== $1"
	grep -E "^(mond|basis|graben|haeuser|aufgabe|handel|sprung|kisten|klemm|schnitt|halt|lauf|schaden|reise|Uhrwerk|   tiefstes|   warten)|SCRIPT ERROR|at: .*(proto|main|world|player)" ".tmp/orbit_$n.log" | awk '!s[$0]++' | head -${ZEILEN:-14}
}
export -f eins
# Laedt ueberhaupt alles? Sonst haengt jeder Lauf bis zu seinem Zeitlimit
timeout 120 "$GODOT" --headless --path . res://proto/orbit.tscn --quit-after 30 > .tmp/orbit_vorab.log 2>&1
if grep -qE "Parse Error|Compile Error" .tmp/orbit_vorab.log; then
	grep -E "Parse Error|at: GDScript" .tmp/orbit_vorab.log | awk '!s[$0]++' | head -6
	exit 1
fi
[ $# -eq 0 ] && set -- halt schnitt "schnitt still" "schnitt wrack" schaden "schaden wrack" kisten "kisten hart" klemm "sprung vorhalten alle" "sprung starr alle" "sprung starr vorhalten alle" reise "mond ort6" "mond ort7" "mond ort8" "basis ort6" "basis ort7" "basis ort8" "uhr 3 1 0" "uhr 3 2 0" "uhr 2 1 1" "uhr 2 1 2" "uhr 2 1 3" "uhr 2 1 4" "uhr 2 1 5"
printf '%s\0' "$@" | xargs -0 -P 4 -I{} bash -c 'eins "$@"' _ {}
