#!/usr/bin/env python3
"""data/grom.bin: the four places of the GROM chapter (LEVEL-GROM.md), made up, 1.2 km across, a mountain ridge between them so that none sees another: north-west a harbour town in Haiti (1994),
   north-east a road between farms in eastern Slavonia (1997), south-west an oil terminal in the Gulf (2003), south-east a valley in the mountains of Afghanistan. Not measured from anything.
   x = east, z = south, y = metres.      python3 -I tools/grom.py   (about 3 s; LOOK=file.png: a picture)      The same kind of file as tools/haiti.py makes."""
import io, json, math, os, random, struct
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
N, CELL, HALF, PX = 401, 3.0, 600.0, 1600
WATER = 2.0
rng = np.random.default_rng(1990); r = random.Random(713)
ROADS = {"harbour": [(-462, -330), (-400, -332), (-320, -326), (-236, -334)], "hill": [(-320, -326), (-306, -400), (-250, -450), (-214, -480)], "back": [(-400, -332), (-392, -270), (-330, -250), (-290, -256), (-268, -330)],
         "road": [(120, -318), (220, -330), (330, -326), (440, -336), (580, -330)], "farm": [(330, -326), (338, -390), (360, -440)], "farm2": [(246, -330), (240, -270)],
         "valley": [(180, 470), (230, 420), (290, 380), (345, 352), (400, 300), (450, 250)], "up": [(345, 352), (352, 322)]}
# [what, x, z, wide, deep, turn, colour or roof]
HOUSES = []
for i, (x, z, t) in enumerate([(-424, -352, 0), (-404, -354, 0), (-382, -352, 2), (-358, -350, 0), (-336, -348, -3), (-430, -308, 180), (-408, -309, 180), (-370, -308, 180), (-346, -306, 180), (-300, -350, 0), (-416, -286, 90), (-370, -272, 200), (-346, -232, 180), (-312, -238, 180)]):
    HOUSES.append(["house" if i % 3 else "store", x, z, 13 if i % 3 else 16, 9, t])
HOUSES += [["hospital", -250, -362, 34, 14, 0]]
for x, z, t in [(-232, -492, 200), (-214, -506, 175), (-194, -494, 140), (-190, -468, 90), (-238, -466, 250), (-206, -450, 20)]: HOUSES.append(["hut", x, z, 7, 5.5, t])          # Cazale, up the hill
for x, z, w, d, t in [(210, -356, 13, 10, 0), (238, -354, 14, 10, 0), (296, -352, 13, 10, 0), (384, -358, 14, 10, 0), (420, -362, 13, 10, -4), (262, -300, 13, 10, 180), (300, -298, 12, 10, 180), (404, -304, 13, 10, 180), (470, -308, 14, 10, 180), (362, -462, 15, 11, 20)]:
    HOUSES.append(["home", x, z, w, d, t])                                                                                                                                       # Slavonia
HOUSES += [["shed", 226, -262, 20, 11, 0], ["shed", 396, -436, 18, 10, 110], ["shed", 330, -474, 16, 10, 10]]
DECK = [(-480, 330, -230, 330, 10.0), (-440, 282, -440, 378, 11.0), (-355, 290, -355, 370, 10.0), (-262, 284, -262, 376, 11.0)]          # the terminal: [from, to, half its width]
HOUSES += [["control", -440, 292, 13, 9, 0], ["control", -262, 366, 14, 9, 180], ["tank", -355, 300, 11, 11, 0], ["tank", -355, 360, 11, 11, 0]]
YARD = (352, 292, 34, 27)                                                                                                                                                       # the compound in the valley: middle, half
HOUSES += [["mud", 332, 274, 12, 8, 0], ["mud", 356, 272, 14, 8, 0], ["mud", 376, 284, 9, 12, 0], ["mud", 328, 302, 8, 11, 0], ["mud", 262, 356, 11, 8, 30], ["mud", 300, 424, 11, 8, -20], ["mud", 418, 318, 10, 8, 50], ["mud", 440, 288, 11, 8, 40]]
LAND = (236, 430, 34)                                                                                                                                                           # where the helicopter comes down


def smooth(sig, amp):
    a = ndimage.gaussian_filter(rng.standard_normal((N, N)), sig, mode="reflect"); return a / a.std() * amp


def seg(x, z, a, b, c, d):
    dx, dz = c - a, d - b; t = np.clip(((x - a) * dx + (z - b) * dz) / (dx * dx + dz * dz), 0, 1); return np.hypot(x - a - t * dx, z - b - t * dz)


