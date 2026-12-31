"""Real hands for scripts/hands.gd -> data/hands.bin. The shape is MakeHuman's free human (CC0; art/heads/LICENSE.md), dumped from Cryptid Forest's people by tools/hands_dump.gd into material/hands/;
   its fingers have no bones, so they're worked out here: where every finger lies, where it bends, and how much of the skin goes along. Then the hand closes round a handle: each finger bends joint by joint until it touches.
     godot --headless --path . --script tools/hands_dump.gd -- <cryptid-forest>/art/people $PWD/material/hands hank
     python3 tools/hands.py [--look=<folder>]          (needs numpy, scipy, Pillow; --look draws every pose)"""
import heapq, json, os, struct, sys
import numpy as np
from concurrent.futures import ProcessPoolExecutor
from PIL import Image
from scipy.optimize import minimize
from scipy.sparse import csr_matrix
from scipy.spatial import cKDTree
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "material", "hands")
LOOK = next((a.split("=", 1)[1] for a in sys.argv if a.startswith("--look=")), "")
unit = lambda a: a / (np.linalg.norm(a) + 1e-12)
F, N, T = np.array([0, -1.0, 0]), np.array([-1.0, 0, 0]), np.array([0, 0, -1.0])          # the right hand as it hangs: where the fingers point, where the palm looks, where the thumb is


def load(who="hank"):
    d = json.load(open(os.path.join(SRC, "hand_%s.json" % who)))
    v, u = np.array(d["v"]).reshape(-1, 3), np.array(d["u"]).reshape(-1, 2)
    b, w = np.array(d["b"]).reshape(-1, 4), np.array(d["w"]).reshape(-1, 4)
    tri = np.array(d["i"]).reshape(-1, 3)
    main = b[np.arange(len(b)), w.argmax(1)]
    tri = tri[np.isin(main, [8, 9])[tri].all(1)]              # (the right hand and the end of its forearm)
    pic = np.asarray(Image.open(os.path.join(SRC, "skin.png")).convert("RGB")) / 255.0
    h, wd = pic.shape[:2]
    # one corner for every place, and the colour kept per triangle corner (the picture has seams)
    key = np.round(v, 5); ix = np.unique(tri)
    _, first, inv = np.unique(key[ix], axis=0, return_index=True, return_inverse=True)
    to = -np.ones(len(v), int); to[ix] = inv.ravel()
    return v[ix][first], to[tri], u[tri], pic


def neighbours(n, tri):
    e = np.concatenate([tri[:, [0, 1]], tri[:, [1, 2]], tri[:, [2, 0]]]); e = np.unique(np.sort(e, 1), axis=0)
    out = [[] for _ in range(n)]
    for a, b in e:
        out[a].append(b); out[b].append(a)
    return out, e


def walk(v, nb, start):
    """How far it is over the skin from these corners"""
    d = np.full(len(v), np.inf); q = []
    for s in start:
        d[s] = 0; q.append((0.0, s))
    heapq.heapify(q)
    while q:
        x, i = heapq.heappop(q)
        if x > d[i]: continue
        for j in nb[i]:
            y = x + np.linalg.norm(v[i] - v[j])
            if y < d[j]:
                d[j] = y; heapq.heappush(q, (y, j))
    return d


# how far from the tip a finger bends, and where the web begins (cm, on a hand of 18.6 cm)
REAL = {"thumb": (3.0, 6.2, 10.0, 5.6), "index": (2.5, 4.9, 9.4, 6.9), "middle": (2.7, 5.4, 10.2, 7.6), "ring": (2.6, 5.1, 9.6, 7.0), "little": (2.1, 3.9, 7.7, 5.3)}


def smooth(x): return np.clip(x, 0, 1) ** 2 * (3 - 2 * np.clip(x, 0, 1))


