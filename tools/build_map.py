#!/usr/bin/env python3
"""Turns the government map files in material/ into data/centre.bin, the map the game loads.
   python3 -I tools/build_map.py        (needs numpy, scipy and pillow; about a minute)

   Game coordinates: metres, the Rynek is 0,0; x = east, z = south, y = height above sea level minus 180.
   Ground heights come from the 1 m height files (material/*.asc); where one is missing, from the foot of every building."""
import glob, io, json, math, os, re, struct, sys, zipfile, collections, random
from concurrent.futures import ProcessPoolExecutor
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from scipy import ndimage
from scipy.interpolate import griddata

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import old_town
import old_east
import later_towns

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
E0, N0, H0 = 444211.0, 247491.0, 180.0
HALF = 1200.0            # half the width of the map
# Which map: the town (data/centre.bin), or another part of the county with its own book: --area=east is Obora, Brzezie and the
# Widok hill for phase 2. [its middle, in the town's metres (x east, z south of the Rynek), half its width]. In a book of its own,
# metres count from its own middle; head["origin"] says where that is in the town's.
AREAS = {"centre": (0.0, 0.0, 1200.0), "east": (2800.0, 1200.0, 2000.0)}
AREA = next((a.split("=", 1)[1] for a in sys.argv[1:] if a.startswith("--area=")), "centre")
OX, OZ, HALF = AREAS[AREA]
E0, N0 = E0 + OX, N0 - OZ
TOWN = AREA == "centre"  # (the town's own hand-made places: Park Roth, the castle yard, the prison wall, 1241)
SHEETS = {"centre": r"M-34-61-C-(b-4|d-2)-|M-34-61-C-(b-3|d-1)-[24]", "east": r"M-34-61-(C-b-4-[24]|C-d-2-[24]|D-a-3-[1-4]|D-c-1-[1-4])"}
CELL = 3.0               # ground grid
TEX = 4096               # ground pictures
CHUNK = 240.0
rnd = random.Random(1241)


def find(sub):
    for p in sorted(glob.glob(os.path.join(ROOT, "material", "*.zip"))):
        try:
            if any(sub in n for n in zipfile.ZipFile(p).namelist()[:200]):
                return p
        except zipfile.BadZipFile:
            pass
    sys.exit("Can't find the map file with %s in material/" % sub)


# ------------------------------------------------------------------ reading
def read_buildings(args):
    path, name = args
    t = zipfile.ZipFile(path).read(name).decode("utf8", "replace")
    out = []
    for b in t.split("<bldg:Building ")[1:]:
        gid = re.search(r"<gen:value>([0-9A-F-]{36})</gen:value>", b)
        faces = []
        for kind, seg in re.findall(r"<bldg:(Roof|Wall|Ground)Surface\b(.*?)</bldg:\1Surface>", b, re.S):
            m = re.search(r"<gml:exterior>(.*?)</gml:exterior>", seg, re.S)
            if not m:
                continue
            p = [[float(x) for x in q.split()] for q in re.findall(r"<gml:pos[^>]*>([^<]+)</gml:pos>", m.group(1))]
            p = [[a - E0, c - H0, -(b_ - N0)] for a, b_, c in p]
            if len(p) > 1 and p[0] == p[-1]:
                p.pop()
            if len(p) >= 3:
                faces.append((kind[0], p))
        if faces and any(abs(q[0]) < HALF and abs(q[2]) < HALF for q in faces[0][1][:1]):
            out.append((gid.group(1) if gid else "", faces))
    return out


class Topo:
    def __init__(self, path):
        self.z = zipfile.ZipFile(path)

    def layer(self, code):
        """[(attributes, outer ring or line, [holes])] in game coordinates, only what touches the map"""
        n = [x for x in self.z.namelist() if "OT_" + code in x]
        if not n:
            return []
        out = []
        for m in self.z.read(n[0]).decode("utf8", "replace").split("<gml:featureMember>")[1:]:
            at = dict(re.findall(r"<ot:(\w+)>([^<]+)</ot:\1>", m))
            rings = []
            for s in re.findall(r"<gml:(?:posList|pos)[^>]*>([^<]+)<", m):
                v = [float(q) for q in s.split()]
                p = [(v[i], v[i + 1]) for i in range(0, len(v) - 1, 2)]
                if p[0][0] < p[0][1]:
                    p = [(b, a) for a, b in p]
                rings.append([(a - E0, -(b - N0)) for a, b in p])
            if rings and any(abs(x) < HALF + 60 and abs(z) < HALF + 60 for x, z in rings[0]):
                out.append((at, rings[0], rings[1:]))
        return out


# ------------------------------------------------------------------ ground
def mask(polys, size=TEX, lines=(), width=None, up=2):
    """Paints polygons (with holes) and lines into a 0..255 picture with soft edges"""
    s = size * up
    im = Image.new("L", (s, s), 0)
    d = ImageDraw.Draw(im)
    k = s / (2 * HALF)
    px = lambda p: [((x + HALF) * k, (z + HALF) * k) for x, z in p]
    for outer, holes in polys:
        if len(outer) >= 3:
            if holes:
                one = Image.new("L", (s, s), 0)
                o = ImageDraw.Draw(one)
                o.polygon(px(outer), fill=255)
                for h in holes:
                    if len(h) >= 3:
                        o.polygon(px(h), fill=0)
                im.paste(255, (0, 0), one)
                d = ImageDraw.Draw(im)
            else:
                d.polygon(px(outer), fill=255)
    for line, w in lines:
        q = px(line)
        wpx = max(1, int(round(w * k)))
        d.line(q, fill=255, width=wpx, joint="curve")
        r = wpx / 2
        for x, y in (q[0], q[-1]):
            d.ellipse((x - r, y - r, x + r, y + r), fill=255)
    return np.asarray(im.resize((size, size), Image.BOX).filter(ImageFilter.GaussianBlur(1.3))) if up > 1 else np.asarray(im)


def measured(gx, gz):
    """Heights from the 1 m files, where there are any (elsewhere: nan)"""
    out = np.full(gx.shape, np.nan)
    for p in sorted(glob.glob(os.path.join(ROOT, "material", "*.asc"))):
        with open(p) as f:
            h = {}
            for _ in range(6):
                k, v = f.readline().split(); h[k.lower()] = float(v)
            nc, nr = int(h["ncols"]), int(h["nrows"])
            x0 = h.get("xllcenter", h.get("xllcorner", 0)) - E0
            z0 = -(h.get("yllcenter", h.get("yllcorner", 0)) + nr - 1 - N0)
            if x0 > gx.max() or x0 + nc * h["cellsize"] < gx.min() or z0 > gz.max() or z0 + nr * h["cellsize"] < gz.min():
                continue                       # (a sheet for another part of the county: not this map)
            data = np.fromstring(f.read(), dtype=np.float32, sep=" ")
        if data.size != nc * nr:
            print("  (%s isn't complete: left out)" % os.path.basename(p)); continue
        data = data.reshape(nr, nc)
        data[data == h.get("nodata_value", -9999)] = np.nan
        x0 = h.get("xllcenter", h.get("xllcorner", 0)) - E0
        z0 = -(h.get("yllcenter", h.get("yllcorner", 0)) + nr - 1 - N0)              # the first row is the most northern
        c, q = (gx - x0) / h["cellsize"], (gz - z0) / h["cellsize"]
        ok = (c >= 0) & (c <= nc - 1) & (q >= 0) & (q <= nr - 1) & np.isnan(out)
        hole = np.isnan(data)                  # (a blank would spread along its whole row in the smoothing)
        soft = ndimage.uniform_filter(np.where(hole, np.nanmean(data), data), 3)
        got = ndimage.map_coordinates(soft, [q[ok], c[ok]], order=1, mode="nearest") - H0
        bad = ndimage.map_coordinates(ndimage.binary_dilation(hole, iterations=2).astype(np.float32), [q[ok], c[ok]], order=1, mode="nearest") > 0.01
        got[bad] = np.nan
        out[ok] = got
        print("  heights from", os.path.basename(p), "%d%% of the map, %d%% of that blank" % (round(100 * ok.mean()), round(100 * bad.mean())))
    return out


# ------------------------------------------------------------------ meshes
def cross3(a, b):
    """numpy's own cross is very slow for single vectors, and this is called 300,000 times"""
    a0, a1, a2 = a; b0, b1, b2 = b
    return np.array((a1 * b2 - a2 * b1, a2 * b0 - a0 * b2, a0 * b1 - a1 * b0), dtype=float)