def heights():
    g = np.arange(N) * CELL - HALF; x, z = np.meshgrid(g, g)
    y = 7.0 + smooth(26, 0.8) + smooth(9, 0.2)
    y += np.where((x < 0) & (z < 0), 26 * np.clip((np.minimum(x + 300, 170) / 130), 0, 1) * np.clip((-z - 380) / 90, 0, 1), 0)              # the hill behind the harbour
    y += np.where((x > 0) & (z > 0), 44 * np.clip((seg(x, z, 180, 470, 450, 250) - 62) / 90, 0, 1) ** 1.3 + smooth(7, 2.4) * np.clip((seg(x, z, 180, 470, 450, 250) - 55) / 60, 0, 1), 0)          # the valley's sides
    sea = np.clip((-470 - x) / 14, 0, 1) * (z < 0); y = y * (1 - sea) - 3.0 * sea                                                        # the harbour
    gulf = np.clip((-120 - x) / 40, 0, 1) * np.clip((z - 120) / 40, 0, 1); y = y * (1 - gulf) - 5.0 * gulf
    ridge = np.maximum(np.exp(-(x / 62.0) ** 2), np.exp(-(z / 62.0) ** 2)); y = y + (52 + smooth(6, 5.0)) * ridge
    edge = np.clip((np.maximum(np.abs(x), np.abs(z)) - 560) / 40, 0, 1); y += np.where(gulf + sea > 0.5, 0, 26 * edge)                        # nobody sees the end of the world
    y = ndimage.gaussian_filter(y, 1.0)
    for name, line in ROADS.items():
        im = Image.new("L", (N, N)); ImageDraw.Draw(im).line([((a + HALF) / CELL, (b + HALF) / CELL) for a, b in line], fill=255, width=4)
        w = np.clip(ndimage.gaussian_filter(np.asarray(im) / 255.0, 1.6) * 1.5, 0, 1); y = y * (1 - w) + ndimage.gaussian_filter(y, 5) * w
    for k, a, b, c, d, t in HOUSES:                                      # level ground under them
        if k in ("control", "tank"): continue
        w = np.clip(1.7 - np.hypot(x - a, z - b) / (max(c, d) * 0.62 + 3), 0, 1); y = y * (1 - w) + float(y[int((b + HALF) / CELL), int((a + HALF) / CELL)]) * w
    for cx, cz, rad in [(YARD[0], YARD[1], 44), (LAND[0], LAND[1], LAND[2]), (-212, -480, 34)]:
        w = np.clip(1.5 - np.hypot(x - cx, z - cz) / rad, 0, 1); y = y * (1 - w) + float(y[int((cz + HALF) / CELL), int((cx + HALF) / CELL)]) * w
    for a, b, c, d, half in DECK: y = np.where(seg(x, z, a, b, c, d) < half + 1.0, 9.0, y)
    return y.astype("<f4")


