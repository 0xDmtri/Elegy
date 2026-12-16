# /// script
# requires-python = ">=3.11"
# dependencies = ["pillow==13.0.0", "vtracer==1.0.0", "resvg-py==0.5.0"]
# ///
"""Generate the full-window Elegy door print and two local Ghostty themes."""

import argparse
import hashlib
import io
import subprocess
from pathlib import Path

import resvg_py
import vtracer
from PIL import Image, ImageChops, ImageColor, ImageDraw, ImageFilter, ImageOps

HERE = Path(__file__).resolve().parent
OUT = HERE / "out"
SIZE = (3440, 2236)
# GTA Boss, dusk (docs/references.md, E). The panel coordinates depend on this framing.
SOURCE = "https://img.gtaboss.gg/articles/gta-6-yagos-elegy-hero.webp"
SHA256 = "bad35846f04500240b94950533c08686544826121eddec7aa418d9e90089c414"
INKS = ("#120e26", "#3b3866", "#7262a4", "#c1bbf3", "#fffbfe")


def source(local):
    if local:
        try:
            data = local.read_bytes()
        except OSError as exc:
            raise SystemExit(str(exc)) from None
    else:
        try:
            data = subprocess.check_output([
                "curl", "-q", "-fsSL", "--proto", "=https", "--max-time", "30",
                "--max-filesize", "8388608", SOURCE,
            ])
        except (OSError, subprocess.CalledProcessError):
            raise SystemExit("Could not download the reference. Use --local with a saved copy.") from None
        if hashlib.sha256(data).hexdigest() != SHA256:
            raise SystemExit("The source changed. Check the framing before supplying it with --local.")
    try:
        with Image.open(io.BytesIO(data)) as image:
            if image.size != (1920, 1080):
                raise SystemExit(f"Expected the 1920×1080 dusk shot, got {image.size}")
            return image.convert("RGB")
    except OSError:
        raise SystemExit("Cannot decode the reference. Use the 1920×1080 dusk image.") from None


def trace(channel, threshold, zoom):
    """Fit curves to one ink separation, then rasterize the paths at final size."""
    binary = channel.point(lambda value: 0 if value >= threshold else 255).convert("RGBA")
    config = vtracer.Config(
        clustering="binary", filter_speckle=8, corner_threshold=60, length_threshold=5.5,
        max_iterations=10, splice_threshold=48, path_precision=2,
    )
    svg = config.convert_pixels(binary.tobytes(), *binary.size)
    png = resvg_py.svg_to_bytes(svg_string=svg, skip_system_fonts=True, zoom=zoom)
    with Image.open(io.BytesIO(png)) as rendered:
        return rendered.getchannel("A")


def panel(image, corners, size, zoom, thresholds):
    # Straighten each strip separately: the door curves away near the wheel arches.
    crop = image.transform(size, Image.Transform.QUAD, corners, Image.Resampling.BICUBIC)
    crop = ImageOps.autocontrast(crop, cutoff=0.4)
    crop = crop.filter(ImageFilter.UnsharpMask(radius=5, percent=180, threshold=3))
    crop = crop.filter(ImageFilter.GaussianBlur(radius=1.55))
    light = crop.convert("L")
    paper = Image.new("RGB", (crop.width * zoom, crop.height * zoom), INKS[0])
    for level, ink in zip(thresholds, INKS[1:], strict=True):
        paper.paste(ink, mask=trace(light, level, zoom))

    # Keep the magenta curls and cyan highlights separate from the violet shadows.
    r, g, b = crop.split()
    pink = ImageChops.darker(ImageChops.subtract(r, g), ImageChops.subtract(b, g))
    cyan = ImageChops.subtract(g, r)
    for channel, level, colors in (
        (pink, 25, ("#2c0b50", "#ffcae7", "#e5239d")),
        (cyan, 36, ("#0c2344", "#caffff", "#22bfc7")),
    ):
        tint = ImageOps.colorize(paper.convert("L"), *colors)
        paper.paste(tint, mask=trace(channel, level, zoom))
    return paper


def halftone(paper):
    """Screen the midtones only, preserving the brightest and darkest contours."""
    field = Image.new("L", (60, 60))
    pen = ImageDraw.Draw(field)
    for x, y in [(30, 30), (0, 0), (60, 0), (0, 60), (60, 60)]:
        pen.ellipse((x - 11, y - 11, x + 11, y + 11), fill=255)
    tile = field.resize((18, 18), Image.Resampling.LANCZOS)
    texture = Image.new("L", paper.size)
    for y in range(0, paper.height, tile.height):
        for x in range(0, paper.width, tile.width):
            texture.paste(tile, (x, y))
    alpha = paper.convert("L").point(lambda v: round(139 * (1 - abs(v - 128) / 128)))
    paper.paste(INKS[0], mask=ImageChops.multiply(texture, alpha))


