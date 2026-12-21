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

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
E0, N0, H0 = 444211.0, 247491.0, 180.0
HALF = 1200.0            # half the width of the map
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
            data = np.fromstring(f.read(), dtype=np.float32, sep=" ")
        nc, nr = int(h["ncols"]), int(h["nrows"])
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


PLASTER = [(0.89, 0.83, 0.68), (0.86, 0.76, 0.58), (0.80, 0.70, 0.58), (0.90, 0.87, 0.80), (0.78, 0.72, 0.64), (0.85, 0.70, 0.58),
           (0.74, 0.76, 0.68), (0.88, 0.80, 0.72), (0.70, 0.66, 0.60), (0.83, 0.79, 0.62), (0.77, 0.63, 0.52), (0.72, 0.74, 0.76)]
BLOCK = [(0.88, 0.86, 0.80), (0.86, 0.80, 0.66), (0.80, 0.84, 0.82), (0.89, 0.82, 0.72), (0.82, 0.80, 0.78)]
TILE = [(0.58, 0.35, 0.27), (0.53, 0.32, 0.25), (0.61, 0.39, 0.30), (0.47, 0.30, 0.25), (0.43, 0.31, 0.27), (0.56, 0.38, 0.30)]
OLD = [(0.47, 0.37, 0.29), (0.70, 0.56, 0.38), (0.56, 0.58, 0.53), (0.72, 0.65, 0.53), (0.60, 0.50, 0.42), (0.76, 0.70, 0.60), (0.62, 0.42, 0.33),
       (0.52, 0.47, 0.42), (0.80, 0.66, 0.47), (0.66, 0.62, 0.55), (0.74, 0.58, 0.50), (0.58, 0.55, 0.47)]
