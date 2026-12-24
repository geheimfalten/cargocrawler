"""Schreibt data/schiffe/bauart_a.json: den Bauplan des Frachters nach Bauart Anselm.
Raster 4 m. x Steuerbord, y oben, s Meter vom Heck nach vorn. Moebel stehen getrennt in bauart_a_dinge.json."""
import json

TX = (-2.0, -0.4)                      # alle Tueren liegen auf einer Achse
oben, unten, mitte = (1.05, 3.05), (-4.05, -2.05), (-1.0, 1.0)
tuer = lambda s0, s1, y: [TX[0], y[0], s0, TX[1], y[1], s1]

raeume = [
    ["reaktor", "Reaktorraum", -5.2, -4.1, 4.8, 5.2, 4.1, 11.8, "reaktor"],
    ["gang", "Gang durchs Tankfeld", -2.3, -1.1, 12.2, -0.1, 1.1, 20.6, "gang"],
    ["lade", "Laderaum", -5.2, -4.1, 21.0, 5.2, 4.1, 35.8, "laderaum"],
    ["k1", "Kabine 1", -5.2, 1.0, 37.0, -2.7, 4.1, 40.2, "kabine"],
    ["k2", "Kabine 2", -5.2, 1.0, 40.6, -2.7, 4.1, 43.8, "kabine"],
    ["k3", "Kabine 3", 0.3, 1.0, 37.0, 5.2, 4.1, 40.2, "kabine"],
    ["k4", "Waschraum", 0.3, 1.0, 40.6, 5.2, 4.1, 43.8, "kabine"],
    ["flur", "Kabinenflur", -2.3, 1.0, 37.0, -0.1, 4.1, 43.8, "crew"],
    ["messe", "Messe", -5.2, 1.0, 45.0, 5.2, 4.1, 51.8, "crew"],
    ["bruecke", "Brücke", -4.4, 1.0, 53.0, 4.4, 3.9, 64.4, "schiff"],
    ["werkstatt", "Werkstatt", -5.2, -4.1, 37.0, 5.2, -1.0, 43.8, "lager"],
    ["luft", "Lebenserhaltung", -5.2, -4.1, 45.0, 5.2, -1.0, 51.8, "gang"],
    ["rechner", "Rechnerraum", -4.8, -4.1, 53.0, 4.8, -1.0, 61.2, "schiff"],
]
tueren = [tuer(11.8, 12.2, mitte), tuer(20.6, 21.0, mitte)]
for a, b in ((35.8, 37.0), (43.8, 45.0), (51.8, 53.0)):
    tueren += [tuer(a, b, oben), tuer(a, b, unten)]
for r, s in (("k1", 38.0), ("k2", 41.6)):
    tueren.append([-2.7, 1.05, s, -2.3, 3.05, s + 1.0])
for r, s in (("k3", 38.0), ("k4", 41.6)):
    tueren.append([-0.1, 1.05, s, 0.3, 3.05, s + 1.0])
tueren.append([3.4, -1.0, 50.4, 4.5, 1.0, 51.5])      # Steigschacht Messe - Lebenserhaltung

