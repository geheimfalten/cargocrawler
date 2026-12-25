"""Fasst die Ergebnisse von modulprobe.gd, einbau.gd und formprobe.gd zu Tabellen zusammen.
   python tools/moduluebersicht.py "SCHNITTE*.jsonl" "EINBAU*.jsonl" FORMPROBE.log  ->  Markdown auf der Konsole
Stufen: gut | klein (Zahl, Halterung oder Form nachtragen) | umbauen (Geraet am Bordnetz ohne Steckbrief)
Als sichtbares Loch zaehlt: mindestens 5 % der Blickstrahlen und 20 cm2."""
import glob, json, re, sys
sys.stdout.reconfigure(encoding="utf8")
lesen = lambda m: [json.loads(z) for f in sorted(glob.glob(m)) for z in open(f, encoding="utf8") if z.strip() != "{}"]
schnitt = {re.sub(r"^.*/|\.res$", "", q["id"]): q for q in lesen(sys.argv[1]) if "schnitte" in q}
orte = {}
for q in lesen(sys.argv[2]): orte.setdefault(q["id"], []).append(q)
form = {m[1]: float(m[2]) for z in open(sys.argv[3], encoding="utf8") if (m := re.match(r"\s+(\S+)\s+im Mittel ([\d.]+)", z))}
brief = {}
for n, q in json.load(open("data/module.json", encoding="utf8")).items(): brief[q["modell"]] = q
kat = {q["id"]: q for q in json.load(open("data/katalog.json", encoding="utf8"))["module"]}
NAME = {"quer": "quer", "laengs": "längs", "schraeg": "schräg", "ende": "am Ende", "quer+2": "2. Schnitt"}

def loecher(q):
	l = []
	for n, s in q["schnitte"].items():
		for k, x in ((n, s), (n + "+2", s.get("nochmal"))):
			if x and x["loch"] >= 5 and x["cm2"] >= 20: l.append((x["loch"], NAME[k]))
	return sorted(l, reverse=True)

def zeile(i):
	q, da, tun, stufe = schnitt.get(i), orte.get(i, []), [], 0
	bef = []
	l = loecher(q) if q else []
	if l:
		bef.append("Loch " + ", ".join(f"{n} {p:.0f} %" for p, n in l))
		tun.append("Lücke im Schneider schließen")
		stufe = 1
	fest = [x for x in da if x["fest"]]
	b = brief.get(i)
	gel = next((x["geloest"] for x in fest if "geloest" in x), None)
	if fest and b and gel:
		bef.append(f"gelöst {gel[1]:.0f} kg, {gel[2]} Cr statt {b['kg']:.0f} kg, {b['wert']:.0f} Cr")
		tun.append("Masse und Wert aus dem Steckbrief nehmen")
		stufe = max(stufe, 1)
	if not b and any("geraet" in x for x in da):
		bef.append(f"am Bordnetz ohne Steckbrief, gelöst {gel[2]} Cr" if gel else "am Bordnetz ohne Steckbrief")
		tun.append("Steckbrief mit Halterungen und Anschlüssen anlegen")
		stufe = 2
	h = kat.get(i, {}).get("halter")
	if b and h and h != len(b["halter"]):
		bef.append(f"Halterungen: Katalog {h}, Steckbrief {len(b['halter'])}")
		tun.append("Halterungen angleichen")
		stufe = max(stufe, 1)
	if form.get(i, 0) > 0.15:
		bef.append(f"Kollision im Mittel {form[i]:.2f} m vor dem Netz")
		tun.append("Form aus mehreren Blöcken backen")
		stufe = max(stufe, 1)
	ms = max(x["ms"] for s in q["schnitte"].values() for x in (s, s.get("nochmal") or s)) if q else 0
	if ms > 1500:
		bef.append(f"Schnitt bis {ms / 1000:.1f} s (Server)")
	return stufe, i, "; ".join(bef) or "ohne Befund", "; ".join(tun) or "keine", sum(x["fest"] + x["lose"] for x in da), len(da)

STUFE = ["gut", "klein", "umbauen"]
module = sorted({*brief, *kat, *(i for i, l in orte.items() if any("geraet" in x for x in l))} & set(schnitt))
titel = lambda i: brief[i]["titel"] if i in brief else kat[i]["name"] if i in kat else orte[i][0]["titel"]
tab = sorted((zeile(i) for i in module), key=lambda z: (-z[0], -z[4]))
print("ZAHL", {STUFE[k]: sum(z[0] == k for z in tab) for k in range(3)})
print("| Modul | Stufe | Verbaut | Befund | Vorschlag |\n|---|---|---|---|---|")
for z in tab: print(f"| {titel(z[1])} `{z[1]}` | {STUFE[z[0]]} | {z[4]} an {z[5]} Ort{'en' * (z[5] != 1)} | {z[2]} | {z[3]} |")
rest = sorted((zeile(i) for i in schnitt if i not in module), key=lambda z: (-z[0], -z[4], z[1]))
print("REST", {STUFE[k]: sum(z[0] == k for z in rest) for k in range(3)})
print("| Teil | Stufe | Verbaut | Befund |\n|---|---|---|---|")
for z in rest:
	if z[0]: print(f"| `{z[1]}` | {STUFE[z[0]]} | {z[4]} | {z[2]} |")
print("GUT", ", ".join(f"`{z[1]}`" for z in rest if not z[0]))
