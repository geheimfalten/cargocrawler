"""Codex baut und berichtigt die Schiffe: python tools/codex_schiffe.py AUFTRAG [bild ...] | AUFTRAG nur (vorhandene Antwort anwenden)
Schickt auftraege/schiffe/AUFTRAG.txt in einer eigenen, fortlaufenden Sitzung. Codex liest nur, seine Antwort wird hier angewendet:
ganze Dateien als Codeblock mit erster Zeile "# DATEI: pfad", Aenderungen als "DATEI pfad" und Bloecke <<<<<<< ALT / ======= / >>>>>>> NEU."""
import json, os, re, shutil, subprocess, sys

ORT = "auftraege/schiffe/"
ERLAUBT = re.compile(r"^(models/\w+\.gd|world/(rumpf|pruefschiff|werft|baukasten|builder|bauplan|zange|fahrkorb|cable)\.gd|tools/(plan_\w+|schiffbau\w*|schiffpruef\w*)\.py|tools/(schiffpruef\w*|bake)\.gd|kit/\w+\.(gd|gdshader)|world/(neu\w*|haendlerbau|bootsbau|flottenbau)\.gd|tools/neu\w*\.(py|gd))$")


def modell(id):
    """Alles, woraus ein Modell entsteht: sein Aufruf in build, alle benutzten Funktionen, die Konstanten der Datei"""
    import glob
    for f in sorted(glob.glob("models/*.gd")):
        z = open(f, encoding="utf8").read().replace("\r\n", "\n").split("\n")
        st = [i for i, l in enumerate(z) if l.startswith("static func ")]
        fn = {re.match(r"static func (\w+)", z[a]).group(1): (a, b) for a, b in zip(st, st[1:] + [len(z)])}
        if "build" not in fn or "ids" not in fn:
            continue
        t = z[fn["build"][0]:fn["build"][1]]
        i = next((i for i, l in enumerate(t) if re.match(r"\t\t.*\"%s\"" % re.escape(id), l)), -1)
        if i < 0:
            continue
        seg = [t[i]]
        for l in t[i + 1:]:
            if re.match(r"\t\t[^\t]", l):
                break
            seg.append(l)
        ruft = lambda x: [w for w in re.findall(r"\b(\w+)\(", x) if w in fn and w != "build"]
        todo, da = ruft("\n".join(seg)), []
        while todo:
            w = todo.pop(0)
            if w not in da:
                da.append(w)
                todo += ruft("\n".join(z[fn[w][0] + 1:fn[w][1]]))
        out = [f"----- {f}: {id}, Aufruf: {' / '.join(x.strip() for x in seg)} -----"] + [l for l in z[:st[0]] if l.startswith("const")]
        for w in da:
            out += z[fn[w][0]:fn[w][1]]
        return out
    raise SystemExit("Modell nicht gefunden: " + id)


def auftrag(p):
    out = []
    for z in open(p, encoding="utf8").read().split("\n"):
        if z.startswith("@@DATEI "):
            q = z.split()[1:]
            zeilen = open(q[0], encoding="utf8", errors="replace").read().split("\n")
            zeilen = zeilen[int(q[1]) - 1:int(q[2])] if len(q) > 2 else zeilen
            out += [f"----- {q[0]} -----", *zeilen, "----- Ende -----"]
        elif z.startswith("@@MODELL "):
            out += modell(z.split()[1])
        else:
            out.append(z)
    return "\n".join(out)


def schicken(n, bilder):
    kenn = ORT + os.environ.get("SITZUNG", "sitzung") + ".txt"
    alt = open(kenn).read().strip() if os.path.exists(kenn) else ""
    cmd = [shutil.which("codex"), "exec"] + (["resume", alt] if alt else ["--no-subagents", "-s", "read-only"]) + ["--json", "-o", ORT + n + ".out"]
    cmd += ["-c", 'sandbox_mode="read-only"', "-c", 'approval_policy="never"', "-c", "mcp_servers.node_repl.enabled=false", "--effort", "high"]
    for b in bilder:
        cmd += ["-i", b]
    with open(ORT + n + ".log", "wb") as log:
        r = subprocess.run(cmd + ["-"], input=auftrag(ORT + n + ".txt").encode("utf8"), stdout=log, stderr=subprocess.STDOUT)
    t = open(ORT + n + ".log", encoding="utf8", errors="replace").read()
    m = re.search(r'"thread_id":"([^"]+)"', t)
    if m and not alt:
        open(kenn, "w").write(m.group(1))
    print("Codex fertig, Code", r.returncode)
    if r.returncode:
        raise SystemExit(t[-900:])


def anwenden(n):
    t = open(ORT + n + ".out", encoding="utf8", errors="replace").read().replace("\r\n", "\n").replace("\u200b", "")
    t = "".join(chr(ord(x) - 0xFF10 + 48) if 0xFF10 <= ord(x) <= 0xFF19 else x for x in t)
    for block in re.findall(r"```\w*\s*\n(.*?)\n```", t, re.S):
        kopf, _, rest = block.partition("\n")
        m = re.match(r"#+ ?DATEI: *(\S+)", kopf)
        if m and ERLAUBT.match(m.group(1)):
            open(m.group(1), "w", encoding="utf8", newline="\n").write(rest + "\n")
            print("NEU", m.group(1), len(rest.splitlines()), "Zeilen")
        elif m:
            print("NICHT ERLAUBT", m.group(1))
    d, datei = {}, None
    for m in re.finditer(r"^DATEI (\S+)[ \t]*\n|^<<<<<<< ALT\n(.*?)\n=======\n(.*?)\n?>>>>>>> NEU", t, re.S | re.M):
        if m.group(1):
            datei = m.group(1)
        else:
            d.setdefault(datei, []).append((m.group(2), m.group(3)))
    for f, l in d.items():
        if not f or not ERLAUBT.match(f):
            print("NICHT ERLAUBT", f)
            continue
        s = open(f, encoding="utf8", newline="").read()
        crlf = "\r\n" in s
        s = s.replace("\r\n", "\n")
        schlecht = [a for a, b in l if s.count(a) != 1]
        if schlecht:
            print("NICHT GESCHRIEBEN", f, [(s.count(a), a[:90]) for a in schlecht])
            continue
        for a, b in l:
            s = s.replace(a, b)
        open(f, "w", encoding="utf8", newline="").write(s.replace("\n", "\r\n") if crlf else s)
        print(f, len(l), "Ersetzungen")


if __name__ == "__main__":
    if sys.argv[2:] != ["nur"]:
        schicken(sys.argv[1], sys.argv[2:])
    anwenden(sys.argv[1])
