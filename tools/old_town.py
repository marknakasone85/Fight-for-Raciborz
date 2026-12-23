"""Racibórz in January 1241: wooden houses along the streets that are still there today, a palisade round the town and
the castle, tracks instead of roads. Called at the end of build_map.py; writes data/1241.bin (same layout as centre.bin).
The churches and the castle are the real ones, so the town stays recognisable (in 1241 they were smaller, and partly wood)."""
import collections, io, json, math, os, random, struct
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage
from scipy.spatial import ConvexHull

OVAL = (-55.0, 38.0, 272.0, 276.0)              # the town wall: its middle and half its width and height
KEEP = {"F2FA", "F328", "F1FD", "F327"}         # St James's, the Assumption, the Holy Spirit
# from the market to the castle gate: down ul. Odrzańska, over the bridge, round by today's roundabout
WAY = [(16.3, -81.2), (24.4, -96.4), (40.5, -130.4), (57.7, -157.9), (73.0, -188.1), (98, -208), (140, -226), (172, -246), (187, -271),
       (189, -282), (192, -295), (197, -316), (200, -330), (203, -343), (203, -372), (202, -400), (190, -418), (160, -423), (128, -419), (112, -417.4), (80, -417)]
LOGS = [(0.40, 0.30, 0.21), (0.34, 0.26, 0.19), (0.45, 0.35, 0.25), (0.37, 0.31, 0.25)]
DAUB = [(0.83, 0.78, 0.66), (0.78, 0.68, 0.50), (0.86, 0.83, 0.75), (0.74, 0.62, 0.46)]
THATCH = [(0.55, 0.46, 0.30), (0.48, 0.40, 0.28), (0.60, 0.50, 0.33)]
SHINGLE = [(0.36, 0.28, 0.22), (0.31, 0.25, 0.21), (0.42, 0.33, 0.26)]


# Big churches that weren't there yet (asked: "in the past it was just at the city centre"): St Nicholas in Stara Wieś is from 1901-02, St John's in Ostróg from 1856-66
LATER = {"1EFC", "F2CE"}


def in_oval(x, z, k=1.0):
    return ((x - OVAL[0]) / OVAL[2]) ** 2 + ((z - OVAL[1]) / OVAL[3]) ** 2 < k * k


def best_box(p):
    """The smallest rectangle round some points: middle, half sizes (long, short), the direction of the long side"""
    p = np.array(p); h = p[ConvexHull(p).vertices]; best = None
    for a, b in zip(h, np.roll(h, -1, axis=0)):
        d = (b - a) / max(np.linalg.norm(b - a), 1e-9); n = np.array([-d[1], d[0]])
        u, v = h @ d, h @ n
        A = (u.max() - u.min()) * (v.max() - v.min())
        if best is None or A < best[0]:
            best = (A, d * (u.max() + u.min()) / 2 + n * (v.max() + v.min()) / 2, (u.max() - u.min()) / 2, (v.max() - v.min()) / 2, d, n)
    _, c, hu, hv, d, n = best
    return (c, hu, hv, d) if hu >= hv else (c, hv, hu, n)


def put(L, a, b, cc, n, uv, uv2, col, k):
    a, b, cc, n = (np.asarray(v, float) for v in (a, b, cc, n))
    x = np.array([(b - a)[1] * (cc - a)[2] - (b - a)[2] * (cc - a)[1], (b - a)[2] * (cc - a)[0] - (b - a)[0] * (cc - a)[2], (b - a)[0] * (cc - a)[1] - (b - a)[1] * (cc - a)[0]])
    q = [(a, uv[0]), (b, uv[1]), (cc, uv[2])]
    if x @ n > 0: q[1], q[2] = q[2], q[1]
    for v, t in q: L.append((*v, *n, *t, *uv2, *col, k))


def slab(L, p, n, uv, uv2, col, k):
    put(L, p[0], p[1], p[2], n, (uv[0], uv[1], uv[2]), uv2, col, k); put(L, p[0], p[2], p[3], n, (uv[0], uv[2], uv[3]), uv2, col, k)