def bones(v, tri):
    nb, e = neighbours(len(v), tri)
    top = np.flatnonzero(v[:, 1] > v[:, 1].max() - 0.012)
    far = walk(v, nb, top)
    tips = [i for i in range(len(v)) if far[i] > 0.10 and all(far[i] >= far[j] for j in nb[i])]
    tips.sort(key=lambda i: -far[i])
    pick = []
    for i in tips:                                            # (one to a finger)
        if all(np.linalg.norm(v[i] - v[j]) > 0.016 for j in pick):
            pick.append(i)
    pick = pick[:5]
    pick.sort(key=lambda i: v[i, 2])                          # thumb first, the little finger last
    names = ["thumb", "index", "middle", "ring", "little"]
    out = {}
    size = (0.975 - v[:, 1].min()) / 0.186                    # (0.975: the crease of the wrist)
    print("  the hand is %.1f cm long" % (size * 18.6))
    for name, t in zip(names, pick):
        d = walk(v, nb, [t])
        cs, rs = [], []
        s = 0.004
        while s < 0.13:                                       # rings of skin, further and further from the tip: their middles are the finger's
            m = np.abs(d - s) < 0.0035
            c = v[m].mean(0); r = np.linalg.norm(v[m] - c, axis=1).mean()
            if cs and s > 0.03 and r > 1.42 * np.median(rs[2:]): break
            cs.append(c); rs.append(r); s += 0.003
        cs, rs = np.array(cs), np.array(rs)
        web = REAL[name][3] * 0.01 * size
        cs, rs = cs[:max(6, int(web / 0.003))], rs[:max(6, int(web / 0.003))]
        k = max(3, int(len(cs) * 0.55))
        way = unit(cs[len(cs) - 1] - cs[len(cs) - k])         # its direction near the palm, to carry on into it
        line = np.vstack([v[t] * 0.75 + cs[0] * 0.25, cs, cs[-1] + way * np.arange(1, 20)[:, None] * 0.003])
        L = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(line, axis=0), axis=1))])
        at = lambda x, L=L, line=line: np.array([np.interp(x, L, line[:, i]) for i in range(3)])
        cuts = [0.0] + [q * 0.01 * size for q in REAL[name][:3]]
        out[name] = {"tip": t, "d": d, "web": web, "r": rs, "J": [at(x) for x in cuts], "cuts": cuts}
        print("  %-7s web %.1f cm, thick %.1f mm, joints at %s cm" % (name, web * 100, np.median(rs[2:]) * 1000, [round(c * 100, 1) for c in cuts]))
    # the thumb's root sits deep in the palm by the wrist
    th = out["thumb"]
    th["J"][3] = th["J"][2] + unit(th["J"][2] - th["J"][1] + 0.35 * (-F) * np.linalg.norm(th["J"][2] - th["J"][1])) * 0.043
    return out, nb


