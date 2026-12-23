#!/bin/bash
# Alle Bewegungstests, je drei gleichzeitig
. tools/env.sh
printf '%s\n' ${@:-gang schacht schachtsprint wand treiben aufprall kisten impuls halten drift} | xargs -P 3 -I{} sh -c 'timeout 50 "$GODOT" --headless --fixed-fps 60 --path . -s tools/test_move.gd -- {} > .tmp/test_{}.log 2>&1'
for t in ${@:-gang schacht schachtsprint wand treiben aufprall kisten impuls halten drift}; do grep -vE "^Godot|^$" .tmp/test_$t.log | sort -u -s -k1,1000 | head -${LINES_MAX:-14} >/dev/null; grep -vE "^Godot|^\s*$" .tmp/test_$t.log | awk '!s[$0]++' | head -${LINES_MAX:-14}; done
