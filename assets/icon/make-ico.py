#!/usr/bin/env python3
"""Makes bloodnote.ico, the icon Windows uses, in the look of bloodnote.svg. Needs rsvg-convert.

Small sizes are drawn on whole pixels, because scaling the large drawing down blurs them.
"""
import os, pathlib, shutil, struct, subprocess, sys, zlib

HERE = pathlib.Path(__file__).parent
# Size: page inset and corner, cursor (x, y, w, h), first line, second line.
SMALL = {
    16: (0, 4, (4, 4, 2, 8), (7, 5, 6, 2), (7, 9, 4, 2)),
    20: (1, 4, (5, 5, 2, 10), (9, 6, 7, 2), (9, 12, 4, 2)),
    24: (1, 5, (6, 6, 2, 12), (10, 8, 8, 2), (10, 14, 5, 2)),
    32: (2, 7, (8, 8, 3, 16), (14, 10, 11, 3), (14, 19, 7, 3)),
}


def drawing(size):
    if size not in SMALL:
        return (HERE / "bloodnote.svg").read_bytes()
    inset, corner, *bars = SMALL[size]
    side = size - 2 * inset
    page = f'<rect x="{inset}" y="{inset}" width="{side}" height="{side}" rx="{corner}" fill="#f8f5ef"/>'
    edge = (f'<rect x="{inset + .5}" y="{inset + .5}" width="{side - 1}" height="{side - 1}" rx="{corner - .5}" '
            'fill="none" stroke="#2b2926" stroke-opacity=".16"/>')
    ink = "".join(
        f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{min(w, h) / 2 if size > 24 else .5}" fill="{color}"/>'
        for (x, y, w, h), color in zip(bars, ("#d8383c", "#2b2926", "#a39f98")))
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 {size} {size}">{page}{edge}{ink}</svg>'.encode()


def render(size, form):
    if not shutil.which("rsvg-convert"):
        sys.exit("rsvg-convert is required (install librsvg).")
    return subprocess.run(["rsvg-convert", "-w", str(size), "-h", str(size), "-f", form],
                          input=drawing(size), stdout=subprocess.PIPE, check=True).stdout


def bitmap(size):
    """The picture as Windows keeps it in an icon: BGRA from the bottom up, then an unused mask."""
    png, at, data = render(size, "png"), 8, b""
    ihdr_ok = False
    while at < len(png):
        n, kind = struct.unpack(">I4s", png[at:at + 8])
        chunk = png[at + 8:at + 8 + n]
        if kind == b"IHDR":
            w, h, depth, ctype, comp, flt, interlace = struct.unpack(">IIBBBBB", chunk)
            if (w, h, depth, ctype, comp, flt, interlace) != (size, size, 8, 6, 0, 0, 0):
                raise ValueError(f"Expected {size}x{size} 8-bit non-interlaced RGBA PNG, got {(w, h, depth, ctype, interlace)}")
            ihdr_ok = True
        elif kind == b"IDAT":
            data += chunk
        at += n + 12
    if not ihdr_ok:
        raise ValueError("Missing PNG IHDR chunk")
    raw, wide, rows, last = zlib.decompress(data), size * 4, [], bytearray(size * 4)
    for y in range(size):
        how, row = raw[y * (wide + 1)], bytearray(raw[y * (wide + 1) + 1:(y + 1) * (wide + 1)])
        for i in range(wide):
            a, b, c = row[i - 4] if i > 3 else 0, last[i], last[i - 4] if i > 3 else 0
            near = min((a, b, c), key=lambda v: abs(a + b - c - v))
            row[i] = (row[i] + (0, a, b, (a + b) // 2, near)[how]) & 255
        rows.append(row)
        last = row
    pixels = b"".join(bytes((r[i + 2], r[i + 1], r[i], r[i + 3])) for r in reversed(rows) for i in range(0, wide, 4))
    mask = bytes((size + 31) // 32 * 4 * size)
    return struct.pack("<IiiHHIIiiII", 40, size, size * 2, 1, 32, 0, len(pixels) + len(mask), 0, 0, 0, 0) + pixels + mask


sizes = [16, 20, 24, 32, 40, 48, 64, 256]
pictures = [render(s, "png") if s == 256 else bitmap(s) for s in sizes]
head, at = struct.pack("<HHH", 0, 1, len(sizes)), 6 + 16 * len(sizes)
for s, p in zip(sizes, pictures):
    head += struct.pack("<BBBBHHII", s % 256, s % 256, 0, 0, 1, 32, len(p), at)
    at += len(p)
out = HERE / "bloodnote.ico"
tmp = HERE / ".bloodnote.ico.tmp"
tmp.write_bytes(head + b"".join(pictures))
os.replace(tmp, out)