def weights(v, B, nb):
    """For every corner: how much it goes with each of the 15 finger bones (the rest is the palm)"""
    W = np.zeros((len(v), 15))
    names = list(B)
    own = np.argmin(np.array([B[n]["d"] / B[n]["web"] for n in names]), 0)
    for k, n in enumerate(names):
        J = B[n]["J"]; web = B[n]["web"]
        mine = (own == k) & (B[n]["d"] < web * 1.02)
        # along the finger, measured on its own middle line: 0 at the tip
        seg = [np.linalg.norm(J[i + 1] - J[i]) for i in range(3)]; cum = [0, seg[0], seg[0] + seg[1], sum(seg)]
        best = np.full(len(v), np.inf); s = np.zeros(len(v))
        for i in range(3):
            a, b = J[i], J[i + 1]; t = ((v - a) @ (b - a)) / seg[i] ** 2
            tc = np.clip(t, -9 if i == 0 else 0, 9 if i == 2 else 1); d = np.linalg.norm(v - (a + tc[:, None] * (b - a)), axis=1)
            m = d < best; best[m] = d[m]; s[m] = (cum[i] + tc * seg[i])[m]
        soft = [0.0065, 0.0075, 0.013] if n != "thumb" else [0.0080, 0.011, 0.017]
        past = [smooth((cum[i + 1] - s) / (2 * soft[i]) + 0.5) for i in range(3)]          # 1 on the tip's side of the joint
        if n == "thumb":
            near = np.where(mine, 1.0, np.exp(-(best / 0.021) ** 2.0 * 1.0))
        else:
            near = np.where(mine, 1.0, np.exp(-(best / 0.0125) ** 2))
        W[:, k * 3 + 0] = near * past[0]
        W[:, k * 3 + 1] = near * (past[1] - past[1] * past[0])
        W[:, k * 3 + 2] = near * (past[2] - past[2] * past[1])
    for k in range(5):                                       # a finger's own skin doesn't listen to its neighbours
        mine = (own == k) & (B[names[k]]["d"] < B[names[k]]["web"] * 0.93)
        for j in range(5):
            if j != k: W[mine, j * 3:j * 3 + 3] = 0
    s = W.sum(1); W[s > 1] /= s[s > 1][:, None]
    r = np.concatenate([[i] * len(q) for i, q in enumerate(nb)]); c = np.concatenate(nb); A = csr_matrix((np.ones(len(r)), (r, c)), (len(v), len(v))); A = csr_matrix(A.multiply(1 / np.maximum(1, A.sum(1))))
    for _ in range(4): W = 0.5 * W + 0.5 * (A @ W)
    return W


def turn(axis, a):
    axis = unit(axis); K = np.array([[0, -axis[2], axis[1]], [axis[2], 0, -axis[0]], [-axis[1], axis[0], 0]])
    return np.eye(3) + np.sin(a) * K + (1 - np.cos(a)) * (K @ K)


def chain(B, n, bend):
    """Where the finger's joints go, and what each of its bones does (R, t): bend = angles from the root out; the thumb's root has three"""
    J = B[n]["J"]
    R, t = np.eye(3), np.zeros(3); out = []; P = [J[3]]
    for i in (2, 1, 0):                                       # root bone, middle, end
        d = unit(J[i] - J[i + 1])
        if n == "thumb":
            side = unit(np.cross(d, unit(0.75 * N + 0.65 * (-T))))          # (a thumb bends across the palm)
            r = turn(side, bend[2 + (2 - i)]) if i < 2 else turn(unit(d), bend[2]) @ turn(T, bend[1]) @ turn(N, bend[0])
        else:
            r = turn(np.cross(d, N - d * (N @ d)), bend[2 - i])
            if i == 2:                                        # (and the fingers close up to the middle one)
                m = unit(B["middle"]["J"][2] - B["middle"]["J"][3]); a, b = d - N * (d @ N), m - N * (m @ N)
                r = r @ turn(N, 0.80 * np.arcsin(np.clip(np.cross(unit(a), unit(b)) @ N, -1, 1)))
        p = R @ J[i + 1] + t
        R = R @ r; t = p - R @ J[i + 1]
        out.insert(0, (R.copy(), t.copy())); P.append(R @ J[i] + t)
    return out, P                                             # bones tip first; joints root first


def gap(a, b, o, ax, n=9):
    """The least distance of a piece of finger from the handle's middle line"""
    p = a + (b - a) * np.linspace(0, 1, n)[:, None] - o
    return np.linalg.norm(p - (p @ ax)[:, None] * ax, axis=1).min()


