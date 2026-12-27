#!/bin/bash
# Webversion nach web/ bauen:   bash tools/web_bauen.sh
# Braucht die Exportvorlage von Godot 4.4.1 mit Threads als .tmp/web/web_release.zip (web_release.zip aus Godot_v4.4.1-stable_export_templates.tpz)
cd "$(dirname "$0")/.." || exit 1
. tools/env.sh
[ -f .tmp/web/web_release.zip ] || { echo "FEHLER: .tmp/web/web_release.zip fehlt"; exit 1; }
rm -rf web && mkdir -p web && touch web/.gdignore
"$GODOT" --headless --path . --export-release Web web/index.html 2>&1 | grep -E "ERROR|WARNING: Export" | head
"$GODOT" --headless --path . -s tools/web_pakete.gd -- web 2>&1 | grep Modelle
touch web/.nojekyll # .gdignore bleibt, sonst importiert Godot die Bilder
# GitHub Pages setzt keine Kopfzeilen fuer Threads, das uebernimmt der Service Worker. Beim ersten Besuch einmal neu laden
python - <<'P'
f = "web/index.html"
s = open(f, encoding="utf8").read()
s = s.replace('<html lang="en">', '<html lang="de">')
alt = "return Promise.reject(new Error('Service worker already exists.'));"
if alt in s:
    s = s.replace(alt, "if (!sessionStorage.getItem('nachgeladen')) { sessionStorage.setItem('nachgeladen', '1'); return navigator.serviceWorker.ready.then(() => { window.location.reload(); return new Promise(() => {}); }); }\n\t\t\t\t\t\t" + alt)
open(f, "w", encoding="utf8", newline="\n").write(s)
P
ls -l web | awk '{print $5, $9}'
