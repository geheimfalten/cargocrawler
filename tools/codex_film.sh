#!/bin/bash
# Codex mit Bildern beauftragen: bash tools/codex_film.sh AUFTRAG ZIELDATEI bild.png ...
# Schickt auftraege/AUFTRAG.txt, die Sitzung laeuft bei weiteren Auftraegen zur selben Zieldatei weiter. Codex liest nur.
cd "$(dirname "$0")/.." || exit 1
. tools/env.sh; cxpath
n=$1; ziel=$2; shift 2
kenn=auftraege/$(basename "$ziel" .gd).sitzung
b=(); for x in "$@"; do b+=(-i "$x"); done
if [ -s "$kenn" ]; then cmd=(exec resume "$(cat "$kenn")"); else cmd=(exec -s read-only); fi
codex "${cmd[@]}" --json -o auftraege/$n.out -c 'sandbox_mode="read-only"' -c 'approval_policy="never"' -c mcp_servers.node_repl.enabled=false "${b[@]}" - < auftraege/$n.txt > auftraege/$n.log 2>&1
echo "Codex fertig, Code $?"
python - "$n" "$ziel" "$kenn" <<'PY'
import os,re,sys
n,ziel,kenn=sys.argv[1:]
if not os.path.exists(kenn):
    m=re.search(r'"thread_id":"([^"]+)"',open(f'auftraege/{n}.log',encoding='utf8',errors='replace').read())
    if m: open(kenn,'w').write(m.group(1))
t=open(f'auftraege/{n}.out',encoding='utf8',errors='replace').read()
b=re.findall(r'```\w*\s*\n(.*?)\n```',t,re.S)
if not b: raise SystemExit('KEIN CODEBLOCK: '+t[-500:])
c=''.join(chr(ord(x)-0xFF10+48) if 0xFF10<=ord(x)<=0xFF19 else x for x in max(b,key=len))
open(ziel,'w',encoding='utf8',newline='\n').write(c+'\n'); print(ziel,len(c.splitlines()),'Zeilen')
PY