# Luken in den Zwischenraum: Name, Quader, offene Seite
luken = [
    ["wl_wasch", 2.6, 0.6, 40.9, 3.6, 1.0, 41.9, "unten"],
    ["wl_werk", 2.6, -1.0, 40.9, 3.6, -0.6, 41.9, "oben"],
    ["wl_lade", 2.6, -3.4, 20.55, 3.6, -2.4, 21.0, "heck"],
    ["wl_reaktor", 3.0, -3.4, 4.35, 4.0, -2.4, 4.8, "heck"],
    ["wl_rechner", 2.6, -4.55, 57.0, 3.6, -4.1, 58.0, "unten"],
]
oeffnungen = [
    ["tor", -8.2, -2.2, 30.4, -5.2, 2.2, 34.6, "backbord"],
    ["dock", -3.75, 4.1, 46.45, -2.65, 6.25, 47.55, "oben"],
    ["bugfenster", -3.4, 2.2, 64.4, 3.4, 3.7, 64.9, "bug"],
]
kaesten = [
    [-5.4, -4.3, 4.6, 5.4, 4.3, 12.0], [-2.5, -1.3, 12.0, 0.1, 1.3, 20.8], [-5.4, -4.3, 20.8, 5.4, 4.3, 36.0],
    [-5.4, 0.8, 36.8, 5.4, 4.3, 44.0], [-5.4, 0.8, 44.8, 5.4, 4.3, 52.0], [-4.6, 0.8, 52.8, 4.6, 4.1, 64.6],
    [-5.4, -4.3, 36.8, 5.4, -0.8, 44.0], [-5.4, -4.3, 44.8, 5.4, -0.8, 52.0], [-5.0, -4.3, 52.8, 5.0, -0.8, 61.4],
]
for a, b in ((36.0, 36.8), (44.0, 44.8), (52.0, 52.8)):
    for y in (oben, unten):
        kaesten.append([TX[0] - 0.24, y[0] - 0.2, a, TX[1] + 0.24, y[1] + 0.24, b])
kaesten += [[3.2, -0.8, 50.2, 4.7, 0.8, 51.7], [-7.9, -2.4, 30.2, -5.4, 2.4, 34.8], [-3.95, 4.3, 46.25, -2.45, 5.9, 47.75]]

# Leitungen: Medium, von, nach, Radius, Weg
S, D, W, T = ("strom", 0.12), ("daten", 0.07), ("wasser", 0.12), ("sprit", 0.14)
leit = []
def l(m, a, b, *weg): leit.append([m[0], a, b, m[1], [list(q) for q in weg]])
l(S, "s_reaktor", "s_lade", (1.6, 4.72, 8.3), (0.05, 4.72, 8.3), (0.05, 4.72, 28.4))
l(S, "s_reaktor", "s_heck", (0.05, 4.72, 8.3), (0.05, 4.72, 2.4))
l(S, "s_lade", "s_mitte", (0.05, 4.72, 28.4), (0.05, 4.72, 36.55), (0.05, -0.5, 36.55), (0.05, -0.5, 40.4))
l(S, "s_mitte", "s_messe", (0.05, -0.5, 40.4), (0.05, -0.5, 48.4))
l(S, "s_messe", "s_bug", (0.05, -0.5, 48.4), (0.05, -0.5, 57.0))
l(D, "d_reaktor", "d_lade", (0.45, 4.68, 8.3), (0.45, 4.68, 28.4))
l(D, "d_reaktor", "d_heck", (0.45, 4.68, 8.3), (0.45, 4.68, 2.4))
l(D, "d_lade", "d_mitte", (0.45, 4.68, 28.4), (0.45, 4.68, 36.3), (0.45, -0.55, 36.3), (0.45, -0.55, 40.4))
l(D, "d_mitte", "d_messe", (0.45, -0.55, 40.4), (0.45, -0.55, 48.4))
l(D, "d_messe", "d_bug", (0.45, -0.55, 48.4), (0.45, -0.55, 57.0))
l(W, "w_reaktor", "w_lade", (0.9, 4.72, 8.3), (0.9, 4.72, 28.4))
l(W, "w_lade", "w_mitte", (0.9, 4.72, 28.4), (0.9, 4.72, 36.4), (0.9, -0.5, 36.4), (0.9, -0.5, 40.4))
l(W, "w_mitte", "w_messe", (0.9, -0.5, 40.4), (0.9, -0.5, 48.4))
l(W, "w_messe", "w_bug", (0.9, -0.5, 48.4), (0.9, -0.5, 57.0))
module, geraete = [], []
X = 0.58                                # Treibstoff laeuft zwischen Gang und Tanks
for s in (14.2, 18.6):
    n = "a" if s < 16 else "b"
    for x in (2.1, -2.1):
        for y in (2.95, -2.95):
            k = "tank_%s%d" % (n, len([m for m in module if m["name"].startswith("tank_" + n)]) + 1)
            h = 1 if y > 0 else -1
            module.append({"name": k, "id": "f_tank", "titel": "Treibstofftank", "kg": 420, "wert": 260, "p": [x, y, s], "rot": [0, 0, 0 if h > 0 else 180],
                           "ecken": [[0, 1.715, 0.9], [0, 1.715, -0.9]], "halter": "f_halter_129", "info": "Speist die Haupttriebwerke."})
            geraete.append({"n": k, "t": "Treibstofftank", "gibt": {"sprit": k}, "ist": k})
            q = "%s_%s" % (n, "o" if h > 0 else "u")
            if x > 0: l(("sprit", 0.09), k, q, (1.1, y, s), (X, y, s))
            else: l(("sprit", 0.09), k, q, (x, 1.95 * h, s), (x, 1.62 * h, s), (X, 1.62 * h, s))
    l(T, n + "_o", n + "_u", (X, 2.95, s), (X, -2.95, s))
    l(T, n + "_u", n + "_m", (X, -2.95, s), (X, -4.75, s))
