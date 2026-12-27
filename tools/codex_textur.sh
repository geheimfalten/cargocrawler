#!/bin/bash
# codex_textur.sh [auftrag]: Codex (nur lesend) liefert tools/texturen.py. Ausgefuehrt wird es erst nach Durchsicht.
. tools/env.sh; cxpath
n=${1:-texturen}
codex exec --no-subagents -s read-only --json -o auftraege/$n.out -c 'sandbox_mode="read-only"' -c 'approval_policy="never"' -c mcp_servers.node_repl.enabled=false - < auftraege/$n.txt > auftraege/$n.log 2>&1
echo "codex exit $?"
PYTHONIOENCODING=utf-8 python - "$n" <<'PY'
import re, sys
t = open(f'auftraege/{sys.argv[1]}.out', encoding='utf-8', errors='replace').read()
b = re.findall(r'```(?:python|py)?\s*\n(.*?)\n```', t, re.S)
if not b:
    print('KEIN CODEBLOCK:', t[-600:]); sys.exit(1)
c = ''.join(chr(ord(x) - 0xFF10 + 48) if 0xFF10 <= ord(x) <= 0xFF19 else x for x in max(b, key=len))
open('tools/texturen.py', 'w', encoding='utf-8', newline='\n').write(c + '\n')
print(len(c.splitlines()), 'Zeilen')
PY
