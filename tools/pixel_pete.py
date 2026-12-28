"""Pixelbild einer Dose 'Pete' (eigenes Etikett, erfundenes Maskottchen). Aufruf: python tools/pixel_pete.py [ziel.png]"""
import sys
from PIL import Image
S = 48
im = Image.new("RGBA", (S, S), (0, 0, 0, 0))
P = im.load()
def rect(x0, y0, x1, y1, c):
    for y in range(y0, y1):
        for x in range(x0, x1):
            P[x, y] = c
LINIE = (30, 24, 28, 255); STAHL = (176, 184, 192, 255); STAHL2 = (122, 130, 142, 255); STAHL3 = (214, 220, 226, 255)
ETI = (38, 124, 142, 255); ETI2 = (28, 92, 108, 255); GELB = (247, 200, 70, 255); GELB2 = (214, 150, 40, 255); ROT = (214, 72, 56, 255); WEISS = (248, 240, 224, 255)
# Dose: Koerper x 8..40, y 10..40
rect(8, 10, 40, 40, LINIE)
rect(9, 11, 39, 39, ETI)
rect(9, 11, 12, 39, ETI2); rect(36, 11, 39, 39, ETI2)   # Schattenstreifen
# Deckel und Boden (Falz)
rect(7, 8, 41, 11, LINIE); rect(8, 9, 40, 11, STAHL); rect(8, 9, 40, 10, STAHL3); rect(8, 10, 40, 11, STAHL2)
rect(7, 39, 41, 42, LINIE); rect(8, 39, 40, 41, STAHL); rect(8, 40, 40, 41, STAHL2)
# Oeffnerring
rect(20, 5, 28, 8, LINIE); rect(21, 6, 27, 7, STAHL3); rect(22, 7, 26, 8, STAHL2)
# gelbes Etikettband
rect(9, 16, 39, 34, GELB); rect(9, 16, 39, 17, LINIE); rect(9, 33, 39, 34, LINIE); rect(9, 31, 39, 33, GELB2)
# Maskottchen: kleine Sonne mit Schnurrbart
for dy in range(-4, 5):
    for dx in range(-4, 5):
        if dx * dx + dy * dy <= 17:
            P[24 + dx, 24 + dy] = ROT
for dy in range(-5, 6):
    for dx in range(-5, 6):
        if 17 < dx * dx + dy * dy <= 28:
            P[24 + dx, 24 + dy] = LINIE
for k in range(8):
    import math
    a = k * math.pi / 4
    x = int(round(24 + 7 * math.cos(a))); y = int(round(24 + 7 * math.sin(a)))
    P[x, y] = LINIE
P[22, 22] = WEISS; P[26, 22] = WEISS; P[22, 23] = LINIE; P[26, 23] = LINIE
rect(21, 26, 28, 27, LINIE); P[20, 25] = LINIE; P[28, 25] = LINIE
# Schrift PETE als Pixelbuchstaben (3x5) auf dem blauen Teil oben
BUCH = {"P": ["111", "101", "111", "100", "100"], "E": ["111", "100", "111", "100", "111"], "T": ["111", "010", "010", "010", "010"]}
x = 14
for ch in "PETE":
    for j, row in enumerate(BUCH[ch]):
        for i, v in enumerate(row):
            if v == "1":
                P[x + i, 12 + j] = WEISS
    x += 5
rect(14, 36, 34, 37, ETI2)
big = im.resize((S * 16, S * 16), Image.NEAREST)
bg = Image.new("RGBA", big.size, (46, 42, 56, 255))
bg.alpha_composite(big)
bg.convert("RGB").save(sys.argv[1] if len(sys.argv) > 1 else "docs/bilder/pete_dose.png")