def grip(B, thick, kind="fist"):
    ax = unit(T * np.cos(0.30) + F * np.sin(0.30)) if kind == "fist" else unit(T * np.cos(0.16) + F * np.sin(0.16))
    if thick > 0.023: ax = unit(T * np.cos(0.16) + F * np.sin(0.16))
    mcp = np.mean([B[n]["J"][3] for n in ("index", "middle", "ring", "little")], 0)
    o = mcp - F * (0.004 if thick < 0.023 else 0.010) + N * (0.0105 + thick)
    out, touch = {}, {}
    LIM = [np.radians(95), np.radians(112), np.radians(72)]
    for n in ("index", "middle", "ring", "little"):
        fr = np.median(B[n]["r"][2:]); bend = [0.0, 0.0, 0.0]
        if n == "index" and kind == "gun":                    # on the trigger
            bend = [np.radians(16), np.radians(38), np.radians(22)]
        else:
            for j in range(3):
                need = thick + fr * [1.00, 0.92, 0.80][j]
                for a in np.arange(0.0, LIM[j], 0.012):
                    bend[j] = a; _, P = chain(B, n, bend)
                    lo = [0.25, 0.42, 0.45][j]
                    if gap(P[j] + (P[j + 1] - P[j]) * lo, P[j + 1], o, ax) < need: break
        out[n], touch[n] = chain(B, n, bend)
    fr = np.median(B["thumb"]["r"][2:])
    f_ = unit(F - ax * (F @ ax)); up = ax
    P2 = touch["index"] if kind == "fist" else touch["middle"]
    def where(P):                                             # the thumb's joints round the handle
        q = np.array(P) - o; h = q @ up; r = q - h[:, None] * up
        return h, np.linalg.norm(r, axis=1), r
    segs = [(touch[n][i], touch[n][i + 1], np.median(B[n]["r"][2:])) for n in ("index", "middle") for i in range(3)]
    if kind == "fist" and thick < 0.023: goal = (touch["index"][2] + touch["index"][3]) / 2 + 0.012 * N * 0 + unit((touch["index"][2] + touch["index"][3]) / 2 - o - ((touch["index"][2] + touch["index"][3]) / 2 - o) @ ax * ax) * (fr * 1.75) + ax * 0.004
    elif kind == "gun": goal = o + ax * 0.037 + unit(N - ax * (N @ ax)) * (thick * 0.9 + fr) + f_ * 0.014          # (along the left side, pointing forward)
    else: goal = o + ax * 0.034 + unit(N * 0.55 - f_ * 0.05 + 0) * (thick + fr) + f_ * 0.030
    def cost(b):
        _, P = chain(B, "thumb", b)
        c = 900 * np.sum((P[3] - goal) ** 2) * 10
        for i in range(3):
            g = gap(P[i] + (P[i + 1] - P[i]) * (0.45 if i == 0 else 0.0), P[i + 1], o, ax) - (thick + fr * 0.95)
            c += 40000 * min(0, g) ** 2 * (0.3 if i == 0 else 1.0)
            if kind != "gun": c += 1500 * max(0, g - 0.012) ** 2 * (i > 0)
            for a, e, r in segs:
                x = P[i] + (P[i + 1] - P[i]) * np.linspace(0.3 if i == 0 else 0, 1, 7)[:, None]; y = a + (e - a) * np.linspace(0, 1, 7)[:, None]
                g = np.linalg.norm(x[:, None] - y[None], axis=2).min() - (r + fr) * 0.96
                c += 60000 * min(0, g) ** 2 * (0 if i == 0 else 1)
        return c + 0.010 * (b[0] ** 2 + b[1] ** 2) + 0.03 * b[2] ** 2 + 0.006 * (b[3] ** 2 + b[4] ** 2) + 3 * sum(max(0, abs(b[k]) - m) ** 2 for k, m in enumerate((0.9, 1.0, 0.7, 0.95, 1.15))) + 3 * (min(0, b[3] + 0.15) ** 2 + min(0, b[4] + 0.25) ** 2)
    best = min((minimize(cost, s, method="Nelder-Mead", options={"maxiter": 1100, "xatol": 1e-4, "fatol": 1e-9}) for s in ([0, 0, 0, 0.3, 0.3], [0.5, 0.3, 0, 0.5, 0.5], [-0.5, 0.3, 0.2, 0.5, 0.4], [0.4, 0.7, 0.3, 0.2, 0.2])), key=lambda r: r.fun)
    out["thumb"], touch["thumb"] = chain(B, "thumb", best.x)
    return out, o, ax, touch, best


