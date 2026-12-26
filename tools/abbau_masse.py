"""Masse der Modelle fuer die Abbaustation und die Steckbriefe, die tools/plan_abbau.py braucht, kurz als Text fuer Codex."""
import json, re
m = json.load(open("data/masse.json", encoding="utf8"))
for k in sorted(m):
    if re.match(r"ab_|tt_|li_|kl_|nd_|ma_|fk_|sm_|o2_|tv_|sc_|rr_handlauf|rr_leine|bs_flutlicht|asteroid_4|f_verteiler|splitter_|lu_schott", k):
        c, d = m[k]
        print(k, *(round(x, 2) for x in d), "" if max(map(abs, c)) < 0.02 else "Mitte %s" % [round(x, 2) for x in c], end="; ")
print("\n\nSteckbriefe:")
for k, a in json.load(open("data/module.json", encoding="utf8")).items():
    if k in ("dose", "verteiler", "kran", "kranpult", "flutlicht", "funkgeraet"):
        print(k, json.dumps({f: v for f, v in a.items() if f in ("modell", "bau", "anschluesse", "gibt", "braucht", "leitet", "last", "rang", "pult", "abgaenge", "einstellungen")}, ensure_ascii=False))
