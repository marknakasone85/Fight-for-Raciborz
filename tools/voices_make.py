#!/usr/bin/env python3
"""Makes the Polish recordings (data/voices_<level>.bin) with Chatterbox Multilingual (MIT), and has each one written down again by Whisper (MIT) to see that it says what it should.
Not needed to play or change the game: only when lines are new or different. See VOICES.md.
    <python with chatterbox> tools/voices_make.py --work=DIR [--only=1241,fall] [--voice=king] [--most=20] [--pack]
DIR has: tts/ (the voice maker's files), ears/ (whisper), people/dark.mp3 mc.mp3 gosia.mp3 (whose voices), and gets lines/<name>_<mark>.mp3. Stop it whenever you like: it goes on where it was. It also stops by itself above --gb=12 of memory: run it again until nothing is left."""
import difflib, json, os, re, subprocess, sys, time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import voices as V


def arg(n, d=None):
    for a in sys.argv:
        if a.startswith("--%s=" % n):
            return a.split("=", 1)[1]
    return d


WORK = os.path.abspath(arg("work", "voices_work"))
LINES = os.path.join(WORK, "lines")
os.makedirs(LINES, exist_ok=True)
FX = {
    "": "highpass=f=70",
    "cave": "highpass=f=60,aecho=0.8:0.6:70|130|210:0.35|0.22|0.12",
    "radio": "highpass=f=420,lowpass=f=2900,acompressor=threshold=-22dB:ratio=6,volume=1.3",
    "tannoy": "highpass=f=380,lowpass=f=3400,acompressor=threshold=-22dB:ratio=6,aecho=0.8:0.5:110|240:0.35|0.2",
}


def path_of(en, mark):
    return os.path.join(LINES, "%s_%s.mp3" % (V.name_of(en), mark))


