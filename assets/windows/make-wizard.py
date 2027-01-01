#!/usr/bin/env python3
"""Makes wizard.bmp, the picture beside the installer's first and last page, in the look of the icon.

It has straight edges only: the installer stretches it to the screen's scaling without smoothing.
"""
import pathlib, struct

W, H = 164, 314
PAPER, EDGE, RED, INK, QUIET = 0xF8F5EF, 0xE3DFD7, 0xD8383C, 0x2B2926, 0xA39F98
COLOURS = [PAPER, EDGE, RED, INK, QUIET]
# A page with a cursor and two lines: left, top, width, height, colour.
PARTS = [(W - 1, 0, 1, H, 1), (46, 117, 8, 64, 2), (64, 127, 52, 10, 3), (64, 161, 32, 10, 4)]

rows = [[0] * W for _ in range(H)]
for left, top, width, height, colour in PARTS:
    for y in range(top, top + height):
        rows[y][left : left + width] = [colour] * width

# Two pixels to a byte, from the bottom line up, each line filled up to four bytes.
pixels = b""
for row in reversed(rows):
    line = bytes(a << 4 | b for a, b in zip(row[::2], row[1::2]))
    pixels += line + b"\0" * (-len(line) % 4)
palette = b"".join(struct.pack("<I", c) for c in COLOURS + [0] * (16 - len(COLOURS)))
start = 14 + 40 + len(palette)
head = b"BM" + struct.pack("<IHHI", start + len(pixels), 0, 0, start)
info = struct.pack("<IiiHHIIiiII", 40, W, H, 1, 4, 0, len(pixels), 2835, 2835, 16, 0)
(pathlib.Path(__file__).parent / "wizard.bmp").write_bytes(head + info + palette + pixels)
