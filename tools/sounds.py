#!/usr/bin/env python3
"""Recorded sounds for the game (asked, December 2026: "royalty-free, open source, Creative Commons"): cuts, joins and levels them, material/sounds/*.zip -> data/sounds/ (wav for what's short, mp3 for crowds).
   python3 -I tools/sounds.py        needs ffmpeg and numpy; afterwards: godot --headless --path . --import
The zips are from opengameart.org (SOUNDS.md says whose they are) and have to be downloaded by a person: the site asks programs like Claude not to. How loud: as loud as the sound made in code that it takes the place of
(the loudest tenth of a second, in dB), so sounds_1241.gd LIST needn't change. autoload/sfx.gd plays them."""
import io, os, subprocess, sys, tempfile, zipfile
import numpy as np

HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC, OUT, R = os.path.join(HERE, "material", "sounds"), os.path.join(HERE, "data", "sounds"), 32000
have = {}
for z in sorted(os.listdir(SRC)):
    if z.endswith(".zip"):
        f = zipfile.ZipFile(os.path.join(SRC, z))
        for n in f.namelist():
            if n.lower().endswith((".ogg", ".mp3", ".wav")) and "__MACOSX" not in n:
                have[os.path.basename(n)] = (f, n)


def load(name):
    hits = [k for k in have if k == name or k.startswith(name)] if name not in have else [name]
    if len(hits) != 1:
        sys.exit("%s: %d files called that" % (name, len(hits)))
    f, n = have[hits[0]]
    with tempfile.NamedTemporaryFile(suffix=os.path.splitext(n)[1]) as t:
        t.write(f.read(n)); t.flush()
        raw = subprocess.run(["ffmpeg", "-v", "error", "-i", t.name, "-ac", "1", "-ar", str(R), "-f", "f32le", "-"], capture_output=True, check=True).stdout
    return np.frombuffer(raw, np.float32).astype(np.float64)


