#!/bin/bash
# Startet den Selbsttest der Browserversion in einem unsichtbaren Edge mit eigenem, leerem Profil.
# Aufruf: bash tools/webprobe.sh [Adresse]
URL=${1:-http://localhost:8123/index.html}
E="/c/Program Files (x86)/Microsoft/Edge/Application/msedge.exe"
D=$(cygpath -w "$PWD/.tmp/edge"); rm -rf .tmp/edge
if [[ "$URL" == *localhost* ]]; then python -m http.server 8123 --bind 127.0.0.1 --directory web >/dev/null 2>&1 & S=$!; sleep 1; fi
timeout ${SEK:-60} "$E" --headless=new --user-data-dir="$D" --no-first-run --window-size=1280,720 --enable-logging=stderr --remote-debugging-port=0 "$URL?probe$2" > .tmp/edge.log 2>&1 &
P=$!
for k in $(seq 1 ${SEK:-60}); do grep -q "PROBE Schnitt" .tmp/edge.log 2>/dev/null && break; sleep 1; done
kill $P 2>/dev/null; wait $P 2>/dev/null
[ -n "$S" ] && kill $S 2>/dev/null
grep -oE 'PROBE [^"]*|SCRIPT ERROR[^"]*|OpenGL API[^"]*|missing[^"]*|registering[^"]*' .tmp/edge.log | awk '!s[$0]++' | head -16
