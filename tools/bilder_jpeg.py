"""Alle Bilder eines Ordners in ein JPEG:  python tools/bilder_jpeg.py [ORDNER] [breite=320] [q=80] [einzeln] [ersetzen]
ORDNER: Vorgabe shots. Ergebnis: ORDNER/alle.jpg, Raster mit Dateinamen
einzeln: statt eines Rasters jede PNG als eigenes JPEG daneben
ersetzen: Originale danach in den Papierkorb, nur nach geprueftem Ergebnis"""
import math, os, subprocess, sys
from PIL import Image, ImageDraw, ImageFont, ImageOps

ENDEN = (".png", ".jpg", ".jpeg", ".webp", ".bmp")


def papierkorb(dateien):
    """Windows-Papierkorb, Pfade ueber stdin"""
    ps = ("Add-Type -AssemblyName Microsoft.VisualBasic; [Console]::InputEncoding=[Text.Encoding]::UTF8; "
          "while($p=[Console]::In.ReadLine()){[Microsoft.VisualBasic.FileIO.FileSystem]::DeleteFile($p,'OnlyErrorDialogs','SendToRecycleBin')}")
    subprocess.run(["powershell", "-NoProfile", "-Command", ps], input="\n".join(os.path.abspath(d) for d in dateien), text=True, encoding="utf8", check=True)
    return sum(not os.path.exists(d) for d in dateien)


def main():
    arg = sys.argv[1:]
    opt = dict(a.split("=", 1) for a in arg if "=" in a)
    ordner = next((a for a in arg if "=" not in a and a not in ("einzeln", "ersetzen")), "shots")
    breite, q = int(opt.get("breite", 320)), int(opt.get("q", 80))
    ziel = os.path.join(ordner, "alle.jpg")
    bilder = sorted(os.path.join(ordner, f) for f in os.listdir(ordner) if f.lower().endswith(ENDEN) and f != "alle.jpg")
    if not bilder:
        sys.exit("Keine Bilder in " + ordner)
    vorher = sum(os.path.getsize(b) for b in bilder)
    fertig, neu = [], []
    if "einzeln" in arg:
        for b in bilder:
            z = os.path.splitext(b)[0] + ".jpg"
            if b.lower().endswith((".jpg", ".jpeg")) or os.path.exists(z):
                continue
            Image.open(b).convert("RGB").save(z, quality=q, optimize=True)
            Image.open(z).load()
            fertig.append(b)
            neu.append(z)
    else:
        spalten = math.ceil(math.sqrt(len(bilder)))
        zeilen = math.ceil(len(bilder) / spalten)
        h, text = breite * 9 // 16, 20
        blatt = Image.new("RGB", (spalten * breite, zeilen * (h + text)), "#15181b")
        stift, schrift = ImageDraw.Draw(blatt), ImageFont.truetype("C:/Windows/Fonts/segoeui.ttf", 13)
        for i, b in enumerate(bilder):
            x, y = i % spalten * breite, i // spalten * (h + text)
            try:
                k = ImageOps.contain(Image.open(b).convert("RGB"), (breite - 4, h - 4))
            except OSError as e:
                print("nicht lesbar, bleibt liegen:", b, e)
                continue
            blatt.paste(k, (x + (breite - k.width) // 2, y + (h - k.height) // 2))
            stift.text((x + 4, y + h), os.path.basename(b), "#c8d0d4", schrift)
            fertig.append(b)
        blatt.save(ziel, quality=q, optimize=True)
        Image.open(ziel).load()
        neu.append(ziel)
    print("%d Bilder, %.1f MB -> %d JPEG, %.1f MB" % (len(fertig), vorher / 1e6, len(neu), sum(os.path.getsize(n) for n in neu) / 1e6))
    if "ersetzen" in arg:
        print("%d Originale im Papierkorb" % papierkorb(fertig))


if __name__ == "__main__":
    main()
