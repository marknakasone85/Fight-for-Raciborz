#!/usr/bin/env python3
"""The country east of Racibórz in June 1648 (phase 2), on the eastern map (build_map.py --area=east): Brzezie, Obora and the town's eastern
   edge as villages of wooden cottages and barns, the roads as dirt tracks, fields and woods. Brzezie's church stands (loosely: it is today's,
   built 1904-06), and so does the long bridge over the old arm of the river (today the Ulga canal). Writes data/1648.bin, which
   scripts/town.gd and scripts/era_1648.gd read.

   It runs inside  python3 -I tools/build_map.py --area=east  and keeps what it was given in material/east_1648.pickle, so it can be run
   again alone in a few seconds:  python3 -I tools/old_east.py"""
import collections, io, json, math, os, pickle, random, struct, sys
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage
from scipy.spatial import cKDTree

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from old_town import cottage, best_box, LOGS, THATCH

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SAVED = os.path.join(ROOT, "material", "east_1648.pickle")
K = 0.5                                      # pixels a metre: 2 m squares over the 4 km
CHURCH = (402.8, 806.9)                      # Sts Matthew and Matthias, Brzezie
LONG_BRIDGE = (-504.0, -1258.0)              # its west end
LIME = [(0.88, 0.86, 0.80), (0.84, 0.81, 0.73), (0.90, 0.89, 0.85), (0.80, 0.76, 0.66), (0.86, 0.80, 0.68)]          # lime-washed walls
TRACKS = {"droga główna": 5.5, "droga zbiorcza": 5.0, "droga lokalna": 4.5}


def save(c):
    with open(SAVED, "wb") as f:
        pickle.dump(c, f, protocol=5)


