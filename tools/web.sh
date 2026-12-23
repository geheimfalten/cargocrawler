#!/bin/bash
# Browserversion nach web/ exportieren. Braucht .tmp/web/web_release.zip aus dem offiziellen Vorlagenpaket von Godot 4.4.1.
. tools/env.sh
mkdir -p web; printf '' > web/.gdignore
"$GODOT" --headless --path . --export-release Web web/index.html 2>&1 | grep -iE 'ERROR|failed' | head
python - <<'PY'
# Beim allerersten Besuch steuert der Service Worker die Seite noch nicht: einmal nachladen statt schwarz bleiben.
p='web/index.html'; s=open(p,encoding='utf-8').read()
a="return Promise.reject(new Error('Service worker already exists.'));"
assert a in s
s=s.replace(a,"if (!sessionStorage.getItem('nachgeladen')) { sessionStorage.setItem('nachgeladen', '1'); return navigator.serviceWorker.ready.then(() => { window.location.reload(); return new Promise(() => {}); }); }\n\t\t\t\t\t\t"+a)
s=s.replace('<html lang="en">','<html lang="de">')
open(p,'w',encoding='utf-8',newline='\n').write(s)
PY
ls -la web/index.pck web/index.wasm | awk '{print $5,$9}'
