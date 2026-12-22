#!/usr/bin/env python3
"""data/volhynia.bin: a made-up piece of Volhynia in July 1943 (LEVEL-1943.md), 1.2 km across: the village of Lipowka, a wooden church, Petro's farm at the
   edge of the wood, the village that defends itself, and the bridge over the Bug. Not measured from anything. x = east, z = south, y = metres above the
   lowest water, more or less.      python3 -I tools/volhynia.py   (about 3 s)      The same kind of file as tools/haiti.py makes."""
import io, json, math, os, random, struct
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
N, CELL, HALF, PX = 401, 3.0, 600.0, 1600
WATER = 2.0
rng = np.random.default_rng(1943); r = random.Random(711)
ROADS = {"road": [(-590, 52), (-470, 40), (-390, 40), (-250, 26), (-60, 60), (120, 46), (250, -20), (330, -90), (430, -150), (590, -190)],
         "church": [(120, 46), (112, 92)], "farm": [(250, -20), (300, 60), (330, 150)], "dabrowa": [(-60, 60), (-84, -40), (-120, -120), (-130, -190)]}
BRIDGE = [(-468, 40), (-392, 40)]
CLEAR = [(330, -100, 120), (112, 104, 62), (336, 160, 52), (-130, -200, 88), (-430, 40, 95)]
HOUSES = [["church", 112, 118, 11, 22, 0]]
for i, (x, z) in enumerate([(282, -78), (306, -112), (338, -128), (368, -154), (402, -172), (232, 14), (300, -44), (340, -62), (372, -86), (404, -112), (440, -120), (322, -178)]):          # Lipowka
    HOUSES.append(["cottage", x, z, 11.5 + i % 3, 6.2, [38, 35, 30, 34, 28, 26, 44, 36, 34, 30, 26, 80][i]])
    if i % 2 == 0: HOUSES.append(["barn", x + (12 if i < 5 else -4), z + (-17 if i < 5 else 18), 10, 7, 120 + i * 3])
HOUSES += [["cottage", 336, 172, 12, 6.4, 10], ["barn", 358, 152, 12, 8, 96]]                                                                                                            # Petro's
for i in range(9):                                                                                                                                                                       # Dabrowa, round its well
    a = math.radians(40 * i + 100); HOUSES.append(["cottage", round(-130 + 40 * math.cos(a), 1), round(-208 + 34 * math.sin(a), 1), 11, 6, round(-math.degrees(a) + 90, 1)])
HOUSES += [["cottage", -520, 78, 12, 6.4, 4], ["cottage", -546, 24, 11, 6.2, -8], ["barn", -502, 8, 11, 7, 12]]                                                                          # over the river


def smooth(sig, amp):
    a = ndimage.gaussian_filter(rng.standard_normal((N, N)), sig, mode="reflect"); return a / a.std() * amp


def river(z): return -430 + 34 * np.sin(z / 170.0) - 34 * math.sin(40 / 170.0) + 12 * np.sin(z / 61.0) - 12 * math.sin(40 / 61.0)


def heights():
    g = np.arange(N) * CELL - HALF; x, z = np.meshgrid(g, g)
    y = 8.0 + smooth(30, 2.0) + smooth(10, 0.5) + 5.0 * np.exp(-(((x + 130) / 120) ** 2 + ((z + 210) / 100) ** 2))
    d = np.abs(x - river(z))
    y = np.minimum(y, np.where(d < 24, -1.2 + 0 * d, WATER + 0.6 + np.clip(d - 32, 0, 400) * 0.085)); y = ndimage.gaussian_filter(y, 1.1)
    for cx, cz, rad in [(112, 110, 30), (-130, -208, 58)]:
        w = np.clip(1.6 - np.hypot(x - cx, z - cz) / rad, 0, 1); h = float(y[int((cz + HALF) / CELL), int((cx + HALF) / CELL)]); y = y * (1 - w) + h * w
    for line in ROADS.values():
        im = Image.new("L", (N, N)); ImageDraw.Draw(im).line([((a + HALF) / CELL, (b + HALF) / CELL) for a, b in line], fill=255, width=3)
        w = np.clip(ndimage.gaussian_filter(np.asarray(im) / 255.0, 1.4) * 1.5, 0, 1) * (d > 40); y = y * (1 - w) + ndimage.gaussian_filter(y, 4) * w
    for bx, bz in BRIDGE:                                             # the ramps up to the bridge
        w = np.clip(1.5 - np.hypot(x - bx, (z - bz) * 1.6) / 14, 0, 1) * (d > 27); y = y * (1 - w) + 4.6 * w
    return y.astype("<f4")


