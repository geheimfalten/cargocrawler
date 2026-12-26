"""Masse aller Modelle, die der Bau der Raetselraeume braucht, kurz als Text: Name Breite Hoehe Tiefe (Mitte, falls nicht 0)."""
import json, re
m = json.load(open("data/masse.json", encoding="utf8"))
story = open("tools/raeume_story.py", encoding="utf8").read()
arten = {a["modell"] for a in json.load(open("data/module.json", encoding="utf8")).values()}
for k in sorted(m):
    if k.startswith("rr_") or f'"{k}"' in story or k in arten or k in ("bordcomputer", "navcomputer", "batteriekern") or k.startswith(("asteroid_", "lu_", "rt_", "f_halter", "eb_", "rohr_")):
        c, d = m[k]
        print(k, *(round(x, 2) for x in d), "" if max(map(abs, c)) < 0.02 else "Mitte %s" % [round(x, 2) for x in c], end="; ")
print("\n\nSteckbriefe:")
for k, a in json.load(open("data/module.json", encoding="utf8")).items():
    if k in ("reaktor", "schaltschrank", "verteiler", "dose", "akkubank", "tank", "ventil", "pumpe", "wassertank", "wasseraufbereiter", "luftaufbereiter", "schwerkraftplatte", "kran", "kranpult", "reaktorpult", "automatik", "fuehler_bewegung",
             "warnleuchte", "verzweiger_sprit", "steuercomputer", "brueckenpult", "speicher", "flutlicht", "reservetank"):
        print(k, json.dumps({f: ([round(x, 2) for x in v] if isinstance(v, list) and v and isinstance(v[0], float) else v) for f, v in a.items() if f in ("modell", "bau", "anschluesse", "halter", "gibt", "braucht", "leitet", "faecher", "last", "rang", "pult")}, ensure_ascii=False), "Varianten", sorted(a.get("varianten", {})))
