#!/usr/bin/env python3
"""The Polish voices: what's said in the game, who says it, and the recordings.
    python3 -I tools/voices.py --list [level]   every spoken line, with its speaker's voice
    python3 -I tools/voices.py --cast            who has which voice
    python3 -I tools/voices.py --check           has every line a recording that still says what the Polish says?
Making them (needs the voice maker, which isn't part of the game): tools/voices_make.py
The lines are read straight out of the scripts, their Polish out of scripts/data/words.gd. A line's name is its English text; the recordings are in data/voices_<level>.bin."""
import glob, hashlib, json, os, re, struct, sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
STR = r'"((?:[^"\\]|\\.)*)"'

# Real people of today keep their own voices to themselves: their words stay on the screen and nobody says them.
SILENT = ("President Karol Nawrocki", "Karol Nawrocki", "Dominik Tarczyński")


def read(p):
    return open(os.path.join(ROOT, p), encoding="utf-8").read()


def plain(s):
    return re.sub(r"\\(.)", lambda m: {"n": "\n", "t": "\t"}.get(m[1], m[1]), s)


def bare(src):
    """without comments"""
    out = []
    for line in src.split("\n"):
        i, q = 0, False
        while i < len(line):
            if line[i] == "\\" and q:
                i += 1
            elif line[i] == '"':
                q = not q
            elif line[i] == "#" and not q:
                line = line[:i]
                break
            i += 1
        out.append(line)
    return "\n".join(out)


def polish():
    src = bare(read("scripts/data/words.gd"))
    body = src[src.index("const PL := {"):]
    body = body[:body.index("\n}")]
    got = [plain(m[1]) for m in re.finditer(STR, body)]
    assert len(got) % 2 == 0
    return dict(zip(got[::2], got[1::2]))


def closing(s, i):
    """where the bracket at i shuts"""
    d, q = 0, False
    while i < len(s):
        c = s[i]
        if q:
            if c == "\\":
                i += 1
            elif c == '"':
                q = False
        elif c == '"':
            q = True
        elif c in "([{":
            d += 1
        elif c in ")]}":
            d -= 1
            if d == 0:
                return i
        i += 1
    return -1


def parts(s):
    """what's between the commas"""
    out, d, q, a, i = [], 0, False, 0, 0
    while i < len(s):
        c = s[i]
        if q:
            if c == "\\":
                i += 1
            elif c == '"':
                q = False
        elif c == '"':
            q = True
        elif c in "([{":
            d += 1
        elif c in ")]}":
            d -= 1
        elif c == "," and d == 0:
            out.append(s[a:i].strip())
            a = i + 1
        i += 1
    out.append(s[a:].strip())
    return [p for p in out if p]


def face(kinds, n, i, quiet, foes, text):
    """whose face is on the screen while a line of the oath is said (the same choice as _pictures() in scripts/oath.gd)"""
    order = {6: "pan over weapon face other hero", 5: "pan over weapon face hero", 4: "pan weapon face hero", 3: "pan face hero", 2: "face hero"}[n].split()
    what, mid = order[i], len(kinds) // 2
    if what == "over" and not foes:
        what = "other"
    if what == "weapon" and quiet:
        what = "other" if i % 2 == 0 else "face"
    if what == "other":
        return kinds[max(0, mid - 1) if len(kinds) < 5 else mid + 2]
    if what in ("pan", "over"):                       # nobody in particular: one of the men further along
        men = [k for j, k in enumerate(kinds) if j != mid and k not in WOMEN] or kinds
        return men[(i + len(text)) % len(men)] + "~"
    return kinds[mid]