def main():
    y = heights(); s = PX / (2 * HALF); P = lambda x, z: ((x + HALF) * s, (z + HALF) * s)
    lay = {k: Image.new("L", (PX, PX)) for k in "tnfw"}; dr = {k: ImageDraw.Draw(v) for k, v in lay.items()}
    big = np.asarray(Image.fromarray(y).resize((PX, PX), Image.BILINEAR))
    wood = ndimage.gaussian_filter(rng.standard_normal((PX, PX)), 46); wood = wood / wood.std()
    lay["w"] = Image.fromarray(np.where((wood > 0.05) & (big > WATER + 1.2), 255, 0).astype(np.uint8)); dr["w"] = ImageDraw.Draw(lay["w"])
    dr["w"].polygon([P(*p) for p in [(-330, -330), (-20, -330), (60, -160), (40, 10), (-60, 20), (-260, -20), (-350, -120)]], fill=255)          # the wood between the church and Dabrowa
    fields = [[(150, -260), (250, -280), (260, -150), (160, -130)], [(150, 90), (260, 60), (270, 170), (160, 200)], [(400, -60), (520, -90), (540, 40), (420, 60)], [(-350, 90), (-150, 90), (-160, 210), (-340, 220)], [(430, -230), (560, -250), (560, -330), (420, -320)], [(-590, 120), (-490, 110), (-500, 240), (-590, 240)]]
    for f in fields: q = [P(*p) for p in f]; dr["w"].polygon(q, fill=0); dr["f"].polygon(q, fill=255)
    for x, z, rad in CLEAR: dr["w"].ellipse([*P(x - rad, z - rad), *P(x + rad, z + rad)], fill=0)
    for line in ROADS.values():
        q = [P(*p) for p in line]
        for k in range(len(q) - 1):
            for l, col, wd in (("w", 0, 9), ("t", 255, 3.8)): dr[l].line([q[k], q[k + 1]], fill=col, width=int(wd * s)); dr[l].ellipse([q[k][0] - wd * s / 2, q[k][1] - wd * s / 2, q[k][0] + wd * s / 2, q[k][1] + wd * s / 2], fill=col)
            dr["f"].line([q[k], q[k + 1]], fill=0, width=int(8 * s))
    solid = Image.fromarray(np.where(big < WATER + 0.25, 255, 0).astype(np.uint8)); sd = ImageDraw.Draw(solid)      # the river: nobody wades it
    sd.line([P(*BRIDGE[0]), P(*BRIDGE[1])], fill=0, width=int(4.4 * s))
    for k, x, z, a, b, t in HOUSES:
        c, n = math.cos(math.radians(t)), math.sin(math.radians(t))
        box = lambda g: [P(x + u * c + v * n, z - u * n + v * c) for u, v in [(-a / 2 - g, -b / 2 - g), (a / 2 + g, -b / 2 - g), (a / 2 + g, b / 2 + g), (-a / 2 - g, b / 2 + g)]]
        dr["n"].polygon(box(5), fill=230); dr["w"].polygon(box(6), fill=0); sd.polygon(box(0.3), fill=255)
    pic = Image.merge("RGBA", [lay["t"].filter(ImageFilter.GaussianBlur(1.6)), lay["n"].filter(ImageFilter.GaussianBlur(5)), lay["f"].filter(ImageFilter.GaussianBlur(1.6)), lay["w"].filter(ImageFilter.GaussianBlur(3))])
    A = {k: np.asarray(v) for k, v in lay.items()}; at = lambda k, x, z: A[k][min(PX - 1, int((z + HALF) * s)), min(PX - 1, int((x + HALF) * s))]
    hh = lambda x, z: float(y[int((z + HALF) / CELL), int((x + HALF) / CELL)])
    trees, used = [], set()
    def tree(x, z, size, kind, gap):
        k = (int(x // gap), int(z // gap))
        if k in used or hh(x, z) < WATER + 0.8 or max(at("t", x, z), at("n", x, z), at("f", x, z)) > 60: return
        used.add(k); trees.append([round(x, 1), round(z, 1), round(size, 2), kind])
    for i in range(11000):
        x, z = r.uniform(-590, 590), r.uniform(-590, 590)
        if at("w", x, z) > 128: tree(x, z, r.uniform(0.75, 1.25), r.choice([0, 1, 1, 2, 2, 2]), 7.6)
    for i in range(500): x, z = r.uniform(-590, 590), r.uniform(-590, 590); tree(x, z, r.uniform(0.6, 1.0), r.choice([0, 1]), 16.0)      # by themselves
    wet = [[int(i), int(j)] for j, i in np.argwhere(np.minimum.reduce([y[:-1, :-1], y[1:, :-1], y[:-1, 1:], y[1:, 1:]]) < WATER + 0.05)]
    blob, toc = io.BytesIO(), {}
    def store(name, data): toc[name] = [blob.tell(), len(data)]; blob.write(data)
    store("ground", y.tobytes())
    for name, im in (("pic0", pic), ("solid", solid)): f = io.BytesIO(); im.save(f, "PNG"); store(name, f.getvalue())
    head = {"toc": toc, "n": N, "cell": CELL, "half": HALF, "h0": 170.0, "water": [{"river": True, "level": WATER, "cells": wet}], "trees": trees, "houses": HOUSES, "fields": fields, "roads": ROADS,
            "decks": [{"pts": [[BRIDGE[0][0] - 3, 4.4, 40.0], [-450.0, 5.1, 40.0], [-410.0, 5.1, 40.0], [BRIDGE[1][0] + 3, 4.4, 40.0]], "w": 5.0}], "pale": [], "gates": [], "way": [], "streets": {}}
    h = json.dumps(head, separators=(",", ":")).encode(); h += b" " * (-len(h) % 4); out = os.path.join(ROOT, "data", "volhynia.bin")
    with open(out, "wb") as f: f.write(b"RAC1" + struct.pack("<I", len(h)) + h + blob.getvalue())
    print("volhynia.bin: %.1f MB, %d trees, %d water squares; bridge ends %.1f %.1f, church %.1f, Lipowka %.1f, Dabrowa %.1f" % (os.path.getsize(out) / 1e6, len(trees), len(wet), hh(-470, 40), hh(-390, 40), hh(112, 110), hh(330, -100), hh(-130, -208)))
    if os.environ.get("LOOK"):
        a = np.asarray(pic).astype(float) / 255; im = np.stack([0.4 + big / 60, 0.5 + big / 60, 0.3 + big / 90], -1)
        for k, c in ((3, [0.1, 0.3, 0.1]), (2, [0.8, 0.7, 0.3]), (0, [0.7, 0.6, 0.45])): im = im * (1 - a[..., k:k + 1]) + np.array(c) * a[..., k:k + 1]
        im[np.asarray(solid) > 100] = [0.5, 0.1, 0.1]; im[big < WATER] = [0.2, 0.45, 0.7]; Image.fromarray((np.clip(im, 0, 1) * 255).astype(np.uint8)).resize((800, 800)).save(os.environ["LOOK"])


main()