def triangulate(p, n):
    """Ear clipping on the face's own plane. p: Nx3, n: unit normal (outwards). Returns index triples."""
    a = int(np.argmax(np.abs(n)))
    u, v = [(1, 2), (2, 0), (0, 1)][a]
    q = [(p[i][u], p[i][v]) for i in range(len(p))]
    if n[a] < 0:
        q = [(-x, y) for x, y in q]
    idx = list(range(len(q)))
    out = []
    cr = lambda o, a, b: (a[0] - o[0]) * (b[1] - o[1]) - (a[1] - o[1]) * (b[0] - o[0])
    guard = 0
    while len(idx) > 3 and guard < 4000:
        ok = False
        for i in range(len(idx)):
            guard += 1
            a_, b_, c_ = idx[i - 1], idx[i], idx[(i + 1) % len(idx)]
            k = cr(q[a_], q[b_], q[c_])
            if k <= 1e-9:
                if abs(k) <= 1e-9:
                    idx.pop(i); ok = True; break
                continue
            if any(cr(q[a_], q[b_], q[j]) > 1e-9 and cr(q[b_], q[c_], q[j]) > 1e-9 and cr(q[c_], q[a_], q[j]) > 1e-9
                   for j in idx if j not in (a_, b_, c_)):
                continue
            out.append((a_, b_, c_)); idx.pop(i); ok = True; break
        if not ok:
            break
    if len(idx) == 3:
        out.append(tuple(idx))
    return out


def eave_height(P, n):
    """The model lets a church roof run down over every buttress: the height its long, straight edges have is the real eave"""
    lo, hi = P[:, 1].min(), P[:, 1].max()
    by = collections.Counter()
    for a, b in zip(P, np.roll(P, -1, axis=0)):
        if abs(a[1] - b[1]) < 0.15 and a[1] < lo + 0.6 * (hi - lo):
            by[round((a[1] + b[1]) * 2.0) / 4.0] += math.hypot(a[0] - b[0], a[2] - b[2])
    h = max(by, key=by.get) if by else lo
    return h if h > lo + 0.25 else lo


def cut(tri_, y):
    """A triangle cut by the level y: (pieces above, pieces below)"""
    out = ([], [])
    for side, keep in enumerate((lambda q: q[1] >= y, lambda q: q[1] < y)):
        poly = []
        for a, b in zip(tri_, tri_[1:] + tri_[:1]):
            if keep(a):
                poly.append(a)
            if keep(a) != keep(b):
                poly.append(a + (b - a) * ((y - a[1]) / (b[1] - a[1])))
        for i in range(1, len(poly) - 1):
            out[side].append((poly[0], poly[i], poly[i + 1]))
    return out


def within(p, x, z):
    c = False
    for a, b in zip(p, p[1:] + p[:1]):
        if (a[2] > z) != (b[2] > z) and x < (b[0] - a[0]) * (z - a[2]) / (b[2] - a[2]) + a[0]:
            c = not c
    return c


def eaves(p, n, others, over, floor_y):
    """The part of a roof that hangs out over the wall: [(outer edge a, b, wall a, b)] for each low, level side of the slope"""
    d = np.array([n[0], 0.0, n[2]]); d /= np.linalg.norm(d)
    drop = -math.hypot(n[0], n[2]) / n[1]
    P = [np.array(q) for q in p]
    mid = sum(P) / len(P)
    out = []
    for i, a in enumerate(P):
        b = P[(i + 1) % len(P)]
        e = b - a; l = math.hypot(e[0], e[2])
        if l < 0.7 or abs(e[1]) > 0.1 * l or a[1] < floor_y - 0.12 or ((a + b) / 2 - mid) @ d < 0.05 or abs(e @ d) > 0.25 * l:
            continue
        m = (a + b) / 2 + d * 0.25
        if any(within(o, m[0], m[2]) and max(q[1] for q in o) > a[1] - 0.5 for o in others):
            continue
        ends = []
        for q, prev in ((a, P[i - 1]), (b, P[(i + 2) % len(P)])):          # follow the line of the hip, so two sides meet at the corner
            h = q - prev; h[1] = 0
            ln = np.linalg.norm(h)
            g = h / ln if ln > 0.05 else d
            g = g / (g @ d) if g @ d > 0.4 else d
            ends.append(q + np.array([g[0], 0, g[2]]) * over + np.array([0, drop * over, 0]))
        out.append((ends[0], ends[1], a, b))
    return out


PLASTER = [(0.89, 0.83, 0.68), (0.86, 0.76, 0.58), (0.80, 0.70, 0.58), (0.90, 0.87, 0.80), (0.78, 0.72, 0.64), (0.85, 0.70, 0.58),
           (0.74, 0.76, 0.68), (0.88, 0.80, 0.72), (0.70, 0.66, 0.60), (0.83, 0.79, 0.62), (0.77, 0.63, 0.52), (0.72, 0.74, 0.76)]
BLOCK = [(0.90, 0.85, 0.70), (0.91, 0.79, 0.55), (0.76, 0.83, 0.72), (0.91, 0.75, 0.60), (0.84, 0.82, 0.77), (0.90, 0.83, 0.62), (0.74, 0.80, 0.84), (0.88, 0.72, 0.64)]
TILE = [(0.58, 0.35, 0.27), (0.53, 0.32, 0.25), (0.61, 0.39, 0.30), (0.47, 0.30, 0.25), (0.43, 0.31, 0.27), (0.56, 0.38, 0.30)]
OLD = [(0.66, 0.48, 0.34), (0.80, 0.63, 0.40), (0.64, 0.69, 0.57), (0.83, 0.74, 0.56), (0.76, 0.60, 0.46), (0.86, 0.79, 0.65), (0.72, 0.47, 0.36),
       (0.70, 0.62, 0.50), (0.86, 0.70, 0.46), (0.78, 0.73, 0.62), (0.82, 0.63, 0.53), (0.70, 0.67, 0.54)]
