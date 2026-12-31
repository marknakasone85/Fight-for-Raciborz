"""What has changed in the town since its buildings were measured in 2017: data/<area>_2026.bin, laid over the map from 2026 on (town.gd `fresh`). The old map files stay as they are.
   New houses: outlines from the topographic data (layer BUBD, September 2026) that no measured building covers. How high they are is a guess from the number of storeys and what they're for.
   Gone: measured buildings whose ground is empty in the topographic data. Their triangles are left out while the town loads ("skip").
   python3 -I tools/new_houses.py [--area=east]      (about a minute; needs material/ and data/<area>.bin)"""
import io, json, math, os, random, re, struct, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import build_map as bm
import numpy as np
from concurrent.futures import ProcessPoolExecutor
from PIL import Image, ImageDraw
from scipy import ndimage
import zipfile

N = 4096
K = N / (2 * bm.HALF)
# not these: made by hand in the game (the station of 2024, the sandstone building by St James's), or built over by something made by hand
HAND = [(470.0, 140.0, 95.0), (27.0, -70.0, 26.0), (48.0, -445.0, 85.0), (-196.0, 748.0, 60.0), (-385.0, 1075.0, 110.0)] if bm.TOWN else [(500.0, -1800.0, 340.0)]
hand = lambda x, z: any(math.hypot(x - a, z - b) < r for a, b, r in HAND)
px = lambda p: [((x + bm.HALF) * K, (z + bm.HALF) * K) for x, z in p]


def book(name):
    raw = open(os.path.join(bm.ROOT, "data", name + ".bin"), "rb").read()
    ln = struct.unpack("<I", raw[4:8])[0]
    return raw, 8 + ln, json.loads(raw[8:8 + ln])


def cover(polys):
    im = Image.new("L", (N, N), 0)
    d = ImageDraw.Draw(im)
    for p in polys:
        if len(p) >= 3:
            d.polygon(px(p), fill=1)
    return np.asarray(im) > 0


def share(p, mask):
    """How much of this outline lies on the mask, and its area in square metres"""
    q = px(p)
    x0, z0 = int(max(0, min(a for a, _ in q))), int(max(0, min(b for _, b in q)))
    x1, z1 = int(min(N - 1, max(a for a, _ in q))) + 1, int(min(N - 1, max(b for _, b in q))) + 1
    if x1 - x0 < 2 or z1 - z0 < 2:
        return 1.0, 0.0
    im = Image.new("L", (x1 - x0, z1 - z0), 0)
    ImageDraw.Draw(im).polygon([(a - x0, b - z0) for a, b in q], fill=1)
    m = np.asarray(im) > 0
    return float((mask[z0:z1, x0:x1] & m).sum()) / max(1, m.sum()), m.sum() / K / K


def box(p):
    """The smallest rectangle round an outline: middle, along, half the length, half the width, how much of it is filled"""
    P = np.array(p)
    best = None
    for i in range(len(P)):
        e = P[(i + 1) % len(P)] - P[i]
        if np.linalg.norm(e) < 0.5:
            continue
        u = e / np.linalg.norm(e); v = np.array([-u[1], u[0]])
        a, b = P @ u, P @ v
        s = (a.max() - a.min()) * (b.max() - b.min())
        if best is None or s < best[0]:
            best = (s, u, v, a.min(), a.max(), b.min(), b.max())
    s, u, v, a0, a1, b0, b1 = best
    c = u * (a0 + a1) / 2 + v * (b0 + b1) / 2
    A = abs(sum(P[i][0] * P[(i + 1) % len(P)][1] - P[(i + 1) % len(P)][0] * P[i][1] for i in range(len(P)))) / 2
    if a1 - a0 < b1 - b0:
        u, v, a0, a1, b0, b1 = v, u, b0, b1, a0, a1
    return c, u, v, (a1 - a0) / 2, (b1 - b0) / 2, A / max(s, 1e-6)