def lines():
    """[(level, who, English)]: who is "" for the one who tells the story, "oath:kind:n" for somebody in the row"""
    out = []

    def add(lv, who, text):
        if text and re.search(r"[a-zA-Z]", text) and not re.search(r"%[ds]", text):
            out.append((lv, who, text))

    files = sorted(glob.glob(os.path.join(ROOT, "scripts", "level*.gd")))
    for f in files:
        lv = os.path.basename(f)[:-3].replace("level_", "")
        src = bare(open(f, encoding="utf-8").read())
        names = {m[1]: plain(m[2]) for m in re.finditer(r"^(?:const|var) ([A-Z_]+) :?= " + STR, src, re.M)}
        names["HELPER"] = "helper"

        def who_of(e):
            m = re.fullmatch(STR, e)
            return plain(m[1]) if m else names.get(e)

        for m in re.finditer(r"\b(_everyone|_tell|screen\.say)\(", src):
            a = parts(src[m.end():closing(src, m.end() - 1)])
            if m[1] == "_tell":
                a = a[1:]
            if len(a) < 2 or who_of(a[0]) in (None, ""):          # (no name: a word of advice on the screen, not somebody talking)
                continue
            for t in re.finditer(r'(==\s*)?' + STR, a[1]):
                if not t[1]:
                    add(lv, who_of(a[0]), plain(t[2]))
        for m in re.finditer(r'"(?:say|after)": \[', src):
            for p in parts(src[m.end():closing(src, m.end() - 1)]):
                a = parts(p[1:-1]) if p.startswith("[") else []
                if len(a) == 2 and who_of(a[0]):
                    add(lv, who_of(a[0]), plain(a[1][1:-1]))
        for m in re.finditer(r'"name": ' + STR + r'[^\n]*?"say": ' + STR, src):
            w = re.search(r'"who": \["(\w+)"', m[0])
            add(lv, "shop:%s:%s" % (w[1] if w else "man", plain(m[1])), plain(m[2]))
        for m in re.finditer(r'"title": ' + STR + r',\s*"text": ' + STR, src):
            add(lv, "", plain(m[2]))
        for m in re.finditer(r'\[Vector2\([^)]*\), ' + STR + ', ' + STR + r'\]', src):                 # what you pass on the way (allotment)
            if m[1]:
                add(lv, plain(m[1]), plain(m[2]))
        for m in re.finditer(r'\[' + STR + r', \["[^\]]*\], \d\]', src):                                # her riddles (hunt)
            add(lv, "The południca", plain(m[1]))
        for m in re.finditer(r'\[(?:\d+(?:\.\d+)?|"\w+"), (' + STR + r'|[A-Z_]{3,}), ' + STR + r'\]', src):      # [[when, who, what], ...]
            w = who_of(m[1])
            if w and " " in m[3] and w in WHO:
                add(lv, w, plain(m[3]))
    rooms = bare(read("scripts/rooms.gd"))                            # the shops you go into, round the Rynek
    for m in re.finditer(r'^(?:\t"(\w+)"|const BREWERY :?=)[: ]*\{"name": ' + STR + r'.*?"say": ' + STR, rooms, re.M | re.S):
        add("level", "shop:%s:%s" % ("today_w" if m[1] in ("bakery", "milkbar", "pharmacy", "restaurant") else "man", plain(m[2])), plain(m[3]))
    add("level", "shop:today_w:The milk bar", plain(re.search(r'else ' + STR + r', "goods"', rooms)[1]))
    cast = bare(read("scripts/data/cast.gd"))
    at = ""
    for ln in cast.split("\n"):
        m = re.match(r'\t"(\w+)": \{', ln)
        if m:
            at = m[1]
        for m in re.finditer(r'\[%s, %s, %s, %s, %s\]' % ((STR,) * 5), ln):
            add(at, "", plain(m[5]))
    oaths = bare(read("scripts/data/oaths.gd"))
    for m in re.finditer(r'\t"(\w+)": \{"who": \[([^\]]*)\][^\n]*?"tone": "(\w+)",\s*"first": \[(.*?)\],\s*"last": \[(.*?)\]\}', oaths, re.S):
        kinds = re.findall(r'"(\w+)"', m[2])
        for said in (m[4], m[5]):
            for i, t in enumerate(re.finditer(STR, said)):
                add(m[1], "oath:%s:%s:%d" % (m[3], face(kinds, len(re.findall(STR, said)), i, m[3] == "quiet", '"foe": []' not in m[0], plain(t[1])), i), plain(t[1]))
    honour = bare(read("scripts/data/honour.gd"))          # when you fall: whoever tells the story
    for t in re.finditer(r'const (?:TITLE|UNDER) := ' + STR, honour):
        add("honour", "", plain(t[1]))
    for m in re.finditer(r'const (?:MONSTERS|QUIET|LINES) := \[([^\]]*)\]', honour):
        for t in re.finditer(STR, m[1]):
            add("honour", "", plain(t[1]))
    for t in re.finditer(r'\t\[' + STR + r', "', honour):
        add("honour", "", plain(t[1]))
    show = bare(read("scripts/show.gd"))
    for m in re.finditer(r'\bshot\(', show):
        a = parts(show[m.end():closing(show, m.end() - 1)])
        if len(a) > 2 and re.fullmatch(STR, a[1]):
            add("show", "", plain(a[1][1:-1]))
    how = bare(read("scripts/harmonia.gd"))                           # how it came to 2032
    for m in re.finditer(r'\bshot\(', how):
        a = parts(how[m.end():closing(how, m.end() - 1)])
        if len(a) > 2 and re.fullmatch(STR, a[1]) and a[1] != '""':
            add("pocket", plain(re.search(r'const PARAGRAPH := ' + STR, how)[1]) if a[0] == "PARAGRAPH" else "", plain(a[1][1:-1]))
    for m in re.finditer(r'^\t\[' + STR + ', ' + STR + r', "[^"]*", "today', how, re.M):      # the Poles on the telephone
        add("pocket", plain(m[1]), plain(m[2]))
    heroes = show[show.index("const HEROES := ["):]
    for ln in heroes[:heroes.index("\n]")].split("\n"):
        t = re.findall(STR, ln)
        if len(t) == 6:
            add("show", "", plain(t[5]))
    for m in re.finditer(r'_leader\(\[[^\]]*\], ' + STR, show):
        add("show", "", plain(m[1]))
    relics = bare(read("scripts/data/relics.gd"))                      # what's true about the things you find
    for m in re.finditer(r'\t"\w+": \[' + STR + ", " + STR + ", " + STR + r'\]', relics):
        add("show", "", plain(m[3]))
    ages = bare(read("scripts/ages.gd"))
    for m in re.finditer(r'"title": ' + STR + r', "text": ' + STR, ages):
        add("ages", "", plain(m[1]))
        add("ages", "", plain(m[2]))
    seen, once = set(), []
    for q in out:
        if q[2] not in seen:
            seen.add(q[2])
            once.append(q)
    return once


