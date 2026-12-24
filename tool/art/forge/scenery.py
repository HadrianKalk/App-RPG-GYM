"""Building blocks of the story places: sky, ground, walls, furniture, light.

Same rules as `backdrops.py` (240x100, no black outlines, low contrast in the
middle, where the hero stands). `phase()` moves flames, water and particles.
"""
import math
import random

import backdrops as b
import engine as e
from backdrops import FLOOR, H, IRON, W, arch, chain, fill, flame, glow, rect, skull  # noqa: F401
from engine import ell, hexes, line, poly, px, vol  # noqa: F401

WOOD = hexes('150d0c', '2a1a14', '45291c', '654029', '8a5d3a')
DARKWOOD = hexes('0f0b0d', '1c1416', '2d2020', '432f2b', '5e4438')
WARMWOOD = hexes('2c150c', '55290f', '864718', 'bd7429', 'ecae52')
STONE = hexes('12131a', '1e2029', '2f323d', '454955', '626773')
WARMSTONE = hexes('2a1610', '4c2818', '7a4423', 'ac6d34', 'dba258')
BONE = hexes('2a2628', '5d5348', '958567', 'd0c096')
GOLD = hexes('3c220f', '6d451a', 'a8742c', 'e2b65a')
CLOTH = {
    'red': hexes('240a10', '4a1219', '7a1f25', 'a93a33'),
    'blue': hexes('0d1222', '1b2640', '2f4263', '4f6a8c'),
    'green': hexes('10180f', '22331d', '3b5530', '5f7d48'),
    'ochre': hexes('2a190b', '573610', '8f5f20', 'c6943f'),
    'grey': hexes('17171c', '2b2b33', '484852', '6d6d77'),
    'bone': hexes('2c2723', '5c5245', '91836b', 'c4b592'),
    'violet': hexes('160f22', '2c1e40', '493163', '6f4f8b'),
}


def phase():
    return b._phase[0]


def mix(a, c, t):
    return tuple(round(x + (y - x) * t) for x, y in zip(a, c))


def soft(lights, x, y):
    """Light received at a point, falling off gently: 0..1."""
    return min(1, sum(max(0, 1 - math.hypot(x - lx, (y - ly) * 1.1) / (r * 1.25)) ** 1.8 for lx, ly, r in lights))


def lit(mask, cold, warm, lights, lvl, gain=.5, lift=-.1, edge=.1):
    """Cold ramp far from the lights, warm one near them, a blend in between."""
    if not lights:
        fill(mask, cold, lvl)
        return
    half = [mix(cold[min(i, len(cold) - 1)], c, .5) for i, c in enumerate(warm)]
    zones = (set(), set(), set())
    for p in mask:
        g = soft(lights, *p) + (.05 if sum(p) % 2 else 0)
        zones[0 if g < edge + .06 else 1 if g < edge + .24 else 2].add(p)
    for m, ramp, up in zip(zones, (cold, half, warm), (0, lift * .4, lift)):
        fill(m, ramp, lambda x, y, up=up: lvl(x, y) + up + gain * soft(lights, x, y))