def main():
    raw, start, head = book(bm.AREA)
    n, cell = int(head["n"]), head["cell"]
    t = head["toc"]["ground"]
    G = np.frombuffer(raw, "<f4", n * n, start + t[0]).reshape(n, n)
    at = lambda x, z: float(ndimage.map_coordinates(G, [[(z + bm.HALF) / cell], [(x + bm.HALF) / cell]], order=1, mode="nearest")[0])
    lod, topo = bm.find("2411_M-34"), bm.find("OT_BUBD_A")
    want = [q for q in zipfile.ZipFile(lod).namelist() if re.search(bm.SHEETS[bm.AREA], q)]
    with ProcessPoolExecutor(4) as ex:
        B = [b for r in ex.map(bm.read_buildings, [(lod, q) for q in want]) for b in r]
    T = bm.Topo(topo).layer("BUBD_A")
    was = [(g, [[(q[0], q[2]) for q in p] for k, p in fs if k == "G"]) for g, fs in B]
    names = {g for g, _ in was}
    old = cover([p for _, ps in was for p in ps])
    now = cover([p for _, p, _ in T])
    inside = lambda p: all(abs(x) < bm.HALF - 3 and abs(z) < bm.HALF - 3 for x, z in p)

    # --- new ones
    chunks, new, kinds = {}, [], {}
    r = random.Random(2026)

    def tri(kd, i, j, pts, nv, uv, uv2, col, kind):
        P = [np.array(q, float) for q in pts]
        if np.cross(P[1] - P[0], P[2] - P[0]) @ nv > 0:          # (the side that's seen)
            P[1], P[2] = P[2], P[1]; uv = [uv[0], uv[2], uv[1]]
        for q, c in zip(P, uv):
            chunks.setdefault((i, j), {"wall": [], "roof": []})[kd].append((*q, *nv, *c, *uv2, *col, kind))

    for a, p, holes in T:
        p = [q for i, q in enumerate(p) if i == 0 or math.dist(q, p[i - 1]) > 0.05]
        if len(p) > 3 and math.dist(p[0], p[-1]) < 0.05:
            p.pop()
        if len(p) < 3 or not inside(p) or a.get("lokalnyId", "") in names:
            continue
        x, z = sum(q[0] for q in p) / len(p), sum(q[1] for q in p) / len(p)
        f, area = share(p, old)
        if f > 0.25 or area < 24 or hand(x, z):
            continue
        storeys = max(1, int(a.get("liczbaKondygnacji", "1") or 1))
        use = (a.get("przewazajacaFunkcjaBudynku", "") + " " + a.get("funkcjaSzczegolowaBudynku", "")).lower()
        st = bm.style_of(a, [("R", [(0, 0, 0)])], storeys, area, x, z)
        if st in ("church", "castle", "prison"):
            st = "tenement"
        hall = re.search("lodowisk|sport|widowisk|basen", use)
        shop = re.search("handlow|market|usługow", use)
        if hall:
            st, h = "works", 8.5
        elif st == "works":
            h = max(3.1 * storeys + 0.6, 4.2 + min(4.0, area / 700.0)) if area > 120 else 3.4
        elif shop and storeys == 1:
            st, h = ("works", 5.4) if area > 500 else ("tenement", 3.9)
        elif st == "shed":
            h = 2.7 if area < 80 else 3.4
        elif st == "house":
            h = 2.95 * storeys + 0.35
        elif st == "block":
            h = 2.8 * storeys + 1.0
        else:
            h = 3.35 * storeys + 0.6
        if sum(p[i][0] * p[(i + 1) % len(p)][1] - p[(i + 1) % len(p)][0] * p[i][1] for i in range(len(p))) < 0:
            p = p[::-1]                                          # (the outside is on the right hand: x east, z south)
        hs = [at(*q) for q in p]
        base, up = min(hs), max(hs)
        top = up + h
        col = r.choice(bm.BLOCK if st == "block" else bm.PLASTER)
        if st == "works":
            col = r.choice([(0.72, 0.73, 0.73), (0.62, 0.66, 0.69), (0.78, 0.77, 0.73), (0.55, 0.60, 0.64)])
        if st == "shed":
            col = r.choice([(0.70, 0.67, 0.60), (0.62, 0.60, 0.56), (0.76, 0.72, 0.64)])
        i, j = int((x + bm.HALF) // bm.CHUNK), int((z + bm.HALF) // bm.CHUNK)
        kind = bm.STYLES[st] / 16.0
        c, u, v, ha, hb, fill = box(p)
        gable = st in ("house", "tenement", "shed") and fill > 0.86 and area < 330 and hb > 1.6 and not (shop and storeys == 1)
        rise = min(4.6, hb * (0.42 if st == "shed" else 0.80)) if gable else 0.0
        flat = st in ("block", "works") or not gable
        lip = 0.45 if flat else 0.0                              # (a parapet)
        if gable:                                                # the walls follow the rectangle, so that the roof sits on them
            p = [tuple(c + u * s * ha + v * w * hb) for s, w in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        for k in range(len(p)):
            q0, q1 = np.array(p[k]), np.array(p[(k + 1) % len(p)])
            d = q1 - q0; ln = np.linalg.norm(d)
            if ln < 0.05:
                continue
            nv = np.array([d[1], 0.0, -d[0]]) / ln
            A, C = (q0[0], base - 1.6, q0[1]), (q1[0], base - 1.6, q1[1])
            D, E = (q1[0], top + lip, q1[1]), (q0[0], top + lip, q0[1])
            uv2 = (ln, top + lip - base)
            U = lambda s, y: (s, y - base)
            tri("wall", i, j, (A, C, D), nv, (U(0, A[1]), U(ln, C[1]), U(ln, D[1])), uv2, col, kind)
            tri("wall", i, j, (A, D, E), nv, (U(0, A[1]), U(ln, D[1]), U(0, E[1])), uv2, col, kind)
            if gable and abs(d @ v) > abs(d @ u):                # the gable's triangle
                m = (q0 + q1) / 2
                tri("wall", i, j, (E, D, (m[0], top + rise, m[1])), nv, (U(0, top), U(ln, top), U(ln / 2, top + rise)), uv2, col, kind)
        tile = r.choice(bm.TILE)
        if gable:
            for s in (-1, 1):
                nv = np.array([v[0] * s * rise, hb, v[1] * s * rise]); nv /= np.linalg.norm(nv)
                o = 0.35
                e = [c + u * w * (ha + o) + v * s * (hb + o) for w in (-1, 1)]
                g = [c + u * w * (ha + o) for w in (1, -1)]
                y0 = top - rise * o / hb
                Q = [(e[0][0], y0, e[0][1]), (e[1][0], y0, e[1][1]), (g[0][0], top + rise, g[0][1]), (g[1][0], top + rise, g[1][1])]
                slope = math.hypot(hb + o, rise)
                R = [(0, 0), (2 * (ha + o), 0), (2 * (ha + o), slope), (0, slope)]
                for a3 in ((0, 1, 2), (0, 2, 3)):
                    tri("roof", i, j, [Q[w] for w in a3], nv, [R[w] for w in a3], (0, 0), tile, 0.0)
                    tri("roof", i, j, [tuple(np.array(Q[w]) - (0, 0.10, 0)) for w in a3], -nv, [R[w] for w in a3], (0, 0), (0.5, 0.45, 0.4), 0.75)
        else:
            up_ = np.array([0.0, 1.0, 0.0])
            P = np.array([(q[0], top, q[1]) for q in p])
            grey = (0.42, 0.44, 0.45) if st == "works" else (0.36, 0.36, 0.36)
            P = P[::-1]                                          # (the other way round, as triangulate() wants it)
            for t3 in bm.triangulate(P, up_) or []:
                tri("roof", i, j, [tuple(P[w]) for w in t3], up_, [(P[w][0], P[w][2]) for w in t3], (0, 0), grey, 0.5)
        new.append({"p": [[round(q[0], 2), round(q[1], 2)] for q in p], "h": round(top - base, 1), "s": st})
        kinds[st] = kinds.get(st, 0) + 1

    # --- gone ones
    gone = []
    for (g, ps), (_, fs) in zip(was, B):
        ps = [p for p in ps if len(p) >= 3]
        if not ps or not all(inside(p) for p in ps):
            continue
        big = max(ps, key=len)
        x, z = sum(q[0] for q in big) / len(big), sum(q[1] for q in big) / len(big)
        s = [share(p, now) for p in ps]
        area = sum(b for _, b in s)
        if area > 24 and sum(a * b for a, b in s) / area < 0.15 and not hand(x, z) and not (bm.hand_area(x, z) and g[9:13] in bm.BYHAND):
            gone.append(big)
    G2 = cover(gone)
    G2 = ndimage.binary_dilation(G2, iterations=max(1, int(0.9 * K))) & ~cover([p for (g, ps) in was for p in ps if p not in gone])          # (with its eaves, but not the neighbour's wall)
    skip = {}
    for key, (o, ln) in head["toc"].items():
        if key[:5] not in ("wall_", "roof_"):
            continue
        c = ln // 56
        V = np.frombuffer(raw, "<f4", c * 3, start + o).reshape(-1, 3, 3)
        m = V.mean(1)
        a, b = np.clip(((m[:, 0] + bm.HALF) * K).astype(int), 0, N - 1), np.clip(((m[:, 2] + bm.HALF) * K).astype(int), 0, N - 1)
        hit = np.flatnonzero(G2[b, a] & (np.abs(m[:, 0]) < bm.HALF) & (np.abs(m[:, 2]) < bm.HALF))
        out = []
        for h in hit:
            if out and out[-1][1] == int(h) * 3:
                out[-1][1] = int(h) * 3 + 3
            else:
                out.append([int(h) * 3, int(h) * 3 + 3])
        if out:
            skip[key] = out

    # --- what lies on the ground between the houses: playgrounds, pitches, graves, petrol stations, monuments (scripts/yards.gd)
    Q = bm.Topo(topo)
    yards, marks, wires = [], [], []
    WHAT = {"plac gier i zabaw": "play", "plac sportowy": "pitch", "kort tenisowy": "tennis", "basen": "pool", "stadion": "stadium", "cmentarz wyznaniowy": "graves", "cmentarz komunalny": "graves", "stacja paliw": "fuel",
            "tężnia": "salt", "szklarnia niebędąca budynkiem": "glass", "wiata lub altana": "roof", "bieżnia": "track"}
    for layer in ("BUSP_A", "BUSP_L", "KUSC_A", "KUKO_A", "BUIB_A", "OIOR_A"):
        for a, p, _ in Q.layer(layer):
            k = WHAT.get(a.get("rodzaj", ""))
            p = [q for i, q in enumerate(p) if i == 0 or math.dist(q, p[i - 1]) > 0.05]
            line = layer == "BUSP_L"
            if not line and len(p) > 3 and math.dist(p[0], p[-1]) < 0.05:
                p.pop()
            if not k or not inside(p) or len(p) < (2 if line else 3):
                continue
            c, u, v, ha, hb, fill = box(p) if len(p) > 2 else ((np.array(p[0]) + np.array(p[-1])) / 2, (np.array(p[-1]) - np.array(p[0])) / max(math.dist(p[0], p[-1]), 0.1), np.zeros(2), math.dist(p[0], p[-1]) / 2, 0.0, 1.0)
            if k == "roof" and share(p, now)[0] > 0.3:
                continue
            yards.append({"k": k, "p": [[round(q[0], 2), round(q[1], 2)] for q in p], "b": [round(float(q), 3) for q in (c[0], c[1], u[0], u[1], ha, hb)]})
    for a, p, _ in Q.layer("BUIT_P"):
        if a.get("rodzaj") == "zespół dystrybutorów paliwa" and inside(p):
            marks.append(["pumps", "", round(p[0][0], 2), round(p[0][1], 2)])
    for a, p, _ in Q.layer("OIOR_P"):
        if a.get("rodzaj") in ("pomnik", "figura, kapliczka lub krzyż") and inside(p):
            marks.append(["monument" if a["rodzaj"] == "pomnik" else "cross", a.get("nazwa", ""), round(p[0][0], 2), round(p[0][1], 2)])
    for a, p, _ in Q.layer("BUWT_P"):
        if inside(p) and a.get("rodzaj") in ("słup energetyczny", "maszt lub wieża telekomunikacyjna"):
            marks.append(["pylon" if a["rodzaj"][0] == "s" else "mast", "", round(p[0][0], 2), round(p[0][1], 2)])
    for a, p, _ in Q.layer("SULN_L"):
        wires.append([[round(q[0], 1), round(q[1], 1)] for q in p])
    print("yards:", {k: sum(1 for y in yards if y["k"] == k) for k in sorted({y["k"] for y in yards})}, "marks:", {k: sum(1 for m in marks if m[0] == k) for k in sorted({m[0] for m in marks})}, len(wires), "power lines")

    blob, toc = io.BytesIO(), {}
    def put(name, data):
        while blob.tell() % 16:
            blob.write(b"\0")
        toc[name] = [blob.tell(), len(data)]; blob.write(data)
    count = 0
    for (i, j), c in sorted(chunks.items()):
        for kd in ("wall", "roof"):
            if c[kd]:
                arr = np.array(c[kd], dtype="<f4"); count += len(arr) // 3
                put("%s_%d_%d" % (kd, i, j), np.concatenate([arr[:, a:b].ravel() for a, b in ((0, 3), (3, 6), (6, 8), (8, 10), (10, 14))]).tobytes())
    h = json.dumps({"toc": toc, "new": new, "gone": [[[round(x, 1), round(z, 1)] for x, z in p] for p in gone], "skip": skip, "yards": yards, "marks": marks, "wires": wires}, separators=(",", ":")).encode()
    h += b" " * (-(len(h) + 8) % 16)
    path = os.path.join(bm.ROOT, "data", bm.AREA + "_2026.bin")
    with open(path, "wb") as f:
        f.write(b"RAC1" + struct.pack("<I", len(h)) + h + blob.getvalue())
    print("%s: %d new houses %s, %d triangles; %d gone, %d triangles left out; %.2f MB" % (bm.AREA, len(new), kinds, count, len(gone), sum(b - a for q in skip.values() for a, b in q) // 3, os.path.getsize(path) / 1e6))


if __name__ == "__main__":
    main()