WOMEN = ("woman", "today_w", "hwoman")

# A voice: [which of the three people who gave theirs (public domain: see VOICES.md), how much higher in half tones, how much feeling 0..1, slower or faster, what it comes through]
VOICES = {
    "teller":   ["mc", 0.0, 0.45, 0.97, ""],
    "captain":  ["dark", -2.5, 0.70, 1.0, ""],
    "sergeant": ["mc", -3.0, 0.75, 1.0, ""],
    "soldier":  ["dark", 0.0, 0.60, 1.0, ""],
    "soldier2": ["mc", 1.5, 0.60, 1.0, ""],
    "soldier3": ["dark", -1.2, 0.60, 1.0, ""],
    "young":    ["dark", 2.5, 0.65, 1.03, ""],
    "old":      ["mc", -2.0, 0.55, 0.92, ""],
    "old2":     ["dark", -3.5, 0.50, 0.92, ""],
    "priest":   ["mc", -1.0, 0.40, 0.94, ""],
    "holy":     ["dark", -1.8, 0.35, 0.90, ""],
    "king":     ["dark", -4.0, 0.60, 0.97, ""],
    "villain":  ["mc", -4.5, 0.65, 0.97, ""],
    "clerk":    ["mc", 2.6, 0.85, 1.05, ""],
    "leader":   ["mc", -1.5, 0.55, 1.0, ""],
    "woman":    ["gosia", 0.0, 0.55, 1.0, ""],
    "woman2":   ["gosia", -1.5, 0.60, 1.0, ""],
    "girl":     ["gosia", 1.8, 0.60, 1.03, ""],
    "granny":   ["gosia", -3.0, 0.60, 0.93, ""],
    "witch":    ["gosia", -4.0, 0.90, 0.92, "cave"],
    "noon":     ["gosia", 0.8, 0.35, 0.88, "cave"],
    "devil":    ["dark", -5.0, 0.80, 0.94, "cave"],
    "radio":    ["dark", 0.5, 0.50, 1.0, "radio"],
    "tannoy":   ["mc", -0.8, 0.45, 0.96, "tannoy"],
}

