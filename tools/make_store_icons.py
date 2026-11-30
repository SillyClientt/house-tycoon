import math
from PIL import Image, ImageDraw, ImageFont, ImageFilter

S = 1024
OUT = 512
INK = (42, 30, 63)
CREAM = (255, 244, 224)
WHITE = (255, 255, 255)
GOLD = (247, 183, 49)
GOLD_D = (214, 140, 20)
GREEN = (46, 158, 99)
GREEN_L = (120, 214, 140)
COLORS = {
    'Coral': (242, 115, 75), 'Berry': (217, 76, 122), 'Violet': (108, 84, 214), 'Sky': (62, 142, 222),
    'Plum': (66, 50, 128), 'Leaf': (46, 158, 99), 'Sun': (247, 183, 49), 'Cherry': (226, 74, 74),
    'Teal': (35, 168, 158), 'Night': (45, 36, 88)
}
FONT = 'FredokaOne.ttf'
W = 22


def mix(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def background(color):
    img = Image.new('RGB', (S, S), color)
    px = img.load()
    light = mix(color, WHITE, 0.45)
    dark = mix(color, INK, 0.25)
    for y in range(S):
        for x in range(0, S, 1):
            d = math.hypot(x - S * 0.5, y - S * 0.42) / (S * 0.72)
            t = min(d, 1)
            px[x, y] = mix(light, dark, t)
    d = ImageDraw.Draw(img)
    for i in range(14):
        a = i / 14 * math.tau
        r1, r2 = S * 0.12, S * 0.75
        w = 0.06
        pts = [(S / 2, S * 0.42), (S / 2 + math.cos(a - w) * r2, S * 0.42 + math.sin(a - w) * r2), (S / 2 + math.cos(a + w) * r2, S * 0.42 + math.sin(a + w) * r2)]
        overlay = Image.new('L', (S, S), 0)
        ImageDraw.Draw(overlay).polygon(pts, fill=28)
        img.paste(WHITE, (0, 0), overlay)
    return img


def shadow(img, draw_fn):
    sh = Image.new('L', (S, S), 0)
    draw_fn(ImageDraw.Draw(sh), True)
    sh = sh.filter(ImageFilter.GaussianBlur(14))
    off = Image.new('L', (S, S), 0)
    off.paste(sh, (0, 18))
    img.paste(INK, (0, 0), off.point(lambda v: int(v * 0.45)))
    draw_fn(ImageDraw.Draw(img), False)


def text(img, label, y, size=150, fill=WHITE):
    d = ImageDraw.Draw(img)
    f = ImageFont.truetype(FONT, size)
    box = d.textbbox((0, 0), label, font=f, stroke_width=W)
    w = box[2] - box[0]
    while w > S * 0.78:
        size -= 6
        f = ImageFont.truetype(FONT, size)
        box = d.textbbox((0, 0), label, font=f, stroke_width=W)
        w = box[2] - box[0]
    x = (S - w) / 2 - box[0]
    d.text((x, y + 10), label, font=f, fill=INK, stroke_width=W + 4, stroke_fill=INK)
    d.text((x, y), label, font=f, fill=fill, stroke_width=W, stroke_fill=INK)


def coin(d, cx, cy, r, m):
    if m:
        d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=255)
        return
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=GOLD, outline=INK, width=W)
    d.ellipse((cx - r * 0.72, cy - r * 0.72, cx + r * 0.72, cy + r * 0.72), outline=GOLD_D, width=int(W * 0.8))
    f = ImageFont.truetype(FONT, int(r * 0.8))
    box = d.textbbox((0, 0), 'DH', font=f)
    d.text((cx - (box[2] - box[0]) / 2 - box[0], cy - (box[3] - box[1]) / 2 - box[1]), 'DH', font=f, fill=CREAM, stroke_width=8, stroke_fill=GOLD_D)


def bill(d, cx, cy, w, h, m, angle=0):
    pts = [(-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2)]
    c, s = math.cos(angle), math.sin(angle)
    pts = [(cx + x * c - y * s, cy + x * s + y * c) for x, y in pts]
    if m:
        d.polygon(pts, fill=255)
        return
    d.polygon(pts, fill=GREEN_L, outline=INK, width=W)
    r = h * 0.28
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=GREEN, outline=INK, width=int(W * 0.6))


def star(d, cx, cy, r, m, fill=GOLD):
    pts = []
    for i in range(10):
        a = -math.pi / 2 + i * math.pi / 5
        rr = r if i % 2 == 0 else r * 0.48
        pts.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr))
    d.polygon(pts, fill=255 if m else fill, outline=None if m else INK, width=0 if m else W)
    if not m:
        d.line(pts + [pts[0]], fill=INK, width=W, joint='curve')


