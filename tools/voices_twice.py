#!/usr/bin/env python3
"""Does any recording say a sentence twice, or something that isn't in it? (the voice maker does that now and then, at the end of a line: "Była obozem pracy. ... Była obozem pracy.")
    python3 -I tools/voices_twice.py --work=material/voice_maker --model=<whisper's large-v3-turbo> [--only=pocket]     about ten minutes for all of them; tells what it finds, changes nothing"""
import glob, json, os, re, subprocess, sys, tempfile
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import voices as V
A = dict(a[2:].split("=", 1) for a in sys.argv[1:] if "=" in a)
LINES = os.path.join(A["work"], "lines")
def bare(s): return re.sub(r"[^\w ]", "", s.lower().replace("-", " ")).split()
want = [(en, q, os.path.join(LINES, "%s_%s.mp3" % (V.name_of(en), q[4]))) for en, q in V.wanted().items() if A.get("only", q[0]) == q[0]]
want = [w for w in want if os.path.exists(w[2])]
bad = 0
with tempfile.TemporaryDirectory() as T:
    for i in range(0, len(want), 60):
        part = want[i:i + 60]; fs = []
        for n, (en, q, p) in enumerate(part):
            f = "%s/%d.wav" % (T, n); subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", p, "-ac", "1", "-ar", "16000", f], check=True); fs.append(f)
        subprocess.run(["whisper-cli", "-m", os.path.expanduser(A["model"]), "-l", "pl", "-np", "-nt", "-otxt"] + fs, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        for n, (en, q, p) in enumerate(part):
            got, say = bare(open(fs[n] + ".txt").read()), bare(q[3])
            # a run of two words or more that comes twice, and only once in the text
            j = " %s " % " ".join(got); t = " %s " % " ".join(say); twice = ""
            for k in (6, 5, 4, 3, 2):
                for a in range(len(got) - k + 1):
                    g = " %s " % " ".join(got[a:a + k])
                    if (j.count(g) > max(1, t.count(g))) and len(g) > 9: twice = g.strip(); break
                if twice: break
            if twice or len(got) > len(say) * 1.25 + 3:
                bad += 1; print("LOOK %s %s | says: %s | should: %s" % (q[0], os.path.basename(p), " ".join(got), q[3]), flush=True)
        print("%d of %d" % (min(i + 60, len(want)), len(want)), flush=True)
print("%d to look at" % bad)
