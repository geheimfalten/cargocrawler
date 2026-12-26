#!/bin/bash
# Kartenpruefung ueber alle Orte oder die genannten, Ergebnis in .tmp/karte.txt:   bash tools/kartenpruefung.sh [ort ...]
cd "$(dirname "$0")/.." || exit 1
. tools/env.sh
: > .tmp/karte.txt
for o in ${@:-wrack eigner bauart_a tanker traeger bergung vermesser geologe labor pruefschiff kontor kraemer tauschhof abbau raetsel kutter messe orbit1 orbit2 orbit3}; do
	case $o in orbit*) a="orbit ort=${o#orbit}" ;; abbau|raetsel|kutter|messe) a="ort=pruefschiff plan=$o" ;; *) a="ort=$o" ;; esac
	timeout 240 "$GODOT" --headless --path . -s tools/kartenpruefung.gd -- $a 2>&1 | tr -d '\r' | grep -E '^(DOPPELT|FREMD|INNEN|==)|SCRIPT ERROR|at: .*karten' >> .tmp/karte.txt
done
grep -E '^==' .tmp/karte.txt
cut -d' ' -f1,2 .tmp/karte.txt | grep -v '==' | sort | uniq -c
