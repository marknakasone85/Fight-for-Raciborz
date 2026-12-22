#!/usr/bin/env python3
"""data/haiti.bin: Saint-Domingue, 1802 and 1803, for the side quest (LEVEL-HAITI.md). Not measured from anything: a made-up piece of the north
   coast, 1.2 km across. A bay with a jetty and a few houses, the plain with a burned sugar plantation, a path up to a camp in the hills, and the ridge
   of Vertieres with its fort. x = east, z = south, y = metres above the sea.      python3 -I tools/haiti.py   (about 3 s)"""
import io, json, math, os, random, struct
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
N, CELL, HALF, PX = 401, 3.0, 600.0, 1600
rng = np.random.default_rng(1803); r = random.Random(1804)
ROADS = {"road": [(0, -322), (4, -270), (30, -200), (52, -130), (58, -70)], "hill": [(58, -70), (20, -6), (-40, 52), (-104, 92), (-150, 150), (-206, 186)],
         "ridge": [(58, -70), (130, -6), (200, 6), (268, -14), (322, -34), (372, -46)]}
# [what, x, z, wide, deep, turn (degrees)]: scripts/era_haiti.gd builds them
HOUSES = [["store", -34, -292, 16, 9, 4], ["store", 30, -296, 13, 8, -6], ["house", -30, -258, 10, 8, 10], ["house", 36, -254, 9, 7, -12], ["house", -14, -226, 9, 7, 24],
          ["great", 112, -112, 26, 15, -8], ["boiling", 20, -66, 20, 9, 6], ["mill", 28, -43, 9, 9, 0]] + \
         [["hut", -44 + (i % 4) * 11, -36 + (i // 4) * 13, 5.4, 4.2, (i * 37) % 17 - 8] for i in range(8)] + \
         [["camp", x, z, 4.6, 4.0, t] for x, z, t in [(-226, 178, 20), (-238, 194, 70), (-228, 212, 130), (-206, 218, 170), (-188, 206, 210)]] + \
         [["blockhouse", 398, -54, 12, 12, 0]]


def smooth(sig, amp):
    a = ndimage.gaussian_filter(rng.standard_normal((N, N)), sig, mode="reflect"); return a / a.std() * amp


def heights():
    g = np.arange(N) * CELL - HALF; x, z = np.meshgrid(g, g)
    bump = lambda cx, cz, sx, sz, h, t=0.0: h * np.exp(-((((x - cx) * math.cos(t) + (z - cz) * math.sin(t)) / sx) ** 2 + ((-(x - cx) * math.sin(t) + (z - cz) * math.cos(t)) / sz) ** 2))
    coast = -334 + 26 * np.cos((x - 0) / 120.0) - 26 + smooth(14, 1.0)[0][None, :] * 5
    d = z - coast                                                   # metres inland
    y = np.where(d < 0, np.maximum(d * 0.10, -9.0), 3.4 * (1 - np.exp(-d / 26.0)) + np.clip(d, 0, 400) * 0.012)
    land = np.clip(d / 60.0, 0, 1)
    y += land * (smooth(9, 0.55) + smooth(26, 1.0))
    y += land * (bump(-250, 230, 150, 130, 62) + bump(-420, 120, 170, 200, 85) + bump(-120, 420, 260, 130, 70) + bump(250, 430, 240, 150, 80) + bump(560, 220, 120, 260, 75) + bump(400, -60, 62, 44, 24, 0.25) + bump(-560, -150, 120, 200, 60) + bump(590, -240, 90, 120, 45))
    y += np.clip((y - 14) / 40, 0, 1) * smooth(8, 3.2)
    level = lambda cx, cz, rad: (np.clip(1.6 - np.hypot(x - cx, z - cz) / rad, 0, 1), float(y[int((cz + HALF) / CELL), int((cx + HALF) / CELL)]))
    for q in [(-210, 196, 40), (398, -54, 16), (110, -110, 22), (20, -40, 40)]:      # level ground for the camp, the fort, the big house, the mill yard
        w, h = level(*q); h = 58.0 if q[0] == -210 else h; w = w * w * (3 - 2 * w); y = y * (1 - w) + h * w          # (the camp lies in a hollow in the hillside: a gentle way up)
    for line in ROADS.values():                                    # the ways are cut a little into the slope: smooth along them
        im = Image.new("L", (N, N)); ImageDraw.Draw(im).line([((a + HALF) / CELL, (b + HALF) / CELL) for a, b in line], fill=255, width=3)
        w = ndimage.gaussian_filter(np.asarray(im) / 255.0, 1.4); w = np.clip(w * 1.5, 0, 1); y = y * (1 - w) + ndimage.gaussian_filter(y, 4) * w
    line = ROADS["hill"][2:]; near, along, tot = np.full((N, N), 1e9), np.zeros((N, N)), 0.0      # the last climb: an even slope, whatever the hill does
    legs = [math.dist(a, b) for a, b in zip(line, line[1:])]
    for (ax, az), (bx, bz), l in zip(line, line[1:], legs):
        t = np.clip(((x - ax) * (bx - ax) + (z - az) * (bz - az)) / l ** 2, 0, 1); q = np.hypot(x - ax - t * (bx - ax), z - az - t * (bz - az))
        along = np.where(q < near, tot + t * l, along); near = np.minimum(near, q); tot += l
    lo = float(y[int((line[0][1] + HALF) / CELL), int((line[0][0] + HALF) / CELL)]); w = np.clip(1.7 - near / 7.0, 0, 1); w = w * w * (3 - 2 * w)
    y = y * (1 - w) + (lo + (58.0 - lo) * np.clip(along / (tot - 14), 0, 1) ** 1.25) * w
    return y.astype("<f4")


def main():
    y = heights(); s = PX / (2 * HALF); P = lambda x, z: ((x + HALF) * s, (z + HALF) * s)
    lay = {k: Image.new("L", (PX, PX)) for k in "tnfw"}; dr = {k: ImageDraw.Draw(v) for k, v in lay.items()}
    big = np.asarray(Image.fromarray(y).resize((PX, PX), Image.BILINEAR))
    wood = ndimage.gaussian_filter(rng.standard_normal((PX, PX)), 26); wood = wood / wood.std()
    w = np.where((big > 15) & (wood > -0.5), 255, 0).astype(np.uint8); w[(big > 3) & (big <= 15) & (wood > 1.35)] = 255
    lay["w"] = Image.fromarray(w); dr["w"] = ImageDraw.Draw(lay["w"])
    fields = [[(80, -60), (190, -70), (200, -20), (110, -26)], [(-120, -150), (-20, -160), (10, -100), (-20, -78), (-120, -80)], [(80, -210), (200, -220), (190, -140), (84, -140)], [(90, 20), (190, 30), (180, 90), (70, 90)]]
    for f in fields:
        q = [P(*p) for p in f]; dr["w"].polygon(q, fill=0); dr["f"].polygon(q, fill=255)
    clear = lambda x, z, rad: dr["w"].ellipse([*P(x - rad, z - rad), *P(x + rad, z + rad)], fill=0)
    for q in [(-210, 196, 36), (398, -54, 60), (320, -30, 70), (110, -110, 40), (10, -40, 62), (0, -280, 80)]: clear(*q)
    for line in ROADS.values():
        q = [P(*p) for p in line]
        for k in range(len(q) - 1):
            for l, col, wd in (("w", 0, 9), ("t", 255, 3.6)): dr[l].line([q[k], q[k + 1]], fill=col, width=int(wd * s)); dr[l].ellipse([q[k][0] - wd * s / 2, q[k][1] - wd * s / 2, q[k][0] + wd * s / 2, q[k][1] + wd * s / 2], fill=col)
            dr["f"].line([q[k], q[k + 1]], fill=0, width=int(8 * s))
    solid = Image.new("L", (PX, PX)); sd = ImageDraw.Draw(solid)
    for k, x, z, a, b, t in HOUSES:
        c, n = math.cos(math.radians(t)), math.sin(math.radians(t))
        box = lambda g: [P(x + u * c + v * n, z - u * n + v * c) for u, v in [(-a / 2 - g, -b / 2 - g), (a / 2 + g, -b / 2 - g), (a / 2 + g, b / 2 + g), (-a / 2 - g, b / 2 + g)]]
        dr["n"].polygon(box(5), fill=230)
        if k not in ("great", "mill", "blockhouse", "boiling"): sd.polygon(box(0.2), fill=255)      # (the ruins, the mill and the fort can be walked into: their walls are in era_haiti.gd's blocks)
    pic = Image.merge("RGBA", [lay["t"].filter(ImageFilter.GaussianBlur(1.6)), lay["n"].filter(ImageFilter.GaussianBlur(5)), lay["f"].filter(ImageFilter.GaussianBlur(1.6)), lay["w"].filter(ImageFilter.GaussianBlur(3))])
    A = {k: np.asarray(v) for k, v in lay.items()}; at = lambda k, x, z: A[k][min(PX - 1, int((z + HALF) * s)), min(PX - 1, int((x + HALF) * s))]
    hh = lambda x, z: float(y[int((z + HALF) / CELL), int((x + HALF) / CELL)])
    trees, used = [], set()
    def tree(x, z, size, kind, gap):
        k = (int(x // gap), int(z // gap))
        if k in used or max(at("t", x, z), at("n", x, z), at("f", x, z)) > 60: return
        used.add(k); trees.append([round(x, 1), round(z, 1), round(size, 2), kind])
    for i in range(9000):                                          # the forest on the hills
        x, z = r.uniform(-585, 585), r.uniform(-585, 585)
        if at("w", x, z) > 128: tree(x, z, r.uniform(0.8, 1.35), 2 if r.random() < 0.93 else 0, 8.0)
    for i in range(1500):                                          # palms along the shore, by the road and here and there on the plain
        x, z = r.uniform(-585, 585), r.uniform(-400, 60); h = hh(x, z)
        if h > 1.3 and (h < 3.2 or r.random() < 0.10): tree(x, z, r.uniform(0.85, 1.2), r.randrange(2), 13.0)
    wet = [[int(i), int(j)] for j, i in np.argwhere(np.minimum.reduce([y[:-1, :-1], y[1:, :-1], y[:-1, 1:], y[1:, 1:]]) < 0.05)]
    blob, toc = io.BytesIO(), {}
    def store(name, data): toc[name] = [blob.tell(), len(data)]; blob.write(data)
    store("ground", y.tobytes())
    for name, im in (("pic0", pic), ("solid", solid)): f = io.BytesIO(); im.save(f, "PNG"); store(name, f.getvalue())
    head = {"toc": toc, "n": N, "cell": CELL, "half": HALF, "h0": 0.0, "water": [{"river": True, "level": 0.0, "cells": wet}], "trees": trees, "houses": HOUSES, "fields": fields, "roads": ROADS,
            "decks": [{"pts": [[0.0, 2.6, -316.0], [0.0, 2.4, -330.0], [0.0, 2.2, -352.0], [0.0, 2.2, -392.0]], "w": 4.4}], "pale": [], "gates": [], "way": [], "streets": {}}
    h = json.dumps(head, separators=(",", ":")).encode(); h += b" " * (-len(h) % 4)
    with open(os.path.join(ROOT, "data", "haiti.bin"), "wb") as f: f.write(b"RAC1" + struct.pack("<I", len(h)) + h + blob.getvalue())
    print("haiti.bin: %.1f MB, %d trees, %d water squares; jetty foot %.1f, camp %.1f, fort %.1f, mill %.1f, great house %.1f, ridge foot %.1f" % (os.path.getsize(os.path.join(ROOT, "data", "haiti.bin")) / 1e6, len(trees), len(wet), hh(0, -316), hh(-210, 196), hh(398, -54), hh(44, -38), hh(112, -112), hh(268, -14)))
    if os.environ.get("LOOK"):
        a = np.asarray(pic).astype(float) / 255; im = np.stack([0.35 + big / 200, 0.5 + big / 220, 0.3 + big / 300], -1); im = im * (1 - a[..., 3:] * 0.5); im = im * (1 - a[..., 2:3]) + np.array([0.7, 0.7, 0.3]) * a[..., 2:3]; im = im * (1 - a[..., :1]) + np.array([0.9, 0.8, 0.6]) * a[..., :1]
        im[big < 0] = [0.2, 0.45, 0.7]; im[np.asarray(solid) > 100] = [0.5, 0.1, 0.1]; Image.fromarray((np.clip(im, 0, 1) * 255).astype(np.uint8)).resize((800, 800)).save(os.environ["LOOK"])


main()