OPEN = {"flat": ((5, 6, 4), (4, 6, 4), (5, 7, 5), (7, 8, 5)), "easy": ((20, 27, 15), (27, 33, 18), (33, 37, 20), (37, 38, 20)), "pinch": ((50, 44, 22), (44, 50, 26), (52, 54, 30), (56, 56, 30))}


def loose(B, kind):
    """A hand with nothing round it: flat against something, at ease, or two fingertips holding something small (that's where its middle is then)"""
    out, touch = {}, {}
    for n, b in zip(("index", "middle", "ring", "little"), OPEN[kind]):
        out[n], touch[n] = chain(B, n, list(np.radians(b)))
    mcp = np.mean([B[n]["J"][3] for n in ("index", "middle", "ring", "little")], 0)
    o = mcp + N * 0.017 - F * 0.012
    b = [0, 0, 0, 0.05, 0.05] if kind == "flat" else [0.10, 0.22, 0, 0.18, 0.18]
    class best: fun = 0.0
    if kind == "pinch":
        fr, ir = np.median(B["thumb"]["r"][2:]), np.median(B["index"]["r"][2:])
        a, e = touch["index"][2], touch["index"][3]; pad = unit(N * 0.2 - F * 0.9 - unit(e - a) * ((N * 0.2 - F * 0.9) @ unit(e - a)))
        o = e * 0.8 + a * 0.2 + pad * ir * 0.95
        goal = o + pad * fr * 0.80
        def cost(b):
            _, P = chain(B, "thumb", b); c = 9000 * np.sum((P[3] * 0.85 + P[2] * 0.15 - goal) ** 2)
            for n in ("index", "middle"):
                for i in range(3):
                    p, q = touch[n][i], touch[n][i + 1]
                    for k in (1, 2):
                        x = P[k] + (P[k + 1] - P[k]) * np.linspace(0, 1, 7)[:, None]; y = p + (q - p) * np.linspace(0, 1, 7)[:, None]
                        c += 30000 * min(0, np.linalg.norm(x[:, None] - y[None], axis=2).min() - (fr + ir) * 0.86) ** 2
            return c + 0.010 * (b[0] ** 2 + b[1] ** 2) + 0.03 * b[2] ** 2 + 0.006 * (b[3] ** 2 + b[4] ** 2) + 3 * sum(max(0, abs(b[k]) - m) ** 2 for k, m in enumerate((0.9, 1.0, 0.7, 0.95, 1.15))) + 3 * (min(0, b[3] + 0.15) ** 2 + min(0, b[4] + 0.15) ** 2)
        best = min((minimize(cost, s, method="Nelder-Mead", options={"maxiter": 1100, "xatol": 1e-4, "fatol": 1e-9}) for s in ([0, 0, 0, 0.3, 0.3], [0.5, 0.3, 0, 0.5, 0.5], [-0.5, 0.3, 0.2, 0.5, 0.4], [0.4, 0.7, 0.3, 0.2, 0.2])), key=lambda r: r.fun)
        b = best.x
    out["thumb"], touch["thumb"] = chain(B, "thumb", b)
    return out, o, T, touch, best


def bent(v, W, bones_):
    p = v * (1 - W.sum(1))[:, None]
    for k, n in enumerate(("thumb", "index", "middle", "ring", "little")):
        for j in range(3):
            R, t = bones_[n][j]
            p = p + W[:, k * 3 + j][:, None] * (v @ R.T + t)
    return p