def cottage(ck, r, x, z, w, l, a, y, eave, two, look=None):
    """A wooden house: log or daub walls, a thatched or shingled roof that hangs over. ck: the chunk's {"wall": [], "roof": []}.
    look (1648): {"daub": chance, "thatch": chance, "walls": [colours], "rise": (lo, hi)} instead of 1241's"""
    if look is None:
        daub = r.random() < (0.75 if two else 0.35)
        col = r.choice(DAUB if daub else LOGS); j = r.uniform(-0.03, 0.03); col = tuple(v + j for v in col)
        k = (15 if daub else 14) / 16.0
        th = r.random() < (0.45 if two else 0.78); rc = r.choice(THATCH if th else SHINGLE); rk = 0.88 if th else 0.12
        rise = w * 0.5 * r.uniform(1.10, 1.35)
    else:
        daub = r.random() < look["daub"]
        col = r.choice(look.get("walls", DAUB) if daub else LOGS); j = r.uniform(-0.03, 0.03); col = tuple(v + j for v in col)
        k = look.get("kind", 15 if daub else 14) / 16.0
        th = r.random() < look["thatch"]; rc = r.choice(THATCH if th else look.get("tiles", SHINGLE)); rk = 0.88 if th else (0.0 if "tiles" in look else 0.12)
        rise = w * 0.5 * r.uniform(*look.get("rise", (1.10, 1.35)))
    U, V, up = np.array([math.cos(a), 0, -math.sin(a)]), np.array([math.sin(a), 0, math.cos(a)]), np.array([0, 1.0, 0])
    o = np.array([x, y - 0.05, z])
    P = lambda u, h, v: o + U * u + up * h + V * v
    for s in (1, -1):
        slab(ck["wall"], [P(s * w / 2, -1.4, -l / 2), P(s * w / 2, -1.4, l / 2), P(s * w / 2, eave, l / 2), P(s * w / 2, eave, -l / 2)], U * s, [(0, -1.4), (l, -1.4), (l, eave), (0, eave)], (l, eave), col, k)
        q = [P(-w / 2, -1.4, s * l / 2), P(w / 2, -1.4, s * l / 2), P(w / 2, eave, s * l / 2), P(-w / 2, eave, s * l / 2)]
        slab(ck["wall"], q, V * s, [(0, -1.4), (w, -1.4), (w, eave), (0, eave)], (w, eave), col, k)
        put(ck["wall"], q[3], q[2], P(0, eave + rise, s * l / 2), V * s, [(0, eave), (w, eave), (w / 2, eave + rise)], (w, eave), col, k)
        # the roof: a thick slab that hangs over
        sl = math.hypot(w / 2, rise); d = np.array(U * s * (w / 2) - up * rise) / sl; n = np.array(U * s * rise + up * (w / 2)) / sl
        ov, vg, tk = (0.62, 0.38, 0.30 if th else 0.10) if look is None or "over" not in look else (*look["over"], 0.12)
        e0, e1 = P(0, eave + rise + 0.06, -l / 2 - vg), P(0, eave + rise + 0.06, l / 2 + vg)
        f0, f1 = e0 + d * (sl + ov), e1 + d * (sl + ov)
        L = ck["roof"]; ln = l + 2 * vg
        slab(L, [f0 + n * tk, f1 + n * tk, e1 + n * tk, e0 + n * tk], n, [(0, 0), (ln, 0), (ln, sl + ov), (0, sl + ov)], (0, 0), rc, rk)
        slab(L, [f0, f1, f1 + n * tk, f0 + n * tk], d, [(0, 0), (ln, 0), (ln, tk), (0, tk)], (0, 0), tuple(v * 0.8 for v in rc), rk)
        slab(L, [f0, f1, e1, e0], -n, [(0, 0), (ln, 0), (ln, sl), (0, sl)], (0, 0), tuple(v * 0.45 for v in rc), rk)
        for e, f, vv in ((e0, f0, -V), (e1, f1, V)):
            slab(L, [f, e, e + n * tk, f + n * tk], vv, [(0, 0), (sl, 0), (sl, tk), (0, tk)], (0, 0), tuple(v * 0.7 for v in rc), rk)


