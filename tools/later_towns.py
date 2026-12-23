#!/usr/bin/env python3
"""Two later towns, made from the same map as today's and 1241's:
   data/1700.bin  Racibórz inside its town wall, 1683 and 1794: plastered houses and timber frames with tiled roofs on 1241's plan (old_town.py)
   data/1920.bin  Racibórz before the war, 1920 to 1945: today's buildings without the concrete blocks. In the old town, rows of townhouses stand
                  where the blocks are now (the centre burned in 1945 and was built again); the estates further out are fields still.
                  Only what changes is in the file: which triangles of centre.bin to leave out, and the new houses.
   Runs inside build_map.py; alone, from what that left in material/centre_later.pickle:  python3 -I tools/later_towns.py"""
import collections, io, json, math, os, pickle, random, struct, sys
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import old_town
from old_town import best_box, cottage

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SAVED = os.path.join(ROOT, "material", "centre_later.pickle")
LIME = [(0.88, 0.85, 0.78), (0.84, 0.76, 0.60), (0.80, 0.66, 0.50), (0.76, 0.72, 0.62), (0.86, 0.80, 0.66), (0.72, 0.58, 0.46), (0.78, 0.74, 0.70)]
TILES = [(0.50, 0.25, 0.17), (0.45, 0.22, 0.16), (0.54, 0.29, 0.19), (0.40, 0.21, 0.16)]
FRONTS = [(0.80, 0.70, 0.52), (0.70, 0.60, 0.48), (0.76, 0.73, 0.66), (0.62, 0.58, 0.52), (0.74, 0.58, 0.44), (0.66, 0.68, 0.60), (0.58, 0.33, 0.25), (0.82, 0.76, 0.62)]
SLATE = [(0.24, 0.24, 0.26), (0.42, 0.22, 0.17), (0.38, 0.21, 0.17), (0.46, 0.25, 0.18)]
MODERN = {"block", "balconies", "ribbed"}
SACRED_HEART = (-875, 1024)                                         # the round church on ul. Warszawska, built 1934-35: town.gd leaves it out before that ("later" in the head)


def save(c):
    with open(SAVED, "wb") as f:
        pickle.dump(c, f, protocol=5)


def look_1700(r, tall):
    if tall and r.random() < 0.72:
        return {"daub": 1.0, "walls": LIME, "kind": 2, "thatch": 0.0, "tiles": TILES, "rise": (1.05, 1.3), "over": (0.42, 0.16)}
    if r.random() < 0.55:
        return {"daub": 1.0, "walls": LIME, "kind": 1, "thatch": 0.0, "tiles": TILES, "rise": (1.05, 1.3), "over": (0.42, 0.2)}
    return {"daub": 0.9, "walls": LIME, "thatch": 0.1, "tiles": TILES}


