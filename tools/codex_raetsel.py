"""Eine einzige Codex-Sitzung fuer die Raetselraeume: python tools/codex_raetsel.py AUFTRAG [bild ...]
Schickt auftraege/raetsel/AUFTRAG.txt. Beim ersten Mal entsteht die Sitzung, danach laeuft sie ueber ihre Kennung weiter.
Codex liest nur. Jede Datei steht in der Antwort als Block, dessen erste Zeile "# DATEI: pfad" lautet, und wird hier gespeichert."""
import json, os, re, shutil, subprocess, sys

ORT = "auftraege/raetsel/"
ERLAUBT = re.compile(r"^(models/(raetsel|abbau|neue|ut|lx|fr)_\w+\.gd|world/abbau\w*\.gd|world/werftbau\.gd|world/neu_\w+\.gd|world/werft_\w+\.gd|tools/plan_(abbau|werft)\w*\.py|tools/plan_(kutter|risse)\.py|tools/himmel_\w+\.py|tools/plan_raetsel\w*\.py|world/raetsel\w*\.gd|data/raetsel\w*\.json)$")


def auftrag(p):
    """@@DATEI pfad [von bis] und @@LAUF befehl werden durch Inhalt ersetzt, weil Codex selbst nicht nachlesen kann."""
    out = []
    for z in open(p, encoding="utf8").read().split("\n"):
        if z.startswith("@@DATEI "):
            q = z.split()[1:]
            zeilen = open(q[0], encoding="utf8", errors="replace").read().split("\n")
            zeilen = zeilen[int(q[1]) - 1:int(q[2])] if len(q) > 2 else zeilen
            out += [f"----- {q[0]} -----", *zeilen, "----- Ende -----"]
        elif z.startswith("@@LAUF "):
            l = subprocess.run([sys.executable, *z.split()[1:]], capture_output=True, text=True, encoding="utf8", errors="replace", env={**os.environ, "PYTHONIOENCODING": "utf8"})
            out += [l.stdout + l.stderr]
        else:
            out.append(z)
    return "\n".join(out)


def main():
    global ORT
    n, bilder = sys.argv[1], sys.argv[2:]
    kennung = ORT + "sitzung.txt"
    if "/" in n: # anderer Ordner, gleiche Sitzung: abbau/1_werkzeug
        ORT, n = "auftraege/%s/" % n.split("/")[0], n.split("/")[1]
    alt = open(kennung).read().strip() if os.path.exists(kennung) else ""
    cmd = [shutil.which("codex"), "exec"] + (["resume", alt] if alt else ["--no-subagents", "-s", "read-only"]) + ["--json", "-o", ORT + n + ".out"]
    # wie im Codex-Plugin: nie nachfragen, dafuer strikt nur lesen. node_repl aus, weil unklar ist, ob dort die Sandbox gilt
    cmd += ["-c", 'sandbox_mode="read-only"', "-c", 'approval_policy="never"', "-c", "mcp_servers.node_repl.enabled=false"]
    for b in bilder:
        cmd += ["-i", b]
    cmd.append("-")
    with open(ORT + n + ".log", "wb") as log:
        r = subprocess.run(cmd, input=auftrag(ORT + n + ".txt").encode("utf8"), stdout=log, stderr=subprocess.STDOUT)
    for z in open(ORT + n + ".log", encoding="utf8", errors="replace"):
        m = re.search(r'"thread_id":"([^"]+)"', z)
        if m and not alt:
            alt = m.group(1)
            open(kennung, "w").write(alt)
    print("Codex fertig, Code", r.returncode, "Sitzung", alt)
    if r.returncode or not os.path.exists(ORT + n + ".out"):
        raise SystemExit(open(ORT + n + ".log", encoding="utf8", errors="replace").read()[-900:])
    t = open(ORT + n + ".out", encoding="utf8", errors="replace").read()
    t = "".join(chr(ord(x) - 0xFF10 + 48) if 0xFF10 <= ord(x) <= 0xFF19 else x for x in t)   # Codex schreibt manchmal breite Ziffern
    zahl = 0
    for block in re.findall(r"```\w*\s*\n(.*?)\n```", t, re.S):
        kopf, _, rest = block.partition("\n")
        m = re.match(r"#+ ?DATEI: *(\S+)", kopf)
        if not m:
            continue
        p = m.group(1)
        if not ERLAUBT.match(p):
            print("NICHT ERLAUBT:", p)
            continue
        open(p, "w", encoding="utf8", newline="\n").write(rest + "\n")
        print(p, len(rest.splitlines()), "Zeilen")
        zahl += 1
    if not zahl:
        raise SystemExit("KEINE DATEI: " + t[-800:])


main()