l(T, "b_m", "a_m", (X, -4.75, 18.6), (X, -4.75, 14.2))
l(T, "a_m", "t_ventil", (X, -4.75, 14.2), (X, -4.75, 10.25))
l(T, "t_ventil_aus", "t_pumpe", (X, -4.75, 9.75), (X, -4.75, 3.8))
l(T, "t_druck", "t_heck", (X, -4.75, 2.6), (X, -4.75, 1.6), (X, 0.0, 1.6))
for k, (x, y) in enumerate(((3.4, 2.6), (-3.4, 2.6), (3.4, -2.6), (-3.4, -2.6)), 1):
    if y > 0: l(("sprit", 0.1), "t_heck", "t_" + ("stb" if x > 0 else "bb"), (X, 0.0, 1.6), (x, 0.0, 1.6))
    l(("sprit", 0.1), "t_" + ("stb" if x > 0 else "bb"), "tw%d" % k, (x, 0.0, 1.6), (x, y, 1.6), (x, y, 0.1))

aussen = [["f_schubgeruest", 0, 0, 2.5, 0, 0, 0], ["f_bugpanzer", 0, -0.8, 69.0, 0, 0, 0],
          ["f_kuehlflaeche", -3.25, 6.3, 13.0, 0, 0, 0], ["f_kuehlflaeche", -3.25, 6.3, 22.6, 0, 0, 0], ["f_kuehlflaeche", 3.25, 6.3, 13.0, 0, 0, 0], ["f_kuehlflaeche", 3.25, 6.3, 22.6, 0, 0, 0],
          ["f_aufbau", -3.4, 6.9, 35.4, 0, 0, 0], ["f_mast", -3.4, 11.3, 32.0, 0, 0, 0], ["c_antennenreihe", -4.8, 8.6, 37.0, 0, -90, 0],
          ["f_andockkragen", -3.2, 6.3, 47.0, 0, 0, 0], ["f_torrahmen", -8.05, 0, 32.5, 0, 90, 0],
          ["f_poslampe_rot", -7.4, 5.35, 60.9, 0, 0, 45], ["f_poslampe_gruen", 7.4, 5.35, 60.9, 0, 0, -45], ["f_poslampe_rot", -6.6, 4.9, 1.5, 0, 0, 45], ["f_poslampe_gruen", 6.6, 4.9, 1.5, 0, 0, -45]]
for s in (6, 26, 42, 50, 54, 58):
    for x in (-1, 1):
        aussen.append(["f_handlauf", x * 8.08, 2.2, s, 90, 90 * x, 0])
for x in (-3.4, 3.4):
    for y in (-2.6, 2.6):
        geraete.append({"n": "triebwerk_%d" % (1 + (x < 0) + 2 * (y < 0)), "t": "Haupttriebwerk", "teil": ["f_triebwerk", x, y, -2.45, 0, 0, 0], "braucht": {"sprit": "tw%d" % (1 + (x < 0) + 2 * (y < 0)), "daten": "d_heck"}, "mit": ["pumpe", "kurs"], "aus": True})
