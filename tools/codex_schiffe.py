"""Codex baut und berichtigt die Schiffe: python tools/codex_schiffe.py AUFTRAG [bild ...] | AUFTRAG nur (vorhandene Antwort anwenden)
Schickt auftraege/schiffe/AUFTRAG.txt in einer eigenen, fortlaufenden Sitzung. Codex liest nur, seine Antwort wird hier angewendet:
ganze Dateien als Codeblock mit erster Zeile "# DATEI: pfad", Aenderungen als "DATEI pfad" und Bloecke <<<<<<< ALT / ======= / >>>>>>> NEU."""
import json, os, re, shutil, subprocess, sys

ORT = "auftraege/schiffe/"
ERLAUBT = re.compile(r"^(models/\w+\.gd|world/(rumpf|pruefschiff|werft|baukasten|builder|bauplan)\.gd|tools/(plan_\w+|schiffbau\w*|schiffpruef\w*)\.py|tools/(schiffpruef\w*|bake)\.gd|kit/\w+\.(gd|gdshader)|world/neu\w*\.gd|tools/neu\w*\.(py|gd))$")


def auftrag(p):
    out = []
    for z in open(p, encoding="utf8").read().split("\n"):
        if z.startswith("@@DATEI "):
            q = z.split()[1:]
            zeilen = open(q[0], encoding="utf8", errors="replace").read().split("\n")
            zeilen = zeilen[int(q[1]) - 1:int(q[2])] if len(q) > 2 else zeilen
            out += [f"----- {q[0]} -----", *zeilen, "----- Ende -----"]
        else:
            out.append(z)
    return "\n".join(out)


def schicken(n, bilder):
    kenn = ORT + os.environ.get("SITZUNG", "sitzung") + ".txt"
    alt = open(kenn).read().strip() if os.path.exists(kenn) else ""
    cmd = [shutil.which("codex"), "exec"] + (["resume", alt] if alt else ["--no-subagents", "-s", "read-only"]) + ["--json", "-o", ORT + n + ".out"]
    cmd += ["-c", 'sandbox_mode="read-only"', "-c", 'approval_policy="never"', "-c", "mcp_servers.node_repl.enabled=false", "-c", 'model_reasoning_effort="high"']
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