# Who has which. Somebody new gets one from the word in their name (GUESS), or else "soldier".
WHO = {
    "": "teller", "helper": "captain", "The captain": "captain", "The captain of the castle": "captain", "Captain Zbroja of the castle": "captain", "Captain Sowa": "captain",
    "Lasota the hunter": "old", "Bartosz, the hajduks' sergeant": "sergeant", "Sergeant Mazur": "sergeant", "Sergeant Kowalczyk": "sergeant", "Lieutenant Rak": "soldier2",
    "Colonel Ostap Hrycenko": "villain", "Captain Black Hryń": "villain", "The Pasha": "villain", "Commander \"Kruk\" of the UPA": "villain", "The Prussian colonel": "king",
    "The Freikorps colonel": "villain", "Colonel Wrona of the riot police": "villain", "Old Kuba": "old2", "Old Kuba, the headman": "old2", "Walenty the forester": "old2", "The Bee Man": "old",
    "Father Melchior": "priest", "Father Ludwik": "priest", "Father Stefan": "priest", "Father Jan": "priest", "The priest": "priest", "A priest with a storm lantern": "priest",
    "Major \"Borsuk\" of GROM": "captain", "Mike, a US Navy SEAL": "soldier2", "Corporal Owen, Royal Marines": "young", "Doctor Ania": "woman", "A small boy": "girl", "The old man of Cazale": "old2", "A woman by the road": "woman2",
    "One of his bodyguards": "villain", "A nurse": "woman", "A nurse from the roundabout": "woman", "A boy from the meadow": "girl", "A woman at the market": "woman2", "The kidnappers' leader": "villain",
    "John Paul II": "holy", "King Jan III Sobieski": "king", "The King's cook": "woman2", "Kasia, who picks berries": "girl", "Teresa, who prints things": "woman", "Bartek the reaper": "soldier3",
    "Cécile, who leads the camp": "woman2", "Captain Morel": "soldier2", "General Capois": "captain", "Kuba, from the next village": "young", "Lieutenant Jan Kowalewski, who breaks codes": "soldier2",
    "Hanka, telephone girl": "girl", "Rozalia, who knows the railway": "woman2", "Wojciech, a miner from Rybnik": "soldier3", "Franek, an engine driver from Racibórz": "sergeant",
    "Hanka, the schoolteacher": "woman", "Petro, their Ukrainian neighbour": "soldier3", "Major \"Jodła\" of the underground": "captain", "Zosia, a messenger": "girl", "Grzegorz, a welder": "soldier3",
    "Ala, a printer": "woman", "Grandmother Ela": "granny", "Olek, the forest ranger": "young", "Mirek, who drives a lorry": "sergeant", "Lena, his apprentice": "girl", "Lena, from the brewery": "girl",
    "Tadeusz, the master brewer": "old", "Mr Zenek": "old", "Your neighbour, pushing the handcart": "old", "Mrs Jadwiga": "granny", "The old woman on the bridge": "granny", "Baba Jaga": "witch",
    "The południca": "noon", "The bies": "devil", "The President of the United States": "leader", "The President, on the station's loudspeakers": "tannoy", "A voice on a loudspeaker": "tannoy",
    "The radio on the handcart": "radio", "The radio in the castle kitchen": "radio", "A German soldier": "soldier2", "Doctor Lis": "woman2", "A neighbour, from under a bed": "granny", "A mushroom picker": "woman2", "A letter, in with the American flour": "woman2",
    "Ania, an engineer": "woman", "Mr Paragraph, from the Commission": "clerk", "Kuba, from London": "soldier2", "Ola, from Paris": "woman2", "Professor Halina, from Kraków": "granny", "Tomek, from San Francisco": "young", "Grandma Trudka, from ul. Długa": "granny", "Mr Alojz, from the allotments": "old", "Somebody on the bridge": "woman", "Uncle's hut": "teller", "At the bottom of the well": "teller", "A French drummer, on the wall": "young", "A young ZOMO man": "young", "A voice in the crowd": "woman2",
    "An old man by the well": "old2", "The blacksmith of Dąbrowa": "sergeant", "The smith": "sergeant", "The driver": "old", "The man with the accordion": "old", "Everybody": "captain",
}
GUESS = [("grandmother", "granny"), ("old man", "old2"), ("woman", "woman"), ("wife", "woman2"), ("Mrs", "granny"), ("captain", "captain"), ("officer", "soldier2"), ("sergeant", "sergeant"), ("guard", "soldier3"),
         ("prisoner", "soldier2"), ("corporal", "young"), ("carter", "old2"), ("sentry", "soldier2")]
MEN = ["soldier", "soldier2", "soldier3", "sergeant", "old", "captain", "young"]