# Technik im Zwischenraum und Schotten
technik = [["f_schott", -1.2, y, s, 0, 0, 0] for a, y in ((36.4, 2.05), (44.4, 2.05), (52.4, 2.05), (36.4, -3.05), (44.4, -3.05), (52.4, -3.05)) for s in (a,)]
technik += [["f_schott", -1.2, 0, 12.0, 0, 0, 0], ["f_schott", -1.2, 0, 20.8, 0, 0, 0]]
technik += [["f_wartungsluke", 3.1, 0.82, 41.4, 90, 0, 0], ["f_wartungsluke", 3.1, -0.82, 41.4, 90, 0, 0], ["f_wartungsluke", 3.1, -2.9, 20.8, 0, 0, 0], ["f_wartungsluke", 3.5, -2.9, 4.6, 0, 0, 0], ["f_wartungsluke", 3.1, -4.3, 57.5, 90, 0, 0]]
module += [{"name": "kapsel", "id": "dock_kapsel", "titel": "Rettungskapsel", "kg": 1500, "wert": 420, "p": [-3.2, 8.45, 47.0], "rot": [90, 0, 0], "ecken": [[0.9, 0.9, 1.75], [-0.9, 0.9, 1.75], [0.9, -0.9, 1.75], [-0.9, -0.9, 1.75]], "halter": "halterung", "info": "Hängt an vier Klammern."}]
for r, s in (("reaktor", "s_reaktor"), ("lade", "s_lade"), ("werkstatt", "s_mitte"), ("messe", "s_messe"), ("luft", "s_messe"), ("bruecke", "s_bug"), ("rechner", "s_bug")):
    geraete.append({"n": "v_" + r, "t": "Verteiler", "ding": ["f_verteiler", r], "braucht": {"strom": s}, "licht": {"lade": ["lade", "gang"], "werkstatt": ["werkstatt", "k1", "k2", "k3", "k4", "flur"]}.get(r, [r])})
