"""Schnelle Arbeitszeichnung zum Bauplan, ohne Godot (Anleitung: SCHIFFBAU.md).
  python tools/bauzeichnung.py NAME          Draufsicht, Seitenansicht und ein Schnitt je Raum nach shots/bau_NAME.png.
                                             Rote Nummern sind die Verstoesse aus dem letzten Lauf von plan_NAME.py.
  python tools/bauzeichnung.py modul ART ..  Anschluesse und Halterungen einer Modulart nach shots/modul_ART.png, ohne ART alle."""
import json
import os
import re
import sys

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
import numpy as np

ART = json.load(open("data/module.json", encoding="utf8"))
MASS = json.load(open("data/masse.json", encoding="utf8"))
FARBE = {"kabel": "#b98a10", "sprit": "#c03a30", "wasser": "#2f7fb5"}
TINTE, STAHL, WAND, HALTER = "#1b2a33", "#5d7480", "#9aa7ad", "#ea7a26"
ACHSE = ["x Steuerbord", "y oben", "s Heck nach Bug"]
plt.rcParams.update({"font.family": "sans-serif", "font.size": 8, "axes.edgecolor": WAND, "axes.linewidth": 0.6})


def rahmen(ax, titel, i, j):
    ax.set_title(titel, loc="left", fontsize=11, fontweight="bold", color=TINTE)
    ax.set_aspect("equal")
    ax.set_xlabel(ACHSE[i], color=STAHL)
    ax.set_ylabel(ACHSE[j], color=STAHL)
    ax.grid(color="#dfe5e7", lw=0.5)
    ax.tick_params(colors=STAHL, length=2)
    ax.set_axisbelow(True)


def ecken(p, basis, c, d):
    """Acht Ecken eines gedrehten Quaders in Schiffsmass."""
    b = np.array(basis)
    out = []
    for x in (-1, 1):
        for y in (-1, 1):
            for z in (-1, 1):
                q = b @ (np.array(c) + np.array([x * d[0], y * d[1], z * d[2]]) / 2)
                out.append([p[0] + q[0], p[1] + q[1], p[2] - q[2]])
    return np.array(out)


def huelle2(pts):
    """Konvexe Huelle in der Ebene."""
    pts = sorted(map(tuple, np.round(pts, 4)))
    def halb(ps):
        h = []
        for q in ps:
            while len(h) > 1 and (h[-1][0] - h[-2][0]) * (q[1] - h[-2][1]) - (h[-1][1] - h[-2][1]) * (q[0] - h[-2][0]) <= 0:
                h.pop()
            h.append(q)
        return h[:-1]
    return np.array(halb(pts) + halb(pts[::-1]))


def ring(sek, s):
    f = sek["form"]
    for a, b in zip(f, f[1:]):
        if s <= b[0] or b is f[-1]:
            t = min(1, max(0, (s - a[0]) / (b[0] - a[0])))
            w, h, c, y = [a[i] + (b[i] - a[i]) * t for i in range(1, 5)]
            break
    e = [(w, y + h - c), (w - c, y + h), (-w + c, y + h), (-w, y + h - c), (-w, y - h + c), (-w + c, y - h), (w - c, y - h), (w, y - h + c)]
    b, o = np.array(sek["basis"]), np.array(sek["ort"])
    out = []
    for x, y in e:
        q = b @ np.array([x, y, -s])
        out.append([o[0] + q[0], o[1] + q[1], o[2] - q[2]])
    return np.array(out)