def door_print(image):
    # Source corners in Pillow QUAD order: UL, LL, LR, UR.
    face = panel(image, (910, 446, 944, 610, 1077, 614, 1071, 458), (475, 559), 4, (62, 112, 163, 221))
    flash = panel(image, (1235, 473, 1255, 495, 1432, 483, 1386, 464), (600, 143), 3, (52, 111, 171, 219))
    csi = panel(image, (1231, 457, 1243, 599, 1554, 618, 1540, 463), (710, 345), 3, (55, 92, 141, 180))
    curl = panel(image, (1114, 470, 1141, 693, 1310, 699, 1301, 497), (710, 500), 3, (65, 113, 160, 206))
    paper = Image.new("RGB", SIZE, "#130e26")
    paper.paste(face, (paper.width - face.width, 0))
    # Keep both the eyes and CSI within the central 1440 rows for ultrawide cover.
    for part, top, points in (
        (flash, 0, [(0, 0), (1530, 0), (1613, 267), (0, 393)]),
        (csi, 272, [(0, 409), (1613, 283), (1794, 1110), (0, 1290)]),
        (curl, paper.height - curl.height, [(0, 1314), (1797, 1134), (1992, 2236), (0, 2236)]),
    ):
        mask = Image.new("L", part.size)
        ImageDraw.Draw(mask).polygon([(x, y - top) for x, y in points], fill=255)
        paper.paste(part, (0, top), mask)
    pen = ImageDraw.Draw(paper)
    pen.line((0, 401, 1613, 275), fill="#100b20", width=24)
    pen.line((1543, -10, 2006, 2246), fill="#100b20", width=30)
    pen.line((0, 1302, 1798, 1122), fill="#100b20", width=26)
    halftone(paper)
    return paper


def wallpaper(mode, paper, base):
    # Compress the range of light and dark values without losing the accent colors.
    low, span, chroma, cast = (11, 30, 61, (0, -1, 6)) if mode == "night" else (229, 25, 57, (2, -1, 3))

    def color(r, g, b):
        luma = 0.2126 * r + 0.7152 * g + 0.0722 * b
        tone = low + span * luma
        return tuple(
            min(255, max(0, tone + chroma * (value - luma) + bias)) / 255
            for value, bias in zip((r, g, b), cast)
        )

    # Quieter behind the gutter and short lines; no empty area at either edge.
    def strength(x):
        t = min(1, max(0, (x / paper.width - 0.04) / 0.55))
        return round(255 * t * t * (3 - 2 * t))

    strip = Image.new("L", (paper.width, 1))
    strip.putdata([strength(x) for x in range(paper.width)])
    mask = strip.resize(paper.size).point(lambda v: round(123 + v * 132 / 255))
    toned = paper.filter(ImageFilter.Color3DLUT.generate(17, color))
    return Image.composite(toned, Image.new("RGB", paper.size, base), mask)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    inputs = parser.add_mutually_exclusive_group(required=True)
    inputs.add_argument("--download", action="store_true", help="fetch the dusk reference in memory")
    inputs.add_argument("--local", type=Path, metavar="DUSK", help="use a local copy instead")
    args = parser.parse_args()
    paper = door_print(source(args.local))
    OUT.mkdir(exist_ok=True)
    paper.save(OUT / "print.png")
    for mode, theme in (("day", "Elegy Day"), ("night", "Elegy")):
        config = (HERE.parent / "ghostty" / theme).read_text(encoding="utf-8")
        bg = next(line.split(" = ")[1] for line in config.splitlines() if line.startswith("background = "))
        path = OUT / f"{mode}.png"
        wallpaper(mode, paper, ImageColor.getrgb(bg)).save(path)
        target = OUT / (theme + " Drive")
        target.write_text(
            "# Local wallpaper variant generated by wallpaper/render.py\n"
            + config.split("\n", 1)[1]
            + f"\nbackground-image = {path}\n"
            + "background-image-fit = cover\nbackground-image-position = center\n"
            + "background-image-repeat = false\n",
            encoding="utf-8",
        )
    print(f"theme = light:{OUT}/Elegy Day Drive,dark:{OUT}/Elegy Drive")


if __name__ == "__main__":
    main()
