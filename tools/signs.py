"""The three big signs on the grey corner house (scripts/fronts.gd) -> art/signs.jpg. All of it made up: no real firm, no telephone.
   First the plate, out of the game's own pierogi:  tests/game.pl 40 --path . -- --test=plate_picture --nolevel --out=$PWD/material/plate.png
   Then:  python3 -I tools/signs.py   (needs Pillow, and a Mac's fonts)"""
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance
import random, math, os
HERE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
F = "/System/Library/Fonts/Supplemental/"
f = lambda n, s: ImageFont.truetype(F + n, s)
W = 1024
im = Image.new("RGB", (W, 1968), "white")
d = ImageDraw.Draw(im)
def mid(y, t, font, col, x=W // 2, dr=None):
    (dr or d).text((x, y), t, font=font, fill=col, anchor="mm")

# ---- the pierogi: a checked cloth, the plate, a blue foot
r = random.Random(3)
for y in range(0, 984, 41):
    for x in range(0, W, 41):
        a, b = (x // 41) % 2, (y // 41) % 2
        d.rectangle([x, y, x + 40, y + 40], fill=[(247, 243, 233), (168, 190, 224), (70, 112, 178)][a + b])
glow = Image.new("L", (W, 984), 0)
ImageDraw.Draw(glow).rectangle([0, 0, W, 330], fill=238)
glow = glow.filter(ImageFilter.GaussianBlur(46))
im.paste(Image.new("RGB", (W, 984), (252, 241, 214)), (0, 0), glow)
p = Image.open(HERE + "/material/plate.png").convert("RGBA")
p = p.crop(p.getbbox()); p = p.resize((820, int(820 * p.height / p.width)), Image.LANCZOS)
rgb = ImageEnhance.Color(p.convert("RGB")).enhance(0.90); rgb.putalpha(p.getchannel("A")); p = rgb
sh = Image.new("L", (W, 984), 0); sh.paste(p.getchannel("A").point(lambda v: v * 0.55), (128, 208)); sh = sh.filter(ImageFilter.GaussianBlur(20))
im.paste(Image.new("RGB", (W, 984), (40, 34, 40)), (0, 0), sh)
im.paste(p, (102, 180), p)
mid(66, "PIEROGI ZWYCIĘSTWA", f("Rockwell.ttc", 75), (150, 26, 26))
mid(148, "Lepione ręcznie. Większe niż życie.", f("Georgia Bold Italic.ttf", 47), (52, 40, 34))
d.rectangle([0, 868, W, 984], fill=(24, 62, 140))
mid(906, "Kto zje dziesięć, ten obroni miasto!", f("Georgia Bold.ttf", 44), (255, 214, 74))
mid(955, "Racibórz  ·  tu za rogiem  ·  codziennie do ostatniego pieroga", f("Trebuchet MS Bold.ttf", 27), (240, 244, 255))

# ---- the utopek's swimming school
y0 = 984
d.rectangle([0, y0, W, y0 + 492], fill=(228, 242, 240))
for i in range(9):
    y = y0 + 330 + i * 22
    pts = [(x, y + 11 * math.sin(x / 46.0 + i * 1.3)) for x in range(0, W + 8, 8)]
    d.polygon(pts + [(W, y0 + 492), (0, y0 + 492)], fill=(max(0, 60 - i * 5), 150 - i * 9, 160 - i * 8))
cx, cy = 838, y0 + 262                                       # him: a green head with a smile, looking out of the water
d.ellipse([cx - 108, cy - 100, cx + 108, cy + 128], fill=(98, 146, 74), outline=(52, 88, 42), width=6)
for s in (-1, 1):
    d.ellipse([cx + s * 62 - 40, cy - 128, cx + s * 62 + 40, cy - 48], fill=(98, 146, 74), outline=(52, 88, 42), width=6)
    d.ellipse([cx + s * 62 - 25, cy - 113, cx + s * 62 + 25, cy - 63], fill="white")
    d.ellipse([cx + s * 62 - 14, cy - 98, cx + s * 62 + 8, cy - 74], fill=(20, 24, 20))
d.arc([cx - 66, cy - 40, cx + 66, cy + 62], 15, 165, fill=(40, 60, 30), width=8)
for i in range(4):
    y = y0 + 366 + i * 34
    pts = [(x, y + 11 * math.sin(x / 46.0 + (i + 3) * 1.3)) for x in range(640, W + 8, 8)]
    d.polygon(pts + [(W, y0 + 492), (640, y0 + 492)], fill=(40 - i * 6, 126 - i * 12, 138 - i * 10))
d.rectangle([0, y0, W, y0 + 78], fill=(196, 30, 42))
mid(y0 + 39, "Pierwsza lekcja gratis. Druga nie była nikomu potrzebna.", f("Trebuchet MS Bold.ttf", 36), "white")
d.text((44, y0 + 104), "UTOPEK", font=f("Arial Black.ttf", 118), fill=(190, 26, 40))
d.text((48, y0 + 254), "SZKOŁA PŁYWANIA", font=f("Trebuchet MS Bold.ttf", 62), fill=(18, 58, 78))
mid(y0 + 448, "Odra, pod mostem. Proszę wołać trzy razy.", f("Georgia Bold.ttf", 36), "white", 424)

# ---- the town
y0 = 1476
for y in range(492):
    k = y / 491
    d.line([(0, y0 + y), (W, y0 + y)], fill=(int(24 + 190 * k), int(48 + 120 * k), int(96 + 20 * k)))
def house(x, w, h, col, gable):
    b = y0 + 492
    d.rectangle([x, b - h, x + w, b], fill=col)
    if gable: d.polygon([(x - 6, b - h), (x + w + 6, b - h), (x + w // 2, b - h - w * gable)], fill=col)
x = 0
r = random.Random(8)
while x < W:
    w = r.randint(48, 96); house(x, w, r.randint(66, 128), (34, 28, 44), r.choice([0, 0.5, 0.8])); x += w + 2
house(150, 58, 214, (26, 22, 36), 1.3); house(742, 66, 206, (26, 22, 36), 0.9); house(812, 150, 134, (26, 22, 36), 0.7)
d.rectangle([497, y0 + 262, 511, y0 + 492], fill=(26, 22, 36)); d.ellipse([492, y0 + 236, 516, y0 + 268], fill=(26, 22, 36))
for _ in range(70):
    a, b = r.randint(0, W), r.randint(y0 + 392, y0 + 480); d.rectangle([a, b, a + 5, b + 8], fill=(255, 206, 98))
mid(y0 + 92, "RACIBÓRZ", f("Rockwell.ttc", 134), (255, 246, 226))
mid(y0 + 190, "Stoi od ponad dziewięciuset lat.  I stać będzie.", f("Georgia Bold Italic.ttf", 40), (255, 222, 150))

big = Image.new("RGB", im.size, (128, 128, 128)); big.putdata([(128 + r.randint(-9, 9),) * 3 for _ in range(W * 1968)])
im = Image.blend(im, big, 0.05)                               # (printed, and some years in the sun)
im.save(HERE + "/art/signs.jpg", quality=90, optimize=True)
print("art/signs.jpg", os.path.getsize(HERE + "/art/signs.jpg") // 1024, "KB")
