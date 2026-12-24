#!/bin/bash
# codex_job.sh name: Codex (nur lesend) liefert models/name.gd als Antwort, danach folgt die Pruefung.
. tools/env.sh; cxpath
n=$1
node --no-deprecation "$(cygpath -m "$HOME")/.claude/plugins/cache/openai-codex/codex/1.0.6/scripts/codex-companion.mjs" task --fresh "$(cat auftraege/$n.txt)" > auftraege/$n.out 2> auftraege/$n.log
echo "== $n codex exit $?"
python - "$n" <<'PY'
import sys,re
n=sys.argv[1]; t=open(f'auftraege/{n}.out',encoding='utf-8',errors='replace').read()
b=re.findall(r'```(?:gdscript|gd)?\s*\n(.*?)\n```',t,re.S)
if not b: print('KEIN CODEBLOCK:',t[-400:]); sys.exit()
c=''.join(chr(ord(x)-0xFF10+48) if 0xFF10<=ord(x)<=0xFF19 else x for x in max(b,key=len)); open(f'models/{n}.gd','w',encoding='utf-8',newline='\n').write(c+'\n'); print(n,len(c.splitlines()),'Zeilen gespeichert')
PY
timeout 60 "$GODOT" --headless --path . -s tools/check.gd -- models/$n.gd > auftraege/$n.check 2>&1
grep -E 'FEHLER|ERROR|FERTIG' auftraege/$n.check | head -12
