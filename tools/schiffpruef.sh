#!/bin/bash
# schiffpruef.sh NAME ...: ein neu gebautes Schiff laden, vermessen, zerschneiden und aufnehmen. Ergebnis kurz, Bilder in .tmp/bild
. tools/env.sh; export PYTHONIOENCODING=utf-8
"$GODOT" --headless --path . --import 2>&1 | grep -A1 "SCRIPT ERROR" | head
for n in "$@"; do
	echo "=== $n"
	"$GODOT" --headless --path . --check-only -s "world/$n.gd" 2>&1 | grep -A1 "ERROR" | head -8
	timeout 100 "$GODOT" --headless --path . -s tools/schiffpruef.gd -- "$n" > ".tmp/$n.log" 2>&1
	grep "Neubau\|SCRIPT\|SCHIFFPRUEF" ".tmp/$n.log" | sort | uniq -c | sort -rn | cut -c1-220 | head -${ZEILEN:-30}
	timeout 300 python tools/schiffpruef.py "$n" 2>&1 | grep "^[FDSL] \|SUMME\|rror" | cut -c1-190 | head -24
	timeout 400 "$GODOT" --headless --fixed-fps 60 --path . -s tools/loesen.gd -- "ort=$n" doppelt teile 2>&1 | grep "FEHLER\|==\|verglichen\|SCRIPT" | cut -c1-240 | head -8
	timeout 120 "$GODOT" --path . --position -4000,0 --resolution 960x540 -s tools/schiffbild.gd -- "$n" 2>&1 | grep "SCRIPT\|Kasten" | sort | uniq -c | cut -c1-200
done