STYLES = {"shed": 0, "house": 1, "tenement": 2, "block": 3, "works": 4, "church": 5, "castle": 6, "arcade": 7, "balconies": 8, "hospital": 9, "ribbed": 10, "prison": 11, "court": 12, "post": 13}
RED, SLATE, METAL, GREY = ((0.60, 0.33, 0.25), 0.0), ((0.27, 0.29, 0.33), 0.12), ((0.47, 0.49, 0.51), 0.25), ((0.62, 0.63, 0.62), 0.25)
WHITE = (0.89, 0.87, 0.81)
# Buildings done from photos (free ones, on Wikimedia Commons). Key: characters 9 to 12 of the building's number.
# style, wall colour, roof, parapet (kind, colour, which sides: n e s w), white: sides that are white plaster on a brick church
BYHAND = {
    # the Rynek, west side, south to north: the mauve house with the sundial, the beige one, the dark one with the arches, the brown one
    "F83C": {"style": "arcade", "col": (0.45, 0.36, 0.37), "roof": RED, "top": ("obelisks", (0.86, 0.84, 0.80), "se")},
    "F846": {"style": "arcade", "col": (0.69, 0.64, 0.55), "roof": RED, "top": ("rounds", (0.88, 0.86, 0.80), "e")},
    "FC43": {"style": "arcade", "col": (0.47, 0.43, 0.37), "roof": RED, "top": ("arches", (0.86, 0.80, 0.66), "en")},
    "F6C3": {"style": "arcade", "col": (0.50, 0.42, 0.35), "roof": RED, "top": ("obelisks", (0.70, 0.62, 0.52), "es")},
    "F76D": {"style": "tenement", "col": (0.50, 0.42, 0.35), "roof": RED, "top": ("obelisks", (0.70, 0.62, 0.52), "e")},
    "F838": {"style": "tenement", "col": (0.72, 0.69, 0.62), "roof": RED},
    "FE7F": {"style": "tenement", "col": (0.80, 0.77, 0.69), "roof": RED},
    "F43F": {"style": "arcade", "col": (0.76, 0.60, 0.32), "roof": RED, "top": ("rounds", (0.84, 0.72, 0.48), "s")},
    # south side
    "F90D": {"style": "arcade", "col": (0.84, 0.81, 0.75), "roof": RED, "top": ("bands", (0.52, 0.16, 0.14), "ens")}, "F3F6": {"style": "tenement", "col": (0.83, 0.70, 0.65), "roof": RED},
    "EDEA": {"style": "tenement", "col": (0.80, 0.74, 0.68), "roof": RED}, "EDEB": {"style": "tenement", "col": (0.84, 0.72, 0.68), "roof": RED},
    "F604": {"style": "tenement", "col": (0.78, 0.72, 0.65), "roof": RED},
    # east side: flats from the 1960s
    "FB72": {"style": "balconies", "col": (0.90, 0.83, 0.58)}, "EB37": {"style": "balconies", "col": (0.80, 0.77, 0.70)}, "F775": {"style": "balconies", "col": (0.66, 0.59, 0.47)},
    "FAB0": {"style": "balconies", "col": (0.64, 0.57, 0.45)}, "F76E": {"style": "balconies", "col": (0.70, 0.64, 0.53)}, "F6B0": {"style": "balconies", "col": (0.83, 0.79, 0.74)},
    # ul. Długa, both sides of the curve
    "F5DA": {"style": "tenement", "col": (0.72, 0.55, 0.33), "roof": RED}, "F5DB": {"style": "tenement", "col": (0.58, 0.60, 0.54), "roof": RED}, "F90B": {"style": "tenement", "col": (0.55, 0.40, 0.30), "roof": RED},
    "F6A2": {"style": "tenement", "col": (0.52, 0.37, 0.24), "roof": RED}, "F6A3": {"style": "tenement", "col": (0.31, 0.45, 0.31), "roof": RED}, "F6A4": {"style": "tenement", "col": (0.77, 0.75, 0.70), "roof": RED},
    "F6A5": {"style": "tenement", "col": (0.81, 0.63, 0.36), "roof": RED}, "FE9A": {"style": "tenement", "col": (0.66, 0.62, 0.55), "roof": RED}, "F845": {"style": "tenement", "col": (0.62, 0.48, 0.31), "roof": RED},
    "F442": {"style": "tenement", "col": (0.84, 0.73, 0.43), "roof": RED}, "0027": {"style": "tenement", "col": (0.69, 0.61, 0.51), "roof": RED},
    "F3BE": {"style": "tenement", "col": (0.42, 0.31, 0.24), "roof": RED, "top": ("bands", (0.80, 0.76, 0.68), "sw")}, "FCF7": {"style": "tenement", "col": (0.68, 0.51, 0.31), "roof": RED},
    "FE86": {"style": "tenement", "col": (0.58, 0.36, 0.28), "roof": RED}, "FCF4": {"style": "tenement", "col": (0.62, 0.60, 0.56), "roof": RED}, "FCF3": {"style": "tenement", "col": (0.81, 0.74, 0.61), "roof": RED},
    "FB5D": {"style": "tenement", "col": (0.72, 0.55, 0.49), "roof": RED}, "FC17": {"style": "tenement", "col": (0.74, 0.60, 0.40), "roof": RED}, "000C": {"style": "tenement", "col": (0.74, 0.50, 0.33), "roof": RED},
    # the Holy Spirit church, now the museum: dark brick, red roofs, a clock tower with a copper cap
    "F1FD": {"style": "church", "col": (0.52, 0.35, 0.28), "roof": RED, "copper": 29.0}, "F327": {"style": "church", "col": (0.52, 0.35, 0.28), "roof": RED}, "EEC3": {"style": "church", "col": (0.52, 0.35, 0.28), "roof": RED},
    "FD19": {"style": "tenement", "col": (0.80, 0.75, 0.64), "roof": RED},
    # the court; round the station: the post office, the brick office block, the green hotel, the coloured flats, the station of 1979
    "F925": {"style": "court", "col": (0.91, 0.89, 0.83), "roof": GREY}, "F91D": {"style": "post", "col": (0.60, 0.33, 0.25), "roof": RED}, "F9C8": {"style": "tenement", "col": (0.62, 0.37, 0.29), "roof": RED},
    "214E": {"style": "tenement", "col": (0.63, 0.73, 0.63)}, "FC3F": {"style": "balconies", "col": (0.92, 0.82, 0.52)}, "FC3E": {"style": "balconies", "col": (0.89, 0.68, 0.50)},
    "E902": {"style": "ribbed", "col": (0.68, 0.71, 0.72)},
    # the brick water tower on ul. 1 Maja, right on the southern edge (built by hand in scripts/landmarks.gd)
    "FAD0": {"style": "works", "skip": True},
    # the Strzecha, and the old hospital
    "F9CF": {"style": "tenement", "col": (0.65, 0.73, 0.55)}, "F9CE": {"style": "tenement", "col": (0.65, 0.73, 0.55)}, "FB81": {"style": "tenement", "col": (0.65, 0.73, 0.55)},
    "2082": {"style": "hospital", "col": (0.55, 0.30, 0.23), "roof": SLATE}, "3AB9": {"style": "hospital", "col": (0.55, 0.30, 0.23), "roof": SLATE}, "3ABA": {"style": "hospital", "col": (0.56, 0.32, 0.25), "roof": SLATE},
    # St James's and the Assumption
    "F2FA": {"style": "church", "col": (0.62, 0.39, 0.30), "roof": GREY, "white": "w", "copper": 24.0}, "F328": {"style": "church", "col": (0.63, 0.40, 0.31), "roof": SLATE, "copper": 42.0},
    # the castle: the brewery wing, the duke's house, the chapel of St Thomas, the gatehouse
    "F365": {"style": "castle", "col": WHITE, "roof": METAL}, "466F": {"style": "castle", "col": WHITE, "roof": METAL}, "FF68": {"style": "castle", "col": WHITE, "roof": METAL},
    "FF77": {"style": "castle", "col": (0.90, 0.87, 0.80), "roof": RED}, "FF76": {"style": "church", "col": (0.90, 0.88, 0.80), "roof": SLATE},
    "F364": {"style": "castle", "col": (0.88, 0.82, 0.71), "roof": RED}, "FF78": {"style": "castle", "skip": True},          # the gatehouse with its passage: scripts/landmarks.gd
    "F2E1": {"style": "castle", "col": WHITE, "roof": METAL}, "FEAB": {"style": "castle", "col": WHITE, "roof": METAL}, "FEAA": {"style": "castle", "col": WHITE, "roof": METAL},
}
# the castle courtyard (cobbled, no trees but the chestnut)
YARD = [(31, -450), (54, -463), (70, -436), (84, -424), (84, -414), (93, -412), (91, -384), (34, -384), (34, -412)]
def hand_area(x, z):
    """Only look for hand-made buildings where they are: four characters aren't unique in the whole county"""
    return TOWN and (math.hypot(x, z + 200) < 420 or math.hypot(x + 100, z - 660) < 100 or math.hypot(x - 410, z - 190) < 110 or math.hypot(x + 645, z + 503) < 45
            or math.hypot(x + 60, z - 300) < 60 or math.hypot(x + 6, z - 1197) < 9)


SIDES = {"n": (0, -1), "e": (1, 0), "s": (0, 1), "w": (-1, 0)}


def style_of(at, faces, storeys, area, x, z):
    f = (at.get("funkcjaSzczegolowaBudynku", "") + " " + at.get("przewazajacaFunkcjaBudynku", "")).lower()
    if "zakład karny" in f:
        return "prison"
    if re.search("kości|kaplic|klasztor|sakral|religij", f):
        return "church"
    if any(math.hypot(x - cx, z - cz) < r and area > 200 for cx, cz, r in ((66, 118, 34),)):
        return "church"                 # the Assumption
    if re.search("zamek|zamk", f) or (math.hypot(x - 30, z + 455) < 62 and area > 120):
        return "castle"
    if re.search("gospodarczy|garaż", f) or area < 45:
        return "shed"
    if re.search("produkcyj|magazyn|przemysł|silos|kotłown", f):
        return "works"
    if "jednorodzinny" in f:
        return "house"
    flat = all(k != "R" or abs(max(q[1] for q in p) - min(q[1] for q in p)) < 0.6 for k, p in faces)
    if flat and area > 250:
        return "block"
    return "tenement"