def prewar(c):
    HALF, CHUNK, CELL, ground = c["HALF"], c["CHUNK"], c["CELL"], c["ground"]
    at = lambda x, z: float(ndimage.map_coordinates(ground, [[(z + HALF) / CELL], [(x + HALF) / CELL]], order=1, mode="nearest")[0])
    r = random.Random(1920); S = 2400
    px = lambda p: [(x + HALF, z + HALF) for x, z in p]
    style = {gid: st for gid, st, *_ in c["spans"]}
    solid = Image.new("L", (S, S), 0); sd = ImageDraw.Draw(solid)
    gone = Image.new("L", (S, S), 0); gd = ImageDraw.Draw(gone)
    plots = []
    for gid, fs in c["B"]:
        g = [[(q[0], q[2]) for q in p] for kd, p in fs if kd == "G"]
        if not g:
            continue
        if style.get(gid) in MODERN:
            for p in g: gd.polygon(px(p), fill=255)
            plots.append(max(g, key=len))
        else:
            for p in g: sd.polygon(px(p), fill=255)
    houses, out = [], collections.defaultdict(lambda: {"wall": [], "roof": []})
    for p in plots:
        x, z = np.mean([q[0] for q in p]), np.mean([q[1] for q in p])
        far = math.hypot(x + 20, z)
        if far > 620 or (far > 420 and r.random() < 0.6):              # the estates: not built yet
            continue
        ctr, hu, hv, d = best_box(p)
        n = max(1, int(round(2 * hu / 11.5))); wide = 2 * hu / n; deep = min(2 * hv, 13.0)
        storeys = r.choice([2, 3, 3, 3]) if far < 300 else r.choice([2, 2, 3])
        for i in range(n):
            q = ctr + d * ((i + 0.5) * wide - hu)
            eave = 1.0 + storeys * 3.35 + r.uniform(-0.5, 0.6)
            a = math.atan2(d[0], d[1])                                  # the ridge along the street
            u, v = np.array([math.cos(a), -math.sin(a)]), np.array([math.sin(a), math.cos(a)])
            cs = [tuple(q + u * s * deep / 2 + v * t * wide / 2) for s, t in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
            base = min(at(*k) for k in cs)
            sd.polygon(px(cs), fill=255)
            houses.append([round(float(k), 2) for k in (q[0], q[1], deep, wide, a, base, eave)] + ["house"])
            cottage(out[(int((q[0] + HALF) // CHUNK), int((q[1] + HALF) // CHUNK))], r, float(q[0]), float(q[1]), deep, wide - 0.02, a, base, eave, True,
                    {"daub": 1.0, "walls": FRONTS, "kind": 2, "thatch": 0.0, "tiles": SLATE, "rise": (0.75, 0.95), "over": (0.45, 0.04)})
    skip = collections.defaultdict(list)
    for gid, st, kd, ck, lo, hi in c["spans"]:
        if st in MODERN and hi > lo:
            L = skip["%s_%d_%d" % (kd, *ck)]
            if L and L[-1][1] == lo: L[-1][1] = hi
            else: L.append([lo, hi])
    later = collections.defaultdict(list)
    round_ = {gid for gid, fs in c["B"] for kd, p in fs if kd == "G" and math.hypot(np.mean([q[0] for q in p]) - SACRED_HEART[0], np.mean([q[2] for q in p]) - SACRED_HEART[1]) < 30}
    for gid, st, kd, ck, lo, hi in c["spans"]:
        if gid in round_ and st == "church" and hi > lo:
            later["%s_%d_%d" % (kd, *ck)].append([lo, hi])
    print("not before 1935:", dict(later))
    gm = ndimage.binary_dilation(np.asarray(gone) > 0, iterations=2)
    stays = lambda x, z: not gm[min(S - 1, max(0, int(z + HALF))), min(S - 1, max(0, int(x + HALF)))]
    head = {"skip": skip, "later": later, "houses": houses, "stacks": [q for q in c["stacks"] if stays(q[0], q[2])], "dormers": [q for q in c["dormers"] if stays(q[0], q[2])],
            "parapets": [q for q in c["parapets"] if stays((q[1] + q[3]) / 2, (q[2] + q[4]) / 2)]}
    write("1920", head, out, solid)
    print("1920: %d townhouses where %d blocks stand today" % (len(houses), len(plots)))


def write(name, head, out, solid):
    blob, toc = io.BytesIO(), {}

    def store(key, data):
        while blob.tell() % 16:
            blob.write(b"\0")
        toc[key] = [blob.tell(), len(data)]; blob.write(data)
    f = io.BytesIO(); solid.save(f, "PNG"); store("solid", f.getvalue())
    for (i, j), cc in sorted(out.items()):
        for kd in ("wall", "roof"):
            if cc[kd]:
                a = np.array(cc[kd], dtype="<f4")
                store("%s_%d_%d" % (kd, i, j), np.concatenate([a[:, 0:3].ravel(), a[:, 3:6].ravel(), a[:, 6:8].ravel(), a[:, 8:10].ravel(), a[:, 10:14].ravel()]).tobytes())
    h = json.dumps({"toc": toc, **head}, ensure_ascii=False, separators=(",", ":")).encode(); h += b" " * (-(len(h) + 8) % 16)
    with open(os.path.join(ROOT, "data", name + ".bin"), "wb") as f:
        f.write(b"RAC1" + struct.pack("<I", len(h)) + h + blob.getvalue())


def build():
    with open(SAVED, "rb") as f:
        c = pickle.load(f)
    ground, HALF, CELL = c["ground"], c["HALF"], c["CELL"]
    c["at"] = lambda x, z: float(ndimage.map_coordinates(ground, [[(z + HALF) / CELL], [(x + HALF) / CELL]], order=1, mode="nearest")[0])
    old_town.build(c, {"name": "1700", "seed": 1683, "two": (0.92, 0.45), "eaves": (5.6, 7.4), "look": look_1700, "wood": c["wood"]})
    prewar(c)


if __name__ == "__main__":
    build()