def build(c=None):
    if c is None:
        with open(SAVED, "rb") as f:
            c = pickle.load(f)
    HALF, CHUNK, CELL, ground = c["HALF"], c["CHUNK"], c["CELL"], c["ground"]
    r = random.Random(1648)
    S = int(2 * HALF * K)
    at = lambda x, z: float(ndimage.map_coordinates(ground, [[(z + HALF) / CELL], [(x + HALF) / CELL]], order=1, mode="nearest")[0])
    px = lambda p: [((x + HALF) * K, (z + HALF) * K) for x, z in p]
    big = lambda m: np.asarray(Image.fromarray(m).resize((S, S), Image.BILINEAR))
    wet = c["low"] + 1.2

    # ---- the tracks: today's main roads, earth; the field tracks, narrower
    track = Image.new("L", (S, S), 0); td = ImageDraw.Draw(track)
    for a, p in c["roads"]:
        w = TRACKS.get(a.get("klasaDrogi", ""))
        soft = a.get("materialNawierzchni", "") in ("grunt naturalny", "żwir", "tłuczeń", "grunt stabilizowany")
        if w:
            td.line(px(p), fill=255, width=max(1, int(w * K + 0.5)), joint="curve")
        elif soft and a.get("klasaDrogi") == "droga wewnętrzna":
            td.line(px(p), fill=150, width=max(1, int(2.6 * K + 0.5)), joint="curve")
    lanes = Image.new("L", (S, S), 0); ld = ImageDraw.Draw(lanes)              # the lanes, only where there's a village (below)
    for a, p in c["roads"]:
        if a.get("klasaDrogi") == "droga dojazdowa":
            ld.line(px(p), fill=255, width=max(1, int(3.6 * K + 0.5)), joint="curve")
    tr = np.asarray(track)
    ln = np.asarray(lanes)

    # ---- the houses: where today's village cores are thick with houses, a cottage or a barn stood then
    fronts, foot = [], []
    for gid, fs in c["B"]:
        g = [p for kd, p in fs if kd == "G"]
        if not g or gid in c["kept"]:
            continue
        bigp = max(g, key=len)
        pts = [(q[0], q[2]) for q in bigp]
        area = abs(sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(pts, pts[1:] + pts[:1]))) / 2
        x, z = float(np.mean([q[0] for q in pts])), float(np.mean([q[1] for q in pts]))
        foot.append(pts)
        if 25.0 < area < 480.0:
            fronts.append((x, z, pts, area))
    tree = cKDTree([(f[0], f[1]) for f in fronts])
    near = [len(tree.query_ball_point((f[0], f[1]), 110.0)) for f in fronts]
    busy = Image.new("L", (S, S), 0); bd = ImageDraw.Draw(busy)
    solid = Image.new("L", (S, S), 0); sd = ImageDraw.Draw(solid)
    for gid in c["kept"]:                                   # the church and its yard
        for g2, fs in c["B"]:
            if g2 == gid:
                for kd, p in fs:
                    if kd == "G":
                        q = px([(v[0], v[2]) for v in p]); sd.polygon(q, fill=255); bd.polygon(q, fill=255)
    bd.ellipse([(CHURCH[0] + HALF - 34) * K, (CHURCH[1] + HALF - 34) * K, (CHURCH[0] + HALF + 34) * K, (CHURCH[1] + HALF + 34) * K], fill=255)
    bd_tracks = ndimage.binary_dilation((tr > 200) | (ln > 200), iterations=1)
    houses = []

    def corners(x, z, w, l, a, extra=0.0):
        u, v = (math.cos(a), -math.sin(a)), (math.sin(a), math.cos(a))
        return [(x + u[0] * s * (w / 2 + extra) + v[0] * t * (l / 2 + extra), z + u[1] * s * (w / 2 + extra) + v[1] * t * (l / 2 + extra)) for s, t in ((-1, -1), (1, -1), (1, 1), (-1, 1))]

    def house(x, z, w, l, a, eave, kind):
        q = corners(x, z, w, l, a, 0.6)
        if any(abs(v) > HALF - 20 for p in q for v in p):
            return False
        x0, x1 = int(min(p[0] for p in q) * K + HALF * K) - 1, int(max(p[0] for p in q) * K + HALF * K) + 2
        z0, z1 = int(min(p[1] for p in q) * K + HALF * K) - 1, int(max(p[1] for p in q) * K + HALF * K) + 2
        m = Image.new("L", (x1 - x0, z1 - z0), 0)
        ImageDraw.Draw(m).polygon([(p[0] * K + HALF * K - x0, p[1] * K + HALF * K - z0) for p in q], fill=255)
        mm = np.asarray(m) > 0
        if (np.asarray(busy.crop((x0, z0, x1, z1))) > 0)[mm].any() or bd_tracks[z0:z1, x0:x1][mm].any():
            return False
        hs = [at(*p) for p in q]
        if max(hs) - min(hs) > 2.6 or min(hs) < wet + 0.6:
            return False
        bd.polygon(px(q), fill=255); sd.polygon(px(corners(x, z, w, l, a)), fill=255)
        houses.append((x, z, w, l, a, min(hs), eave, kind))
        return True

    order = list(range(len(fronts)))
    r.shuffle(order)
    for i in order:
        x, z, pts, area = fronts[i]
        if math.hypot(x - CHURCH[0], z - CHURCH[1]) < 40.0:
            continue
        if r.random() > min(0.55, max(0.05, (near[i] - 6) / 45.0)):
            continue
        ctr, hu, hv, d = best_box(pts)
        barn = area > 150.0 and r.random() < 0.65
        if barn:
            w, l, eave = min(max(2 * hv, 7.0), 10.0), min(max(2 * hu, 12.0), 22.0), r.uniform(2.6, 3.2)
        else:
            w, l, eave = min(max(2 * hv, 5.4), 7.6), min(max(2 * hu, 8.0), 14.0), r.uniform(2.5, 2.9)
        a = math.atan2(d[0], d[1])                                  # the ridge along the long side
        house(float(ctr[0]), float(ctr[1]), w, l, a, eave, "barn" if barn else "house")
    cottages = len(houses)
    solid_a = np.asarray(solid)
    villages = ndimage.binary_dilation(solid_a > 0, iterations=int(26 * K))
    tr = np.maximum(tr, np.where(villages, ln, 0)).astype(np.uint8)

    # ---- the woods and orchards: today's trees, less where the tracks and houses are; fruit trees behind the cottages
    wide = ndimage.binary_dilation((solid_a > 0) | (tr > 120), iterations=3)
    trees = [t for t in c["trees"] if not wide[min(S - 1, int((t[1] + HALF) * K)), min(S - 1, int((t[0] + HALF) * K))]]
    for x, z, w, l, a, y, eave, kind in houses:
        if kind == "house":
            for _ in range(r.randint(0, 3)):
                t = r.uniform(0, math.tau); dd = r.uniform(9, 18)
                qx, qz = x + math.cos(t) * dd, z + math.sin(t) * dd
                if not wide[min(S - 1, int((qz + HALF) * K)), min(S - 1, int((qx + HALF) * K))] and at(qx, qz) > wet:
                    trees.append([round(qx, 1), round(qz, 1), round(r.uniform(0.45, 0.7), 2), 1])

    # ---- the meshes: the church as it is, and the cottages
    out = collections.defaultdict(lambda: {"wall": [], "roof": []})
    for ck, kd, rows in c["kept_rows"]:
        out[ck][kd] += [tuple(v) for v in rows]
    for x, z, w, l, a, y, eave, kind in houses:
        look = {"daub": 0.0, "thatch": 0.92, "rise": (1.25, 1.5)} if kind == "barn" else {"daub": 0.62, "thatch": 0.8, "walls": LIME, "rise": (1.15, 1.4)}
        cottage(out[(int((x + HALF) // CHUNK), int((z + HALF) // CHUNK))], r, x, z, w, l, a, y, eave, False, look)

    # ---- the ground: tracks, trodden earth by the houses, fields, the forest floor
    near_h = np.clip(1.5 - ndimage.distance_transform_edt(solid_a == 0) / (7.0 * K), 0, 1) * 255
    wood = big(c["wood"]); field = big(c["field"]); garden = big(c["garden"])
    noise = ndimage.gaussian_filter(np.random.default_rng(16).random((S, S)).astype(np.float32), 2); noise = (noise - noise.mean()) / noise.std()
    soft = ndimage.gaussian_filter(tr.astype(np.float32), 0.9)
    pic = np.dstack([np.clip(soft + noise * 14 * (soft > 6), 0, 255), near_h, field, np.maximum(wood, (garden * 0.5).astype(np.uint8))]).astype(np.uint8)

    # ---- the file
    blob, toc = io.BytesIO(), {}

    def store(name, data):
        while blob.tell() % 16:
            blob.write(b"\0")
        toc[name] = [blob.tell(), len(data)]; blob.write(data)
    f = io.BytesIO(); Image.fromarray(pic, "RGBA").save(f, "PNG"); store("pic0", f.getvalue())
    f = io.BytesIO(); solid.save(f, "PNG"); store("solid", f.getvalue())
    count = 0
    for (i, j), cc in sorted(out.items()):
        for kd in ("wall", "roof"):
            if cc[kd]:
                arr = np.array(cc[kd], dtype="<f4"); count += len(arr) // 3
                store("%s_%d_%d" % (kd, i, j), np.concatenate([arr[:, 0:3].ravel(), arr[:, 3:6].ravel(), arr[:, 6:8].ravel(), arr[:, 8:10].ravel(), arr[:, 10:14].ravel()]).tobytes())
    decks = [min(range(len(c["decks"])), key=lambda i: math.dist(c["decks"][i]["pts"][0][::2], LONG_BRIDGE))]
    head = {"toc": toc, "pale": [], "gates": [], "trees": trees, "way": [], "decks": decks, "houses": [[round(v, 2) for v in h[:7]] + [h[7]] for h in houses]}
    h = json.dumps(head, ensure_ascii=False, separators=(",", ":")).encode(); h += b" " * (-(len(h) + 8) % 16)
    p = os.path.join(ROOT, "data", "1648.bin")
    with open(p, "wb") as f:
        f.write(b"RAC1" + struct.pack("<I", len(h)) + h + blob.getvalue())
    print("1648: %d cottages and barns (%d barns) from %d of today's houses, %d trees, the bridge deck %s, %d triangles, %.1f MB" % (
        cottages, sum(1 for h in houses if h[7] == "barn"), len(fronts), len(trees), decks, count, os.path.getsize(p) / 1e6))


if __name__ == "__main__":
    build()
