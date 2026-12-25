"""Meldet die Pruefung in tools/schiffbau.py wirklich jeden Regelverstoss?   python tools/schiffbau_probe.py
Baut einen fehlerfreien Raum, dann je Fall einen Fehler ein und sucht die passende Meldung."""
import subprocess
import sys

GRUND = '''
from schiffbau import *
beginne("probe", "Probe", (0, 0, 5), 8)
raum("r", "Raum", (-3, 3), (-2, 2), (3, 11), "reaktor")
einstieg("luke", "r", "steuerbord", 9.5, halb=5.0)
rumpfteil("rumpf", 10, 8, 14)
an_wand("akku", "akkubank", "r", "heck", -1.2)
an_wand("v", "verteiler", "r", "backbord", 6.0, y=0.6, licht=["r"])
deckenlicht("v", "r")
verlege("akku", "v")
'''
ENDE = '''
fertig(speichern=False)
'''
FAELLE = [
    ("fehlerfrei", "", None),
    ("Kabel durch ein Modul", 'im_raum("t", "tank", "r", 0, 7)\ngestell("t")\nan_wand("l", "flutlicht", "r", "steuerbord", 7, y=0.5)\nkabel("v.u1", "l.netz", "s7", "y-0.9", "xB")', "laeuft durch"),
    ("zwei Leitungen ineinander", 'an_wand("s", "speicher", "r", "backbord", 9.0)\nan_wand("s2", "speicher", "r", "backbord", 7.8)\nkabel("v.u2", "s.netz", "y-0.4", "s9")\nkabel("v.u3", "s2.netz", "y-0.4", "s8")', "trifft"),
    ("Module ineinander", 'an_wand("s", "speicher", "r", "backbord", 9.0)\nan_wand("s2", "speicher", "r", "backbord", 9.4)', "steckt in"),
    ("Modul ragt aus dem Raum", 'modul("s", "speicher", (2.9, -0.8, 6), raum="r")', "ragt bei"),
    ("Halterung haengt in der Luft", 'im_raum("tk", "tank", "r", 0.5, 6.5)', "ohne Halt"),
    ("Verbraucher ohne Strom", 'an_wand("l", "luftpult", "r", "bug", 0)', "bekommt kein strom"),
    ("falsche Leitungsart", 'im_raum("w", "wassertank", "r", 1.2, 6.5)\nkabel("v.u1", "w.wasser")', "passt nicht an"),
    ("Anschluss doppelt belegt", 'an_wand("l", "flutlicht", "r", "bug", 0, y=0)\nkabel("v.u1", "l.netz", "y-1.5")\nkabel("v.u1", "l.netz", "y-1.7")', "-mal belegt"),
    ("Kabel zu lang", 'an_wand("l", "funkgeraet", "r", "bug", 1.0)\nkabel("v.u1", "l.netz", "y-1.6", "x2.7", "y1.5", "s4")', "erlaubt sind"),
    ("kein Ausgang", 'P["oeffnungen"].clear()', "kein Weg nach draussen"),
    ("kein Platz fuer die Leitung", 'an_wand("s", "speicher", "r", "bug", 0)\nfor a in range(-9, 10):\n    for b in (0, 1):\n        balken((-3, -2 + b * 0.0 + (a + 9) * 0.21, 8), (3, -2 + (a + 9) * 0.21, 8), 0.2, 0.2)\nbalken((0, -4, 8), (0, 4, 8), 9, 9)\nverlege("v", "s.netz")', "kein Weg gefunden"),
]


def main():
    schlecht = 0
    for name, code, soll in FAELLE:
        r = subprocess.run([sys.executable, "-c", "import sys; sys.path.insert(0, 'tools')\n" + GRUND + code + ENDE], capture_output=True, text=True, encoding="utf8", errors="replace", env={**__import__("os").environ, "PYTHONIOENCODING": "utf8"})
        z = [l.strip() for l in r.stdout.splitlines() if "FEHLER" in l]
        ok = r.returncode == 0 and (not z if soll is None else any(soll in l for l in z))
        schlecht += not ok
        print(("  ok     " if ok else "  FEHLER ") + name + ("" if ok else f": {z or r.stderr[-300:]}"))
    print(f"{schlecht} von {len(FAELLE)} Faellen falsch")
    return schlecht


sys.exit(main())
