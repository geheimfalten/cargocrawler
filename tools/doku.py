"""Codereferenz aus den Skripten: python tools/doku.py  -> docs/CODE_REFERENZ.md
Nur woertlich Vorhandenes: Klasse, Basis, Kopfkommentar, Signale, Enums, innere Klassen, oeffentliche Funktionen."""
import glob, os, re

ZIEL = "docs/CODE_REFERENZ.md"
TEILE = [("Hauptszene und Oberfläche", "*.gd"), ("Welt", "world/*.gd"), ("Spielfigur", "player/*.gd"), ("Orbit", "orbit/*.gd"), ("Modellbaukasten", "kit/*.gd")]
KURZ = [("Modelle", "models/*.gd"), ("Werkzeuge", "tools/*")]


def lesen(p):
    return open(p, encoding="utf8", errors="replace").read().replace("\r\n", "\n").split("\n")


def zelle(s):
    return s.replace("|", "\\|").replace("<", "&lt;").strip()


def vorspann(z, i):
    """Dokumentationskommentar direkt ueber Zeile i"""
    out = []
    while i > 0 and z[i - 1].startswith("##"):
        i -= 1
        out.insert(0, z[i][2:].strip())
    return " ".join(out)


def kopf(z):
    """Erster ##-Block vor der ersten Deklaration"""
    out = []
    for q in z:
        if q.startswith("##"):
            out.append(q[2:].strip())
        elif out or re.match(r"(static |@\w+ )*(var|const|func|enum|signal|class) ", q):
            break
    return " ".join(x for x in out if x)


def signatur(z, i):
    """Funktionskopf, auch ueber mehrere Zeilen"""
    s = z[i]
    while not re.search(r":\s*(#.*)?$", s) and i + 1 < len(z):
        i += 1
        s += " " + z[i].strip()
    s = re.sub(r"\s*:\s*(#.*)?$", "", s)
    return re.sub(r"\(\s+", "(", re.sub(r"\s+\)", ")", re.sub(r"\s+", " ", s))).replace("static func ", "static ").replace("func ", "")


def datei(p):
    z = lesen(p)
    t = "\n".join(z)
    name = re.search(r"^class_name (\w+)", t, re.M)
    basis = re.search(r"^extends (.+)$", t, re.M)
    out = [f"### `{p}`" + (f" · {name[1]}" if name else ""), "", f"[Quelltext](../{p}) · {len(z) - 1} Zeilen · Basis `{basis[1].strip() if basis else 'RefCounted'}`", ""]
    k = kopf(z)
    if k:
        out += ["> " + zelle(k), ""]
    for titel, muster in (("Signale", r"^signal (.+?)\s*(##.*)?$"), ("Aufzählungen", r"^enum (.+?)\s*(##.*)?$"), ("Innere Klassen", r"^class (\w+.*?):\s*(##.*)?$")):
        l = [f"`{m[0].strip()}`" for m in re.findall(muster, t, re.M) if not (titel == "Aufzählungen" and m[0].strip().endswith("{"))]
        if l:
            out += [f"**{titel}:** " + ", ".join(l), ""]
    f = [(i, signatur(z, i)) for i, q in enumerate(z) if re.match(r"(static )?func [a-zA-Z]", q)]
    if f:
        out += ["| Funktion | Kommentar im Code |", "|---|---|"]
        out += [f"| [`{zelle(s)}`](../{p}#L{i + 1}) | {zelle(vorspann(z, i))} |" for i, s in f]
        out.append("")
    return out


def main():
    out = ["# Codereferenz", "", "Erzeugt von `tools/doku.py`, nicht von Hand ändern. Kommentare sind wörtlich aus dem Code übernommen. Funktionen mit führendem `_` gelten als intern und fehlen hier. Erklärungen stehen in [CODE.md](CODE.md).", ""]
    for titel, muster in TEILE:
        l = sorted(glob.glob(muster))
        out += [f"## {titel}", ""]
        for p in l:
            out += datei(p.replace(os.sep, "/"))
    for titel, muster in KURZ:
        out += [f"## {titel}", "", "| Datei | Kopfkommentar im Code |", "|---|---|"]
        for p in sorted(glob.glob(muster)):
            p = p.replace(os.sep, "/")
            if not p.endswith((".gd", ".py", ".sh")):
                continue
            z = lesen(p)
            if p.endswith(".gd"):
                k = kopf(z)
            elif p.endswith(".py"):
                m = re.search(r'^"""(.*?)(\n|""")', "\n".join(z), re.S)
                k = m[1] if m else ""
            else:
                k = next((q.lstrip("# ") for q in z if q.startswith("# ")), "")
            out.append(f"| [`{p}`](../{p}) | {zelle(k)} |")
        out.append("")
    open(ZIEL, "w", encoding="utf8", newline="\n").write("\n".join(out))
    print(ZIEL, len(out), "Zeilen")


if __name__ == "__main__":
    main()
