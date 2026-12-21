#!/usr/bin/env python3
"""Puts pictures from shots/ side by side.  tests/sheet.py out.jpg name name ..."""
import sys
from PIL import Image, ImageDraw
out, names = sys.argv[1], sys.argv[2:]
W, H, c = 800, 450, 2
im = Image.new("RGB", (W * c, H * ((len(names) + c - 1) // c)))
for i, n in enumerate(names):
    a = Image.open("shots/%s.jpg" % n).resize((W, H), Image.LANCZOS)
    ImageDraw.Draw(a).text((8, 8), n, fill="yellow")
    im.paste(a, ((i % c) * W, (i // c) * H))
im.save(out, quality=88)