geraete += [
    {"n": "reaktor", "t": "Reaktor", "ding": ["f_reaktor", "reaktor"], "gibt": {"strom": "s_reaktor"}, "braucht": {"wasser": "w_reaktor"}, "geduld": 40},
    {"n": "akku", "t": "Akkubank", "ding": ["f_akkubank", "rechner"], "gibt": {"strom": "s_bug"}, "faecher": {"id": "batteriekern", "p": [[-0.8, 0.15, -0.05], [0, 0.15, -0.05], [0.8, 0.15, -0.05]], "voll": 2}},
    {"n": "rechner", "t": "Rechner", "ding": ["f_rechner", "rechner"], "gibt": {"daten": "d_bug"}, "braucht": {"strom": "s_bug"}, "mit": ["v_rechner"]},
    {"n": "wasser", "t": "Wasseraufbereiter", "ding": ["f_wasseraufbereiter", "luft"], "gibt": {"wasser": "w_messe"}, "braucht": {"strom": "s_messe"}, "mit": ["v_luft"]},
    {"n": "lueftung", "t": "Luftaufbereiter", "ding": ["f_luftaufbereiter", "luft"], "braucht": {"strom": "s_messe", "wasser": "w_messe"}, "mit": ["v_luft"]},
    {"n": "ventil", "t": "Treibstoffventil", "teil": ["f_ventil", X, -4.75, 10.0, 0, 0, 0], "leitet": {"sprit": ["t_ventil", "t_ventil_aus"]}, "pult": "ventil"},
    {"n": "pumpe", "t": "Treibstoffpumpe", "teil": ["f_pumpe", X, -4.75, 3.2, 0, 90, 0], "leitet": {"sprit": ["t_pumpe", "t_druck"]}, "braucht": {"strom": "s_heck"}},
    {"n": "kurs", "t": "Navigationscomputer", "teil": ["f_steckplatz", 3.6, 1.13, 63.4, 0, 0, 0], "braucht": {"strom": "s_bug"}, "faecher": {"id": "navcomputer", "p": [[0, 0.36, 0]], "voll": 1}},
    {"n": "tor", "t": "Ladetor", "braucht": {"strom": "s_lade"}, "mit": ["v_lade"], "aus": True},
    {"n": "kran", "t": "Ladekran", "braucht": {"strom": "s_lade"}, "mit": ["v_lade"], "arm": [0.4, 4.1, 27.6], "park": [0, 3.0, 3.6]},
    {"n": "p_reaktor", "t": "Reaktorpult", "ding": ["f_reaktorpult", "reaktor"], "pult": "schalter", "steuert": ["reaktor"]},
    {"n": "p_tor", "t": "Ladepult", "ding": ["f_ladepult", "lade"], "pult": "schalter", "steuert": ["tor"], "braucht": {"strom": "s_lade"}},
    {"n": "p_kran", "t": "Kransteuerung", "ding": ["s_armsteuerung", "lade"], "pult": "arm", "steuert": ["kran"], "braucht": {"strom": "s_lade"}},
    {"n": "p_luft", "t": "Luftpult", "ding": ["f_luftpult", "luft"], "pult": "schalter", "steuert": ["wasser", "lueftung"], "braucht": {"strom": "s_messe"}},
    {"n": "p_netz", "t": "Netzpult", "ding": ["f_netzpult", "rechner"], "pult": "netz", "braucht": {"strom": "s_bug", "daten": "d_bug"}},
    {"n": "p_bruecke", "t": "Brückenpult", "ding": ["f_bruecke_pult", "bruecke"], "pult": "schalter", "steuert": ["triebwerk_1", "triebwerk_2", "triebwerk_3", "triebwerk_4"], "braucht": {"strom": "s_bug", "daten": "d_bug"}},
]
plan = {
    "titel": "Frachter nach Bauart Anselm", "mitte": 32.0, "steg": 0.5, "feldmass": 4.6, "ebene": 2.4,
    "form": [[0, 7.2, 5.3, 2.2, 0], [4, 8, 6, 2.4, 0], [62, 8, 6, 2.4, 0], [66.4, 6.3, 4.6, 2.3, -0.5], [68, 4.7, 3.3, 1.5, -0.8]],
    "spanten": [0.4] + list(range(4, 61, 4)) + [62, 66], "felder": list(range(0, 61, 4)) + [62, 66.4, 68], "deck": list(range(36, 61, 4)),
    "spant_luecken": [[32, 3], [32, 2]], "laengs": [[-2.1, 5.42], [2.1, 5.42], [-2.1, -5.42], [2.1, -5.42]],
    "glas": [[0, 62], [1, 62], [2, 62], [0, 66.4], [1, 66.4], [2, 66.4]], "streifen": [[0, 0], [2, 0], [3, 0], [7, 0], [4, 0], [6, 0], [0, 60], [2, 60], [3, 60], [7, 60], [4, 60], [6, 60]],
    "bruch": [4.9, 62.2, 13.0, 57.0], "start": [-1.2, 0.2, 24.0], "raeume": raeume, "tueren": tueren, "luken": luken, "oeffnungen": oeffnungen, "kaesten": kaesten,
    "nachtrag": [{"id": "s_armsteuerung", "r": "lade", "p": [0.7, -3.5, 21.27], "w": 0}, {"id": "f_deckenlampe", "r": "gang", "p": [-1.2, 1.02, 14.3], "w": 90}, {"id": "f_deckenlampe", "r": "gang", "p": [-1.2, 1.02, 18.5], "w": 90},
                 {"id": "f_deckenlampe", "r": "flur", "p": [-1.2, 4.02, 38.6], "w": 90}, {"id": "f_deckenlampe", "r": "flur", "p": [-1.2, 4.02, 42.2], "w": 90}],
    "leitungen": leit, "aussen": aussen, "technik": technik, "module": module, "geraete": geraete,
}
if __name__ == "__main__":
    json.dump(plan, open("data/schiffe/bauart_a.json", "w", encoding="utf8", newline="\n"), ensure_ascii=False, indent=1)
    print({k: len(v) for k, v in plan.items() if isinstance(v, list)})
