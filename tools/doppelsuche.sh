#!/bin/bash
# Sucht an allen Orten, was beim Schneiden doppelt erscheint, Ergebnis in .tmp/doppelt.txt:   bash tools/doppelsuche.sh [ort ... | modelle]
cd "$(dirname "$0")/.." || exit 1
. tools/env.sh
: > .tmp/doppelt.txt
rm -f .tmp/doppel/*
for o in ${@:-wrack eigner bauart_a tanker traeger bergung vermesser geologe labor pruefschiff kontor kraemer tauschhof abbau raetsel kutter messe orbit1 orbit2 orbit3 modelle}; do
	case $o in orbit*) a="orbit ort=${o#orbit}" ;; modelle) a=modelle ;; abbau|raetsel|kutter|messe) a="ort=pruefschiff plan=$o" ;; *) a="ort=$o" ;; esac
	timeout 400 "$GODOT" --headless --path . -s tools/doppelsuche.gd -- $a 2>&1 | tr -d '\r' | grep -E '^(WAND|WANDWAND|==)|SCRIPT ERROR|at: .*doppelsuche|Parse Error' | head -4000 >> .tmp/doppelt.txt
	[ "${PIPESTATUS[0]}" = 0 ] || echo "ABBRUCH $o" >> .tmp/doppelt.txt
done
python tools/doppelsuche.py >> .tmp/doppelt.txt
grep -E '^==|ABBRUCH|ERROR' .tmp/doppelt.txt
cut -d'|' -f1,2 .tmp/doppelt.txt | grep -v '==\|^MODELL' | sort | uniq -c