def finer(v, tri, keep):
    """Every triangle into four, rounded off (Loop's way), once; keep: things to go along per triangle corner"""
    e = np.concatenate([tri[:, [0, 1]], tri[:, [1, 2]], tri[:, [2, 0]]]); s = np.sort(e, 1)
    u, inv, cnt = np.unique(s, axis=0, return_inverse=True, return_counts=True); inv = inv.ravel(); m = len(tri)
    opp = np.concatenate([tri[:, 2], tri[:, 0], tri[:, 1]]); so = np.zeros((len(u), 3)); np.add.at(so, inv, v[opp])
    mid = np.where((cnt == 2)[:, None], (v[u[:, 0]] + v[u[:, 1]]) * 0.375 + so * 0.125, (v[u[:, 0]] + v[u[:, 1]]) * 0.5)
    n = np.zeros(len(v)); ns = np.zeros_like(v)
    for a, b in ((0, 1), (1, 0)): np.add.at(n, u[:, a], 1); np.add.at(ns, u[:, a], v[u[:, b]])
    edge = np.zeros(len(v), bool); edge[u[cnt == 1].ravel()] = True
    beta = np.where(n == 3, 3 / 16, 3 / (8 * np.maximum(n, 1))); nv = v * (1 - n * beta)[:, None] + ns * beta[:, None]; nv[edge] = v[edge]
    a, b, c = (len(v) + inv[i * m:(i + 1) * m] for i in range(3))
    out = np.vstack([np.stack(q, 1) for q in ((tri[:, 0], a, c), (a, tri[:, 1], b), (c, b, tri[:, 2]), (a, b, c))])
    ka, kb, kc = (keep[:, 0] + keep[:, 1]) / 2, (keep[:, 1] + keep[:, 2]) / 2, (keep[:, 2] + keep[:, 0]) / 2
    k2 = np.concatenate([np.stack(q, 1) for q in ((keep[:, 0], ka, kc), (ka, keep[:, 1], kb), (kc, kb, keep[:, 2]), (ka, kb, kc))])
    return np.vstack([nv, mid]), out, k2


def normals(v, tri):
    fn = np.cross(v[tri[:, 1]] - v[tri[:, 0]], v[tri[:, 2]] - v[tri[:, 0]]); n = np.zeros_like(v)
    for k in range(3): np.add.at(n, tri[:, k], fn)
    return n / (np.linalg.norm(n, axis=1, keepdims=True) + 1e-12)


