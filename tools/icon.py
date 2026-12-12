#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-or-later
# SPDX-FileCopyrightText: techonerd
"""Draw contents/icons/treat-drawer.svg: Casper raiding the drawer where everything is kept.

Casper's head and the palette come from the One Man Nine Lives repository.
Run: python3 -I tools/icon.py ../one-man-nine-lives
"""
import sys
from pathlib import Path

SUITE = Path(sys.argv[1]).resolve()
sys.path[:0] = [str(SUITE / "color-scheme/tabby-and-tweed/tools"), str(SUITE / "sddm/doorstep/tools")]
import casper_parts as casper  # noqa: E402
from generate import DARK, LIGHT  # noqa: E402

INK = LIGHT["text"]
s = casper.style(False)     # outlined, so the white coat also reads on light panels


def fish(x, y, size, turn, color):
    """A fish biscuit, nose up."""
    return (f'<g transform="translate({x} {y}) rotate({turn}) scale({size})">'
            f'<path d="M0 -10 C5 -6 5.5 1 1.8 5 L5 10.5 Q0 8.6 -5 10.5 L-1.8 5 C-5.5 1 -5 -6 0 -10 Z" '
            f'fill="{color}" stroke="{INK}" stroke-width="1" stroke-linejoin="round"/>'
            f'<circle cx="1.5" cy="-4.4" r="1" fill="{INK}"/></g>')


def paw(x, y):
    return (f'<path d="M{x-5} {y+1} C{x-5} {y-6} {x+5} {y-6} {x+5} {y+1} V{y+3} C{x+5} {y+7} {x-5} {y+7} {x-5} {y+3} Z" '
            f'fill="{s["coat"]}" stroke="{INK}" stroke-width="1.1"/>'
            f'<path d="M{x-1.7} {y+5.4} v-2.6 M{x+1.7} {y+5.4} v-2.6" stroke="{INK}" stroke-width="0.9" stroke-linecap="round"/>')


def head(x, y, k):
    layers = "".join(casper.inner(f(s)) for f in (casper.head, casper.eyes_open, casper.pupils))
    return f'<g transform="translate({x - 40 * k:.2f} {y - 44 * k:.2f}) scale({k})">{layers}</g>'


body = "\n".join([
    # the drawer's inside, seen from slightly above
    f'<path d="M10 27 H54 L60 39 H4 Z" fill="{LIGHT["visited"]}"/>',
    f'<path d="M12.5 29.5 H51.5 L55.5 39 H8.5 Z" fill="{DARK["view"]}"/>',
    fish(13.5, 31, 0.95, -16, DARK["negative"]),
    fish(51, 31, 0.95, 16, DARK["positive"]),
    head(32, 25, 0.5),
    # front panel, top edge and handle
    f'<rect x="2" y="37" width="60" height="24" rx="4" fill="{DARK["accent"]}"/>',
    f'<path d="M6 37 H58 A4 4 0 0 1 62 41 H2 A4 4 0 0 1 6 37 Z" fill="{DARK["hover"]}"/>',
    f'<rect x="7" y="45" width="50" height="12" rx="2" fill="none" stroke="{DARK["selection"]}" stroke-width="1.4"/>',
    f'<rect x="23" y="48.4" width="18" height="5" rx="2.5" fill="{LIGHT["visited"]}"/>',
    paw(21.5, 37), paw(42.5, 37),
])
out = Path(__file__).resolve().parents[1] / "contents/icons/treat-drawer.svg"
out.write_text('<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" viewBox="0 0 64 64">\n' + body + "\n</svg>\n", encoding="utf-8")
