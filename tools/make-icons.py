#!/usr/bin/env python3
"""Erzeugt Icons und Logo von PiXX Fernwartung aus dem PiXX-Media-Logo.

Vorlage: branding/icon.svg (= favicon.svg der Website pixx-media.de) und
branding/logo.svg (= logo.svg der Website). Die SVGs werden hier mit Pillow
nachgezeichnet (zwei gedrehte, abgerundete Karten in Rot #e5241d und Grau
#818181, darüber ein schwarzer Balken mit weißer Schrift), damit kein
SVG-Renderer nötig ist.

Ergebnis (wird ins Repository eingecheckt):

  branding/icon.ico        16, 20, 24, 32, 40, 48, 64, 128, 256 px
  branding/icon.png        256 px  (Flutter assets/icon.png, res/icon.png)
  branding/logo.png        600 x 120 px (Flutter assets/logo.png, Anzeige max. 300 x 60)

Aufruf (Pillow nötig: pip install pillow):

  python3 tools/make-icons.py [--font /pfad/zu/Fett.ttf]

Schrift: Vorgabe ist eine fette Grotesk (Liberation Sans Bold, Arial-metrisch
gleich; sonst DejaVu Sans Bold / FreeSans Bold).
"""
from __future__ import annotations

import argparse
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "branding"

RED = (0xE5, 0x24, 0x1D, 255)
GRAY = (0x81, 0x81, 0x81, 255)
BLACK = (0, 0, 0, 255)
WHITE = (255, 255, 255, 255)

FONT_CANDIDATES = [
    "/usr/share/fonts/truetype/liberation/LiberationSans-Bold.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    "/usr/share/fonts/truetype/freefont/FreeSansBold.ttf",
    "C:/Windows/Fonts/arialbd.ttf",
]
ICO_SIZES = [16, 20, 24, 32, 40, 48, 64, 128, 256]


def find_font(explicit: str | None) -> str:
    for cand in ([explicit] if explicit else []) + FONT_CANDIDATES:
        if cand and Path(cand).is_file():
            return cand
    raise SystemExit("Keine fette Schrift gefunden — bitte --font angeben.")


def rotated_card(canvas: Image.Image, box, radius, angle, color, center):
    """Abgerundetes Rechteck zeichnen und um `center` drehen (Grad, SVG-Sinn)."""
    layer = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(layer).rounded_rectangle(box, radius=radius, fill=color)
    # SVG rotate(+a) dreht im Uhrzeigersinn, Pillow rotate(+a) gegen ihn
    layer = layer.rotate(-angle, resample=Image.BICUBIC, center=center)
    canvas.alpha_composite(layer)


def draw_text(canvas, text, font_path, size, center, fill):
    draw = ImageDraw.Draw(canvas)
    font = ImageFont.truetype(font_path, size)
    draw.text(center, text, font=font, fill=fill, anchor="mm")


def make_icon(px: int, font_path: str) -> Image.Image:
    """favicon.svg (viewBox 32 x 32) in hoher Auflösung, dann verkleinert."""
    big = 1024
    s = big / 32
    img = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    c = (16 * s, 16 * s)
    card = (3 * s, 6 * s, 29 * s, 26 * s)
    rotated_card(img, card, 3 * s, -6, RED, c)
    rotated_card(img, card, 3 * s, 4, GRAY, c)
    ImageDraw.Draw(img).rounded_rectangle((2 * s, 9 * s, 30 * s, 23 * s), radius=2 * s, fill=BLACK)
    draw_text(img, "PiXX", font_path, int(11 * s), (16 * s, 16.4 * s), WHITE)
    return img.resize((px, px), Image.LANCZOS)


def make_logo(font_path: str) -> Image.Image:
    """logo.svg (240 x 72), Schrift „PiXX Fernwartung“, Ausgabe 600 x 120."""
    w, h = 1200, 360
    s = w / 240
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    c = (120 * s, 36 * s)
    card = (14 * s, 10 * s, 226 * s, 62 * s)
    rotated_card(img, card, 6 * s, -3, RED, c)
    rotated_card(img, card, 6 * s, 2.5, GRAY, c)
    ImageDraw.Draw(img).rounded_rectangle((8 * s, 16 * s, 232 * s, 56 * s), radius=5 * s, fill=BLACK)
    draw_text(img, "PiXX Fernwartung", font_path, int(22 * s), (120 * s, 36.5 * s), WHITE)
    img = img.crop(img.getbbox())
    img.thumbnail((600, 120), Image.LANCZOS)
    return img


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--font", help="Pfad zu einer fetten TrueType-Schrift")
    args = parser.parse_args()
    font_path = find_font(args.font)
    OUT.mkdir(parents=True, exist_ok=True)

    icon256 = make_icon(256, font_path)
    icon256.save(OUT / "icon.png")
    # Jede Größe eigens verkleinern (schärfer als Pillows automatische Ableitung)
    frames = [make_icon(px, font_path) for px in ICO_SIZES]
    frames[-1].save(OUT / "icon.ico", format="ICO",
                    sizes=[(px, px) for px in ICO_SIZES], append_images=frames[:-1])
    make_logo(font_path).save(OUT / "logo.png")
    print(f"Schrift: {font_path}")
    for name in ("icon.ico", "icon.png", "logo.png"):
        print(f"  {OUT / name}  ({(OUT / name).stat().st_size} Bytes)")


if __name__ == "__main__":
    main()