def schiff(name):
    P = json.load(open(f"data/schiffe/{name}.json", encoding="utf8"))
    if "module" not in P:
        raise SystemExit(f"{name} ist nicht mit tools/schiffbau.py gebaut")
    f = f".tmp/bau_{name}.json"
    meldungen = json.load(open(f, encoding="utf8")) if os.path.exists(f) else []
    marken = [(k, m, [float(x) for x in re.findall(r"-?\d+\.?\d*", z[-1])]) for k, m in enumerate(meldungen, 1) if (z := re.findall(r"\[-?[\d.]+, -?[\d.]+, -?[\d.]+\]", m))]
    raeume = P["raeume"]
    zeilen = -(-len(raeume) // 3)
    alle = np.concatenate([ring(d, s) for d in P["sektionen"] for s in (d["form"][0][0], d["form"][-1][0])])
    triebwerke = np.concatenate([ecken(m["p"], m["basis"], *MASS.get(ART[m["art"]]["modell"], ([0, 0, 0], [0.5] * 3))) for m in P["module"]])
    lo, hi = np.minimum(alle.min(0), triebwerke.min(0)) - 0.6, np.maximum(alle.max(0), triebwerke.max(0)) + 0.6
    breit = hi - lo
    haupt = max(P["sektionen"], key=lambda d: np.prod(np.max(np.array(d["form"])[:, 1:3], axis=0)))
    quer = np.concatenate([ring(haupt, f[0]) for f in haupt["form"]])
    qlo, qhi = quer.min(0) - 0.8, quer.max(0) + 0.8
    k = 14.6 / breit[2]   # Zoll je Meter
    hoch = [breit[0] * k, breit[1] * k] + [4.5 * (qhi[1] - qlo[1]) / (qhi[0] - qlo[0])] * zeilen
    kopf, fuss = 0.8, 0.9 + 0.17 * len(meldungen)
    ganz = sum(hoch) + 0.75 * (len(hoch) - 1) + kopf + fuss
    fig = plt.figure(figsize=(16, ganz))
    gs = fig.add_gridspec(2 + zeilen, 3, height_ratios=hoch, left=0.05, right=0.965, top=1 - kopf / ganz, bottom=fuss / ganz, hspace=0.75 / (sum(hoch) / len(hoch)), wspace=0.12)
    sichten = [(fig.add_subplot(gs[0, :]), "Draufsicht", 2, 0, None), (fig.add_subplot(gs[1, :]), "Seitenansicht von Steuerbord", 2, 1, None)]
    for k, r in enumerate(raeume):
        sichten.append((fig.add_subplot(gs[2 + k // 3, k % 3]), f"{r[1]}, von Heck gesehen (s {r[4]:g} bis {r[7]:g})", 0, 1, (r[4] - 0.7, r[7] + 0.7, r)))
    for ax, titel, i, j, schnitt in sichten:
        rahmen(ax, titel, i, j)
        def zeigen(q):
            return schnitt is None or schnitt[0] <= q <= schnitt[1]
        for d in P["sektionen"]:
            if schnitt is None:
                h = huelle2(np.concatenate([ring(d, s) for s in [f[0] for f in d["form"]]])[:, [i, j]])
                ax.fill(*h.T, fc="#eef2f3", ec=STAHL, lw=1.0, zorder=1)
                for s in d["spanten"]:
                    h = huelle2(ring(d, s)[:, [i, j]] + np.random.default_rng(0).normal(0, 1e-6, (8, 2)))
                    if len(h) > 2:
                        ax.fill(*h.T, fc="none", ec=STAHL, lw=0.5, ls=(0, (4, 3)), zorder=2)
            elif np.allclose(d["basis"], np.eye(3)) and d["form"][0][0] + d["ort"][2] <= (schnitt[0] + schnitt[1]) / 2 <= d["form"][-1][0] + d["ort"][2]:
                h = ring(d, (schnitt[0] + schnitt[1]) / 2 - d["ort"][2])
                ax.fill(h[:, i], h[:, j], fc="#eef2f3", ec=STAHL, lw=1.0, zorder=1)
        for r in raeume:
            if schnitt is None or r is schnitt[2]:
                a, b = r[2:5], r[5:8]
                ax.add_patch(plt.Rectangle((a[i], a[j]), b[i] - a[i], b[j] - a[j], fc="white", ec=TINTE, lw=1.3, zorder=2.5, alpha=0.85))
                if schnitt is None:
                    ax.text(a[i] + 0.1, b[j] - 0.12, r[1], color=TINTE, fontsize=8, fontweight="bold", va="top", zorder=9)
        for q in P["balken"]:
            if zeigen(q["a"][2]):
                ax.plot([q["a"][i], q["b"][i]], [q["a"][j], q["b"][j]], color=WAND, lw=1.6, zorder=3)
        for m in P["module"]:
            if not zeigen(m["p"][2]):
                continue
            c, d = MASS.get(ART[m["art"]]["modell"], ([0, 0, 0], [0.5] * 3))
            h = huelle2(ecken(m["p"], m["basis"], c, d)[:, [i, j]])
            ax.fill(*h.T, fc="#d5dee1", ec=TINTE, lw=0.8, alpha=0.75, zorder=4)
            if schnitt is not None or np.ptp(h[:, 0]) > 0.7:
                ax.text(m["p"][i], m["p"][j], m["name"], fontsize=6.5, ha="center", va="center", color=TINTE, zorder=9, clip_on=True)
        for l, art in [(l, l["m"]) for l in P["rohre"]] + [(l, "kabel") for l in P["kabel"] + P["licht"]]:
            w = np.array(l["weg"])
            for a, b in zip(w, w[1:]):
                if zeigen(a[2]) or zeigen(b[2]):
                    ax.plot([a[i], b[i]], [a[j], b[j]], color=FARBE[art], lw=1.0 if art == "kabel" else 2.2, solid_capstyle="round", zorder=6 if art == "kabel" else 5)
        for k, m, p in marken:
            if zeigen(p[2]):
                ax.scatter(p[i], p[j], s=150, fc="none", ec="#e0002b", lw=1.8, zorder=11)
                ax.annotate(str(k), (p[i], p[j]), xytext=(9, 7), textcoords="offset points", color="#e0002b", fontweight="bold", fontsize=10, zorder=11)
        ax.set_xlim((lo if schnitt is None else qlo)[i], (hi if schnitt is None else qhi)[i])
        ax.set_ylim((lo if schnitt is None else qlo)[j], (hi if schnitt is None else qhi)[j])
        ax.set_anchor("NW")
    unten = [f"{k}  {m}" for k, m in enumerate(meldungen, 1)] or ["Keine Verstöße."]
    fig.suptitle(f"{P['titel']}: {len(P['module'])} Module, {len(P['rohre'])} Rohre, {len(P['kabel'])} Kabelbäume", x=0.05, y=1 - 0.12 / ganz, ha="left", va="top", fontsize=15, fontweight="bold", color=TINTE)
    fig.text(0.05, 0.1 / ganz, "Gelb Kabelbaum, rot Treibstoff, blau Wasser. Gestrichelt: Spanten.\n" + "\n".join(unten), fontsize=9, color="#e0002b" if meldungen else STAHL, va="bottom")
    os.makedirs("shots", exist_ok=True)
    fig.savefig(f"shots/bau_{name}.png", dpi=95, facecolor="white")
    print(f"shots/bau_{name}.png, {len(meldungen)} Verstoesse, davon {len(marken)} mit Ort")


def modul(n):
    a = ART[n]
    c, d = MASS.get(a["modell"], ([0, 0, 0], [0.5] * 3))
    fig, axs = plt.subplots(1, 3, figsize=(16, 6.4))
    for ax, (i, j, t) in zip(axs, ((0, 1, "Von hinten (Blick nach -z)"), (2, 1, "Von der Seite, vorn ist links"), (0, 2, "Von oben, vorn ist unten"))):
        ax.set_title(t, loc="left", fontsize=10, fontweight="bold", color=TINTE)
        ax.set_aspect("equal")
        ax.grid(color="#dfe5e7", lw=0.5)
        ax.set_axisbelow(True)
        ax.add_patch(plt.Rectangle((c[i] - d[i] / 2, c[j] - d[j] / 2), d[i], d[j], fc="#eef2f3", ec=TINTE, lw=1.2))
        lang = max(d) * 0.13
        for h in a["halter"]:
            ax.scatter(h[i], h[j], marker="s", s=46, fc=HALTER, ec="white", lw=0.8, zorder=4)
        for x, q in a["anschluesse"].items():
            p, r, f = q["p"], q["n"], FARBE[q["art"]]
            ax.scatter(p[i], p[j], s=38, color=f, zorder=5)
            if abs(r[i]) + abs(r[j]) > 0.1:
                ax.annotate("", (p[i] + r[i] * lang, p[j] + r[j] * lang), (p[i], p[j]), arrowprops=dict(arrowstyle="->", color=f, lw=1.8), zorder=5)
            ax.annotate(x, (p[i] + r[i] * lang, p[j] + r[j] * lang), xytext=(4, 4), textcoords="offset points", color=f, fontweight="bold", fontsize=9, zorder=6)
        ax.set_xlabel("xyz"[i])
        ax.set_ylabel("xyz"[j])
        ax.margins(0.18)
        ax.autoscale_view()
    e = "; ".join(f"{k}: {', '.join(q['stufen'])}" for k, q in a["einstellungen"].items()) or "keine"
    fig.suptitle(f"{a['titel']}  ({n}, Modell {a['modell']})", x=0.05, ha="left", fontsize=15, fontweight="bold", color=TINTE)
    fig.text(0.05, 0.02, f"{d[0]:.2f} x {d[1]:.2f} x {d[2]:.2f} m, {a['kg']} kg, {a['wert']} Cr. Orange: Halterungen. Gelb Kabelbaum, rot Treibstoff, blau Wasser, Pfeil: Richtung des Anschlusses.\n"
             f"Braucht: {', '.join(a.get('braucht', {})) or 'nichts'}. Gibt: {', '.join(a.get('gibt', {})) or 'nichts'}. Leitet: {', '.join(a.get('leitet', {})) or 'nichts'}. Einstellungen: {e}.", fontsize=9, color=STAHL)
    fig.subplots_adjust(left=0.05, right=0.98, top=0.86, bottom=0.17, wspace=0.18)
    fig.savefig(f"shots/modul_{n}.png", dpi=85, facecolor="white")
    plt.close(fig)
    print(f"shots/modul_{n}.png")


if len(sys.argv) < 2:
    raise SystemExit(__doc__)
os.makedirs("shots", exist_ok=True)
if sys.argv[1] == "modul":
    for n in sys.argv[2:] or ART:
        modul(n)
else:
    schiff(sys.argv[1])
