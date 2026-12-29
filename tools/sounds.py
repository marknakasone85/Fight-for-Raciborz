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


for d in [SRC, os.path.join(SRC, "hold-the-line"), os.path.join(SRC, "free-firearm")]:              # and what lies there by itself: Pixabay's, the park, Hold the Line's own cuts of guns, steps and explosions
    for n in sorted(os.listdir(d)) if os.path.isdir(d) else []:
        if n.lower().endswith((".ogg", ".mp3", ".wav")) and "(1)" not in n:
            have[n] = (None, os.path.join(d, n))


def load(name):
    hits = [k for k in have if k == name or k.startswith(name)] if name not in have else [name]
    if len(hits) != 1:
        sys.exit("%s: %d files called that" % (name, len(hits)))
    f, n = have[hits[0]]
    if f is None:
        raw = subprocess.run(["ffmpeg", "-v", "error", "-i", n, "-ac", "1", "-ar", str(R), "-f", "f32le", "-"], capture_output=True, check=True).stdout
        return np.frombuffer(raw, np.float32).astype(np.float64)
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

# ---------------------------------------------------------------- 29 December 2026: real guns, horses, steps, bells and people (Hold the Line's cuts; Pixabay's, downloaded by the owner; the park's field recordings)
def fast(x, hz):
    """without what's below that (wind on the microphone, rumble)"""
    a = 1 - np.exp(-2 * np.pi * hz / R); y = np.empty_like(x); s = 0.0
    for i, v in enumerate(x):
        s += a * (v - s); y[i] = v - s
    return y


