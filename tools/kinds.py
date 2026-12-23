#!/usr/bin/env python3
"""Who comes in which level: reads the levels and the cut-scenes' people, writes scripts/data/kinds.gd (folk.gd ahead() makes them while the town loads).
Run it after giving a level somebody new: python3 -I tools/kinds.py   (--check: only says whether it's up to date)"""
import glob, os, re, sys
os.chdir(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
src = open("scripts/folk.gd").read()
kinds = ["man", "woman", "smith", "monk", "today", "today_w", "soldier", "trooper", "ally", "raider", "archer", "heavy", "rider", "chief", "guard", "bowman", "captain", "utopek", "strzyga", "poludnica",
	"cossack", "musketeer", "ataman", "tatar", "hajduk", "priest", "hero", "leader", "pmuk", "pmjp"] + re.findall(r'^\t"(\w+)": \{', src[src.index("const UNI"):src.index("const DEEL")], re.M)
shared = {n: open("scripts/data/cast.gd").read() for n in [1]}[1] + "\n"
out = []
for p in sorted(glob.glob("scripts/level_*.gd")):
	n = os.path.basename(p)[6:-3]
	if n in ("hud", "story"):
		continue
	t = open(p).read()
	m = re.search(r'^\t"%s": \{(.*?)(?=^\t"\w+": \{|^\})' % n, shared, re.S | re.M)
	t += m.group(1) if m else ""
	out.append('\t"%s": [%s],' % (n, ", ".join('"%s"' % k for k in kinds if '"%s"' % k in t)))
text = ("extends RefCounted\n## Who comes in which level (folk.gd ahead(): made while the town loads). Written from the levels themselves by tools/kinds.py: run it after giving a level somebody new.\n"
	"const OF := {\n" + "\n".join(out) + "\n}\n")
if "--check" in sys.argv:
	same = open("scripts/data/kinds.gd").read() == text
	print("ok   kinds.gd is up to date" if same else "BAD  run tools/kinds.py: a level has somebody new")
	sys.exit(0 if same else 1)
open("scripts/data/kinds.gd", "w").write(text)
