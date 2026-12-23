#!/bin/bash
# Veroeffentlicht web/ auf dem Zweig gh-pages (nur die Browserversion, ohne Verlauf).
set -e
URL=$(git remote get-url origin); N=$(git config user.name); M=$(git config user.email)
rm -rf .tmp/seite; mkdir -p .tmp/seite; cp web/index.* .tmp/seite/; touch .tmp/seite/.nojekyll
cd .tmp/seite; git init -q -b gh-pages; git config user.name "$N"; git config user.email "$M"; git config core.autocrlf false
git add -A; git commit -q -m "Browserversion"; git push -q -f "$URL" gh-pages; echo veroeffentlicht
