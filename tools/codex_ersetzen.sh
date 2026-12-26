#!/bin/bash
# codex_ersetzen.sh name: Codex (nur lesend) antwortet mit Ersetzungen fuer vorhandene Dateien unter models/. Alles oder nichts je Datei.
#   nur = schon vorhandene Antwort anwenden:  codex_ersetzen.sh name nur
. tools/env.sh; cxpath
n=$1
[ "$2" = nur ] || node --no-deprecation "$(cygpath -m "$HOME")/.claude/plugins/cache/openai-codex/codex/1.0.6/scripts/codex-companion.mjs" task --fresh "$(cat auftraege/$n.txt)" > auftraege/$n.out 2> auftraege/$n.log
echo "== $n codex exit $?"
[ "$2" = holen ] && exit
PYTHONIOENCODING=utf-8 python - "$n" <<'PY'
import sys,re,os
t=open(f'auftraege/{sys.argv[1]}.out',encoding='utf-8',errors='replace').read().replace('\r\n','\n').replace('\u200b','')
d={}
for m in re.finditer(r'^DATEI (\S+)[ \t]*\n|^<<<<<<< ALT\n(.*?)\n=======\n(.*?)\n?>>>>>>> NEU',t,re.S|re.M):
    if m.group(1): datei=m.group(1); continue
    d.setdefault(datei,[]).append((m.group(2),m.group(3)))
if not d: print('KEINE ERSETZUNG:',t[-600:]); sys.exit(1)
for f,l in d.items():
    if not re.fullmatch(r'models/\w+\.gd',f): print('UEBERGANGEN, nicht unter models/:',f); continue
    s=open(f,encoding='utf-8',newline='').read(); crlf='\r\n' in s; s=s.replace('\r\n','\n'); schlecht=0
    for a,b in l:
        if s.count(a)!=1: schlecht+=1; print(f'FEHLER {f}: {s.count(a)} Treffer fuer',repr(a[:90])); continue
        s=s.replace(a,b)
    if schlecht: print(f,'NICHT geschrieben'); continue
    open(f,'w',encoding='utf-8',newline='').write(s.replace('\n','\r\n') if crlf else s); print(f,len(l),'Ersetzungen')
print(t[t.rfind('>>>>>>> NEU')+11:].strip())
PY
