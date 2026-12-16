# /// script
# requires-python = ">=3.10"
# dependencies = ["pillow", "fonttools"]
# ///
"""Draws a Neovim screen, as scripts/shots/screen.lua exports it, to a PNG.

    uv run scripts/shots/render.py screen.json out.png

It is a terminal in miniature: a cell grid, one font in four styles, the box
drawing characters drawn as shapes so borders join up, and the underline
styles Neovim uses.
"""

import json
import math
import os
import sys
from functools import cache
from pathlib import Path

from fontTools.ttLib import TTFont
from PIL import Image, ImageDraw, ImageFont

SIZE = int(os.environ.get("ELEGY_FONT_SIZE", "26"))  # pixels; the image is at 2x
PADDING = 20

FONT_DIRS = [Path.home() / "Library/Fonts", Path("/Library/Fonts"), Path.home() / ".local/share/fonts"]
# Regular, bold, italic, bold italic.
FAMILIES = [
    ["HackNerdFontMono-Regular.ttf", "HackNerdFontMono-Bold.ttf", "HackNerdFontMono-Italic.ttf", "HackNerdFontMono-BoldItalic.ttf"],
    ["HackNerdFont-Regular.ttf", "HackNerdFont-Bold.ttf", "HackNerdFont-Italic.ttf", "HackNerdFont-BoldItalic.ttf"],
]
MENLO = Path("/System/Library/Fonts/Menlo.ttc")  # faces 0..3 in the same order
FALLBACKS = [
    Path("/System/Library/Fonts/Apple Symbols.ttf"),
    Path("/System/Library/Fonts/Supplemental/Arial Unicode.ttf"),
]


def find_family():
    for names in FAMILIES:
        for directory in FONT_DIRS:
            paths = [directory / name for name in names]
            if all(path.exists() for path in paths):
                return [(path, 0) for path in paths]
    if MENLO.exists():
        return [(MENLO, 0), (MENLO, 1), (MENLO, 2), (MENLO, 3)]
    sys.exit("render: no monospace font found; install Hack Nerd Font Mono")


class Face:
    def __init__(self, path, index, size):
        self.font = ImageFont.truetype(str(path), size, index=index)
        self.codepoints = set(TTFont(str(path), fontNumber=index, lazy=True).getBestCmap())

    def has(self, char):
        return all(ord(c) in self.codepoints for c in char)


def color(value, fallback):
    if value is None or value < 0:
        value = fallback
    return ((value >> 16) & 255, (value >> 8) & 255, value & 255)


# Box drawing: (left, right, up, down), each 0 (none), 1 (light) or 2 (heavy).
LINES = {
    "─": (1, 1, 0, 0), "━": (2, 2, 0, 0), "│": (0, 0, 1, 1), "┃": (0, 0, 2, 2),
    "┌": (0, 1, 0, 1), "┐": (1, 0, 0, 1), "└": (0, 1, 1, 0), "┘": (1, 0, 1, 0),
    "├": (0, 1, 1, 1), "┤": (1, 0, 1, 1), "┬": (1, 1, 0, 1), "┴": (1, 1, 1, 0), "┼": (1, 1, 1, 1),
    "┏": (0, 2, 0, 2), "┓": (2, 0, 0, 2), "┗": (0, 2, 2, 0), "┛": (2, 0, 2, 0),
    "┣": (0, 2, 2, 2), "┫": (2, 0, 2, 2), "┳": (2, 2, 0, 2), "┻": (2, 2, 2, 0), "╋": (2, 2, 2, 2),
    "╴": (1, 0, 0, 0), "╵": (0, 0, 1, 0), "╶": (0, 1, 0, 0), "╷": (0, 0, 0, 1),
    "╸": (2, 0, 0, 0), "╹": (0, 0, 2, 0), "╺": (0, 2, 0, 0), "╻": (0, 0, 0, 2),
}
# Rounded corners: which way the arc turns, as (horizontal, vertical) = right/left, down/up.
ARCS = {"╭": (1, 1), "╮": (-1, 1), "╰": (1, -1), "╯": (-1, -1)}
# Dashed lines: (horizontal?, dashes per cell, heavy?)
DASHES = {
    "╌": (True, 2, False), "╍": (True, 2, True), "┄": (True, 3, False), "┅": (True, 3, True),
    "┈": (True, 4, False), "┉": (True, 4, True), "╎": (False, 2, False), "╏": (False, 2, True),
    "┆": (False, 3, False), "┇": (False, 3, True), "┊": (False, 4, False), "┋": (False, 4, True),
}
# Blocks: (x0, y0, x1, y1) in eighths of the cell.
BLOCKS = {"█": (0, 0, 8, 8), "▀": (0, 0, 8, 4), "▐": (4, 0, 8, 8), "▔": (0, 0, 8, 1), "▕": (7, 0, 8, 8)}
for i, char in enumerate("▁▂▃▄▅▆▇"):
    BLOCKS[char] = (0, 7 - i, 8, 8)
