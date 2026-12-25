#!/bin/bash
# Alle Orte nachzaehlen: bash tools/ortsregister.sh [pruefen]
cd "$(dirname "$0")/.." || exit 1
. tools/env.sh
r=0
for o in wrack eigner bauart_a tanker traeger bergung vermesser geologe labor pruefschiff kontor kraemer tauschhof; do
	timeout 120 "$GODOT" --headless --path . -s tools/ortsregister.gd -- ort=$o $1 2>&1 | grep -E "Module|FEHLER|ok  |SCRIPT" || r=1
done
exit $r