def rrect(d, box, r, m, fill):
    if m:
        d.rounded_rectangle(box, r, fill=255)
    else:
        d.rounded_rectangle(box, r, fill=fill, outline=INK, width=W)


def sparkle(d, cx, cy, r, m, fill=WHITE):
    pts = []
    for i in range(8):
        a = -math.pi / 2 + i * math.pi / 4
        rr = r if i % 2 == 0 else r * 0.22
        pts.append((cx + math.cos(a) * rr, cy + math.sin(a) * rr))
    if m:
        d.polygon(pts, fill=255)
    else:
        d.polygon(pts, fill=fill)
        d.line(pts + [pts[0]], fill=INK, width=W, joint='curve')


def gift(d, cx, cy, s, m, color):
    rrect(d, (cx - s, cy - s * 0.55, cx + s, cy + s * 0.95), 26, m, color)
    rrect(d, (cx - s * 1.1, cy - s * 0.85, cx + s * 1.1, cy - s * 0.35), 22, m, mix(color, WHITE, 0.2))
    if m:
        return
    d.rectangle((cx - s * 0.16, cy - s * 0.85, cx + s * 0.16, cy + s * 0.95), fill=GOLD, outline=INK, width=W)
    for sign in (-1, 1):
        d.ellipse((cx + sign * s * 0.55 - s * 0.38, cy - s * 1.35, cx + sign * s * 0.55 + s * 0.38, cy - s * 0.8), fill=GOLD, outline=INK, width=W)


def key(d, cx, cy, s, m):
    fill = 255 if m else GOLD
    o = None if m else INK
    w = 0 if m else W
    d.rounded_rectangle((cx - s * 0.2, cy - s * 0.12, cx + s * 1.05, cy + s * 0.12), 20, fill=fill, outline=o, width=w)
    d.rounded_rectangle((cx + s * 0.62, cy, cx + s * 0.82, cy + s * 0.42), 10, fill=fill, outline=o, width=w)
    d.rounded_rectangle((cx + s * 0.88, cy, cx + s * 1.05, cy + s * 0.32), 10, fill=fill, outline=o, width=w)
    d.ellipse((cx - s * 0.95, cy - s * 0.45, cx - s * 0.05, cy + s * 0.45), fill=fill, outline=o, width=w)
    if not m:
        d.ellipse((cx - s * 0.68, cy - s * 0.18, cx - s * 0.32, cy + s * 0.18), fill=mix(GOLD, INK, 0.35), outline=INK, width=int(W * 0.7))


def sofa(d, cx, cy, s, m, color):
    rrect(d, (cx - s * 0.85, cy - s * 0.75, cx + s * 0.85, cy + s * 0.15), 40, m, mix(color, WHITE, 0.15))
    rrect(d, (cx - s * 0.85, cy - s * 0.05, cx + s * 0.85, cy + s * 0.45), 30, m, color)
    rrect(d, (cx - s * 1.15, cy - s * 0.35, cx - s * 0.7, cy + s * 0.55), 34, m, mix(color, INK, 0.15))
    rrect(d, (cx + s * 0.7, cy - s * 0.35, cx + s * 1.15, cy + s * 0.55), 34, m, mix(color, INK, 0.15))
    rrect(d, (cx - s * 0.95, cy + s * 0.5, cx - s * 0.75, cy + s * 0.78), 8, m, INK)
    rrect(d, (cx + s * 0.75, cy + s * 0.5, cx + s * 0.95, cy + s * 0.78), 8, m, INK)
    if not m:
        cr = [(cx - s * 0.35, cy - s * 1.05), (cx - s * 0.2, cy - s * 0.82), (cx, cy - s * 1.1), (cx + s * 0.2, cy - s * 0.82), (cx + s * 0.35, cy - s * 1.05), (cx + s * 0.3, cy - s * 0.72), (cx - s * 0.3, cy - s * 0.72)]
        d.polygon(cr, fill=GOLD)
        d.line(cr + [cr[0]], fill=INK, width=W, joint='curve')