def main():
    lod, topo = find("2411_M-34"), find("OT_BUBD_A")
    print("buildings from", os.path.basename(lod), "| everything else from", os.path.basename(topo))
    T = Topo(topo)
    want = [n for n in zipfile.ZipFile(lod).namelist() if re.search(SHEETS[AREA], n)]
    with ProcessPoolExecutor(4) as ex:
        B = [b for r in ex.map(read_buildings, [(lod, n) for n in want]) for b in r]
    info = {a.get("lokalnyId", ""): a for a, _, _ in T.layer("BUBD_A")}
    print(len(B), "buildings,", sum(1 for g, _ in B if g in info), "of them named in the other file")

    # --- layers
    roads, paths, rails = T.layer("SKJZ_L"), T.layer("SKRP_L"), T.layer("SKTR_L")
    water, woods, ut, squares = T.layer("PTWP_A"), T.layer("PTLZ_A"), T.layer("PTUT_A"), T.layer("PTPL_A")
    grass, town, points = T.layer("PTTR_A"), T.layer("PTZB_A"), T.layer("OIPR_P")
    rows, banks, tall, marks = T.layer("OIPR_L"), T.layer("BUZM_L"), T.layer("BUWT_P"), T.layer("OIOR_P")

    # --- ground heights: from the foot of each building
    pts, val = [], []
    for _, fs in B:
        g = [q for k, p in fs if k == "G" for q in p]
        if g:
            pts.append((sum(q[0] for q in g) / len(g), sum(q[2] for q in g) / len(g))); val.append(min(q[1] for q in g))
    pts, val = np.array(pts), np.array(val)
    n = int(2 * HALF / CELL) + 1
    ax = np.linspace(-HALF, HALF, n)
    gx, gz = np.meshgrid(ax, ax)
    near = griddata(pts, val, (gx, gz), "nearest")
    lin = griddata(pts, val, (gx, gz), "linear")
    ground = np.where(np.isnan(lin), near, lin)
    ground = ndimage.gaussian_filter(ndimage.median_filter(ground, 9), 5)
    fine_h = measured(gx, gz)
    have = ~np.isnan(fine_h)
    if have.any() and not have.all():          # narrow blanks between the files: take the nearest measured height
        far, (ii, jj) = ndimage.distance_transform_edt(~have, return_indices=True)
        gap = ~have & (far * CELL < 45)
        fine_h[gap] = ndimage.gaussian_filter(fine_h[ii, jj], 2)[gap]
        have |= gap
    if have.any():
        # the two files use slightly different zero levels: line them up at the feet of the buildings
        foot_h = ndimage.map_coordinates(np.where(have, fine_h, 0), [(pts[:, 1] + HALF) / CELL, (pts[:, 0] + HALF) / CELL], order=1)
        known = ndimage.map_coordinates(have.astype(float), [(pts[:, 1] + HALF) / CELL, (pts[:, 0] + HALF) / CELL], order=1) > 0.99
        shift = float(np.median(foot_h[known] - val[known]))
        print("  the height files sit %.2f m higher than the buildings: lowered to match" % shift)
        fine_h -= shift
        edge = np.clip(ndimage.distance_transform_edt(have) * CELL / 30.0, 0, 1) if not have.all() else np.ones_like(ground)
        ground = np.where(have, np.where(have, fine_h, 0) * edge + ground * (1 - edge), ground)
    print("ground from %.1f to %.1f m above the sea" % (ground.min() + H0, ground.max() + H0))
    at = lambda G, x, z: float(ndimage.map_coordinates(G, [[(z + HALF) / CELL], [(x + HALF) / CELL]], order=1, mode="nearest")[0])

    # flood banks and embankments
    up = 4
    fine = lambda polys=(), lines=(): mask(polys, (n - 1) * up, lines, up=1) > 0
    for a, line, _ in banks:
        if "fosa" in a.get("rodzaj", "") or have.mean() > 0.5:          # (the height files have the banks in them already)
            continue
        h = min(4.0, float(a.get("wysokosc", "2.0") or 2.0))
        d = ndimage.distance_transform_edt(~fine(lines=[(line, 1.0)])) * CELL / up
        bump = np.clip((h * 2.0 + 1.5 - d) / 2.0, 0, h)
        bump = np.pad(ndimage.zoom(bump, 1 / up, order=1), ((0, 1), (0, 1)), mode="edge")[:n, :n]
        ground = np.maximum(ground, ndimage.gaussian_filter(ground, 6) + bump) if bump.max() > 0 else ground

    # water: the river lies well below the banks, ponds just below
    dry = ground.copy()
    sheets = []
    wet = np.zeros((n, n), bool)
    for a, outer, holes in water:
        m = fine([(outer, holes)])
        if not m.any():
            continue
        river = "płynąca" in a.get("rodzaj", "")
        inside = np.pad(ndimage.zoom(ndimage.distance_transform_edt(m) * CELL / up, 1 / up, order=1), ((0, 1), (0, 1)), mode="edge")[:n, :n]
        ring = ndimage.binary_dilation(inside > 0, iterations=3) & ~(inside > 0)
        bank = float(np.percentile(dry[ring], 20)) if ring.any() else 5.0
        real = np.isfinite(fine_h) & (inside > 6)
        level = float(np.median(fine_h[real])) if real.sum() > 20 else bank - (3.6 if river else 0.6)          # (what was measured there is the water itself)
        depth = 2.8 if river else 1.4
        bed = np.maximum(np.minimum(dry, level + 0.25) - inside * (0.5 if river else 0.35), level - depth) if real.sum() > 20 else np.maximum(dry - inside * (0.75 if river else 0.45), level - depth)
        ground = np.where(inside > 0, np.minimum(ground, bed), ground)
        near_w = ndimage.binary_dilation(inside > 0, iterations=2)
        wet |= inside > 0
        cells = [[int(j), int(i)] for i, j in zip(*np.nonzero(near_w[:-1, :-1]))]
        sheets.append({"level": round(level, 2), "river": river, "name": a.get("nazwa", ""), "cells": cells})
    print(len(sheets), "stretches of water; the river lies at %s m" % sorted({round(s["level"] + H0, 1) for s in sheets if s["river"]}))

    # --- ground pictures
    W = {"droga główna ruchu przyśpieszonego": 9.0, "droga główna": 8.0, "droga zbiorcza": 7.0, "droga lokalna": 6.0, "droga dojazdowa": 5.5}
    wid = lambda a: W.get(a.get("klasaDrogi", ""), 4.0)
    surf = lambda a: a.get("materialNawierzchni", "")
    hard, soft = ("masa bitumiczna", "beton", "płyty betonowe"), ("grunt naturalny", "żwir", "tłuczeń", "grunt stabilizowany")
    on = [r for r in roads if "ponad" not in r[0].get("polozenie", "")]
    L = lambda sel, extra=0.0: [(p, wid(a) + extra) for a, p, _ in on if sel(a)]
    asphalt = mask([], lines=L(lambda a: surf(a) in hard))
    cobble = mask([(p, h) for a, p, h in squares if "kostka" in surf(a) or a.get("placNazwa1") == "Rynek"],
                  lines=L(lambda a: surf(a) in ("bruk", "kostka prefabrykowana", "kostka kamienna", "kostka")))
    if TOWN:
        cobble = np.maximum(cobble, mask([(YARD, [])]))
    dirt = mask([(p, h) for a, p, h in squares if surf(a) in soft],
                lines=L(lambda a: surf(a) in soft) + [(p, 2.0) for a, p, _ in paths if surf(a) in soft])
    built = ndimage.maximum_filter(mask([(p, h) for _, p, h in town], 1024, up=1), 21)
    built = np.asarray(Image.fromarray(built).resize((TEX, TEX)))
    walk = mask([(p, h) for a, p, h in squares if surf(a) not in soft and a.get("placNazwa1") != "Rynek"],
                lines=L(lambda a: a.get("klasaDrogi") != "droga wewnętrzna" and surf(a) not in soft, 4.4)
                + [(p, 3.0) for a, p, _ in paths if surf(a) not in soft])
    walk = np.minimum(walk, built)
    field = mask([(p, h) for a, p, h in grass if "uprawa" in a.get("rodzaj", "")])
    wood = mask([(p, h) for _, p, h in woods])
    garden = mask([(p, h) for a, p, h in ut if "dzia" in a.get("rodzaj", "") or "sad" in a.get("rodzaj", "")])
    yard = mask([(p, h) for a, p, h in town if "twardy" in a.get("roslinnosc", "") or "przemys" in a.get("rodzaj", "") or "handlowo" in a.get("rodzaj", "")])
    old = mask([([(math.cos(i / 16 * math.tau) * 330 - 20, math.sin(i / 16 * math.tau) * 300 - 10) for i in range(16)], [])], 1024, up=1)
    old = np.asarray(Image.fromarray(old).filter(ImageFilter.GaussianBlur(12)).resize((TEX, TEX)))
    allt = np.asarray(Image.fromarray(mask([(p, h) for _, p, h in town])))
    # hard ground only near the houses; the rest of a "built-up" patch is grass
    fm = Image.new("L", (1024, 1024), 0); fq = ImageDraw.Draw(fm); kk = 1024 / (2 * HALF)
    for _, fs in B:
        for kd, p in fs:
            if kd == "G":
                fq.polygon([((q[0] + HALF) * kk, (q[2] + HALF) * kk) for q in p], fill=255)
    near_h = np.clip(1.6 - ndimage.distance_transform_edt(np.asarray(fm) == 0) / kk / 9.0, 0, 1) * 255
    near_h = np.asarray(Image.fromarray(near_h.astype(np.uint8)).resize((TEX, TEX), Image.BILINEAR))
    yard = np.maximum(np.minimum(yard, near_h), np.minimum(old, allt))
    rail = mask([], lines=[(p, 3.4) for _, p, _ in rails])
    pics = [np.dstack(c) for c in ((asphalt, cobble, dirt), (walk, field, wood), (garden, yard, rail))]
    busy = ((asphalt > 90) | (cobble > 90) | (dirt > 120) | (rail > 60))

    stacks, dormers = [], []

    def attic(P, r, old_town, wall, tile_):
        """A chimney or two along the ridge, and little windows in the big slopes of the old town"""
        n_ = sum((cross3(P[i] - P[0], P[i + 1] - P[0]) for i in range(1, len(P) - 1)), np.zeros(3))
        a_ = np.linalg.norm(n_) / 2
        if a_ < 22:
            return
        n_ = n_ / np.linalg.norm(n_)
        if not 0.45 < n_[1] < 0.93:
            return
        hi, lo = P[:, 1].max(), P[:, 1].min()
        top = P[P[:, 1] > hi - 0.25]
        flat_ = np.array([n_[0], 0, n_[2]]) / math.hypot(n_[0], n_[2])
        side = np.array([-flat_[2], 0, flat_[0]])
        if len(top) >= 2:
            u = top @ side
            a0, b0 = top[u.argmin()], top[u.argmax()]
            ln = np.linalg.norm(b0 - a0)
            if ln > 5 and r.random() < 0.62:
                q = a0 + (b0 - a0) * r.uniform(0.12, 0.88) + flat_ * r.uniform(0.3, 1.1)
                stacks.append([round(float(v), 2) for v in (q[0], hi - 0.7, q[2], math.atan2(side[2], side[0]), r.uniform(0.8, 1.7))])
        if old_town and hi - lo > 3.0 and a_ > 45 and r.random() < 0.7:
            u = P @ side
            w_ = u.max() - u.min()
            k = int((w_ - 3.0) // 4.4)
            for i in range(k):
                q0 = u.min() + (w_ - (k - 1) * 4.4) / 2 + i * 4.4
                y_ = lo + (hi - lo) * 0.30
                d_ = float(((P[0] @ n_) - n_[1] * y_ - q0 * (side @ n_)) / (flat_ @ n_))
                c_ = side * q0 + flat_ * d_
                dormers.append([round(float(v), 2) for v in (c_[0], y_, c_[2], math.atan2(flat_[0], flat_[2]))] + [round(float(v), 2) for v in wall] + [round(float(v), 2) for v in tile_])

    # --- buildings
    chunks = collections.defaultdict(lambda: {"wall": [], "roof": []})
    foot = Image.new("L", (TEX, TEX), 0); fd = ImageDraw.Draw(foot); k = TEX / (2 * HALF)
    stats, places, parapets = collections.Counter(), [], []
    spans = []                              # every building: its number, style and where its triangles are (later_towns.py)
    kept, slices = {}, []                   # what of today stands in 1241 too: the churches and the castle
    for gid, fs in B:
        g = [p for kd, p in fs if kd == "G"]
        if not g:
            continue
        big = max(g, key=len)
        x, z = sum(q[0] for q in big) / len(big), sum(q[2] for q in big) / len(big)
        area = sum(abs(sum(a[0] * b[2] - b[0] * a[2] for a, b in zip(p, p[1:] + p[:1]))) / 2 for p in g)
        base, top = min(q[1] for p in g for q in p), max(q[1] for _, p in fs for q in p)
        a = info.get(gid, {})
        st = BYHAND.get(gid[9:13], {}).get("style") if hand_area(x, z) and gid[9:13] in BYHAND else style_of(a, fs, int(a.get("liczbaKondygnacji", "0") or 0), area, x, z)
        if st == "shed" and top - base > 5.5:          # too tall for a shed: somebody lives there
            st = "house"
        stats[st] += 1
        for p in g:
            fd.polygon([((q[0] + HALF) * k, (q[2] + HALF) * k) for q in p], fill=255)
        r = random.Random(gid or str(x))
        hand = BYHAND.get(gid[9:13], {}) if hand_area(x, z) else {}
        near_old = math.hypot(x + 20, z + 10) < 420
        col = r.choice(BLOCK if st == "block" else (OLD if near_old else PLASTER))
        if st == "church": col = (0.60, 0.38, 0.30)
        if st == "castle": col = (0.87, 0.83, 0.74)
        if st == "prison": col = (0.46, 0.30, 0.24)
        if st == "works": col = r.choice([(0.58, 0.38, 0.31), (0.66, 0.66, 0.64), (0.72, 0.70, 0.64), (0.54, 0.36, 0.30)])
        if st == "shed": col = r.choice([(0.70, 0.67, 0.60), (0.55, 0.32, 0.24), (0.62, 0.60, 0.56), (0.76, 0.72, 0.64)])
        j = r.uniform(-0.03, 0.03); col = tuple(min(1, max(0, c + j)) for c in col)
        tile = r.choice(TILE)
        if st == "church": tile = r.choice([(0.46, 0.29, 0.24), (0.42, 0.30, 0.26)])
        col = hand.get("col", col)
        ck = chunks[(int((x + HALF) // CHUNK), int((z + HALF) // CHUNK))]
        was = (len(ck["wall"]), len(ck["roof"]))
        roofs_ = [p for kd, p in fs if kd == "R"]
        flats_ = [p[0][1] for p in roofs_ if max(q[1] for q in p) - min(q[1] for q in p) < 0.5]

        def put_roof(a_, b_, c_, n_, s_, w_, col_, kind_):
            if cross3(b_ - a_, c_ - a_) @ n_ > 0:
                b_, c_ = c_, b_
            for q in (a_, b_, c_):
                ck["roof"].append((*q, *n_, q @ s_, q @ w_, 0, 0, *col_, kind_))
        for kd, p in fs:
            if kd == "G" or hand.get("skip"):
                continue
            P = np.array(p)
            if kd == "R" and st in ("tenement", "arcade", "house", "post"):
                attic(P, r, near_old or st == "post", hand.get("col", col), tile if "roof" not in hand else hand["roof"][0])
            nv = sum((cross3(P[i] - P[0], P[i + 1] - P[0]) for i in range(1, len(P) - 1)), np.zeros(3))
            ln = np.linalg.norm(nv)
            if ln < 1e-4:
                continue
            nv /= ln
            tri = triangulate(P, nv)
            if not tri:
                continue
            if kd == "W" and abs(nv[1]) < 0.4:
                u = cross3([0, 1, 0], nv); u /= np.linalg.norm(u)
                U = P @ u; U -= U.min(); V = P[:, 1] - base
                tops = [v for v in V if v > (0.3 if st == "church" or V.min() < 1.0 else V.min() + 0.3)] or [0.0]
                Q = P.copy(); Q[P[:, 1] < base + 0.05, 1] -= 1.6      # down into the ground, so nothing floats
                c = col
                if "copper" in hand and P[:, 1].min() > base + hand["copper"] and hand["copper"] < 30:
                    c = (0.52, 0.66, 0.60)
                if "white" in hand and any(nv[0] * SIDES[q][0] + nv[2] * SIDES[q][1] > 0.8 for q in hand["white"]):
                    c = (0.90, 0.88, 0.83)
                if "top" in hand and U.max() > 3.0 and any(nv[0] * SIDES[q][0] + nv[2] * SIDES[q][1] > 0.72 for q in hand["top"][2]):
                    i0, i1 = int(np.argmin(U)), int(np.argmax(U))
                    parapets.append([hand["top"][0], *[round(float(q), 2) for q in (P[i0, 0], P[i0, 2], P[i1, 0], P[i1, 2], base + min(tops), nv[0], nv[2])], *hand["col"], *hand["top"][1]])
                if st == "prison" and U.max() > 2.5 and max(tops) - min(tops) < 0.4 and any(abs(base + max(tops) - q) < 0.5 for q in flats_):
                    i0, i1 = int(np.argmin(U)), int(np.argmax(U))
                    parapets.append(["merlons", *[round(float(q), 2) for q in (P[i0, 0], P[i0, 2], P[i1, 0], P[i1, 2], base + max(tops), nv[0], nv[2])], *col, *col])
                UV2 = (U.max(), min(tops) if st != "church" else max(min(tops), 0.62 * max(tops)))
                for t3 in tri:
                    for i in (t3[0], t3[2], t3[1]):
                        ck["wall"].append((*Q[i], *nv, U[i], Q[i, 1] - base, *UV2, *c, STYLES[st] / 16.0))
            else:
                flat = nv[1] > 0.985
                kind = 0.5 if flat else (0.25 if st == "works" else 0.0)
                c = (0.36, 0.36, 0.36) if flat else ((0.42, 0.44, 0.45) if st == "works" else tile)
                if "roof" in hand and not (flat and st == "arcade"):
                    c, kind = hand["roof"]
                if "copper" in hand and P[:, 1].min() > base + hand["copper"]:
                    c, kind = (0.45, 0.60, 0.53), 0.25
                if kd == "W":
                    c, kind = col, 0.75
                s = cross3([0, 1, 0], nv); s = s / np.linalg.norm(s) if np.linalg.norm(s) > 1e-3 else np.array([1.0, 0, 0])
                w = cross3(nv, s)
                low_ = eave_height(P, nv) if st == "church" and kd == "R" and not flat else -99.0
                for t3 in tri:
                    if P[list(t3), 1].min() < low_ - 0.05:            # the caps of the buttresses are stone, the tiles stop at the eave
                        up_, dn_ = cut([P[i] for i in t3], low_)
                        for q in up_: put_roof(*q, nv, s, w, c, kind)
                        for q in dn_: put_roof(*q, nv, s, w, tuple(v * 0.86 for v in col), 0.75)
                    else:
                        put_roof(P[t3[0]], P[t3[1]], P[t3[2]], nv, s, w, c, kind)
                if kd == "R" and 0.2 < nv[1] < 0.985 and st != "prison":
                    over = {"shed": 0.18, "church": 0.32, "works": 0.25, "court": 0.7}.get(st, 0.42)
                    for a_, b_, wa, wb in eaves(p, nv, [o for o in roofs_ if o is not p], over, low_):
                        dn = np.array([0, -0.15, 0]); lip = np.array([0, 0.012, 0])
                        fr = np.array([nv[0], 0, nv[2]]); fr /= np.linalg.norm(fr)
                        put_roof(wa + lip, wb + lip, b_ + lip, nv, s, w, c, kind); put_roof(wa + lip, b_ + lip, a_ + lip, nv, s, w, c, kind)
                        put_roof(a_ + lip, b_ + lip, b_ + dn, fr, s, w, (0.40, 0.38, 0.36), 0.75); put_roof(a_ + lip, b_ + dn, a_ + dn, fr, s, w, (0.40, 0.38, 0.36), 0.75)
                        under = np.array([0, -1.0, 0]); c2 = tuple(v * 0.9 for v in col)
                        put_roof(a_ + dn, b_ + dn, wb + dn, under, s, w, c2, 0.75); put_roof(a_ + dn, wb + dn, wa + dn, under, s, w, c2, 0.75)
        for kd_, w0 in zip(("wall", "roof"), was):
            spans.append((gid, st, kd_, (int((x + HALF) // CHUNK), int((z + HALF) // CHUNK)), w0, len(ck[kd_])))
        if st == "castle" and math.hypot(x - 45, z + 445) < 80 or gid[9:13] in old_town.KEEP and hand or (st == "church" and top - base > 40):
            kept[gid] = "castle" if st == "castle" or gid[9:13] == "FF76" else "church"
        if gid[9:13] == "FF76" and hand:
            kept[gid] = "castle"
        if gid in kept:
            for kd_, w0 in zip(("wall", "roof"), was):
                slices.append((gid, (int((x + HALF) // CHUNK), int((z + HALF) // CHUNK)), kd_, w0, len(ck[kd_])))
        if st in ("church", "castle") and area > 150 and top - base > 9:
            places.append([a.get("nazwa", st), round(x, 1), round(z, 1), round(top - base, 1)])
    print("kinds of building:", dict(stats))
    footm = np.asarray(foot) > 0

    # --- roads in the air: bridges
    decks = []
    low = min([w_["level"] for w_ in sheets if w_["river"]] or [0.0])
    for lay, extra in ((roads, None), (paths, 3.0), (rails, 4.0)):
        for a, p, _ in lay:
            wx = [(q[0], q[1]) for q in p]
            over = "ponad" in a.get("polozenie", "")
            if not over:
                m = [wet[min(n - 1, max(0, int(round((z + HALF) / CELL)))), min(n - 1, max(0, int(round((x + HALF) / CELL))))] for x, z in wx]
                over = sum(m) > 0 and extra != 3.0
            if over:
                land = lambda x, z: max(at(dry, x + i, z + j) for i in (-14, -7, 0, 7, 14) for j in (-14, -7, 0, 7, 14)) if at(dry, x, z) < low + 2.5 else at(dry, x, z)
                ln = np.concatenate([[0], np.cumsum([math.dist(p_, q_) for p_, q_ in zip(wx, wx[1:])])])
                ya, yb = land(*wx[0]), land(*wx[-1])
                decks.append({"w": extra or wid(a) + 3.0, "rail": extra == 4.0, "pts": [[round(x, 2), round(ya + (yb - ya) * float(t / max(ln[-1], 1e-3)) + 0.12, 2), round(z, 2)] for (x, z), t in zip(wx, ln)]})
    # --- Park Roth: the round square on the shore towards ul. Bema, the wooded islet, the concert shell (its place is a guess)
    square, shell, park = [9e9, 9e9, 0.0], [9e9, 9e9, 0.0], {}
    if TOWN:
        pond = max((w_ for w_ in sheets if not w_["river"] and w_["level"] > 2.0), key=lambda w_: len(w_["cells"]))
        pc = np.zeros((n, n), bool)
        for j_, i_ in pond["cells"]:
            pc[i_, j_] = True
        room = ndimage.distance_transform_edt(pc) * CELL
        mid = np.array([np.mean([c[0] for c in pond["cells"]]), np.mean([c[1] for c in pond["cells"]])]) * CELL - HALF
        def shore(tx, tz, back):
            d_ = np.array([tx, tz]) - mid; d_ = d_ / np.linalg.norm(d_)
            for t_ in range(5, 160):
                q = mid + d_ * t_
                if not pc[int((q[1] + HALF) / CELL), int((q[0] + HALF) / CELL)] and at(dry, *q) > pond["level"] + 0.3:
                    q = q + d_ * back
                    return [round(float(q[0]), 1), round(float(q[1]), 1), round(float(math.atan2(-d_[0], -d_[1])), 2)]
            return [float(mid[0]), float(mid[1]), 0.0]
        square, shell = shore(-120, 690, 9.0), shore(-420, 830, 13.0)
        best = None
        for i_, j_ in zip(*np.nonzero(room > 9.0)):
            x_, z_ = j_ * CELL - HALF, i_ * CELL - HALF
            far_ = math.hypot(x_ - square[0], z_ - square[1])
            if best is None or far_ + room[i_, j_] > best[0]:
                best = (far_ + room[i_, j_], x_, z_)
        park = {"square": square, "shell": shell, "isle": [best[1], best[2]], "level": pond["level"]}
    if TOWN:
        print("Park Roth:", park)
    # --- trees
    trees = []

    def tree(x, z, s, kind):
        if abs(x) >= HALF - 4 or abs(z) >= HALF - 4 or (TOWN and ((22 < x < 104 and -470 < z < -372) or math.hypot(x - square[0], z - square[1]) < 16 or math.hypot(x - shell[0], z - shell[1]) < 13 or (0 < x < 46 and 303 < z < 322) or math.hypot(x + 44, z - 321) < 19)):
            return
        i, j = int((z + HALF) * k), int((x + HALF) * k)
        if footm[max(0, i - 3):i + 4, max(0, j - 3):j + 4].any() or busy[i, j]:
            return
        if wet[int(round((z + HALF) / CELL)), int(round((x + HALF) / CELL))]:
            return
        trees.append([round(x, 1), round(z, 1), round(s, 2), kind])
    for a, p, _ in points:
        if "drzewo" in a.get("rodzaj", ""):
            tree(*p[0], rnd.uniform(0.55, 0.95), rnd.choice([0, 1, 1, 2]))
        elif "las" in a.get("rodzaj", ""):
            for _ in range(5):
                tree(p[0][0] + rnd.gauss(0, 7), p[0][1] + rnd.gauss(0, 7), rnd.uniform(0.5, 0.9), rnd.choice([0, 1, 2]))
    for a, p, _ in rows:
        if "rząd" not in a.get("rodzaj", ""):
            continue
        for (x1, z1), (x2, z2) in zip(p, p[1:]):
            d = math.hypot(x2 - x1, z2 - z1)
            for i in range(int(d // 9) + 1):
                f = min(1, i * 9 / max(d, 1e-3)); tree(x1 + (x2 - x1) * f, z1 + (z2 - z1) * f, rnd.uniform(0.6, 0.85), rnd.choice([0, 1]))
    wm = np.asarray(Image.fromarray(wood).resize((600, 600)))
    for i, j in zip(*np.nonzero(wm > 128)):
        if rnd.random() < 0.20:
            tree(j * 4 - HALF + rnd.uniform(-2, 2), i * 4 - HALF + rnd.uniform(-2, 2), rnd.uniform(0.6, 1.1), rnd.choice([0, 0, 1, 2]))
    # lawns between the houses: the map only has the biggest trees, the real town has thousands
    dist_h = ndimage.distance_transform_edt(~footm) / k
    pixel = lambda A, x, z: A[min(TEX - 1, max(0, int((z + HALF) * k))), min(TEX - 1, max(0, int((x + HALF) * k)))]
    keep_clear = [] if not TOWN else [(0, 0, 80), (-50, 320, 26), (398, 130, 26), (404, 186, 48), (-6, 44, 10), (22, -4, 10), (16, 128, 12), (-274, -142, 12), (172, -248, 14), (122, -417, 16), (392, 176, 10), (-196, 748, 10), (-38, 622, 10), (38, 328, 14)]
    free = lambda x, z: all(math.hypot(x - a, z - b) > c for a, b, c in keep_clear) and not (22 < x < 104 and -470 < z < -372)
    lawn = (allt > 200) & (yard < 40) & (walk < 40) & (asphalt < 20) & (cobble < 20) & (dirt < 40) & (garden < 40) & (rail < 20) & (field < 40)
    before = len(trees)
    for i in range(0, 171):
        for j in range(0, 171):
            x, z = -HALF + 14 * i + rnd.uniform(0, 14), -HALF + 14 * j + rnd.uniform(0, 14)
            if rnd.random() < 0.42 and abs(x) < HALF - 6 and abs(z) < HALF - 6 and pixel(lawn, x, z) and pixel(dist_h, x, z) > 5.0 and free(x, z):
                tree(x, z, rnd.uniform(0.40, 0.80), rnd.choice([0, 1, 1, 2]))
    print(len(trees) - before, "trees on the lawns")
    # --- parked cars, crossings, dashes down the middle of the main roads, street names, bus stops
    town_roads = [(a, p) for a, p, _ in on if surf(a) not in soft and a.get("klasaDrogi") != "droga wewnętrzna"]
    key = lambda q: (round(q[0]), round(q[1]))
    nodes = collections.defaultdict(list)
    for a, p in town_roads:
        nodes[key(p[0])].append((a, p)); nodes[key(p[-1])].append((a, p[::-1]))
    node_xy = np.array([q for q, v in nodes.items() if len(v) > 2])
    off_node = lambda x, z, d: np.hypot(node_xy[:, 0] - x, node_xy[:, 1] - z).min() > d
    named = lambda a: " ".join(filter(None, [a.get("ulicaCecha", "ul."), a.get("ulicaNazwa2", ""), a.get("ulicaNazwa1", "")])) if a.get("ulicaNazwa1") else ""
    cars, zebras, dashes, corners, stops = [], [], [], [], []

    def car(x, z, dx, dz):
        """dx, dz = which way it points"""
        if abs(x) > HALF - 30 or abs(z) > HALF - 30 or not free(x, z) or wet[int(round((z + HALF) / CELL)), int(round((x + HALF) / CELL))]:
            return
        for t in (-1.9, 0, 1.9):
            if pixel(dist_h, x + dx * t, z + dz * t) < 1.5 or pixel(rail, x + dx * t, z + dz * t) > 20 or pixel(asphalt, x + dx * t, z + dz * t) > 150:
                return
        if any(math.hypot(x - c[0], z - c[1]) < 2.45 or (abs((x - c[0]) * dz - (z - c[1]) * dx) < 2.1 and math.hypot(x - c[0], z - c[1]) < 4.9) for c in cars[-60:]):
            return
        cars.append([round(x, 2), round(z, 2), round(math.atan2(-dx, -dz), 3), rnd.choices([0, 1, 2], [5, 4, 1])[0]])
    chance = {"droga dojazdowa": 0.17, "droga lokalna": 0.15, "droga zbiorcza": 0.04}
    for a, p in town_roads:
        ch = chance.get(a.get("klasaDrogi"), 0)
        if not ch or a.get("ulicaNazwa1") in ("Długa", "Rynek"):
            continue
        for sgn in (1, -1):
            run, t0 = False, rnd.uniform(0, 5)
            for (x1, z1), (x2, z2) in zip(p, p[1:]):
                d = math.hypot(x2 - x1, z2 - z1)
                if d < 6:
                    continue
                dx, dz = (x2 - x1) / d, (z2 - z1) / d
                t = t0 + 2
                while t < d - 2:
                    if rnd.random() < 0.25:
                        run = rnd.random() < ch
                    if run:
                        o = (wid(a) / 2 + 0.95) * sgn                    # half up on the pavement, facing the way the traffic goes
                        x, z = x1 + dx * t - dz * o, z1 + dz * t + dx * o
                        if off_node(x, z, 12):
                            car(x, z, dx * sgn, dz * sgn)
                    t += rnd.uniform(5.2, 6.4)
    along = len(cars)
    for a, p, h in squares:                                              # car parks
        if a.get("placNazwa1") or surf(a) in soft or len(p) < 4:
            continue
        A_ = abs(sum(q[0] * w_[1] - w_[0] * q[1] for q, w_ in zip(p, p[1:] + p[:1]))) / 2
        if not 250 < A_ < 9000:
            continue
        q0, q1 = max(zip(p, p[1:]), key=lambda e: math.dist(*e))
        d = math.dist(q0, q1); ux, uz = (q1[0] - q0[0]) / d, (q1[1] - q0[1]) / d
        ring = [(q[0], 0, q[1]) for q in p]
        us, vs = [q[0] * ux + q[1] * uz for q in p], [-q[0] * uz + q[1] * ux for q in p]
        v, row = min(vs) + 2.9, 0
        while v < max(vs) - 2.0:
            u = min(us) + 1.6
            while u < max(us) - 1.2:
                x, z = u * ux - v * uz, u * uz + v * ux
                if rnd.random() < 0.26 and all(within(ring, x - uz * t_, z + ux * t_) for t_ in (-2.2, 2.2)):
                    s_ = rnd.choice([1, 1, -1]) * (1 if row % 2 else -1)
                    car(x + rnd.uniform(-.1, .1), z, -uz * s_, ux * s_)
                u += 2.7
            v += 5.1 if row % 2 else 11.4
            row += 1
    big = {"droga główna": 3, "droga zbiorcza": 2, "droga lokalna": 1}
    for q, v in nodes.items():
        if len(v) < 3 or abs(q[0]) > HALF - 40 or abs(q[1]) > HALF - 40:
            continue
        for a, p in v:
            if rnd.random() < (0, 0.35, 0.7, 0.7)[big.get(a.get("klasaDrogi"), 0)]:
                want_, (x, z) = 9.0, p[0]
                for (x1, z1), (x2, z2) in zip(p, p[1:]):
                    d = math.hypot(x2 - x1, z2 - z1)
                    if d >= want_:
                        x, z = x1 + (x2 - x1) * want_ / d, z1 + (z2 - z1) * want_ / d
                        if not any(math.hypot(x - c[0], z - c[1]) < 22 for c in zebras) and pixel(asphalt, x, z) > 200 and not at(dry, x, z) < low + 3.2:
                            zebras.append([round(x, 2), round(z, 2), round(math.atan2(x2 - x1, z2 - z1), 3), wid(a)])
                        break
                    want_ -= d
        nm = {}
        for a, p in v:
            if named(a) and named(a) not in nm:
                nm[named(a)] = math.atan2(p[1][0] - p[0][0], p[1][1] - p[0][1])
        if len(nm) > 1:
            best_ = None
            for t in range(16):
                for rad in (6.0, 7.5, 9.0):
                    x, z = q[0] + math.cos(t * math.tau / 16) * rad, q[1] + math.sin(t * math.tau / 16) * rad
                    if pixel(asphalt, x, z) < 15 and pixel(cobble, x, z) < 15 and pixel(dist_h, x, z) > 0.7 and (best_ is None or rad < best_[2]):
                        best_ = (x, z, rad)
            if best_ and not any(math.hypot(best_[0] - c[0], best_[1] - c[1]) < 14 for c in corners):
                corners.append([round(best_[0], 2), round(best_[1], 2), [[n_, round(t_, 3)] for n_, t_ in list(nm.items())[:2]]])
    for a, p in town_roads:
        if big.get(a.get("klasaDrogi"), 0) >= 2 and surf(a) in hard and sum(math.dist(*e) for e in zip(p, p[1:])) > 25:
            dashes.append([[round(x, 2), round(z, 2)] for x, z in p])
    for a, p, _ in T.layer("OIKM_P"):
        x, z = p[0]
        if "autobus" not in a.get("rodzaj", "") or abs(x) > HALF - 25 or abs(z) > HALF - 25:
            continue
        best_ = None
        for b_, l_ in town_roads:
            for (x1, z1), (x2, z2) in zip(l_, l_[1:]):
                d2 = (x2 - x1) ** 2 + (z2 - z1) ** 2
                t = min(1, max(0, ((x - x1) * (x2 - x1) + (z - z1) * (z2 - z1)) / max(d2, 1e-6)))
                qx, qz = x1 + (x2 - x1) * t, z1 + (z2 - z1) * t
                d = math.hypot(x - qx, z - qz)
                if best_ is None or d < best_[0]:
                    best_ = (d, qx, qz, (x2 - x1) / math.sqrt(d2 + 1e-9), (z2 - z1) / math.sqrt(d2 + 1e-9), wid(b_))
        d, qx, qz, dx, dz, w_ = best_
        side = 1 if (x - qx) * -dz + (z - qz) * dx >= 0 else -1
        if d > 25:
            continue
        x, z = qx - dz * side * (w_ / 2 + 2.6), qz + dx * side * (w_ / 2 + 2.6)
        if pixel(dist_h, x, z) < 1.9 or any(math.hypot(x - q[1], z - q[2]) < 12 for q in stops):
            continue
        nm = re.sub(r",\s*\d+$", "", a.get("nazwa", "")).replace("Racibórz, ", "").strip()
        stops.append([nm, round(x, 2), round(z, 2), round(math.atan2(dz * side, -dx * side), 3)])          # faces the road
    near_stop = lambda c: any(math.hypot(c[0] - q[1], c[1] - q[2]) < 9 for q in stops) or any(math.hypot(c[0] - q[0], c[1] - q[1]) < 6.5 for q in zebras) or any(math.hypot(c[0] - q[0], c[1] - q[1]) < 3.2 for q in corners)
    cars = [c for c in cars if not near_stop(c)]
    blocked = np.array([[c[0], c[1]] for c in cars] + [[q[1], q[2]] for q in stops])
    trees[:] = [t for t in trees if np.hypot(blocked[:, 0] - t[0], blocked[:, 1] - t[1]).min() > 2.6]
    print("%d parked cars (%d along the streets), %d crossings, %d street-name posts, %d bus stops" % (len(cars), along, len(zebras), len(corners), len(stops)))
    # the wall round the prison: its line is a guess, round all its buildings
    from scipy.spatial import ConvexHull
    cells_ = [(q[0], q[2]) for g_, fs in B if "zakład karny" in info.get(g_, {}).get("przewazajacaFunkcjaBudynku", "") for kd, p in fs if kd == "G" for q in p if math.hypot(q[0] + 415, q[2] - 1120) < 190]
    ring = []
    if TOWN and len(cells_) > 2:
        H_ = np.array(cells_); H_ = H_[ConvexHull(H_).vertices]; mid_ = H_.mean(axis=0)
        ring = [q + (q - mid_) / np.linalg.norm(q - mid_) * 5.0 for q in H_]
    jail = []
    for a, b in zip(ring, ring[1:] + ring[:1]):
        m_ = max(1, int(math.dist(a, b) // 4))
        for i in range(m_):
            q0, q1 = a + (b - a) * i / m_, a + (b - a) * (i + 1) / m_
            c = (q0 + q1) / 2
            if abs(c[1]) < HALF - 4 and pixel(asphalt, *c) < 40 and pixel(cobble, *c) < 40 and pixel(dist_h, *c) > 1.0:
                jail.append([round(float(v), 2) for v in (*q0, *q1)])
    gm = np.asarray(Image.fromarray(garden).resize((600, 600)))
    huts = []
    for i, j in zip(*np.nonzero(gm > 200)):
        x, z = j * 4 - HALF, i * 4 - HALF
        if i % 5 == 2 and j % 4 == 1 and rnd.random() < 0.55 and not busy[int((z + HALF) * k), int((x + HALF) * k)]:
            huts.append([round(x + rnd.uniform(-2, 2), 1), round(z + rnd.uniform(-2, 2), 1), round(rnd.choice([0, math.pi / 2]) + rnd.uniform(-.08, .08), 2)])
        elif rnd.random() < 0.05:
            tree(x + rnd.uniform(-2, 2), z + rnd.uniform(-2, 2), rnd.uniform(0.22, 0.36), 1)
    print(len(trees), "trees,", len(huts), "allotment huts,", len(decks), "pieces of bridge")

    # --- names of streets, chimneys, crosses
    streets = collections.defaultdict(list)
    for a, p, _ in roads:
        if a.get("ulicaNazwa1") and any(abs(x) < HALF and abs(z) < HALF for x, z in p):
            nm = " ".join(filter(None, [a.get("ulicaCecha", "ul."), a.get("ulicaNazwa2", "") , a["ulicaNazwa1"]]))
            streets[nm].append([[round(x, 1), round(z, 1)] for x, z in p])
    chim = [[round(p[0][0], 1), round(p[0][1], 1), float(a.get("wysokosc", 25) or 25)] for a, p, _ in tall if "komin" in a.get("rodzaj", "")]
    signs = [[a.get("nazwa", ""), a.get("rodzaj", ""), round(p[0][0], 1), round(p[0][1], 1)] for a, p, _ in marks if "studnia" not in a.get("rodzaj", "")]
    tracks = [[[round(x, 2), round(z, 2)] for x, z in p] for _, p, _ in rails]

    if TOWN:
        ctx = {"HALF": HALF, "CHUNK": CHUNK, "ROOT": ROOT, "at": lambda x, z: at(ground, x, z), "B": B, "chunks": chunks, "kept": kept, "slices": slices, "squares": squares,
                    "town_roads": [(a, p) for a, p, _ in on if surf(a) not in soft and a.get("klasaDrogi") != "droga wewnętrzna"], "trees": trees, "field": field, "low": low}
        old_town.build(ctx)
        later_towns.save({**{k_: v_ for k_, v_ in ctx.items() if k_ not in ("at", "chunks")}, "ground": ground, "CELL": CELL, "wood": wood, "spans": spans, "stacks": stacks, "dormers": dormers,
                          "parapets": parapets, "chunks": {ck: {kd: chunks[ck][kd] if any(s[1] == ck and s[2] == kd for s in slices) else [] for kd in ("wall", "roof")} for ck in chunks}})
        later_towns.build()                 # 1683-1794 and 1920-1945: data/1700.bin, data/1920.bin
    if AREA == "east":                      # 1648, phase 2: data/1648.bin (tools/old_east.py). What it needs is kept in material/, to run it again alone
        old_east.save({"HALF": HALF, "CHUNK": CHUNK, "CELL": CELL, "ROOT": ROOT, "ground": ground, "B": B, "kept": kept, "low": low, "decks": decks,
                       "kept_rows": [(ck, kd, chunks[ck][kd][lo:hi]) for gid, ck, kd, lo, hi in slices],
                       "roads": [(a, p) for a, p, _ in on], "trees": trees, "field": field, "wood": wood, "garden": garden, "water": sheets})
        old_east.build()

    # --- write it all into one file: a list of contents, then the numbers
    blob, toc = io.BytesIO(), {}

    def put(name, data):
        while blob.tell() % 16:
            blob.write(b"\0")
        toc[name] = [blob.tell(), len(data)]; blob.write(data)
    put("ground", ground.astype("<f4").tobytes())
    pics.append(np.asarray(foot.resize((2048, 2048), Image.BOX)))
    for i, pic in enumerate(pics):
        f = io.BytesIO(); Image.fromarray(pic.astype(np.uint8)).save(f, "PNG"); put("pic%d" % i, f.getvalue())
    count = 0
    for (i, j), c in sorted(chunks.items()):
        for kd in ("wall", "roof"):
            if c[kd]:
                arr = np.array(c[kd], dtype="<f4"); count += len(arr) // 3
                # position, normal, uv, uv2, colour: kept apart so the game can load each in one go
                put("%s_%d_%d" % (kd, i, j), np.concatenate([arr[:, 0:3].ravel(), arr[:, 3:6].ravel(), arr[:, 6:8].ravel(), arr[:, 8:10].ravel(), arr[:, 10:14].ravel()]).tobytes())
    head = {"half": HALF, "cell": CELL, "n": n, "h0": H0, "e0": E0, "n0": N0, "chunk": CHUNK, "area": AREA, "origin": [OX, OZ], "toc": toc, "water": sheets, "decks": decks, "trees": trees,
            "huts": huts, "streets": streets, "chimneys": chim, "marks": signs, "tracks": tracks, "places": places, "parapets": parapets, "stacks": stacks, "dormers": dormers, "park": park,
            "cars": cars, "zebras": zebras, "dashes": dashes, "corners": corners, "stops": stops, "jail": jail}
    h = json.dumps(head, ensure_ascii=False, separators=(",", ":")).encode()
    h += b" " * (-(len(h) + 8) % 16)
    os.makedirs(os.path.join(ROOT, "data"), exist_ok=True)
    out = os.path.join(ROOT, "data", "%s.bin" % AREA)
    with open(out, "wb") as f:
        f.write(b"RAC1" + struct.pack("<I", len(h)) + h + blob.getvalue())
    print("%d triangles of buildings, %d streets, %.1f MB -> data/%s.bin" % (count, len(streets), os.path.getsize(out) / 1e6, AREA))
    print("churches and castle:", places)
    print("marks near the middle:", [s for s in signs if abs(s[2]) < 300 and abs(s[3]) < 300])


if __name__ == "__main__":
    main()
