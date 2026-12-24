#!/usr/bin/env python3
"""What tests/lodges.sh found -> scripts/data/lodges.gd: an armoury near where each stage begins (the last one still does if it's near enough), and an inn or two for each story."""
import glob, math, os, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
found = {}
for f in glob.glob(sys.argv[1] + "/*.txt"):
    lv, s = os.path.basename(f)[:-4].rsplit("_", 1)
    found.setdefault(lv, {})[int(s)] = [l.split() for l in open(f) if l.strip()]
NO_INN = {"1943"}                                   # (nobody sits in an inn there)
R_ = {"arms": 4.7, "inn": 6.0}
out = {}
for lv in found:
    got = []
    for s in sorted(found[lv]):
        rows = found[lv][s]
        home = (float(rows[0][5]), float(rows[0][6]))
        for what, near in (("arms", 45.0), ("inn", 130.0)):
            if what == "inn" and (lv in NO_INN or sum(g[0] == "inn" for g in got) >= 2):
                continue
            old = [g for g in got if g[0] == what and math.dist((g[1], g[2]), home) < near]
            if old:
                old[0][5] = s
                continue
            for r in rows:
                p = (float(r[1]), float(r[2]))
                if r[0] == what and all(math.dist(p, (g[1], g[2])) > R_[what] + R_[g[0]] + 1.5 for g in got):
                    got.append([what, p[0], p[1], float(r[3]), s, s])
                    break
            else:
                print("     %s %d: no room for %s near %.0f %.0f" % (lv, s, what, *home))
    for g in got:                                     # (an inn's open whenever you come by)
        if g[0] == "inn":
            g[4], g[5] = 1, 9
    out[lv] = got
order = "fall allotment 1241 1648 maze 1683 1794 haiti 1920 1921 1943 1945 1981 1983 grom pocket hunt beasts dragon brewery".split()
with open(R + "/scripts/data/lodges.gd", "w") as f:
    f.write("extends RefCounted\n## Where the armouries and inns stand (scripts/lodges.gd): [what, x, z, which way the door faces, first stage, last stage]. Written by tests/lodges.sh: run it again after changing a map, or where a stage begins.\nconst OF := {\n")
    for lv in order:
        if out.get(lv):
            f.write('\t"%s": [%s],\n' % (lv, ", ".join('["%s", %.2f, %.2f, %.3f, %d, %d]' % tuple(g) for g in out[lv])))
    f.write("}\n")
print("%d houses in %d levels" % (sum(map(len, out.values())), len(out)))