def even(x, secs=1.5, most=6.0):
    """somebody close to the microphone and somebody far away nearer to each other in loudness"""
    w = int(secs * R); c = np.cumsum(np.concatenate([[0], np.pad(x ** 2, (w // 2, w - w // 2), mode="reflect")])); e = np.sqrt((c[w:] - c[:-w]) / w)[:len(x)] + 1e-6
    return x * np.clip(np.median(e) / e, 1 / most, most) ** 0.7


def away(x, k=0.35, hz=1400, gap=0.19):
    """out of doors, some way off: the wood or the houses answer, darker each time"""
    return mix([(x, 0.0, 1.0), (soft(x, hz), gap, k), (soft(slower(x, 0.99), hz * 0.6), gap * 2.3, k * 0.5), (soft(x, hz * 0.4), gap * 3.9, k * 0.28)])


gun = lambda f, db, n: level(trim(load(f), 0.004, 0.25)[:int(n * R)], db)
for i, f in enumerate(["rifle_near_1.wav", "sniper_near_1.wav", "rifle_near_2.wav", "sniper_near_2.wav"]):
    save("rifle_%d" % i, gun(f, -11.0, 1.5))
for i in range(4):
    save("mg_%d" % i, gun("mg_near_%d.wav" % (i + 1), -11.5, 0.9))
    save("ak_%d" % i, gun("ak_near_%d.wav" % (i + 1), -11.5, 0.9))
for i in range(3):
    save("pistol_%d" % i, gun("pistol_near_%d.wav" % (i + 1), -13.0, 0.8))
    save("smg_%d" % i, gun("smg_near_%d.wav" % (i + 1), -13.0, 0.8))
for i, (f, t) in enumerate([("mosin.wav", 1.14), ("mosin.wav", 6.10), ("mosin.wav", 10.74), ("m1917.wav", 6.73)]):          # the real thing: a Mosin-Nagant, and an American rifle of 1917
    save("mosin_%d" % i, level(piece(load(f), t - 0.004, t + 1.7, 0.002, 1.1), -11.0))
for i, (f, t) in enumerate([("ppsh.wav", 1.23), ("ppsh.wav", 11.72), ("ppsh.wav", 20.59), ("ppsh_b.wav", 9.04)]):
    save("ppsh_%d" % i, level(piece(load(f), t - 0.004, t + 0.9, 0.002, 0.6), -12.5))
for i in range(2):                                              # the same from a long way off: what's left is the roll of it
    save("rifle_far_%d" % i, level(trim(load("rifle_far_%d.wav" % (i + 1)), 0.01, 0.3), -10.0))
    save("mg_far_%d" % i, level(trim(load("mg_far_%d.wav" % (i + 1)), 0.01, 0.3), -10.0))
    save("ak_far_%d" % i, level(trim(load("ak_far_%d.wav" % (i + 1)), 0.01, 0.3), -10.0))
    save("rocket_%d" % i, level(piece(load("rocket_close_%d.wav" % (1 + 3 * i)), 0.0, 2.6, 0.002, 1.4), -9.0))
powder = trim(load("freesound_community-musket-explosion"), 0.01, 0.4)
guns = [trim(load(f), 0.01, 0.3) for f in ["universfield-cannon-shot", "universfield-powerful-cannon"]]
for i, k in enumerate([1.0, 0.92, 1.09]):                       # a musket: the flash in the pan, the bang, and the hill behind answering
    save("musket_%d" % i, level(mix([(slower(powder, k), 0.0, 1.0), (soft(slower(powder, k * 0.94), 700), 0.30 + 0.05 * i, 0.22), (soft(slower(powder, 0.86), 400), 0.72, 0.10)]), -7.0))
for i in range(2):
    save("cannon_%d" % i, level(mix([(slower(guns[i], 0.88), 0.0, 1.0), (slower(trim(load("howitzer_short_%d.wav" % (i + 1)), 0.01), 0.9), 0.02, 0.7), (soft(slower(guns[1 - i], 0.7), 350), 0.55, 0.22)]), -4.5))
for i in range(3):                                              # a shell or a grenade (the stones coming down are "rubble")
    save("blast_%d" % i, level(mix([(slower(trim(load("cannon_%d.wav" % (i + 1)), 0.01), 0.85), 0.0, 1.0), (slower(trim(load("howitzer_short_%d.wav" % (i + 1)), 0.01), 0.80), 0.01, 0.85), (soft(slower(trim(load("bang_%d.wav" % (i + 3)), 0.01), 0.55), 500), 0.0, 0.7)]), -5.5))
for i, f in enumerate(["distant_1.wav", "distant_2.wav", "howitzer.wav"]):
    save("faraway_%d" % i, level(soft(slower(trim(load(f), 0.01, 0.4), 0.8), 420), -9.0))
save("reload_0", one("rifle.wav", -13.0, 0.02)); save("reload_1", one("rifle_b.wav", -13.0, 0.02)); save("reload_2", one("pistol.wav", -14.0, 0.02))
# bows
tw = trim(load("djartmusic-arrow-twang"), 0.01); rel = trim(load("freesound_community-bow-release"), 0.05); sw = trim(load("djartmusic-arrow-swish"), 0.02)
for i, k in enumerate([1.0, 0.92, 1.08]):
    save("twang_%d" % i, level(mix([(slower(tw, k), 0.0, 1.0), (rel, 0.0, 0.5), (slower(sw, k), 0.05, 0.35)]), -8.5))
save("arrows_0", level(trim(load("djartmusic-many-arrows"), 0.02), -10.0))
# horses: four single beats out of a trot, a neigh
hv = fast(load("freesound_community-clatter-of-hooves"), 90); e = env(hv, 320); at = []
for j in np.argsort(-e):
    if len(at) < 4 and 1.5 * R < j * 320 < len(hv) - 0.6 * R and all(abs(j - k) > 26 for k in at): at.append(int(j))
for i, j in enumerate(sorted(at)):
    save("hoof_%d" % i, level(piece(hv, j * 0.01 - 0.02, j * 0.01 + 0.27, 0.004, 0.17), -10.5))
hf = [level(piece(hv, j * 0.01 - 0.02, j * 0.01 + 0.27, 0.004, 0.17), -10.5) for j in sorted(at)]
save("neigh_0", level(mix([(piece(load("dragon-studio-horse-neigh"), 0.0, 2.15, 0.05, 0.3), 0.0, 1.0), (hf[0], 1.55, 0.45), (hf[1], 1.78, 0.5), (hf[2], 2.15, 0.35)]), -8.5))          # and it stamps
for i, (a, b) in enumerate([(0.0, 4.2), (7.8, 12.2), (18.4, 22.8)]):
    save("howl_%d" % i, level(piece(fast(load("Wolf_howls"), 150), a, b, 0.35, 1.2), -7.0))
save("cock_0", level(away(piece(load("dragon-studio-rooster"), 0.28, 1.95, 0.01, 0.1)), -7.5))
save("sheep_0", level(away(piece(load("teoglas-sheep"), 0.3, 1.2, 0.02, 0.1), 0.25), -10.0)); save("cow_0", level(away(piece(load("u_jd81cxyq22-cow"), 0.05, 2.0, 0.05, 0.15), 0.3), -10.0))
save("owl_0", level(away(piece(load("freesound_community-owl-hooting"), 0.4, 5.6, 0.05, 0.3), 0.4, 900, 0.27), -8.0)); save("owl_1", level(away(piece(fast(load("freesound_community-tawny-owl"), 250), 1.9, 3.1, 0.05, 0.3), 0.4, 1200, 0.31), -8.0))
save("owl_2", level(away(piece(fast(load("freesound_community-tawny-owl"), 250), 7.0, 8.7, 0.1, 0.2), 0.4, 1200, 0.31), -8.0))
bl = fast(load("jasonlee3071-church"), 60)
save("bell_0", level(piece(bl, 0.72, 3.65, 0.003, 1.4), -9.0)); save("bell_1", level(piece(bl, 6.72, 9.5, 0.003, 1.6), -9.0))
# steps
for nm, f, n, db in [("step", "concrete", 5, -16.0), ("step_grass", "grass", 5, -13.0), ("step_snow", "snow", 5, -13.0), ("step_wood", "wood", 4, -12.0), ("step_hall", "stone", 4, -14.0)]:
    for i in range(n):
        k = [x for x in have if x.startswith(f + "_%d." % (i + 1))]
        save("%s_%d" % (nm, i), level(trim(load(k[0]), 0.02, 0.05)[:int(0.45 * R)], db))
save("door_0", one("open.wav", -9.0) if "open.wav" in have else one("metal_open.wav", -9.0))
# what goes on and on
loops = [("engine", "jci21-engine", 2.0, 9.0, -12.0), ("tankengine", "dennish18-tank", 1.0, 8.4, -10.0), ("drone", "drone.ogg", 0.0, 4.2, -10.5), ("helicopter", "helicopter.ogg", 0.0, 7.0, -10.0), ("radio", "radio_noise.ogg", 0.0, 5.2, -15.0),
         ("steam", "freesound_community-steam-engine", 3.0, 15.0, -11.0)]
for nm, f, a, b, db in loops:
    save(nm + "_0", level(ring(load(f), a, b, 0.7), db), True)
save("water_0", level(ring(fast(load("park_ambience_river"), 120), 20.0, 40.0, 2.0), -14.0), True)
save("wind_0", level(ring(load("wind.ogg"), 0.0, 17.5, 2.0), -13.0), True)
save("birds_0", level(ring(fast(load("park_ambience_birds"), 900), 60.0, 95.0, 2.5), -16.0), True)
# people
pan, tt = even(load("freesound_community-029586"), 1.0), load("time-traveling-city"); L = 8.6
save("panic_0", level(ring(pan, 0.6, 9.4, 0.9), -12.0), True); save("panic_1", level(ring(pan, 13.7, 20.2, 0.9), -12.0), True)
a = ring(pan, 26.2, 26.2 + 7.0, 0.8); b = ring(tt, 3.0, 10.0, 0.8); save("panic_2", level(a / a.std() + 0.8 * b / b.std(), -12.0), True)
save("murmur_0", level(ring(even(fast(load("freesound_community-people-talking-in-small"), 110)), 6.0, 34.0, 2.0), -14.5), True)
save("cafe_0", level(ring(even(fast(load("freesound_community-people-talking-at-cafe"), 140)), 20.0, 52.0, 2.0), -16.0), True)
big = load("vishiv-crowd-cheering")
save("cheer_3", level(piece(big, 7.0, 18.0, 0.4, 5.0), -9.5), True)
save("triumph_0", level(mix([(piece(big, 0.0, 30.0, 0.8, 7.0), 0.0, 1.0), (piece(strong, 2.0, min(18.0, len(strong) / R), 1.0, 6.0), 3.0, 0.5), (piece(beat, 4.5, 16.5, 1.5, 3.5), 9.0, 0.45)])[:int(30 * R)], -9.0), True)
pl = piece(fast(load("traian1984-church"), 60), 1.5, 45.5, 0.4, 6.0)          # two churches: one close by, a slower and deeper bell over the roofs
save("peal_0", level(mix([(pl, 0.0, 1.0)] + [(slower(piece(bl, 0.72, 3.65, 0.003, 1.4), 0.70), 1.4 + 3.1 * i, 0.42 if i < 11 else 0.42 - 0.12 * (i - 10)) for i in range(13)])[:int(46 * R)] , -10.0), True)
