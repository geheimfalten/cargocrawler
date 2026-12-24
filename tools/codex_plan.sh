#!/bin/bash
# codex_plan.sh name ziel: Codex (nur lesend) liefert einen Plan als JSON-Antwort, gespeichert wird er in ziel.
. tools/env.sh; cxpath
n=$1
node --no-deprecation "$(cygpath -m "$HOME")/.claude/plugins/cache/openai-codex/codex/1.0.6/scripts/codex-companion.mjs" task --fresh "$(cat auftraege/$n.txt)" > auftraege/$n.out 2> auftraege/$n.log
echo "== $n codex exit $?"
python - "$n" "$2" <<'PY'
import sys,re,json
t=open(f'auftraege/{sys.argv[1]}.out',encoding='utf-8',errors='replace').read()
b=re.findall(r'```(?:json)?\s*\n(.*?)\n```',t,re.S) or [t]
try: d=json.loads(max(b,key=len))
except Exception as e: print('KEIN GUELTIGES JSON:',e,t[-300:]); sys.exit(1)
json.dump(d,open(sys.argv[2],'w',encoding='utf-8',newline='\n'),ensure_ascii=False,indent=1); print(sys.argv[1],'gespeichert:',len(d) if isinstance(d,list) else list(d))
PY