def build(c, spec=None):
    """The town of 1241; or, with a spec (later_towns.py), a later one on the same plan: {"name", "seed", "two": (chance near the Rynek, further
    out), "eaves": (lo, hi) of the tall ones, "look": function(random, tall) -> cottage()'s look, "wood": the woods' mask}"""
    spec = spec or {}
    HALF, CHUNK, at, B, chunks, kept = c["HALF"], c["CHUNK"], c["at"], c["B"], c["chunks"], c["kept"]
    r = random.Random(spec.get("seed", 1241))
    S = 2400                                                            # one square metre each
    px = lambda p: [(x + HALF, z + HALF) for x, z in p]
    # ---- the tracks
    track = Image.new("L", (S, S), 0); td = ImageDraw.Draw(track)
    lanes, crossings = [], []
    def lane(p, w, named=""):
        td.line(px(p), fill=255, width=int(w), joint="curve")
        lanes.append((p, w))
        for a, b in zip(p, p[1:]):
            if in_oval(*a) != in_oval(*b):
                lo, hi = 0.0, 1.0
                for _ in range(20):
                    m = (lo + hi) / 2; q = (a[0] + (b[0] - a[0]) * m, a[1] + (b[1] - a[1]) * m)
                    lo, hi = (m, hi) if in_oval(*q) == in_oval(*a) else (lo, m)
                crossings.append((q, math.atan2(b[0] - a[0], b[1] - a[1]), named))
    for a, p in c["town_roads"]:
        inside = all(in_oval(x, z, 0.965) for x, z in p)
        big = a.get("klasaDrogi") in ("droga główna", "droga zbiorcza")
        nm = a.get("ulicaNazwa1", "")
        mid = p[len(p) // 2]
        if inside:
            lane(p, 5)
        elif nm == "Nowa" and not big:
            lane(p, 5, nm)
        elif big and not in_oval(*mid, 1.04) and not (-60 < mid[0] < 260 and -460 < mid[1] < -190):
            lane(p, 4)
    lane(WAY, 6, "way")
    lane([(-215, -106), (-245, -122), (-270, -138), (-300, -174), (-327, -208), (-347, -232)], 5, "west")
    lane([(100, 0), (150, -14), (190, -20), (232, -22), (300, -26), (420, -40)], 5, "east")
    for a, p, h in c["squares"]:
        if a.get("placNazwa1") == "Rynek":
            td.polygon(px(p), fill=255)
    td.polygon(px([(31, -450), (54, -463), (70, -436), (84, -424), (84, -414), (93, -412), (91, -384), (34, -384), (34, -412)]), fill=200)
    tr = np.asarray(track)
    # ---- what stands already
    busy = Image.new("L", (S, S), 0); bd = ImageDraw.Draw(busy)
    solid = Image.new("L", (S, S), 0); sd = ImageDraw.Draw(solid)
    old, castle = [], []
    for gid, fs in B:
        if gid in kept:
            for kd, p in fs:
                if kd == "G":
                    q = px([(v[0], v[2]) for v in p])
                    bd.polygon(q, fill=255)
                    if gid[9:13] != "FF78": sd.polygon(q, fill=255)          # (you walk through the gatehouse)
                    if kept[gid] == "castle": castle += [(v[0], v[2]) for v in p]
    churchyard = ndimage.binary_dilation(np.asarray(busy) > 0, iterations=7)
    busy = Image.fromarray((churchyard | (tr > 60)).astype(np.uint8) * 255); bd = ImageDraw.Draw(busy)
    keep_clear = [(0, 30, 52), (0, -20, 30), (112, -417, 26), (187, -262, 24), (203, -350, 22), (90, -200, 13)]
    houses = []

    def corners(x, z, w, l, a, extra=0.0):
        u, v = (math.cos(a), -math.sin(a)), (math.sin(a), math.cos(a))            # u along the gable, v along the ridge
        return [(x + u[0] * s * (w / 2 + extra) + v[0] * t * (l / 2 + extra), z + u[1] * s * (w / 2 + extra) + v[1] * t * (l / 2 + extra)) for s, t in ((-1, -1), (1, -1), (1, 1), (-1, 1))]

    def house(x, z, w, l, a, tall=None):
        """a: the way the ridge runs; the gable looks at the street"""
        nonlocal busy
        q = corners(x, z, w, l, a, 0.45)
        if any(abs(v) > HALF - 12 for p in q for v in p) or any(math.hypot(x - i, z - j) < d for i, j, d in keep_clear):
            return False
        x0, x1 = int(min(p[0] for p in q) + HALF), int(max(p[0] for p in q) + HALF) + 2
        z0, z1 = int(min(p[1] for p in q) + HALF), int(max(p[1] for p in q) + HALF) + 2
        m = Image.new("L", (x1 - x0, z1 - z0), 0)
        ImageDraw.Draw(m).polygon([(p[0] + HALF - x0, p[1] + HALF - z0) for p in q], fill=255)
        if (np.asarray(busy.crop((x0, z0, x1, z1))) & np.asarray(m)).any():
            return False
        g = [at(*p) for p in q]
        if max(g) - min(g) > 2.2 or min(g) < c["low"] + 1.5:
            return False
        bd.polygon(px(q), fill=255); sd.polygon(px(corners(x, z, w, l, a)), fill=255)
        near = math.hypot(x, z)
        two = tall if tall is not None else r.random() < (spec.get("two", (0.55, 0.12))[0] if near < 130 else spec.get("two", (0.55, 0.12))[1])
        houses.append((x, z, w, l, a, min(g), r.uniform(*spec.get("eaves", (4.9, 5.5))) if two else r.uniform(2.5, 3.1), two))
        return True

    # ---- where houses stand today, houses stood then: split into narrow ones with their gables to the street
    for gid, fs in B:
        g = [p for kd, p in fs if kd == "G"]
        if not g or gid in kept:
            continue
        big = max(g, key=len)
        x, z = np.mean([q[0] for q in big]), np.mean([q[2] for q in big])
        if not in_oval(x, z, 0.93):
            continue
        ctr, hu, hv, d = best_box([(q[0], q[2]) for q in big])
        if hu * hv * 4 < 45:
            continue
        n = max(1, int(round(hu * 2 / 8.2))); w = hu * 2 / n
        deep = min(hv * 2 - 0.4, r.uniform(9.0, 12.5))
        ang = math.atan2(-d[1], d[0])
        for i in range(n):
            q = ctr + d * ((i + 0.5) * w - hu)
            if deep > 4.5 and r.random() < 0.93:
                house(float(q[0]), float(q[1]), min(w - 0.9, 8.6), deep, ang)
    first = len(houses)
    # ---- and along every lane where there's room
    for p, w in lanes:
        for sgn in (1, -1):
            walked = r.uniform(3, 8)
            for (x1, z1), (x2, z2) in zip(p, p[1:]):
                d = math.hypot(x2 - x1, z2 - z1)
                if d < 1: continue
                dx, dz = (x2 - x1) / d, (z2 - z1) / d
                while walked < d:
                    wide, deep = r.uniform(5.6, 7.6), r.uniform(8.0, 12.0)
                    x, z = x1 + dx * walked, z1 + dz * walked
                    off = w / 2 + 1.6 + deep / 2
                    town_ = in_oval(x, z, 0.94)
                    x, z = x - dz * off * sgn, z + dx * off * sgn
                    if town_ and in_oval(x, z, 0.93) or (not in_oval(x, z, 1.05) and r.random() < (0.30 if math.hypot(x, z) < 750 else 0.10)):
                        house(x, z, wide, deep, math.atan2(-dz * sgn, dx * sgn))
                    walked += wide + r.uniform(0.8, 2.6) if town_ else r.uniform(14, 40)
                walked -= d
    for _ in range(2600):                                             # yards behind: small barns and sheds
        t, k = r.uniform(0, math.tau), math.sqrt(r.random()) * 0.90
        x, z = OVAL[0] + math.cos(t) * OVAL[2] * k, OVAL[1] + math.sin(t) * OVAL[3] * k
        if r.random() < 0.33: house(x, z, r.uniform(4.0, 5.5), r.uniform(5.0, 8.0), r.uniform(0, math.pi), False)
    # ---- the palisades
    pale, gates = [], []
    built = np.asarray(solid).copy()
    def ring(pts, openings, h, name):
        """openings: (x, z, half width). Pieces about 3 m long, left out at gates, water and buildings"""
        for a, b in zip(pts, pts[1:] + pts[:1]):
            d = math.dist(a, b); m = max(1, int(round(d / 3.0)))
            for i in range(m):
                q0 = (a[0] + (b[0] - a[0]) * i / m, a[1] + (b[1] - a[1]) * i / m); q1 = (a[0] + (b[0] - a[0]) * (i + 1) / m, a[1] + (b[1] - a[1]) * (i + 1) / m)
                mx, mz = (q0[0] + q1[0]) / 2, (q0[1] + q1[1]) / 2
                if any(math.hypot(mx - ox, mz - oz) < ow for ox, oz, ow in openings): continue
                if built[int(mz + HALF) - 1:int(mz + HALF) + 2, int(mx + HALF) - 1:int(mx + HALF) + 2].any(): continue
                pale.append([round(v, 2) for v in (*q0, *q1)] + [h])
                sd.line(px([q0, q1]), fill=255, width=2)
    open_ = []
    want = {"west": "west", "Nowa": "south", "way": "river", "east": "east"}
    done = set()
    for (x, z), a, nm in crossings:
        if nm in want and want[nm] not in done:
            done.add(want[nm]); gates.append([want[nm], round(x, 2), round(z, 2), round(a, 3)]); open_.append((x, z, 4.2))
    oval_pts = [(OVAL[0] + math.cos(t) * OVAL[2], OVAL[1] + math.sin(t) * OVAL[3]) for t in np.linspace(0, math.tau, 181)[:-1]]
    ring(oval_pts, open_, 3.6, "town")
    H = np.array(castle + [(34, -384), (93, -384), (93, -412)]); H = H[ConvexHull(H).vertices]; mid = H.mean(axis=0)
    hull = [tuple(q + (q - mid) / np.linalg.norm(q - mid) * 6.0) for q in H]
    # the castle's ring bends out to take in a yard behind its own gate
    gx, gz = 121.0, -419.0
    hull2 = []
    for a, b in zip(hull, hull[1:] + hull[:1]):
        d = math.dist(a, b)
        for i in range(max(1, int(d // 3))):
            t = i / max(1, int(d // 3)); hull2.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t))
    hull2 = [q for q in hull2 if not (q[0] > 92 and -440 < q[1] < -396)]
    j = max(range(len(hull2)), key=lambda i: math.dist(hull2[i], hull2[(i + 1) % len(hull2)]))
    a, b = hull2[j], hull2[(j + 1) % len(hull2)]
    yard = [(gx, -436.0), (gx, -402.0)]
    if math.dist(a, yard[0]) > math.dist(a, yard[1]): yard.reverse()
    hull2 = hull2[:j + 1] + yard + hull2[j + 1:]
    gates.append(["castle", gx, gz, round(math.pi / 2, 3)])
    ring(hull2, [(gx, gz, 2.9)], 4.2, "castle")
    # ---- woods: the real trees, and more of them where today there are streets
    trees = [t for t in c["trees"] if r.random() < (0.42 if not in_oval(t[0], t[1], 1.05) else 0.06)]
    solid_a = np.asarray(solid); wide_busy = ndimage.binary_dilation((solid_a > 0) | (tr > 60), iterations=5)
    lump = ndimage.gaussian_filter(np.random.default_rng(1241).random((200, 200)), 5); lump = (lump - lump.min()) / np.ptp(lump)
    for _ in range(7000):
        x, z = r.uniform(-HALF + 8, HALF - 8), r.uniform(-HALF + 8, HALF - 8)
        if in_oval(x, z, 1.12) or (-40 < x < 270 and -560 < z < -190) or lump[int((z + HALF) / 12.0) % 200, int((x + HALF) / 12.0) % 200] < 0.56:
            continue
        if wide_busy[int(z + HALF), int(x + HALF)] or at(x, z) < c["low"] + 1.2: continue
        trees.append([round(x, 1), round(z, 1), round(r.uniform(0.55, 1.15), 2), r.choice([0, 0, 1, 2])])
    trees = [t for t in trees if not (-20 < t[0] < 125 and -515 < t[1] < -375) and not (125 < t[0] < 235 and -440 < t[1] < -230) and not wide_busy[min(S - 1, int(t[1] + HALF)), min(S - 1, int(t[0] + HALF))]]
    # ---- the big churches of the 1800s and 1900s go; in Ostróg a small wooden one stands instead (one is written of in 1307, and burnt and built again in 1637)
    small = []
    for gid, fs in B:
        if gid in kept and gid[9:13] in LATER:
            pts = [(v[0], v[2]) for kd, p in fs if kd == "G" for v in p]
            for kd, p in fs:
                if kd == "G": sd.polygon(px([(v[0], v[2]) for v in p]), fill=0)
            if gid[9:13] == "F2CE":
                ctr, hu, hv, d = best_box(pts)
                a = math.atan2(d[0], d[1])
                for along, w, l, eave, steep in ((0.0, 8.4, 15.0, 4.8, 1.45), (-9.6, 4.6, 4.4, 10.5, 2.3), (10.2, 5.6, 5.6, 4.0, 1.5)):          # the nave, the tower, the choir
                    q = ctr + d * along
                    small.append((float(q[0]), float(q[1]), w, l, a, at(float(q[0]), float(q[1])), eave, steep))
                    sd.polygon(px(corners(float(q[0]), float(q[1]), w, l, a)), fill=255)
    # ---- meshes
    out = collections.defaultdict(lambda: {"wall": [], "roof": []})
    for x, z, w, l, a, y, eave, steep in small:
        cottage(out[(int((x + HALF) // CHUNK), int((z + HALF) // CHUNK))], random.Random(1307), x, z, w, l, a, y, eave, False, {"daub": 0.0, "thatch": 0.0, "rise": (steep, steep)})
    for gid, ck, kd, lo, hi in c["slices"]:
        if gid[9:13] in LATER:
            continue
        rows = chunks[ck][kd][lo:hi]
        if kd == "roof":                                               # no sheet metal in 1241
            rows = [v[:10] + ((*SHINGLE[int(abs(v[0]) + abs(v[2])) // 9 % 3], 0.12) if v[13] in (0.12, 0.25, 0.5) or v[13] == 0.0 else v[10:]) for v in rows]
            rows = [tuple(v) for v in rows]
        out[ck][kd] += rows

    for x, z, w, l, a, y, eave, two in houses:
        cottage(out[(int((x + HALF) // CHUNK), int((z + HALF) // CHUNK))], r, x, z, w, l, a, y, eave, two, spec["look"](r, two) if "look" in spec else None)
    # ---- the file
    near = np.asarray(Image.fromarray((np.clip(1.4 - ndimage.distance_transform_edt(np.asarray(solid) == 0) / 7.0, 0, 1) * 255).astype(np.uint8)))
    noise = ndimage.gaussian_filter(np.random.default_rng(7).random((S, S)).astype(np.float32), 3); noise = (noise - noise.mean()) / noise.std()
    soft = ndimage.gaussian_filter(tr.astype(np.float32), 1.6)
    pic = np.dstack([np.clip(soft + noise * 14 * (soft > 6), 0, 255), np.minimum(near, 255), np.asarray(Image.fromarray(c["field"]).resize((S, S), Image.BILINEAR))]).astype(np.uint8)
    if "wood" in spec:                                                 # (the summer ground reads the woods from the fourth channel)
        pic = np.dstack([pic, np.asarray(Image.fromarray(spec["wood"]).resize((S, S), Image.BILINEAR))]).astype(np.uint8)
    blob, toc = io.BytesIO(), {}
    def store(name, data):
        while blob.tell() % 16: blob.write(b"\0")
        toc[name] = [blob.tell(), len(data)]; blob.write(data)
    f = io.BytesIO(); Image.fromarray(pic).save(f, "PNG"); store("pic0", f.getvalue())
    f = io.BytesIO(); solid.save(f, "PNG"); store("solid", f.getvalue())
    count = 0
    for (i, j), cc in sorted(out.items()):
        for kd in ("wall", "roof"):
            if cc[kd]:
                arr = np.array(cc[kd], dtype="<f4"); count += len(arr) // 3
                store("%s_%d_%d" % (kd, i, j), np.concatenate([arr[:, 0:3].ravel(), arr[:, 3:6].ravel(), arr[:, 6:8].ravel(), arr[:, 8:10].ravel(), arr[:, 10:14].ravel()]).tobytes())
    head = {"toc": toc, "pale": pale, "gates": gates, "trees": trees, "way": WAY, **({"decks": [0]} if spec else {}), "houses": [[round(v, 2) for v in h[:7]] for h in houses]}
    h = json.dumps(head, ensure_ascii=False, separators=(",", ":")).encode(); h += b" " * (-(len(h) + 8) % 16)
    p = os.path.join(c["ROOT"], "data", spec.get("name", "1241") + ".bin")
    with open(p, "wb") as f: f.write(b"RAC1" + struct.pack("<I", len(h)) + h + blob.getvalue())
    print(spec.get("name", "1241") + ": %d houses (%d where houses stand today), %d pieces of palisade, gates %s, %d trees, %d triangles, %.1f MB" % (len(houses), first, len(pale), [g[:3] for g in gates], len(trees), count, os.path.getsize(p) / 1e6))
