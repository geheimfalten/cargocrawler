"""Konzept-Splashscreen: treibende Sauerstoffflasche vor rostigen Paneelen, lose Kabel nah an der Kamera. python tools/splash_bild.py [ziel.png]"""
import sys, math, random
from PIL import Image, ImageDraw, ImageFilter, ImageFont
W, H = 1920, 1080
r = random.Random(7)
img = Image.new("RGB", (W, H), (14, 12, 14))
d = ImageDraw.Draw(img, "RGBA")
# Hintergrund: rostige Paneele mit Nieten, leicht schraeg, dunkel
panels = Image.new("RGB", (W, H), (20, 16, 16))
p = ImageDraw.Draw(panels, "RGBA")
for gx in range(-1, 9):
    for gy in range(-1, 6):
        x0 = gx * 260 + (gy % 2) * 90 - 40; y0 = gy * 220 - 30
        base = r.choice([(74, 42, 28), (88, 50, 30), (62, 40, 32), (96, 62, 36), (54, 38, 34)])
        p.rectangle([x0, y0, x0 + 252, y0 + 212], fill=base + (255,), outline=(26, 20, 18, 255), width=5)
        for k in range(26):
            cx = x0 + r.uniform(8, 244); cy = y0 + r.uniform(8, 204); s = r.uniform(6, 40)
            p.ellipse([cx - s, cy - s * .5, cx + s, cy + s * .5], fill=(140, 76, 36, r.randint(20, 70)))
        for cxn, cyn in ((x0 + 14, y0 + 14), (x0 + 238, y0 + 14), (x0 + 14, y0 + 198), (x0 + 238, y0 + 198)):
            p.ellipse([cxn - 5, cyn - 5, cxn + 5, cyn + 5], fill=(40, 30, 26, 255), outline=(130, 96, 70, 200))
panels = panels.filter(ImageFilter.GaussianBlur(2.2))
# Vignette und warmer Schein von links oben
vig = Image.new("L", (W, H), 0); v = ImageDraw.Draw(vig)
for i in range(60):
    k = i / 60; v.ellipse([-W * (0.1 + 0.7 * (1 - k)) + 200, -H * (0.1 + 0.7 * (1 - k)) + 80, W * (0.5 + 0.7 * k) + 700, H * (0.6 + 0.7 * k) + 500], fill=int(255 * k ** 1.6 / 6))
dunkel = Image.new("RGB", (W, H), (6, 6, 10))
img = Image.composite(panels, dunkel, vig.point(lambda a: min(255, int(a * 6))).filter(ImageFilter.GaussianBlur(60)))
d = ImageDraw.Draw(img, "RGBA")
# Sauerstoffflasche, schraeg treibend
fl = Image.new("RGBA", (700, 700), (0, 0, 0, 0)); f = ImageDraw.Draw(fl)
f.rounded_rectangle([210, 150, 490, 620], 110, fill=(40, 118, 128, 255), outline=(18, 40, 46, 255), width=6)
f.rectangle([210, 330, 490, 400], fill=(228, 222, 206, 255)); f.rectangle([210, 330, 490, 338], fill=(18, 40, 46, 255)); f.rectangle([210, 392, 490, 400], fill=(18, 40, 46, 255))
f.ellipse([235, 175, 330, 300], fill=(90, 170, 178, 120))        # Glanz
f.rectangle([320, 96, 380, 160], fill=(150, 140, 120, 255), outline=(40, 34, 30, 255), width=4)   # Hals
f.rectangle([300, 70, 400, 104], fill=(190, 150, 70, 255), outline=(60, 44, 20, 255), width=4)     # Ventil
f.rectangle([396, 80, 470, 94], fill=(190, 150, 70, 255), outline=(60, 44, 20, 255), width=3)
f.ellipse([452, 70, 494, 104], fill=(184, 52, 40, 255), outline=(60, 20, 16, 255), width=4)        # Handrad
for k in range(30):
    x = r.uniform(215, 485); y = r.uniform(160, 610)
    f.line([x, y, x + r.uniform(-14, 14), y + r.uniform(10, 40)], fill=(30, 70, 76, 120), width=2)   # Kratzer
for k in range(10):
    x = r.uniform(230, 470); y = r.uniform(420, 600); s = r.uniform(8, 26)
    f.ellipse([x - s, y - s * .6, x + s, y + s * .6], fill=(120, 70, 36, 90))                      # Rost
fl = fl.rotate(-24, resample=Image.BICUBIC, expand=True)
sh = Image.new("RGBA", fl.size, (0, 0, 0, 0))
img.paste(fl, (1010, 170), fl)
# Kabel im Vordergrund, unscharf, nah an der Kamera
kab = Image.new("RGBA", (W, H), (0, 0, 0, 0)); kd = ImageDraw.Draw(kab)
def kabel(x0, y0, x1, y1, sag, col, w):
    pts = []
    for i in range(41):
        t = i / 40
        pts.append((x0 + (x1 - x0) * t + math.sin(t * 6 + x0) * 14, y0 + (y1 - y0) * t + math.sin(math.pi * t) * sag))
    kd.line(pts, fill=col, width=w, joint="curve")
    kd.line([(x, y - w * .25) for x, y in pts], fill=tuple(min(255, c + 40) for c in col[:3]) + (140,), width=max(2, w // 5))
kabel(-50, -20, 380, 640, 120, (190, 60, 44, 255), 34)
kabel(120, -40, 640, 520, 80, (36, 38, 42, 255), 26)
kabel(1880, -30, 1560, 760, 140, (60, 120, 170, 255), 40)
kabel(1700, 0, 1960, 540, 60, (214, 176, 60, 255), 22)
kab = kab.filter(ImageFilter.GaussianBlur(5))
img.paste(kab, (0, 0), kab)
# Schein, Titel
glow = Image.new("RGBA", (W, H), (0, 0, 0, 0)); g = ImageDraw.Draw(glow)
for i in range(30):
    k = i / 30; g.ellipse([300 - 700 * (1 - k), 120 - 500 * (1 - k), 300 + 700 * (1 - k) + 400, 120 + 500 * (1 - k) + 300], fill=(255, 190, 110, int(4 * k)))
img.paste(glow, (0, 0), glow)
d = ImageDraw.Draw(img, "RGBA")
try:
    ft = ImageFont.truetype("arialbd.ttf", 120); fs = ImageFont.truetype("arial.ttf", 34)
except Exception:
    ft = fs = ImageFont.load_default()
d.text((120, 800), "CARGOCRAWLER", font=ft, fill=(240, 226, 200, 245), stroke_width=3, stroke_fill=(20, 14, 12, 255))
# Abdunkeln zu den Raendern (Vignette), damit die Flasche leuchtet
vg = Image.new("L", (W, H), 0); vd = ImageDraw.Draw(vg)
for i in range(40):
    k = i / 40
    vd.ellipse([-300 * (1 - k) - 100 + 700 * k * 0.3, -250 * (1 - k) + 150 * k * 0.3, W + 300 * (1 - k) + 100 - 700 * k * 0.3 + 0, H + 250 * (1 - k) - 150 * k * 0.3], outline=None, fill=int(255 * k))
vg = vg.filter(ImageFilter.GaussianBlur(90))
img = Image.composite(img, Image.new("RGB", (W, H), (6, 5, 7)), vg.point(lambda a: int(70 + a * 0.73)))
img.save(sys.argv[1] if len(sys.argv) > 1 else "docs/bilder/splash_konzept.png")
