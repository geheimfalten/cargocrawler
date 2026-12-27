"""Masse der Werftbauteile ut_... und Steckbriefe einiger Arten, kurz als Text fuer Codex."""
import json
m = json.load(open("data/masse.json", encoding="utf8"))
for k in sorted(m):
    if k.startswith(("ut_", "halterung", "wr_stecker", "f_halter_96")):
        c, d = m[k]
        print(k, *(round(x, 2) for x in d), "" if max(map(abs, c)) < 0.02 else "Mitte %s" % [round(x, 2) for x in c], end="; ")
print("\n\nSteckbriefe:")
for k, a in json.load(open("data/module.json", encoding="utf8")).items():
    if k in ("dose", "verteiler", "kranpult", "flutlicht"):
        print(k, json.dumps({f: v for f, v in a.items() if f in ("modell", "bau", "anschluesse", "gibt", "braucht", "leitet", "last", "rang", "pult", "abgaenge", "einstellungen")}, ensure_ascii=False))