for i, char in enumerate("▏▎▍▌▋▊▉"):
    BLOCKS[char] = (0, 0, i + 1, 8)
SHADES = {"░": 0.25, "▒": 0.5, "▓": 0.75}


def mix(fg, bg, alpha):
    return tuple(round(alpha * f + (1 - alpha) * b) for f, b in zip(fg, bg))


def draw_shape(draw, char, x, y, w, h, fg, bg):
    """Draw `char` as a shape in the cell at (x, y). False if it isn't one."""
    light = max(2, round(w / 9))
    heavy = light * 2
    cx, cy = x + w // 2, y + h // 2

    def bar(x0, y0, x1, y1):
        if x1 > x0 and y1 > y0:
            draw.rectangle([x0, y0, x1 - 1, y1 - 1], fill=fg)

    def thickness(weight):
        return heavy if weight == 2 else light

    if char in LINES:
        left, right, up, down = LINES[char]
        across = thickness(max(left, right)) if left or right else 0
        along = thickness(max(up, down)) if up or down else 0
        if left:
            t = thickness(left)
            bar(x, cy - t // 2, cx + along - along // 2, cy - t // 2 + t)
        if right:
            t = thickness(right)
            bar(cx - along // 2, cy - t // 2, x + w, cy - t // 2 + t)
        if up:
            t = thickness(up)
            bar(cx - t // 2, y, cx - t // 2 + t, cy + across - across // 2)
        if down:
            t = thickness(down)
            bar(cx - t // 2, cy - across // 2, cx - t // 2 + t, y + h)
        return True

    if char in ARCS:
        sx, sy = ARCS[char]
        radius = min(w, h) // 2
        # The arc joins a horizontal stub to a vertical one through the centre.
        ex, ey = cx + sx * radius, cy + sy * radius
        box = [min(cx, cx + 2 * sx * radius), min(cy, cy + 2 * sy * radius), max(cx, cx + 2 * sx * radius), max(cy, cy + 2 * sy * radius)]
        start = {(1, 1): 180, (-1, 1): 270, (1, -1): 90, (-1, -1): 0}[(sx, sy)]
        half = light / 2
        draw.arc([box[0] - half, box[1] - half, box[2] + half, box[3] + half], start, start + 90, fill=fg, width=light)
        if sx > 0:
            bar(ex, cy - light // 2, x + w, cy - light // 2 + light)
        else:
            bar(x, cy - light // 2, ex, cy - light // 2 + light)
        if sy > 0:
            bar(cx - light // 2, ey, cx - light // 2 + light, y + h)
        else:
            bar(cx - light // 2, y, cx - light // 2 + light, ey)
        return True

    if char in DASHES:
        horizontal, count, is_heavy = DASHES[char]
        t = heavy if is_heavy else light
        span = w if horizontal else h
        step = span / count
        gap = max(2, round(step * 0.3))
        for i in range(count):
            a = round(i * step + gap / 2)
            b = round((i + 1) * step - gap / 2)
            if horizontal:
                bar(x + a, cy - t // 2, x + b, cy - t // 2 + t)
            else:
                bar(cx - t // 2, y + a, cx - t // 2 + t, y + b)
        return True

    if char in BLOCKS:
        x0, y0, x1, y1 = BLOCKS[char]
        bar(x + round(w * x0 / 8), y + round(h * y0 / 8), x + round(w * x1 / 8), y + round(h * y1 / 8))
        return True

    if char in SHADES:
        draw.rectangle([x, y, x + w - 1, y + h - 1], fill=mix(fg, bg, SHADES[char]))
        return True

    if char in "╱╲╳":
        if char in "╱╳":
            draw.line([x, y + h, x + w, y], fill=fg, width=light)
        if char in "╲╳":
            draw.line([x, y, x + w, y + h], fill=fg, width=light)
        return True

    return False


def main():
    source, target = sys.argv[1], sys.argv[2]
    screen = json.loads(Path(source).read_text())
    family = [Face(path, index, SIZE) for path, index in find_family()]
    regular = family[0]

    @cache
    def fallback(char):
        for path in FALLBACKS:
            if path.exists():
                face = Face(path, 0, SIZE)
                if face.has(char):
                    return face
        return regular

    ascent, descent = regular.font.getmetrics()
    cell_w = round(regular.font.getlength("M"))
    cell_h = ascent + descent
    width, height = screen["width"], screen["height"]

    default = screen["default"]
    # A screen with no background of its own is drawn over this one.
    backdrop = os.environ.get("ELEGY_TERMINAL_BG")
    default_bg = color(int(backdrop.lstrip("#"), 16) if backdrop else default["bg"], 0x000000)
    default_fg = color(default["fg"], 0xFFFFFF)

    image = Image.new("RGB", (width * cell_w + 2 * PADDING, height * cell_h + 2 * PADDING), default_bg)
    draw = ImageDraw.Draw(image)
    draw.fontmode = "L"

    def attrs_of(hl):
        attrs = screen["hls"].get(str(hl), {})
        fg = color(attrs.get("foreground"), -1) if "foreground" in attrs else default_fg
        bg = color(attrs.get("background"), -1) if "background" in attrs else default_bg
        sp = color(attrs.get("special"), -1) if "special" in attrs else fg
        if attrs.get("reverse"):
            fg, bg = bg, fg
        return attrs, fg, bg, sp

    cursor = screen["cursor"]

    # Backgrounds first, so a glyph that overhangs its cell isn't clipped by the next.
    for r, row in enumerate(screen["rows"]):
        for c, (_, hl) in enumerate(row):
            _, _, bg, _ = attrs_of(hl)
            if bg != default_bg:
                x, y = PADDING + c * cell_w, PADDING + r * cell_h
                draw.rectangle([x, y, x + cell_w - 1, y + cell_h - 1], fill=bg)

    for r, row in enumerate(screen["rows"]):
        for c, (text, hl) in enumerate(row):
            attrs, fg, bg, sp = attrs_of(hl)
            x, y = PADDING + c * cell_w, PADDING + r * cell_h

            if cursor["visible"] and cursor["row"] == r and cursor["col"] == c:
                if cursor["shape"] == "block":
                    # A terminal draws its block cursor in its own colours:
                    # the theme's ink, with the text under it in the background's.
                    fg, bg = default_bg, default_fg
                    if cursor["hl"]:
                        cursor_attrs, cursor_fg, cursor_bg, _ = attrs_of(cursor["hl"])
                        if cursor_attrs:
                            fg, bg = cursor_fg, cursor_bg
                    draw.rectangle([x, y, x + cell_w - 1, y + cell_h - 1], fill=bg)
                elif cursor["shape"] == "vertical":
                    draw.rectangle([x, y, x + max(2, cell_w // 6) - 1, y + cell_h - 1], fill=default_fg)
                else:
                    draw.rectangle([x, y + cell_h - max(2, cell_h // 8), x + cell_w - 1, y + cell_h - 1], fill=default_fg)

            if text not in ("", " ") and not draw_shape(draw, text, x, y, cell_w, cell_h, fg, bg):
                style = (1 if attrs.get("bold") else 0) + (2 if attrs.get("italic") else 0)
                face = family[style]
                if not face.has(text):
                    face = regular if regular.has(text) else fallback(text)
                draw.text((x, y + ascent), text, font=face.font, fill=fg, anchor="ls")

            line = max(2, round(cell_h / 18))
            under = y + ascent + max(2, descent // 3)
            if attrs.get("underline"):
                draw.rectangle([x, under, x + cell_w - 1, under + line - 1], fill=sp)
            if attrs.get("underdouble"):
                draw.rectangle([x, under - line, x + cell_w - 1, under - 1], fill=sp)
                draw.rectangle([x, under + line, x + cell_w - 1, under + 2 * line - 1], fill=sp)
            if attrs.get("undercurl"):
                amplitude = max(2, descent / 4)
                points = [
                    (x + i, under + amplitude * math.sin(2 * math.pi * (c * cell_w + i) / cell_w))
                    for i in range(cell_w + 1)
                ]
                draw.line(points, fill=sp, width=line, joint="curve")
            if attrs.get("underdotted") or attrs.get("underdashed"):
                step = max(2, cell_w // (4 if attrs.get("underdotted") else 2))
                for i in range(0, cell_w, 2 * step):
                    draw.rectangle([x + i, under, x + min(i + step, cell_w) - 1, under + line - 1], fill=sp)
            if attrs.get("strikethrough"):
                middle = y + ascent - round(SIZE * 0.3)
                draw.rectangle([x, middle, x + cell_w - 1, middle + line - 1], fill=fg)

    Path(target).parent.mkdir(parents=True, exist_ok=True)
    image.save(target)


if __name__ == "__main__":
    main()