def voice_of(who):
    """[voice, feeling or None]"""
    if any(n in who for n in SILENT):
        return None, None
    if who in WHO:
        return WHO[who], None
    if who.startswith("shop:"):
        kind, name = who.split(":", 2)[1:]
        if name == "The inn":
            return "woman2", None
        if "Ela" in name:
            return "granny", None
        if kind in WOMEN:
            return ["woman", "woman2", "granny"][sum(map(ord, name)) % 3], None
        if kind == "priest":
            return "priest", None
        return ["sergeant", "old", "soldier3", "old2"][sum(map(ord, name)) % 4], None
    if who.startswith("oath:"):
        tone, kind, i = who.split(":")[1:]
        k = kind.rstrip("~")
        much = 0.3 if tone == "quiet" else 0.75
        if k in WOMEN:
            return "woman2" if k == "woman" else "woman", much
        if k == "priest":
            return "priest", much
        if kind.endswith("~"):                        # not the one in the middle, so not his voice either
            return ["soldier2", "old", "sergeant"][(int(i) + len(k)) % 3], much
        return {"trooper": "captain", "captain": "captain", "hussar": "king", "hajduk": "sergeant", "kosynier": "soldier3", "polonais": "young", "indigene": "captain", "legion": "soldier3", "insurgent": "sergeant",
                "partisan": "soldier3", "striker": "soldier3", "brewer": "old", "today": "soldier", "man": "old2"}.get(k, "captain"), much
    for w, v in GUESS:
        if w.lower() in who.lower():
            return v, None
    return "soldier", None


# ---- how it's written, and how it's said
ONES = "zerowy pierwszy drugi trzeci czwarty piąty szósty siódmy ósmy dziewiąty dziesiąty jedenasty dwunasty trzynasty czternasty piętnasty szesnasty siedemnasty osiemnasty dziewiętnasty".split()
TENS = ["", "", "dwudziesty", "trzydziesty", "czterdziesty", "pięćdziesiąty", "sześćdziesiąty", "siedemdziesiąty", "osiemdziesiąty", "dziewięćdziesiąty"]
HUNDREDS = ["", "sto", "dwieście", "trzysta", "czterysta", "pięćset", "sześćset", "siedemset", "osiemset", "dziewięćset"]