def env(x, w=160):
    n = max(1, len(x) // w)
    return np.sqrt(np.mean(x[:n * w].reshape(n, w) ** 2, axis=1)) if len(x) >= w else np.array([np.sqrt(np.mean(x ** 2))])


def trim(x, quiet=0.03, tail=0.12):
    """from where it begins to where it's died away"""
    e = env(x); on = np.nonzero(e > e.max() * quiet)[0]
    a, b = max(0, on[0] * 160 - 64), min(len(x), on[-1] * 160 + int(tail * R))
    y = x[a:b].copy(); k = min(int(0.05 * R), len(y) // 3)
    y[-k:] *= np.linspace(1, 0, k) ** 2
    return y


def level(x, db):
    """the loudest tenth of a second as loud as that, the peaks bent and not cut"""
    w = min(len(x), R // 10); c = np.cumsum(np.concatenate([[0], x ** 2]))
    x = x * 10 ** (db / 20) / np.sqrt(((c[w:] - c[:-w]) / w).max() + 1e-12)
    return np.where(np.abs(x) > 0.7, np.sign(x) * (0.7 + 0.25 * np.tanh((np.abs(x) - 0.7) / 0.25)), x)


def slower(x, k):
    return np.interp(np.arange(0, len(x) - 1, k), np.arange(len(x)), x)


def soft(x, hz):
    """without what's above that: two poles"""
    a = 1 - np.exp(-2 * np.pi * hz / R)
    for _ in range(2):
        y = np.empty_like(x); s = 0.0
        for i, v in enumerate(x):
            s += a * (v - s); y[i] = s
        x = y
    return x


def mix(parts):
    n = max(int(t * R) + len(x) for x, t, g in parts); o = np.zeros(n)
    for x, t, g in parts:
        i = int(t * R); o[i:i + len(x)] += x * g / (np.abs(x).max() + 1e-9)
    return o


def piece(x, a, b, up, down):
    y = x[int(a * R):int(b * R)].copy(); i, j = int(up * R), int(down * R)
    y[:i] *= np.linspace(0, 1, i); y[-j:] *= np.linspace(1, 0, j) ** 1.5
    return y


def ring(x, a, b, over):
    """a piece that goes round without a seam"""
    n, m = int((b - a) * R), int(over * R); y = x[int(a * R):int(b * R) + m]
    k = np.linspace(0, 1, m); o = y[:n].copy(); o[:m] = y[:m] * np.sqrt(k) + y[n:n + m] * np.sqrt(1 - k)
    return o


def save(name, x, mp3=False):
    os.makedirs(OUT, exist_ok=True)
    p = os.path.join(OUT, name + (".mp3" if mp3 else ".wav"))
    enc = ["-c:a", "libmp3lame", "-b:a", "96k"] if mp3 else ["-c:a", "pcm_s16le"]
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "f32le", "-ar", str(R), "-ac", "1", "-i", "-", "-map_metadata", "-1", "-fflags", "+bitexact"] + enc + [p], input=x.astype(np.float32).tobytes(), check=True)
    print("%-12s %5.2f s %5d KB" % (name, len(x) / R, os.path.getsize(p) // 1024))


one = lambda f, db, q=0.03: level(trim(load(f), q), db)
for i in range(1, 11):
    save("clang_%d" % (i - 1), one("sword_clash.%d.ogg" % i, -10.5))
    save("swing_%d" % (i - 1), one("sword.%d.ogg" % i, -10.5, 0.10))
for i, f in enumerate(["wood_hit_03.ogg", "wood_hit_05.ogg", "wood_hit_07.ogg", "wood_hit_08.ogg", "wood_hit_09.ogg", "wood_hammer_01.ogg"]):
    save("thunk_%d" % i, one(f, -12.0))
for i in range(1, 5):
    save("coin_%d" % (i - 1), one("item_coins_0%d.ogg" % i, -9.5)[:int(0.9 * R)])
    save("anvil_%d" % (i - 1), one("hammer_0%d.ogg" % i, -11.0))
for i in range(1, 4):
    save("draw_%d" % (i - 1), one("blade_0%d.ogg" % i, -12.0))
for i, f in enumerate(["metal_hit_01.ogg", "metal_hit_04.ogg", "metal_hit_05.ogg", "bfh1_metal_hit_02.ogg", "bfh1_metal_hit_04.ogg", "metal_sheet_01.ogg"]):          # a bullet on an armoured car
    save("iron_%d" % i, one(f, -10.5))
for i, f in enumerate(["metal_falling_01.ogg", "metal_falling_02.ogg", "bfh1_metal_falling_01.ogg", "bfh1_metal_falling_02.ogg"]):                                       # what comes off a wreck
    save("scrap_%d" % i, one(f, -10.0))
for i, f in enumerate(["metal_close_01.ogg", "metal_open_01.ogg", "lock_open_01.ogg"]):                                                                             # a gun made ready
    save("ready_%d" % i, one(f, -13.0)[:int(0.55 * R)])
for i, f in enumerate(["bfh1_metal_hit_01.ogg", "metal_spring_02.ogg", "metal_hit_02.ogg"]):                                                                        # an empty case on the stones
    save("case_%d" % i, one(f, -16.0)[:int(0.30 * R)])
# an explosion: a low thump, the crack of it, and then stones and earth coming down (over the one made in code)
for i, (thump, crack, a, b) in enumerate([("bang_03.ogg", "cannon_01.ogg", "bfh1_rock_breaking_02.ogg", "bfh1_rock_falling_01.ogg"), ("bang_03.ogg", "cannon_02.ogg", "bfh1_rock_falling_03.ogg", "bfh1_rock_breaking_01.ogg"),
        ("bang_10.ogg", "cannon_04.ogg", "bfh1_rock_falling_09.ogg", "bfh1_rock_breaking_02.ogg")]):
    save("rubble_%d" % i, level(mix([(slower(trim(load(thump)), 0.62), 0.0, 1.0), (slower(trim(load(crack)), 0.72), 0.0, 0.8), (trim(load(a)), 0.45, 0.30), (trim(load(b)), 0.85, 0.24), (trim(load("bfh1_rock_falling_05.ogg")), 1.25, 0.14), (trim(load("bfh1_rock_falling_07.ogg")), 1.5, 0.10)]), -6.5))
# a gate giving way
for i, (a, b, c) in enumerate([("wood_breaking_01.ogg", "wood_breaking_02.ogg", "wood_falling_01.ogg"), ("wood_breaking_02.ogg", "bfh1_wood_breaking_03.ogg", "wood_falling_03.ogg")]):
    save("splinter_%d" % i, level(mix([(slower(trim(load(a)), 0.75), 0.0, 1.0), (trim(load(b)), 0.18, 0.8), (trim(load("wood_cracking_03.ogg")), 0.42, 0.5), (trim(load(c)), 0.55, 0.7), (trim(load("wood_falling_05.ogg")), 0.85, 0.5)]), -9.0))
# crowds (Gregor Quendel, CC BY 4.0)
q = "Gregor Quendel - Crowd Cheering Sounds - %s"
strong, short, soft_, beat, air = [load(q % n) for n in ["03", "04", "05", "08", "10"]]
save("cheer_0", level(piece(strong, 4.0, 15.0, 0.25, 6.0), -9.5), True)
save("cheer_1", level(piece(short, 4.0, 12.5, 0.25, 4.0), -9.5), True)
save("cheer_2", level(piece(soft_, 7.0, 17.0, 0.3, 5.0), -11.0), True)
save("chant_0", level(piece(beat, 4.5, 16.5, 0.6, 3.5), -10.0), True)
save("crowd_0", level(ring(air, 13.0, 27.0, 1.5), -13.5), True)