def masonry(mask, cold, warm, lights, base=.45, bw=12, bh=6, seed=1):
    """Stone blocks: bevel per block and a random tint."""
    def lvl(x, y):
        row = int(y // bh)
        ox = x + (bw / 2 if row % 2 else 0)
        u, v = ox % bw, y % bh
        tint = random.Random(row * 977 + int(ox // bw) * 31 + seed).uniform(-.09, .09)
        return base + tint + (-.24 if v < 1 or u < 1 else .09 if v < 2 or u > bw - 1 else 0)
    lit(mask, cold, warm, lights, lvl)


def flags(cold, warm, lights, seed=5):
    """Flagstones in perspective, brighter at the front edge."""
    rows = [FLOOR, FLOOR + 2, FLOOR + 5, FLOOR + 9, H + 1]

    def lvl(x, y):
        i = max(j for j in range(4) if y >= rows[j])
        w = 13 + i * 5
        u = (x - W / 2) / (1 + (y - FLOOR) * .035) + (w / 2 if i % 2 else 0)
        tint = random.Random(i * 71 + int(u // w) * 13 + seed).uniform(-.1, .1)
        return .5 + tint + (-.3 if y - rows[i] < 1 and i or u % w < 1 else .1 if y - rows[i] < 2 else 0)
    lit(rect(0, FLOOR, W, H), cold, warm, lights, lvl)
    line(cold[-1], 0, FLOOR, W, FLOOR)


# --- outdoors ----------------------------------------------------------------
def sky(ramp, bottom=FLOOR, curve=1.2, stars=0, seed=1, dith=.9):
    fill(rect(0, 0, W, bottom), ramp, lambda x, y: .03 + .94 * (y / bottom) ** curve, dith)
    r = random.Random(seed)
    for _ in range(stars):
        px((92, 90, 118) if r.random() < .75 else (186, 184, 200), (r.randrange(W), r.randrange(int(bottom * .55))))


def disc(x, y, r, ramp, craters=True):
    """Moon or low sun."""
    fill(ell(x, y, r, r), ramp, lambda a, c: .92 - .032 * math.hypot(a - x - 3, c - y + 3) * 13 / r
         - (.2 if craters and min(math.hypot(a - x + r * .4, c - y - r * .2) - r * .22, math.hypot(a - x - r * .3, c - y + r * .35) - r * .14) < 0 else 0))


def clouds(ramp, bands, seed=1):
    r = random.Random(seed)
    for x, y, w in bands:
        for k in range(3):
            fill(ell(x + r.uniform(-.3, .3) * w, y + k - 1, w * (.5 - .1 * k), 1.6), ramp, lambda a, c: .55 + (y - c) * .2)


def ridge(ramp, y, amp, seed, rough=3, bottom=FLOOR, level=.45):
    """Mountains, hills or a tree line as one hazy layer."""
    r = random.Random(seed)
    f = [(r.uniform(.012, .03) * (1.9 ** k), r.uniform(0, 7), amp / (1.7 ** k)) for k in range(rough + 1)]
    top = [y - sum(a * math.sin(x * w + p) for w, p, a in f) for x in range(W)]
    m = {(x, yy) for x in range(W) for yy in range(max(0, int(top[x])), bottom)}
    fill(m, ramp, lambda x, yy: level + (.28 if yy - top[int(x) % W] < 1.4 else 0) - .006 * (yy - y))
    return top


def ground(cold, warm, lights, seed=3, tufts=None, ruts=False):
    """Beaten earth, brighter at the front."""
    r = random.Random(seed)
    spots = [(r.randrange(W), r.uniform(FLOOR, H), r.uniform(4, 14)) for _ in range(34)]

    def lvl(x, y):
        v = .42 + .012 * (y - FLOOR)
        for sx, sy, sr in spots:
            d = ((x - sx) / sr) ** 2 + ((y - sy) / 1.6) ** 2
            if d < 1:
                v += .13 * (1 if y < sy else -1)
        if ruts:
            for c0 in (-34, 34):
                if abs(x - 120 - c0 * (1 + (y - FLOOR) * .045)) < 2 + (y - FLOOR) * .12:
                    v -= .16
        return v
    lit(rect(0, FLOOR, W, H), cold, warm, lights, lvl)
    line(cold[-2], 0, FLOOR, W, FLOOR)
    if tufts:
        for _ in range(26):
            x, y = r.randrange(W), r.randrange(FLOOR + 1, H)
            for k in range(r.randrange(2, 5)):
                line(tufts[r.randrange(len(tufts))], x + k, y, x + k + r.choice((-1, 0, 1)), y - r.randrange(1, 4))


def water(ramp, y0=FLOOR, y1=H, seed=2, x0=0, x1=W):
    """Still water; the glints walk with the phase."""
    r = random.Random(seed)
    fill(rect(x0, y0, x1, y1), ramp[:-1], lambda x, y: .3 + .014 * (y - y0) + .1 * math.sin(x * .09 + y * 1.7))
    for _ in range(int((x1 - x0) * .2)):
        x, y, n = r.randrange(int(x0), int(x1)), r.randrange(int(y0) + 1, int(y1)), r.randrange(2, 7)
        x += (phase() + _) % 3
        px(ramp[-1] if _ % 3 else ramp[-2], *[(min(x1 - 1, x + k), y) for k in range(n)])


def puddle(cx, cy, rx, ry, ramp, seed=1):
    """Small oval of water on the ground, with moving glints."""
    m = ell(cx, cy, rx, ry)
    fill(m, ramp[:-1], lambda x, y: .3 + .3 * (cy - y) / ry + .08 * math.sin(x * .3))
    r = random.Random(seed)
    for _ in range(int(rx * .6)):
        x, y = int(cx + r.uniform(-rx, rx)) + (phase() + _) % 3, int(cy + r.uniform(-ry, ry))
        px(ramp[-1 if _ % 2 else -2], *[p for p in ((x, y), (x + 1, y), (x + 2, y)) if p in m])


def deadtree(x, y, h, seed, ramp=DARKWOOD, lean=0):
    r = random.Random(seed)

    def grow(x0, y0, ang, length, w):
        x1, y1 = x0 + math.cos(ang) * length, y0 - math.sin(ang) * length
        n = max(2, int(length))
        for i in range(n + 1):
            t = i / n
            cx, cy = x0 + (x1 - x0) * t + math.sin(t * 5 + seed) * .8, y0 + (y1 - y0) * t
            ww = w * (1 - .35 * t)
            for k in range(int(-ww / 2), int(ww / 2 + .99)):
                px(ramp[3] if k >= ww / 2 - 1 and w > 1.5 else ramp[2] if k > -ww / 4 else ramp[1], (cx + k, cy))
        if length > 5:
            for _ in range(2 if w > 1.4 else 1 + (r.random() < .6)):
                grow(x1, y1, ang + r.uniform(-.85, .85), length * r.uniform(.55, .78), w * .62)
    grow(x, y, math.pi / 2 + lean, h * .42, max(2.5, h / 11))


def pine(x, y, h, ramp, seed=0):
    r = random.Random(seed + int(x))
    for i in range(int(h)):
        w = (i / h) * h * .27 * (.7 + .5 * ((i % 6) / 6)) + 1
        fill(rect(x - w, y - h + i, x + w + r.random(), y - h + i + 1), ramp, lambda a, c: .5 + .3 * (a - x) / (w + 1) - (.2 if i % 6 == 0 else 0))


def particles(colours, n, seed, y0=0, y1=FLOOR, drift=2, fall=3, size=1):
    """Ash, embers, snow or motes, each phase a little further."""
    r = random.Random(seed)
    for _ in range(n):
        x, y, s = r.randrange(W), r.randrange(y0, y1), r.random()
        x, y = (x + drift * phase()) % W, y0 + (y - y0 + fall * phase()) % (y1 - y0)
        c = colours[int(s * len(colours))]
        px(c, (x, y), *(((x, y + 1),) if size > 1 and s > .5 else ()))


def mist(ramp, y, h, density=.5, seed=1):
    """Checkered bands that never hide what is behind."""
    r = random.Random(seed)
    waves = [(r.uniform(.02, .06), r.uniform(0, 7)) for _ in range(3)]
    for x in range(W):
        v = sum(math.sin(x * w + p) for w, p in waves) / 3
        for yy in range(int(y - h * (.6 + .4 * v)), int(y + h * .3)):
            if (x + yy) % 2 == 0 and math.sin(x * .13 + yy * 1.9) + math.sin(x * .05 - yy) < density * 4 - 2:
                px(ramp[(x // 14 + yy // 2) % len(ramp)], (x, yy))


# --- buildings ---------------------------------------------------------------
def planks(mask, lights, ramp=WOOD, warm=WARMWOOD, base=.42, w=9, across=False, seed=1):
    """Boards with grain, seams and a few nails."""
    def lvl(x, y):
        u, v = (y, x) if across else (x, y)
        i = int(u // w)
        t = random.Random(i * 31 + seed).uniform(-.1, .1)
        seam = -.3 if u % w < 1 else .08 if u % w < 2 else 0
        return base + t + seam + .05 * math.sin(v * .5 + i * 2.1 + math.sin(u * 1.3)) - (.1 if (int(v) + i * 17) % 43 == 0 else 0)
    lit(mask, ramp, warm, lights, lvl)


def beam(x0, y0, x1, y1, lights=(), ramp=WOOD, warm=WARMWOOD):
    m = rect(x0, y0, x1, y1)
    tall = y1 - y0 > x1 - x0
    lit(m, ramp, warm, lights, lambda x, y: .5 + (.16 * (x - (x0 + x1) / 2) / (x1 - x0) * 2 if tall else (.2 if y - y0 < 1 else -.12 if y1 - y < 1.2 else 0)) + .04 * math.sin((y if tall else x) * .8))


def boards_floor(lights, ramp=WOOD, warm=WARMWOOD):
    """Floorboards running away from the viewer."""
    def lvl(x, y):
        u = (x - W / 2) / (1 + (y - FLOOR) * .04)
        t = random.Random(int(u // 11) * 7 + 3).uniform(-.08, .08)
        return .46 + t + .008 * (y - FLOOR) - (.28 if u % 11 < .9 else 0) - (.12 if int(y + int(u // 11) * 5) % 11 == 0 else 0)
    lit(rect(0, FLOOR, W, H), ramp, warm, lights, lvl)
    line(ramp[-1], 0, FLOOR, W, FLOOR)


def cobbles(cold, warm, lights, seed=4):
    rows = [FLOOR, FLOOR + 2, FLOOR + 5, FLOOR + 9, FLOOR + 13, H + 2]

    def lvl(x, y):
        row = max(j for j in range(5) if y >= rows[j])
        top, h, w = rows[row], rows[row + 1] - rows[row], 7 + row * 2
        u = x - W / 2 + (w / 2 if row % 2 else 0)
        i = int(u // w)
        du, dv = abs((u % w) / w - .5) * 2, (y - top) / h
        if du > .84 or dv > .86:
            return .12
        return .5 + random.Random(row * 91 + i * 7 + seed).uniform(-.12, .12) + (.16 if dv < .35 else -.08 if dv > .6 else 0) - (.12 if du > .6 else 0)
    lit(rect(0, FLOOR, W, H), cold, warm, lights, lvl)
    line(cold[-1], 0, FLOOR, W, FLOOR)


def window(x, y, w, h, on=True, bars=True, round_top=False):
    m = arch(x, x + w, y, y + h) if round_top else rect(x, y, x + w, y + h)
    fill(m, hexes('8a4a1a', 'cf8330', 'f6c464') if on else hexes('0b0d14', '141a26', '202a3a'), lambda a, c: .75 - .05 * (c - y) + .06 * (a - x - w / 2) / w)
    if bars:
        fill(rect(x + w // 2, y, x + w // 2 + 1, y + h) | rect(x, y + h // 2, x + w, y + h // 2 + 1), DARKWOOD[:2], lambda a, c: .5)


def door(x, y, w, h, ramp=WOOD, lights=(), open_=False):
    fill(rect(x - 2, y - 2, x + w + 2, y + h), DARKWOOD, lambda a, c: .55 if a - x < w / 2 else .75)
    if open_:
        fill(rect(x, y, x + w, y + h), hexes('050508', '0c0b10', '16131a'), lambda a, c: .3 + .3 * (c - y) / h)
        return
    planks(rect(x, y, x + w, y + h), lights, ramp, w=4, base=.5, seed=int(x))
    for yy in (y + 4, y + h - 6):
        fill(rect(x, yy, x + w - 2, yy + 1), IRON, lambda a, c: .7)
    px(GOLD[3], (x + w - 3, y + h // 2), (x + w - 3, y + h // 2 + 1))


def house(x, y, w, h, wall, roof, lights=(), warm=WARMWOOD, slant=8, lit_windows=(1,), timber=True, seed=1):
    """Front of a house: `y` is its base. Windows are drawn by index."""
    m = rect(x, y - h, x + w, y)
    lit(m, wall, warm, lights, lambda a, c: .5 + random.Random(int(a // 7) * 57 + int((c + int(a // 7) * 2) // 5) * 13 + seed).uniform(-.09, .09) - .1 * (c - y + h) / h)
    if timber:
        for a in (x, x + w // 2 - 1, x + w - 2):
            beam(a, y - h, a + 2, y, lights, DARKWOOD)
        beam(x, y - h // 2 - 1, x + w, y - h // 2 + 1, lights, DARKWOOD)
    peak = y - h - slant * 1.7
    r = poly((x - 4, y - h + 2), (x + w * .5, peak), (x + w + 4, y - h + 2))
    fill(r, roof, lambda a, c: .42 + .22 * ((a - x) / w) - (.26 if int(c + (int(a // 5) % 2)) % 4 == 0 else 0))
    n = max(1, w // 16)
    for i in range(n):
        window(int(x + (i + .5) * w / n - 3), y - h + 5, 6, 7, i in lit_windows)


def pillar(x, w, top, lights, cold=STONE, warm=WARMSTONE, bottom=FLOOR, cap=4):
    m = rect(x, top, x + w, bottom) | rect(x - 2, top, x + w + 2, top + cap) | rect(x - 2, bottom - cap - 1, x + w + 2, bottom)
    lit(m, cold, warm, lights, lambda a, c: .5 + .2 * math.sin((a - x) / w * 3.1 - .4) - .15 + .16 * (a - x) / w - (.25 if int(c) in (int(top + cap), int(bottom - cap - 1)) or int(c) % 15 == 0 else 0))


# --- props -------------------------------------------------------------------
def shade(x, y, w):
    """Soft shadow under something."""
    for i in range(int(-w), int(w) + 1):
        for yy in (y, y + 1):
            if (int(x) + i + yy) % 2 == 0 and abs(i) < w - (yy - y) * 2:
                px((14, 11, 14), (x + i, yy))


def barrel(x, y, s=1):
    shade(x, y, 6 * s)
    m = {p for p in ell(x, y - 6 * s, 5.6 * s, 11 * s) if y - 12 * s <= p[1] < y}
    vol(m, WOOD, .5, outline=False, tex=lambda a, c: -.14 if int(a - x) % 3 == 0 else 0)
    for yy in (y - 10 * s, y - 3 * s):
        fill({p for p in m if int(yy) <= p[1] < int(yy) + 1}, IRON, lambda a, c: .75 + .04 * (a - x))


def crate(x, y, w=13, h=11, ramp=WOOD):
    shade(x + w / 2, y, w / 2 + 1)
    planks(rect(x, y - h, x + w, y), (), ramp, w=4, across=True, base=.55, seed=int(x))
    for a in (x, x + w - 2):
        fill(rect(a, y - h, a + 2, y), ramp, lambda i, c: .8)
    for i in range(h - 2):
        px(ramp[3], (x + 2 + i * (w - 4) / (h - 2), y - 2 - i))


def sack(x, y, ramp=CLOTH['bone'], s=1):
    shade(x, y, 6 * s)
    vol(ell(x, y - 4 * s, 5.5 * s, 4.6 * s) | poly((x - 2 * s, y - 7 * s), (x - 3 * s, y - 11 * s), (x + 2.6 * s, y - 11 * s), (x + 2 * s, y - 7 * s)), ramp, .5, outline=False)
    line(DARKWOOD[1], x - 2 * s, y - 8 * s, x + 2 * s, y - 8 * s)


def table(x, y, w, h=11, ramp=WOOD, lights=()):
    shade(x + w / 2, y, w / 2)
    for a in (x + 2, x + w - 4):
        beam(a, y - h + 2, a + 2, y, lights, ramp)
    lit(rect(x, y - h, x + w, y - h + 3), ramp, WARMWOOD, lights, lambda a, c: .9 if c < y - h + 1 else .5)


def stool(x, y, ramp=WOOD):
    fill(rect(x - 4, y - 6, x + 4, y - 4), ramp, lambda a, c: .85 if c < y - 5 else .5)
    for a in (x - 3, x + 2):
        fill(rect(a, y - 4, a + 1, y), ramp, lambda i, c: .5)


def candle(x, y, h=4):
    fill(rect(x - 1, y - h, x + 1, y), hexes('8c7a62', 'd8c8a0'), lambda a, c: .7)
    flame(x, y - h, .42)


def lantern(x, y, rope=None):
    if rope is not None:
        line(DARKWOOD[1], x, rope, x, y - 4)
    fill(rect(x - 3, y - 4, x + 3, y - 3) | rect(x - 3, y + 3, x + 3, y + 4), IRON, lambda a, c: .7)
    hot = hexes('b05a1c', 'f0a23c', 'ffe08a')
    fill(rect(x - 2, y - 3, x + 2, y + 3), hot, lambda a, c: (.95, .75, .85)[(phase() + int(x)) % 3] - .16 * abs(c - y))
    for a in (x - 3, x + 2):
        fill(rect(a, y - 3, a + 1, y + 3), IRON, lambda i, c: .5)


def bottle(x, y, c='green', h=6):
    fill(rect(x, y - h + 2, x + 3, y) | rect(x + 1, y - h, x + 2, y - h + 2), CLOTH[c], lambda a, q: .5 + .2 * (a - x))


def shelf(x, y, w, kind='books', seed=1, rows=3, gap=11, ramp=DARKWOOD, lights=()):
    """Shelves with `kind` on them; `y` is the base."""
    r = random.Random(seed)
    h = rows * gap + 3
    fill(rect(x, y - h, x + w, y), hexes('08070a', '110d10', '1b1518'), lambda a, c: .5)
    for i in range(rows):
        base = y - i * gap - 2
        a = x + 2
        while a < x + w - 4:
            if kind == 'books':
                bw, bh = r.choice((2, 2, 3)), r.randrange(6, gap - 2)
                c = CLOTH[r.choice(('red', 'blue', 'ochre', 'grey', 'green', 'violet'))]
                if r.random() < .12:
                    a += r.randrange(2, 6)
                    continue
                lit(rect(a, base - bh, a + bw, base), c, WARMWOOD, lights, lambda i_, q: .55 + (.2 if i_ - a > bw - 1 else 0), edge=.5)
                a += bw
            elif kind == 'scrolls':
                fill(ell(a + 2, base - 2, 2, 2), CLOTH['bone'], lambda i_, q: .75 - .12 * (q - base + 3))
                px(DARKWOOD[1], (a + 1, base - 3))
                if r.random() < .55:
                    fill(ell(a + 4, base - 5, 2, 2), CLOTH['bone'], lambda i_, q: .7 - .12 * (q - base + 6))
                a += 4
            elif kind == 'bottles':
                bottle(a, base, r.choice(('green', 'red', 'ochre', 'blue')), r.randrange(5, 8))
                a += r.randrange(4, 7)
            elif kind == 'skulls':
                skull(a + 3, base - 3)
                a += 7
            else:                                  # assorted goods
                k = r.random()
                if k < .4:
                    fill(ell(a + 3, base - 3, 2.8, 2.8), CLOTH[r.choice(('ochre', 'bone', 'grey'))], lambda i_, q: .6 - .1 * (q - base + 3))
                elif k < .75:
                    fill(rect(a, base - 5, a + 5, base), WOOD, lambda i_, q: .7)
                else:
                    bottle(a + 1, base, 'ochre')
                a += 7
        fill(rect(x, base, x + w, base + 2), ramp, lambda i_, q: .85 if q < base + 1 else .4)
    for a in (x, x + w - 2):
        beam(a, y - h, a + 2, y, lights, ramp)
    fill(rect(x - 1, y - h - 2, x + w + 1, y - h), ramp, lambda i_, q: .85 if q < y - h - 1 else .5)


# --- people ------------------------------------------------------------------
people = [True]              # the build draws each place with and without them
_dolls = {}
_FOLK = {   # clothes, hair, beard, back, tint, hair colour, skin, legs, boots
    'guard': ('mercenaryArmor', 'ironHelm', 'stubble', 'none', 'ironAndLeather', 'darkBrown', 0, 'platedGreaves', 'ironSabaton'),
    'crown': ('royalPlate', 'ironHelm', 'none', 'dragonslayerCape', 'crimsonWar', 'darkBrown', 1, 'platedGreaves', 'ironSabaton'),
    'villager': ('trainingTunic', 'shortCrop', 'stubble', 'none', 'forestRanger', 'darkBrown', 1, 'trainingPants', 'cuffedMercenaryBoots'),
    'woman': ('trainingTunic', 'longFlowing', 'none', 'none', 'emberGold', 'emberRed', 0, 'trainingPants', 'cuffedMercenaryBoots'),
    'elder': ('arcaneRobes', 'bald', 'warlordBeard', 'none', 'ironAndLeather', 'silverWhite', 0, 'scholarTunic', 'strappedSandals'),
    'crone': ('trainingTunic', 'longFlowing', 'none', 'tatteredCloak', 'obsidianShadow', 'silverWhite', 0, 'scholarTunic', 'strappedSandals'),
    'hood': ('trainingTunic', 'hooded', 'none', 'tatteredCloak', 'obsidianShadow', 'darkBrown', 1, 'darkBreeches', 'cuffedMercenaryBoots'),
    'monk': ('arcaneRobes', 'hooded', 'none', 'none', 'ironAndLeather', 'darkBrown', 0, 'scholarTunic', 'strappedSandals'),
    'scribe': ('arcaneRobes', 'shortCrop', 'goatee', 'none', 'ironAndLeather', 'silverWhite', 0, 'scholarTunic', 'strappedSandals'),
    'smith': ('bareChestWraps', 'topknot', 'warlordBeard', 'none', 'obsidianShadow', 'emberRed', 2, 'darkBreeches', 'cuffedMercenaryBoots'),
    'merchant': ('crimsonBrigandine', 'bald', 'goatee', 'none', 'arcaneTwilight', 'darkBrown', 2, 'trainingPants', 'gildedBoots'),
    'noble': ('royalPlate', 'longFlowing', 'none', 'none', 'arcaneTwilight', 'goldenBlonde', 0, 'scholarTunic', 'gildedBoots'),
}


def person(kind, x, y=FLOOR + 3, flip=False, dim=.52, tone=(15, 14, 24), keep=1.0):
    """A townsperson: the game's own paper doll sunk into the shadows.

    `keep` cuts the figure at the waist (0.5) for people behind a counter.
    """
    if not people[0]:
        return
    import doll
    import looks
    if kind not in _dolls:
        t, hair, beard, back, tint, hc, skin, legs, boots = _FOLK[kind]
        skins = list(looks.SIMPLE['SkinTone'])
        p = dict(torsoStyle=t, hairStyle=hair, beardStyle=beard, backStyle=back, legsStyle=legs, bootsStyle=boots,
                 eyeStyle='serene', outfitTint=tint,
                 hairColor=hc, skinTone=skins[skin % len(skins)], eyeColor=list(looks.EYES)[0])
        pal = looks.palette(p)
        c = doll.compose(_layers(), looks.look(p), 'idle')
        _dolls[kind] = {k: tuple(pal[v]) for k, v in c.items()}
    pts = _dolls[kind]
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    cx, foot, top = (min(xs) + max(xs)) // 2, max(ys), min(ys)
    cut = top + (foot - top) * keep
    if keep == 1.0:
        shade(x, y, 11)
    else:
        foot = int(cut)
    for (a, q), c in pts.items():
        if q <= cut:
            v = mix(c, tone, dim)
            px(tuple(min(255, int(k / 12 + .5) * 12) for k in v), (x + (cx - a if flip else a - cx), y - foot + q))


_cache = {}


def _layers():
    if not _cache:
        import doll
        canvas, size_, off, base = e.img, e.size[:], e._off[:], e._base[:]
        _cache.update(doll.catalog())
        e.img, e.size[:], e._off[:], e._base[:] = canvas, size_, off, base
    return _cache


def tomb(x, y, seed=0, ramp=STONE):
    h = 10 + seed % 5
    shade(x, y, 6)
    vol(arch(x - 4, x + 4, y - h, y), ramp, .5, outline=False, tex=lambda a, c: -.2 if (int(a) + int(c) * 3 + seed) % 11 == 0 else 0)


def rug(x0, x1, y0, y1, ramp, trim=GOLD):
    k = (x1 - x0) * .08
    m = poly((x0 + k, y0), (x1 - k, y0), (x1, y1), (x0, y1))
    fill(m, ramp, lambda a, c: .5 + (.18 if (int(a) // 4 + int(c) // 2) % 3 == 0 else 0))
    for y in (y0, y1 - 1):
        fill({p for p in m if p[1] == int(y)}, trim, lambda a, c: .6)
