#!/usr/bin/env python3
"""
Build Daily Jackie frames for the CrowPanel 4.2" e-paper (400x300, 1-bit).

Input:
  photos/      any .jpg/.jpeg/.png/.webp/.heic of Jackie
  fullscreen/  finished 400x300 designs, shown as-is with no quote added
  quotes.txt   one Jackie quote per line (blank lines and lines starting with # ignored)

Output:
  frames/N.bin      15,000-byte raw bitmaps (MSB first, 1 = black) the device downloads
  frames/count.txt  how many frames exist
  previews/N.png    what each frame will look like on the screen

Every photo is paired with a quote. There is one frame per photo;
quotes are reused when there are fewer quotes than photos (and photos are
reused if there are more quotes than photos), so nothing is left out.
"""
from __future__ import annotations

import sys
import textwrap
from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageOps

try:  # iPhone HEIC support, optional
    from pillow_heif import register_heif_opener

    register_heif_opener()
except ImportError:
    pass

W, H = 400, 300
ROOT = Path(__file__).resolve().parent.parent
PHOTOS = ROOT / "photos"
QUOTES = ROOT / "quotes.txt"
FULLSCREEN = ROOT / "fullscreen"
FRAMES = ROOT / "frames"
PREVIEWS = ROOT / "previews"
EXTS = {".jpg", ".jpeg", ".png", ".webp", ".heic", ".heif", ".bmp", ".gif"}

FONT_CANDIDATES = [
    ROOT / "fonts" / "quote.ttf",  # drop your own font here to override
    Path("/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf"),  # GitHub Actions / Linux
    Path("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"),
    Path("/System/Library/Fonts/Supplemental/Georgia Bold.ttf"),  # macOS
    Path("/System/Library/Fonts/Supplemental/Arial Bold.ttf"),
    Path("C:/Windows/Fonts/georgiab.ttf"),
]


def font(size: int) -> ImageFont.FreeTypeFont:
    for p in FONT_CANDIDATES:
        if p.exists():
            return ImageFont.truetype(str(p), size)
    return ImageFont.load_default(size=size)


def prep_photo(path: Path, size: tuple[int, int]) -> Image.Image:
    """Crop to size (biased toward the top, where faces usually are) and punch up contrast."""
    img = Image.open(path)
    img = ImageOps.exif_transpose(img).convert("L")
    img = ImageOps.fit(img, size, Image.LANCZOS, centering=(0.5, 0.35))
    img = ImageOps.autocontrast(img, cutoff=1)
    img = img.filter(ImageFilter.UnsharpMask(radius=1.5, percent=80, threshold=2))
    return img


def photo_frame(photo: Path, number: int) -> Image.Image:
    band = 30
    canvas = Image.new("L", (W, H), 255)
    canvas.paste(prep_photo(photo, (W, H - band)), (0, 0))
    d = ImageDraw.Draw(canvas)
    d.rectangle([0, H - band, W, H], fill=0)
    f = font(17)
    d.text((10, H - band / 2), "DAILY JACKIE", font=f, fill=255, anchor="lm")
    d.text((W - 10, H - band / 2), f"#{number}", font=f, fill=255, anchor="rm")
    return canvas


def fit_quote(d: ImageDraw.ImageDraw, quote: str, box_w: int, box_h: int):
    """Largest font size whose wrapped quote fits in the box."""
    for size in range(30, 11, -1):
        f = font(size)
        avg = d.textlength("abcdefghijklmnopqrstuvwxyz", font=f) / 26
        cols = max(8, int(box_w / avg))
        lines = textwrap.wrap(quote, width=cols)
        line_h = int(size * 1.25)
        too_wide = any(d.textlength(l, font=f) > box_w for l in lines)
        if not too_wide and line_h * len(lines) <= box_h:
            return f, lines, line_h
    f = font(12)
    return f, textwrap.wrap(quote, width=30)[: box_h // 15], 15


def quote_frame(photo: Path, quote: str) -> Image.Image:
    pw = 180  # ~0.6 aspect, close to typical portrait phone crops
    canvas = Image.new("L", (W, H), 255)
    canvas.paste(prep_photo(photo, (pw, H)), (0, 0))
    d = ImageDraw.Draw(canvas)
    d.rectangle([pw, 0, pw + 3, H], fill=0)

    x0, pad = pw + 18, 14
    box_w = W - x0 - pad
    # big decorative quote mark
    d.text((x0 - 4, 4), "\u201c", font=font(64), fill=0)
    attrib_h = 34
    top = 52
    f, lines, line_h = fit_quote(d, quote, box_w, H - top - attrib_h - pad)
    block_h = line_h * len(lines)
    y = top + (H - top - attrib_h - pad - block_h) // 2
    for line in lines:
        d.text((x0, y), line, font=f, fill=0)
        y += line_h
    d.text((W - pad, H - pad), "\u2014 Jackie", font=font(18), fill=0, anchor="rs")
    return canvas


def fullscreen_frame(path: Path) -> Image.Image:
    """A finished design: fit to the screen, snap near-black/near-white so text stays crisp."""
    img = ImageOps.exif_transpose(Image.open(path)).convert("RGBA")
    img = Image.alpha_composite(Image.new("RGBA", img.size, "white"), img).convert("L")
    img = ImageOps.pad(img, (W, H), Image.LANCZOS, color=255)
    img = img.filter(ImageFilter.UnsharpMask(radius=1.5, percent=80, threshold=2))
    lo, hi, gamma = 45, 235, 0.55  # gamma < 1 lifts mid-tones, so shaded faces stay readable
    return img.point(lambda v: round(255 * max(0.0, min(1.0, (v - lo) / (hi - lo))) ** gamma))


def to_bin(img: Image.Image) -> bytes:
    """Dither to 1-bit and pack: MSB first, 1 = black (what Adafruit GFX drawBitmap expects)."""
    bw = img.convert("1")  # Floyd-Steinberg dither
    return bytes(b ^ 0xFF for b in bw.tobytes())  # Pillow packs 1 = white, so invert


def main() -> int:
    photos = sorted(p for p in PHOTOS.glob("*") if p.suffix.lower() in EXTS)
    quotes = []
    if QUOTES.exists():
        quotes = [
            q.strip()
            for q in QUOTES.read_text(encoding="utf-8").splitlines()
            if q.strip() and not q.strip().startswith("#")
        ]
    if not photos:
        print("No photos in photos/ — add some Jackie pics first.", file=sys.stderr)
        return 1

    if not quotes:
        print("No quotes in quotes.txt — every photo needs a quote.", file=sys.stderr)
        return 1

    frames: list[Image.Image] = []
    for k in range(max(len(photos), len(quotes))):
        frames.append(quote_frame(photos[k % len(photos)], quotes[k % len(quotes)]))

    designs = sorted(p for p in FULLSCREEN.glob("*") if p.suffix.lower() in EXTS)
    frames = [fullscreen_frame(p) for p in designs] + frames  # first, so frame 0 is the title screen

    FRAMES.mkdir(exist_ok=True)
    PREVIEWS.mkdir(exist_ok=True)
    for old in list(FRAMES.glob("*.bin")) + list(PREVIEWS.glob("*.png")):
        old.unlink()
    for n, img in enumerate(frames):
        data = to_bin(img)
        assert len(data) == W * H // 8
        (FRAMES / f"{n}.bin").write_bytes(data)
        img.convert("1").save(PREVIEWS / f"{n}.png")
    (FRAMES / "count.txt").write_text(f"{len(frames)}\n")
    print(f"Built {len(frames)} frames ({len(photos)} photos, {len(quotes)} quotes, {len(designs)} full-screen).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