STYLES = {"shed": 0, "house": 1, "tenement": 2, "block": 3, "works": 4, "church": 5, "castle": 6, "arcade": 7, "balconies": 8}
RED, SLATE, METAL, GREY = ((0.60, 0.33, 0.25), 0.0), ((0.27, 0.29, 0.33), 0.12), ((0.47, 0.49, 0.51), 0.25), ((0.62, 0.63, 0.62), 0.25)
WHITE = (0.89, 0.87, 0.81)
# Buildings done from photos (free ones, on Wikimedia Commons). Key: characters 9 to 12 of the building's number.
# style, wall colour, roof, parapet (kind, colour, which sides: n e s w), white: sides that are white plaster on a brick church
BYHAND = {
    # the Rynek, west side, south to north: the mauve house with the sundial, the beige one, the dark one with the arches, the brown one
    "F83C": {"style": "arcade", "col": (0.50, 0.42, 0.44), "roof": RED, "top": ("obelisks", (0.86, 0.84, 0.80), "se")},
    "F846": {"style": "arcade", "col": (0.69, 0.64, 0.55), "roof": RED, "top": ("rounds", (0.88, 0.86, 0.80), "e")},
    "FC43": {"style": "arcade", "col": (0.47, 0.43, 0.37), "roof": RED, "top": ("arches", (0.86, 0.80, 0.66), "en")},
    "F6C3": {"style": "arcade", "col": (0.50, 0.42, 0.35), "roof": RED, "top": ("obelisks", (0.70, 0.62, 0.52), "es")},
    "F76D": {"style": "tenement", "col": (0.50, 0.42, 0.35), "roof": RED, "top": ("obelisks", (0.70, 0.62, 0.52), "e")},
    "F838": {"style": "tenement", "col": (0.72, 0.69, 0.62), "roof": RED},
    "FE7F": {"style": "tenement", "col": (0.80, 0.77, 0.69), "roof": RED},
    "F43F": {"style": "arcade", "col": (0.76, 0.60, 0.32), "roof": RED, "top": ("rounds", (0.84, 0.72, 0.48), "s")},
    # south side
    "F90D": {"style": "arcade", "col": (0.82, 0.80, 0.77), "roof": RED}, "F3F6": {"style": "tenement", "col": (0.83, 0.70, 0.65), "roof": RED},
    "EDEA": {"style": "tenement", "col": (0.80, 0.74, 0.68), "roof": RED}, "EDEB": {"style": "tenement", "col": (0.84, 0.72, 0.68), "roof": RED},
    "F604": {"style": "tenement", "col": (0.78, 0.72, 0.65), "roof": RED},
    # east side: flats from the 1960s
    "FB72": {"style": "balconies", "col": (0.90, 0.83, 0.58)}, "EB37": {"style": "balconies", "col": (0.80, 0.77, 0.70)}, "F775": {"style": "balconies", "col": (0.66, 0.59, 0.47)},
    "FAB0": {"style": "balconies", "col": (0.64, 0.57, 0.45)}, "F76E": {"style": "balconies", "col": (0.70, 0.64, 0.53)}, "F6B0": {"style": "balconies", "col": (0.83, 0.79, 0.74)},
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
SIDES = {"n": (0, -1), "e": (1, 0), "s": (0, 1), "w": (-1, 0)}


def style_of(at, faces, storeys, area, x, z):
    f = (at.get("funkcjaSzczegolowaBudynku", "") + " " + at.get("przewazajacaFunkcjaBudynku", "")).lower()
    if re.search("kości|kaplic|klasztor|sakral|religij", f):
        return "church"
    if any(math.hypot(x - cx, z - cz) < r and area > 200 for cx, cz, r in ((66, 118, 34), (-170, -108, 30))):
        return "church"                 # the Assumption, and the old Dominican nuns' church that's now the museum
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
    want = [n for n in zipfile.ZipFile(lod).namelist() if re.search(r"M-34-61-C-(b-4|d-2)-|M-34-61-C-(b-3|d-1)-[24]", n)]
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

    # --- buildings
    chunks = collections.defaultdict(lambda: {"wall": [], "roof": []})
    foot = Image.new("L", (TEX, TEX), 0); fd = ImageDraw.Draw(foot); k = TEX / (2 * HALF)
    stats, places, parapets = collections.Counter(), [], []
    for gid, fs in B:
        g = [p for kd, p in fs if kd == "G"]
        if not g:
            continue
        big = max(g, key=len)
        x, z = sum(q[0] for q in big) / len(big), sum(q[2] for q in big) / len(big)
        area = sum(abs(sum(a[0] * b[2] - b[0] * a[2] for a, b in zip(p, p[1:] + p[:1]))) / 2 for p in g)
        base, top = min(q[1] for p in g for q in p), max(q[1] for _, p in fs for q in p)
        a = info.get(gid, {})
        st = BYHAND.get(gid[9:13], {}).get("style") if math.hypot(x, z + 200) < 420 and gid[9:13] in BYHAND else style_of(a, fs, int(a.get("liczbaKondygnacji", "0") or 0), area, x, z)
        stats[st] += 1
        for p in g:
            fd.polygon([((q[0] + HALF) * k, (q[2] + HALF) * k) for q in p], fill=255)
        r = random.Random(gid or str(x))
        hand = BYHAND.get(gid[9:13], {}) if math.hypot(x, z + 200) < 420 else {}
        near_old = math.hypot(x + 20, z + 10) < 420
        col = r.choice(BLOCK if st == "block" else (OLD if near_old else PLASTER))
        if st == "church": col = (0.60, 0.38, 0.30)
        if st == "castle": col = (0.87, 0.83, 0.74)
        if st in ("tenement", "block") and area > 180 and math.hypot(x + 130, z - 645) < 75: col = (0.60, 0.37, 0.30)     # the old hospital: red clinker brick
        if st == "works": col = r.choice([(0.58, 0.38, 0.31), (0.66, 0.66, 0.64), (0.72, 0.70, 0.64), (0.54, 0.36, 0.30)])
        if st == "shed": col = r.choice([(0.70, 0.67, 0.60), (0.55, 0.32, 0.24), (0.62, 0.60, 0.56), (0.76, 0.72, 0.64)])
        j = r.uniform(-0.03, 0.03); col = tuple(min(1, max(0, c + j)) for c in col)
        tile = r.choice(TILE)
        if st == "church": tile = r.choice([(0.46, 0.29, 0.24), (0.42, 0.30, 0.26)])
        col = hand.get("col", col)
        ck = chunks[(int((x + HALF) // CHUNK), int((z + HALF) // CHUNK))]
        for kd, p in fs:
            if kd == "G" or hand.get("skip"):
                continue
            P = np.array(p)
            nv = sum((np.cross(P[i] - P[0], P[i + 1] - P[0]) for i in range(1, len(P) - 1)), np.zeros(3))
            ln = np.linalg.norm(nv)
            if ln < 1e-4:
                continue
            nv /= ln
            tri = triangulate(P, nv)
            if not tri:
                continue
            if kd == "W" and abs(nv[1]) < 0.4:
                u = np.cross([0, 1, 0], nv); u /= np.linalg.norm(u)
                U = P @ u; U -= U.min(); V = P[:, 1] - base
                tops = [v for v in V if v > 0.3] or [0.0]
                Q = P.copy(); Q[P[:, 1] < base + 0.05, 1] -= 1.6      # down into the ground, so nothing floats
                c = col
                if "copper" in hand and P[:, 1].min() > base + hand["copper"] and hand["copper"] < 30:
                    c = (0.52, 0.66, 0.60)
                if "white" in hand and any(nv[0] * SIDES[q][0] + nv[2] * SIDES[q][1] > 0.8 for q in hand["white"]):
                    c = (0.90, 0.88, 0.83)
                if "top" in hand and U.max() > 3.0 and any(nv[0] * SIDES[q][0] + nv[2] * SIDES[q][1] > 0.72 for q in hand["top"][2]):
                    i0, i1 = int(np.argmin(U)), int(np.argmax(U))
                    parapets.append([hand["top"][0], *[round(float(q), 2) for q in (P[i0, 0], P[i0, 2], P[i1, 0], P[i1, 2], base + min(tops), nv[0], nv[2])], *hand["col"], *hand["top"][1]])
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
                s = np.cross([0, 1, 0], nv); s = s / np.linalg.norm(s) if np.linalg.norm(s) > 1e-3 else np.array([1.0, 0, 0])
                w = np.cross(nv, s)
                for t3 in tri:
                    for i in (t3[0], t3[2], t3[1]):
                        ck["roof"].append((*P[i], *nv, P[i] @ s, P[i] @ w, 0, 0, *c, kind))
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
    # --- trees
    trees = []

    def tree(x, z, s, kind):
        if abs(x) >= HALF - 4 or abs(z) >= HALF - 4 or (22 < x < 104 and -470 < z < -372):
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
    head = {"half": HALF, "cell": CELL, "n": n, "h0": H0, "e0": E0, "n0": N0, "chunk": CHUNK, "toc": toc, "water": sheets, "decks": decks, "trees": trees,
            "huts": huts, "streets": streets, "chimneys": chim, "marks": signs, "tracks": tracks, "places": places, "parapets": parapets}
    h = json.dumps(head, ensure_ascii=False, separators=(",", ":")).encode()
    h += b" " * (-(len(h) + 8) % 16)
    os.makedirs(os.path.join(ROOT, "data"), exist_ok=True)
    out = os.path.join(ROOT, "data", "centre.bin")
    with open(out, "wb") as f:
        f.write(b"RAC1" + struct.pack("<I", len(h)) + h + blob.getvalue())
    print("%d triangles of buildings, %d streets, %.1f MB -> data/centre.bin" % (count, len(streets), os.path.getsize(out) / 1e6))
    print("churches and castle:", places)
    print("marks near the middle:", [s for s in signs if abs(s[2]) < 300 and abs(s[3]) < 300])


if __name__ == "__main__":
    main()