def main():
    y = heights(); s = PX / (2 * HALF); P = lambda x, z: ((x + HALF) * s, (z + HALF) * s)
    lay = {k: Image.new("L", (PX, PX)) for k in "tnfw"}; dr = {k: ImageDraw.Draw(v) for k, v in lay.items()}
    big = np.asarray(Image.fromarray(y).resize((PX, PX), Image.BILINEAR)); gg = (np.arange(PX) + 0.5) / s - HALF; X, Z = np.meshgrid(gg, gg)
    wood = ndimage.gaussian_filter(rng.standard_normal((PX, PX)), 40); wood = wood / wood.std()
    lay["w"] = Image.fromarray(np.where((((wood > 0.35) & (X > 0) & (np.abs(Z + 330) > 70)) | ((X < 0) & (X > -330) & (Z < -350) & (wood > -0.2)) | ((np.abs(X) < 90) & (Z < 0))) & (Z < -60) & (big > WATER + 1.2), 255, 0).astype(np.uint8)); dr["w"] = ImageDraw.Draw(lay["w"])
    fields = [[(130, -300), (228, -306), (224, -190), (130, -190)], [(270, -280), (560, -280), (560, -180), (270, -180)], [(130, -380), (320, -380), (310, -520), (130, -520)], [(420, -390), (560, -390), (560, -540), (420, -540)]]
    for f in fields: q = [P(*p) for p in f]; dr["w"].polygon(q, fill=0); dr["f"].polygon(q, fill=255)
    for line in ROADS.values():
        q = [P(*p) for p in line]
        for k in range(len(q) - 1):
            for l, col, wd in (("w", 0, 12), ("t", 255, 6.5)): dr[l].line([q[k], q[k + 1]], fill=col, width=int(wd * s)); dr[l].ellipse([q[k][0] - wd * s / 2, q[k][1] - wd * s / 2, q[k][0] + wd * s / 2, q[k][1] + wd * s / 2], fill=col)
            dr["f"].line([q[k], q[k + 1]], fill=0, width=int(11 * s))
    dr["w"].ellipse([*P(-212 - 40, -480 - 40), *P(-212 + 40, -480 + 40)], fill=0)
    solid = Image.fromarray(np.where((big < WATER + 0.25) | (np.abs(X) < 34) | (np.abs(Z) < 34) | (np.maximum(np.abs(X), np.abs(Z)) > 572), 255, 0).astype(np.uint8)); sd = ImageDraw.Draw(solid)
    def box(x, z, a, b, t, g):
        c, n = math.cos(math.radians(t)), math.sin(math.radians(t)); return [P(x + u * c + v * n, z - u * n + v * c) for u, v in [(-a / 2 - g, -b / 2 - g), (a / 2 + g, -b / 2 - g), (a / 2 + g, b / 2 + g), (-a / 2 - g, b / 2 + g)]]
    for k, x, z, a, b, t in HOUSES:
        dr["n"].polygon(box(x, z, a, b, t, 4), fill=230); dr["w"].polygon(box(x, z, a, b, t, 5), fill=0); sd.polygon(box(x, z, a, b, t, 0.3), fill=255)
    cx, cz, a, b = YARD                                                  # the compound's wall, a gate to the south
    for p, q in [((cx - a, cz - b), (cx + a, cz - b)), ((cx + a, cz - b), (cx + a, cz + b)), ((cx - a, cz - b), (cx - a, cz + b)), ((cx - a, cz + b), (cx - 5, cz + b)), ((cx + 5, cz + b), (cx + a, cz + b))]: sd.line([P(*p), P(*q)], fill=255, width=int(1.6 * s))
    pic = Image.merge("RGBA", [lay["t"].filter(ImageFilter.GaussianBlur(1.6)), lay["n"].filter(ImageFilter.GaussianBlur(5)), lay["f"].filter(ImageFilter.GaussianBlur(1.6)), lay["w"].filter(ImageFilter.GaussianBlur(3))])
    A = {k: np.asarray(v) for k, v in lay.items()}; at = lambda k, x, z: A[k][min(PX - 1, int((z + HALF) * s)), min(PX - 1, int((x + HALF) * s))]
    hh = lambda x, z: float(y[int((z + HALF) / CELL), int((x + HALF) / CELL)])
    trees, used = [], set()
    def tree(x, z, size, kind, gap):
        k = (int(x // gap), int(z // gap))
        if k in used or hh(x, z) < WATER + 0.8 or max(at("t", x, z), at("n", x, z), at("f", x, z)) > 60: return
        used.add(k); trees.append([round(x, 1), round(z, 1), round(size, 2), kind])
    for i in range(9000):
        x, z = r.uniform(-560, 560), r.uniform(-560, -50)
        if at("w", x, z) > 128: tree(x, z, r.uniform(0.7, 1.15), r.choice([0, 1, 1, 2]) if x > 0 else r.choice([0, 0, 1]), 8.0)
    for i in range(60): tree(110 + i * 8.0, -309.0 + r.uniform(-1, 1), r.uniform(0.8, 1.0), 1, 7.0)                                             # poplars along the road
    for i in range(50): x, z = r.uniform(180, 450), r.uniform(240, 470); tree(x, z, r.uniform(0.4, 0.6), 1, 14.0) if hh(x, z) < 16 and math.hypot(x - LAND[0], z - LAND[1]) > 40 and max(abs(x - YARD[0]) - YARD[2], abs(z - YARD[1]) - YARD[3]) > 6 else None
    wet = [[int(i), int(j)] for j, i in np.argwhere(np.minimum.reduce([y[:-1, :-1], y[1:, :-1], y[:-1, 1:], y[1:, 1:]]) < WATER + 0.05)]
    blob, toc = io.BytesIO(), {}
    def store(name, data): toc[name] = [blob.tell(), len(data)]; blob.write(data)
    store("ground", y.tobytes())
    for name, im in (("pic0", pic), ("solid", solid)): f = io.BytesIO(); im.save(f, "PNG"); store(name, f.getvalue())
    head = {"toc": toc, "n": N, "cell": CELL, "half": HALF, "h0": 20.0, "water": [{"river": True, "level": WATER, "cells": wet}], "trees": trees, "houses": HOUSES, "fields": fields, "roads": ROADS, "deck": DECK, "yard": YARD, "land": LAND,
            "decks": [], "pale": [], "gates": [], "way": [], "streets": {}}
    h = json.dumps(head, separators=(",", ":")).encode(); h += b" " * (-len(h) % 4); out = os.path.join(ROOT, "data", "grom.bin")
    with open(out, "wb") as f: f.write(b"RAC1" + struct.pack("<I", len(h)) + h + blob.getvalue())
    print("grom.bin: %.1f MB, %d trees, %d water squares; harbour %.1f, Cazale %.1f, road %.1f, deck %.1f, yard %.1f, landing %.1f" % (os.path.getsize(out) / 1e6, len(trees), len(wet), hh(-440, -330), hh(-212, -480), hh(330, -326), hh(-355, 330), hh(YARD[0], YARD[1]), hh(LAND[0], LAND[1])))
    if os.environ.get("LOOK"):
        a = np.asarray(pic).astype(float) / 255; im = np.stack([0.4 + big / 90, 0.5 + big / 90, 0.3 + big / 120], -1)
        for k, c in ((3, [0.1, 0.3, 0.1]), (2, [0.8, 0.7, 0.3]), (0, [0.7, 0.6, 0.45])): im = im * (1 - a[..., k:k + 1]) + np.array(c) * a[..., k:k + 1]
        im[np.asarray(solid) > 100] = [0.5, 0.1, 0.1]; im[big < WATER] = [0.2, 0.45, 0.7]; Image.fromarray((np.clip(im, 0, 1) * 255).astype(np.uint8)).resize((900, 900)).save(os.environ["LOOK"])


main()