def year(n, case):
    """1241 -> tysiąc dwieście czterdziestym pierwszym ("w ... roku", case "ym") or czterdziestego pierwszego ("ego")"""
    def bend(w):
        if case == "y":
            return w
        soft = w.endswith("i")
        return w[:-1] + (("im" if w[-2] in "gk" else "im") if soft and case == "ym" else "iego" if soft and w[-2] in "gk" else "ego" if soft else case)
    low, out = n % 100, (["tysiąc"] if n < 2000 else ["dwa", "tysiące"]) + [HUNDREDS[n // 100 % 10]]
    out += [bend(ONES[low])] if 0 < low < 20 else [bend(TENS[low // 10])] + ([bend(ONES[low % 10])] if low % 10 else [])
    return " ".join(w for w in out if w)


# written one way, said another: the voice maker stumbles over these
SAY = {"Na koń.": "Na koń, panowie!", "My też.": "My też mamy.", "Vertières.": "Wertier.", "Brama płonie.": "Brama płonie!", "Kto dobiegnie, gasi lont.": "Kto dobiegnie, ten gasi lont."}


def spoken(pl):
    """the Polish as somebody would read it out"""
    if pl in SAY:
        return SAY[pl]
    s = pl
    s = s.split(" Dalej, z menu:")[0]                                       # (that's for the screen)
    for a, b in [("św. Jacek", "święty Jacek"), ("św. Anny", "świętej Anny"), ("św. ", "świętego "), ("ul. ", "ulicy "), ("w XIX wieku", "w dziewiętnastym wieku"), ("w XIII wieku", "w trzynastym wieku"), ("XIX wieku", "dziewiętnastego wieku"), ("XIII wieku", "trzynastego wieku"), ("15 sierpnia", "Piętnasty sierpnia"),
                 ("w latach 1725–1727", "od tysiąc siedemset dwudziestego piątego do tysiąc siedemset dwudziestego siódmego roku"), ("21 czerwca", "dwudziestego pierwszego czerwca"), ("sprzed około 2800 lat", "sprzed prawie trzech tysięcy lat"), ("Dżed-Amonet-ius-anch", "Dżed Amonet jus anch"),
                 ("lat 20", "lat dwadzieścia"), ("lat 9", "lat dziewięć"), ("Dywizjonu 303", "Dywizjonu trzysta trzy"), ("O'Hare", "Oher"), ("Jan III", "Jan Trzeci"), ("Jana III", "Jana Trzeciego"),
                 ("Jan Paweł II", "Jan Paweł Drugi"), ("Jana Pawła II", "Jana Pawła Drugiego")]:
        s = s.replace(a, b)

    def y(m):
        before = m[1].lower()
        return m[1] + year(int(m[2]), "ym" if before.strip() == "w" else "ego")
    s = re.sub(r"((?:\b[Ww]|\b[Oo]d|\b[Zz]e?|\bokoło|\bdo|stycz\w+|czerw\w+) )(\d{4})", y, s)
    s = re.sub(r'["„”*]', "", s)
    s = re.sub(r"\b[A-ZĄĆĘŁŃÓŚŹŻ]{2,}\b", lambda m: m[0].lower(), s)
    for a, b in (("Liberty", "Liberti"), ("covid", "kowid"), ("Görlitz", "Gerlitz")):          # (foreign names, as a Pole says them)
        s = s.replace(a, b)
    s = re.sub(r"([.!?])\s*\.\.\.\s*", r"\1 ", s)
    s = re.sub(r"\s*\.\.\.\s*", "… ", s).strip(" …")
    s = re.sub(r"(^|[.!?] )(\w)", lambda m: m[1] + m[2].upper(), s)
    return s if s[-1] in ".!?…" else s + "."


def wanted():
    """{English: [level, voice, feeling, what to say, mark]}: the mark changes when the line or its voice does"""
    pl, out = polish(), {}
    for lv, who, en in lines():
        v, much = voice_of(who)
        if v and en in pl:
            q = VOICES[v]
            much = q[2] if much is None else much
            say = spoken(pl[en])
            out[en] = [lv, v, much, say, hashlib.md5(repr([say, q, much]).encode()).hexdigest()[:8]]
    return out


def name_of(en):
    return hashlib.md5(en.encode()).hexdigest()[:12]


def pack_path(lv):
    return os.path.join(ROOT, "data", "voices_%s.bin" % lv)


def read_packs():
    """{name: [level, seconds, mark, recording]}"""
    out = {}
    for f in glob.glob(pack_path("*")):
        b = open(f, "rb").read()
        assert b[:4] == b"RVOX", f
        n = struct.unpack("<I", b[4:8])[0]
        for k, (at, size, secs, mark) in json.loads(b[8:8 + n]).items():
            out[k] = [os.path.basename(f)[7:-4], secs, mark, b[8 + n + at:8 + n + at + size]]
    return out


def write_pack(lv, got):
    """got: {name: (seconds, mark, recording)}"""
    head, blob = {}, b""
    for k in sorted(got):
        secs, mark, b = got[k]
        head[k] = [len(blob), len(b), round(secs, 2), mark]
        blob += b
    h = json.dumps(head, separators=(",", ":")).encode()
    open(pack_path(lv), "wb").write(b"RVOX" + struct.pack("<I", len(h)) + h + blob)


def main():
    pl = polish()
    all_ = lines()
    if "--check" in sys.argv:
        want, have, bad = wanted(), read_packs(), 0
        for en, q in want.items():
            h = have.pop(name_of(en), None)
            if h is None or h[2] != q[4]:
                bad += 1
                if bad <= 20:
                    print("BAD  %s (%s): %s" % ("no recording" if h is None else "says something older", q[0], q[3][:90]))
        left = re.findall(r"[^\n]*\d[^\n]*", "\n".join(q[3] for q in want.values()))
        for t in left:
            print("BAD  a number nobody can read out: %s" % t[:110])
        print("ok   %d lines, %d recordings nobody needs any more" % (len(want), len(have)))
        print("RESULT", "ALL GOOD" if not bad and not left else "%d PROBLEMS" % (bad + len(left)))
        sys.exit(bool(bad or left))
    if "--cast" in sys.argv:
        by = {}
        for lv, who, en in all_:
            by.setdefault(voice_of(who)[0], {}).setdefault(who if not who.startswith("oath") else "(oath)", []).append(en)
        for v in sorted(by, key=str):
            print("%s: %d lines: %s" % (v, sum(map(len, by[v].values())), "; ".join("%s %d" % (w or "(the teller)", len(t)) for w, t in by[v].items())))
        return
    if "--list" in sys.argv:
        only = sys.argv[sys.argv.index("--list") + 1:]
        n = 0
        for lv, who, en in all_:
            if not only or lv in only:
                print("%s | %s | %s | %s" % (lv, who, en, pl.get(en, "??")))
                n += 1
        miss = [q for q in all_ if q[2] not in pl]
        print("%d lines, %d letters of Polish, %d without Polish" % (n, sum(len(pl.get(q[2], "")) for q in all_), len(miss)))


if __name__ == "__main__":
    main()