def one(a):
    (name, thick, kind), v, tri, uv, pic, B, W, wrist = a
    h, w = pic.shape[:2]
    bones_, o, ax, touch, best = grip(B, thick, kind) if kind in ("fist", "gun") else loose(B, kind)
    p = bent(v, W, bones_)
    keep = tri[(p[tri][:, :, 1] < 1.03).any(1)]; kuv = uv[(p[tri][:, :, 1] < 1.03).any(1)]          # (the sleeve hides the rest of the arm)
    q, t2, uv2 = finer(p, keep, kuv)
    n = normals(q, t2)
    if (n * (q - q.mean(0))).sum() < 0: n = -n; t2 = t2[:, ::-1]; uv2 = uv2[:, ::-1]
    # colour: the picture's, without its overall tone; darker where little light gets in
    px = lambda a: pic[np.clip((a[..., 1] * h).astype(int), 0, h - 1), np.clip((a[..., 0] * w).astype(int), 0, w - 1)]
    c = np.zeros((len(q), 3)); cn = np.zeros(len(q))
    for k in range(3): np.add.at(c, t2[:, k], px(uv2[:, k])); np.add.at(cn, t2[:, k], 1)
    c /= np.maximum(cn, 1)[:, None]
    tone = np.median(c, 0); c = np.clip(1 + (c / tone - 1) * 1.25, 0.45, 1.6)
    tree = cKDTree(q); dark = np.zeros(len(q))
    for i, near in enumerate(tree.query_ball_point(q, 0.017)):
        d = q[near] - q[i]; l = np.linalg.norm(d, axis=1); m = l > 0.0012
        dark[i] = np.mean(np.clip((d[m] / l[m][:, None]) @ n[i] - 0.12, 0, 1)) if m.any() else 0
    sh = np.clip(1.06 - 2.1 * dark, 0.42, 1.06)
    c = c * np.stack([sh ** 0.72, sh, sh ** 1.12], 1)
    # into the handle's own space: it stands along Y, the thumb's end up; the palm at +X; the fingers go round by -Z
    X = unit(-(N - ax * (N @ ax))); Y = ax; Z = np.cross(X, Y); M = np.stack([X, Y, Z])
    q2 = (q - o) @ M.T; n2 = n @ M.T
    used = np.unique(t2); to = -np.ones(len(q), int); to[used] = np.arange(len(used)); q2, n2, c2, t3 = q2[used], n2[used], c[used], to[t2]
    wr = (wrist - o) @ M.T; arm = unit((v[v[:, 1] > 1.04].mean(0) - wrist) @ M.T)
    print("%-8s thumb %.3f, %d corners, wrist %s, the arm goes %s" % (name, best.fun, len(q2), wr.round(3), arm.round(2)))
    info = {"thick": thick, "n": len(q2), "t": len(t3), "wrist": [round(float(a), 4) for a in wr], "arm": [round(float(a), 3) for a in arm]}
    data = q2.astype("<f4").tobytes() + n2.astype("<f4").tobytes() + np.hstack([c2, np.ones((len(c2), 1))]).astype("<f4").tobytes() + t3.astype("<i4").tobytes()
    if LOOK:
        sys.path.insert(0, LOOK); import hv
        a = np.linspace(0, 2 * np.pi, 25)[:-1]; ring = np.stack([np.cos(a) * thick * 0.97, a * 0, np.sin(a) * thick * 0.97], 1)
        hp = np.vstack([ring + [0, -0.10, 0], ring + [0, 0.12, 0]]); m = len(a); ht = np.array([[i, (i + 1) % m, m + i] for i in range(m)] + [[(i + 1) % m, m + (i + 1) % m, m + i] for i in range(m)])
        V = np.vstack([q2, hp]); TT = np.vstack([t3, ht + len(q2)]); C = np.vstack([c2 * [0.80, 0.58, 0.47], np.tile([0.36, 0.22, 0.13], (len(hp), 1))])
        look = lambda d, u=np.array([0, 1.0, 0]): np.stack([unit(np.cross(u, unit(d))), np.cross(unit(d), unit(np.cross(u, unit(d)))), unit(d)])
        Image.fromarray(np.hstack([hv.render(V, TT, C, look(np.array(d, float)), 620, 2900) for d in ((-1, 0.25, 0.35), (0.2, 0.2, -1), (1, 0.3, 0.2), (-0.35, 0.65, 0.9))])).save(os.path.join(LOOK, "pose_%s.png" % name))
    return name, info, data


def main():
    v, tri, uv, pic = load()
    print(len(v), "corners,", len(tri), "triangles")
    B, nb = bones(v, tri)
    W = weights(v, B, nb)
    wrist = v[(np.abs(v[:, 1] - 0.975) < 0.006)].mean(0)
    poses = [("clench", 0.0085, "fist"), ("fist017", 0.017, "fist"), ("fist021", 0.021, "fist"), ("fist026", 0.026, "fist"), ("fist036", 0.036, "fist"), ("gun", 0.019, "gun"), ("flat", 0.002, "flat"), ("easy", 0.002, "easy"), ("pinch", 0.002, "pinch")]
    head, blob = {"poses": {}}, b""
    with ProcessPoolExecutor(3) as ex:
        for name, info, data in ex.map(one, [(q, v, tri, uv, pic, B, W, wrist) for q in poses]):
            info["at"] = len(blob); head["poses"][name] = info; blob += data
    j = json.dumps(head, separators=(",", ":")).encode(); j += b" " * (-(len(j) + 8) % 16)
    open(os.path.join(ROOT, "data", "hands.bin"), "wb").write(b"RAC1" + struct.pack("<I", len(j)) + j + blob)
    print("data/hands.bin %.2f MB" % (os.path.getsize(os.path.join(ROOT, "data", "hands.bin")) / 1e6))


if __name__ == "__main__":
    main()