def run(*a):
    subprocess.run(list(map(str, a)), check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def person(v):
    """ten seconds of whoever gave the voice, a few half tones higher or lower"""
    base, up = V.VOICES[v][:2]
    out = os.path.join(WORK, "people", "%s_%+.1f.wav" % (base, up))
    if not os.path.exists(out):
        src = os.path.join(WORK, "people", base + ".wav")
        if not os.path.exists(src):
            run("ffmpeg", "-y", "-i", src[:-4] + ".mp3", "-t", "14", "-ac", "1", "-ar", "24000", "-af", "silenceremove=1:0:-45dB,loudnorm=I=-20", src)
        if up == 0.0:
            run("cp", src, out)
        else:                                               # (the shape of the throat goes with it, or it sounds like a cartoon)
            run("rubberband-r3", "-q", "-p", up, src, out)
    return out


def words(n):
    """123 -> sto dwadzieścia trzy (the ears write numbers down in figures)"""
    ones = "zero jeden dwa trzy cztery pięć sześć siedem osiem dziewięć dziesięć jedenaście dwanaście trzynaście czternaście piętnaście szesnaście siedemnaście osiemnaście dziewiętnaście".split()
    tens = "- - dwadzieścia trzydzieści czterdzieści pięćdziesiąt sześćdziesiąt siedemdziesiąt osiemdziesiąt dziewięćdziesiąt".split()
    if n >= 10000:
        return str(n)
    out = [] if n < 1000 else ["tysiąc"] if n < 2000 else [ones[n // 1000], "tysiące" if n < 5000 else "tysięcy"]
    out += [V.HUNDREDS[n // 100 % 10]] if n // 100 % 10 else []
    n %= 100
    out += [ones[n]] if 0 < n < 20 or (n == 0 and not out) else ([tens[n // 10]] + ([ones[n % 10]] if n % 10 else [])) if n else []
    return " ".join(out)


def letters(s):
    s = re.sub(r"(\d) (\d{3})\b", r"\1\2", s)
    s = re.sub(r"\d+", lambda m: words(int(m[0])), s)
    return re.sub(r"[^a-ząćęłńóśźż ]", "", re.sub(r"[-–—]", " ", s.lower())).split()


def like(a, b):
    return difflib.SequenceMatcher(None, "".join(letters(a)), "".join(letters(b))).ratio()


def main():
    want = V.wanted()
    for name, (_lv, _secs, mark, b) in V.read_packs().items():          # what's in the game already is as good as made: out of its own files, if it isn't here
        p = os.path.join(LINES, "%s_%s.mp3" % (name, mark))
        if not os.path.exists(p):
            open(p, "wb").write(b)
    todo = [(en, q) for en, q in want.items() if not os.path.exists(path_of(en, q[4]))
            and (not arg("only") or q[0] in arg("only").split(",")) and (not arg("voice") or q[1] in arg("voice").split(","))]
    if arg("redo"):                                          # --redo=words from some lines, one after another with |: those again, with other luck
        todo = [(en, q) for en, q in want.items() if any(w in q[3] for w in arg("redo").split("|"))]
    todo.sort(key=lambda t: t[1][1])
    if "--each" in sys.argv:                                # one line in every voice, to try them
        todo = [next(t for t in todo[::-1] if t[1][1] == v and (len(t[1][3]) > 45 or v in ("witch", "radio"))) for v in dict.fromkeys(t[1][1] for t in todo)]
    todo = todo[:int(arg("most", 9999))]
    if todo:
        make(todo)
    if "--pack" in sys.argv:
        pack(want)


def make(todo):
    import numpy as np, soundfile as sf, torch
    from chatterbox.mtl_tts import ChatterboxMultilingualTTS
    from transformers import pipeline
    import transformers, logging
    import chatterbox.models.t3.t3 as t3

    def steps(it, **_):                                       # (instead of its progress bar) every sound makes the last ones' notes a little longer, and a Mac keeps all the shorter copies: 30 GB for one long line
        for i, x in enumerate(it):
            if i % 25 == 24 and torch.backends.mps.is_available():
                torch.mps.empty_cache()
            yield x
    t3.tqdm = steps
    transformers.logging.set_verbosity_error()
    transformers.utils.logging.disable_progress_bar()
    dev = arg("device", "mps" if torch.backends.mps.is_available() else "cpu")
    tts = ChatterboxMultilingualTTS.from_local(os.path.join(WORK, "tts"), dev, t3_model="v3")          # (needs Chatterbox from GitHub: the 0.1.7 on PyPI cuts lines short; and setuptools<81 for the watermark)
    ears = pipeline("automatic-speech-recognition", model=os.path.join(WORK, "ears"), device=dev, torch_dtype=torch.float16 if dev == "mps" else torch.float32)
    free = torch.mps.empty_cache if dev == "mps" else (lambda: None)     # (or it keeps 7 GB more with every line, and in an hour the whole Mac crawls)
    think = tts.t3.inference

    def then_free(*a, **k):
        r = think(*a, **k)
        free()
        return r
    tts.t3.inference = then_free
    log = open(os.path.join(WORK, "log.txt"), "a")
    was, t0 = None, time.time()
    for i, (en, (lv, v, much, say, mark)) in enumerate(todo):
        if i and gigabytes() > float(arg("gb", 12)):          # (a Mac keeps memory with every line, more with a long one, and at 30 GB a line takes minutes: start again)
            print("STOPPED at %d: too much memory" % i, flush=True)
            break
        while playing():                                    # (somebody has the game open: it needs the graphics card more than this does)
            time.sleep(10)
        q = V.VOICES[v]
        if v != was:
            tts.prepare_conditionals(person(v), exaggeration=much)
            was = v
        best = (-1.0, None, "")
        for go in range(int(arg("tries", 5))):
            torch.manual_seed(1000 * (go + int(arg("luck", 0))) + int(V.name_of(en)[:6], 16) % 997)
            wav = tts.generate(say, "pl", exaggeration=much, cfg_weight=0.5 if much < 0.7 else 0.35, temperature=0.7 + 0.05 * (go % 5)).squeeze().cpu().numpy()
            free()
            wav = tidy(wav, tts.sr, np)
            if len(wav) < tts.sr * 0.25:
                continue
            heard = ears({"raw": wav.copy(), "sampling_rate": tts.sr}, generate_kwargs={"language": "polish", "task": "transcribe"})["text"]
            free()
            secs, n = len(wav) / tts.sr, len(say)
            k = like(say, heard) - (0.3 if secs > 1.6 + n * 0.115 else 0.0) - (0.2 if secs < n * 0.035 else 0.0)     # (far too long: it went on talking, or fell asleep)
            if k > best[0]:
                best = (k, wav, heard)
            if k > 0.93 or (k > 0.85 and go >= 2) or (k > 0.72 and re.search(r"\d", heard)):          # (a year in figures: which ending he said it with, nobody can tell)
                break
        if best[1] is None:
            print("NOTHING %s: %s" % (v, say), flush=True)
            continue
        tmp = os.path.join(WORK, "now_%s.wav" % os.getpid())
        sf.write(tmp, best[1], tts.sr)
        fx = FX[q[4]] + (",atempo=%.2f" % q[3] if q[3] != 1.0 else "") + ",loudnorm=I=-17:TP=-1.5:LRA=9,aresample=24000"
        run("ffmpeg", "-y", "-i", tmp, "-af", fx, "-ac", "1", "-ar", "24000", "-c:a", "libmp3lame", "-b:a", "40k", "-map_metadata", "-1", path_of(en, mark) + ".part.mp3")
        os.rename(path_of(en, mark) + ".part.mp3", path_of(en, mark))
        log.write(json.dumps([round(best[0], 3), go + 1, v, lv, say, best[2].strip(), en], ensure_ascii=False) + "\n")
        log.flush()
        if best[0] < 0.8 or i % 25 == 0 or "--each" in sys.argv:
            print("%d/%d %4.0f s  %.2f %s%s: %s  <- %s" % (i + 1, len(todo), time.time() - t0, best[0], "LISTEN " if best[0] < 0.8 else "", v, say[:70], best[2].strip()[:70]), flush=True)
    os.path.exists(tmp) and os.remove(tmp)


def gigabytes():
    t = subprocess.run(["top", "-l", "1", "-pid", str(os.getpid()), "-stats", "mem"], capture_output=True, text=True).stdout.split("\n")
    m = re.match(r"(\d+)([MG])", next((x for x in reversed(t) if x.strip()), ""))
    return 0.0 if not m else float(m[1]) / (1.0 if m[2] == "G" else 1000.0)


def playing():
    ps = subprocess.run(["ps", "axo", "command"], capture_output=True, text=True).stdout.split("\n")
    for p in ps:                                              # this game as an app, or any game started with Godot (Goat War Front too); not the tests
        app = re.match(r"/[^\n]*Racib[^\n]*\.app/Contents/MacOS/", p)
        godot = re.match(r"\S*[Gg]odot( |$)", p)
        if (app or godot) and "--headless" not in p and "--test=" not in p and "--import" not in p:
            return True
    return False


def tidy(w, sr, np):
    """no silence at either end, and none longer than 0.7 s in the middle"""
    n = sr // 50
    loud = [float(np.sqrt(np.mean(w[i:i + n] ** 2))) > 0.006 for i in range(0, max(0, len(w) - n), n)]
    if True not in loud:
        return w[:0]
    a, b = loud.index(True), len(loud) - loud[::-1].index(True)
    keep, quiet = [], 0
    for i in range(max(0, a - 3), min(len(loud), b + 6)):
        quiet = 0 if loud[i] else quiet + 1
        if quiet < 35:
            keep.append(w[i * n:(i + 1) * n])
    w = np.concatenate(keep)
    e = min(len(w) // 2, sr // 60)
    w[:e] *= np.linspace(0, 1, e)
    w[-e:] *= np.linspace(1, 0, e)
    return w


def pack(want):
    by = {}
    for en, q in want.items():
        p = path_of(en, q[4])
        if os.path.exists(p):
            secs = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", p], capture_output=True, text=True).stdout)
            by.setdefault(q[0], {})[V.name_of(en)] = (secs, q[4], open(p, "rb").read())
    for lv, got in by.items():
        V.write_pack(lv, got)
        print("%s: %d lines, %.1f minutes, %.1f MB" % (lv, len(got), sum(g[0] for g in got.values()) / 60, os.path.getsize(V.pack_path(lv)) / 1e6))


if __name__ == "__main__":
    main()
