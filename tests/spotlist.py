#!/usr/bin/env python3
"""Has every spot where a level tells you to do something a thing of its own?   python3 -I tests/spotlist.py"""
import glob, os, re, sys
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
what = set(re.findall(r'"([^"]+)": "\w+"', re.search(r"const WHAT := \{(.*?)\n?\}\n", open(R + "/scripts/spotart.gd").read(), re.S)[1]))
# built by the level itself, or somebody or something that's standing there anyway
OWN = {"Knock on the shutter", "Open the barn", "Put your shoulder to the wheel", "Turn the lamp on", "Tip the pot over", "Draw water from the castle's well", "Pick the hops", "Pour in the water and the malt", "Throw in the hops",
       "Stir in the honey", "Come with me", "Shoulder a sack of sulphur", "Stuff the sheepskin", "Sew it up", "Give it a face", "Look at the mill", "Open the car door"}
how = set(re.findall(r'"([^"]+)": \["\w+", "\w*"', open(R + "/scripts/doing.gd").read()))          # and a movement for your hands (doing.gd)
bad = 0
for f in sorted(glob.glob(R + "/scripts/level_*.gd")):
    s = open(f).read()
    for t in sorted(set(re.findall(r', "F   ([^"]+)", \d', s))):
        if t not in what and t not in OWN:
            bad += 1
            print("BAD  %s: nothing to see for \"%s\"" % (os.path.basename(f), t))
        if t not in how:
            bad += 1
            print("BAD  %s: the hands do nothing for \"%s\"" % (os.path.basename(f), t))
print("RESULT", "ALL GOOD" if not bad else "%d PROBLEMS" % bad)
sys.exit(bool(bad))