def clipboard(d, cx, cy, s, m):
    rrect(d, (cx - s * 0.75, cy - s * 0.85, cx + s * 0.75, cy + s * 1.0), 40, m, (196, 140, 84))
    rrect(d, (cx - s * 0.58, cy - s * 0.65, cx + s * 0.58, cy + s * 0.85), 20, m, WHITE)
    rrect(d, (cx - s * 0.32, cy - s * 1.02, cx + s * 0.32, cy - s * 0.7), 20, m, (160, 160, 175))
    if m:
        return
    for i in range(3):
        y = cy - s * 0.35 + i * s * 0.38
        d.line((cx - s * 0.4, y, cx - s * 0.25, y + s * 0.12, cx - s * 0.05, y - s * 0.12), fill=GREEN, width=W, joint='curve')
        d.line((cx + s * 0.05, y, cx + s * 0.42, y), fill=(190, 178, 218), width=W)


def bank(d, cx, cy, s, m):
    roof = [(cx - s * 1.05, cy - s * 0.35), (cx, cy - s * 1.0), (cx + s * 1.05, cy - s * 0.35)]
    if m:
        d.polygon(roof, fill=255)
        d.rectangle((cx - s, cy - s * 0.4, cx + s, cy + s * 0.9), fill=255)
        return
    d.rounded_rectangle((cx - s * 1.0, cy + s * 0.62, cx + s * 1.0, cy + s * 0.9), 14, fill=CREAM, outline=INK, width=W)
    for i in range(4):
        x = cx - s * 0.72 + i * s * 0.48
        d.rounded_rectangle((x - s * 0.13, cy - s * 0.3, x + s * 0.13, cy + s * 0.62), 10, fill=WHITE, outline=INK, width=W)
    d.polygon(roof, fill=CREAM)
    d.line(roof + [roof[0]], fill=INK, width=W, joint='curve')
    coin(d, cx, cy - s * 0.55, s * 0.26, False)


def crate(d, cx, cy, s, m):
    rrect(d, (cx - s, cy - s * 0.55, cx + s, cy + s * 0.9), 24, m, (196, 140, 84))
    if m:
        return
    for i in range(3):
        y = cy - s * 0.55 + i * s * 0.48
        d.line((cx - s + W, y + s * 0.48, cx + s - W, y + s * 0.48), fill=INK, width=int(W * 0.6))
    d.line((cx - s * 0.75, cy - s * 0.4, cx + s * 0.75, cy + s * 0.75), fill=mix((196, 140, 84), INK, 0.35), width=W)


def make(name, color, draw_fn, label=None, label_y=650):
    img = background(COLORS[color])
    shadow(img, draw_fn)
    if label:
        text(img, label, label_y)
    img = img.resize((OUT, OUT), Image.LANCZOS)
    img.save(f'out/{name}.png', optimize=True)


import os
os.makedirs('out', exist_ok=True)

make('DoubleCash', 'Leaf', lambda d, m: (bill(d, 450, 360, 360, 190, m, -0.2), bill(d, 560, 420, 360, 190, m, 0.15)), '2X CASH')
make('VIP', 'Sun', lambda d, m: star(d, 512, 380, 270, m, WHITE), 'VIP')
make('Royal', 'Violet', lambda d, m: sofa(d, 512, 420, 240, m, (217, 76, 122)), None)
make('FastRent', 'Sky', lambda d, m: (key(d, 470, 380, 260, m), sparkle(d, 790, 230, 90, m)), '2X RENT')
make('BigGift', 'Berry', lambda d, m: gift(d, 512, 380, 200, m, (108, 84, 214)), 'X3')

make('Starter', 'Berry', lambda d, m: (gift(d, 420, 400, 170, m, (62, 142, 222)), coin(d, 690, 470, 120, m)), 'STARTER')
make('CashS', 'Leaf', lambda d, m: coin(d, 512, 380, 220, m), '+2,500')
make('CashM', 'Leaf', lambda d, m: (bill(d, 512, 470, 420, 200, m), bill(d, 512, 380, 420, 200, m), bill(d, 512, 290, 420, 200, m)), '+12K')
make('CashL', 'Teal', lambda d, m: (crate(d, 512, 420, 260, m), bill(d, 430, 230, 260, 140, m, -0.3), bill(d, 600, 220, 260, 140, m, 0.25)), '+40K')
make('CashXL', 'Sun', lambda d, m: bank(d, 512, 420, 270, m), '+150K')
make('Boost', 'Coral', lambda d, m: (sparkle(d, 512, 360, 250, m, GOLD), sparkle(d, 760, 200, 80, m)), '2X 30 MIN')
make('RentNow', 'Sky', lambda d, m: (key(d, 470, 330, 230, m), coin(d, 700, 470, 110, m)), 'RENT NOW')
make('NewClients', 'Violet', lambda d, m: (clipboard(d, 512, 360, 230, m), sparkle(d, 760, 200, 80, m)), 'NEW!')
print('done')
