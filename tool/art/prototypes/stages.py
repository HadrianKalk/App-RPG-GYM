"""PROTOTYPE: battle backdrops (240x100) and 20x20 icons in the forge style.

Usage: python3 tool/art/prototypes/stages.py OUTDIR   (needs Pillow)
Backdrops use no black outlines and low contrast so the fighters stand out.
"""
import math, os, random, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../forge'))
import engine as e
from engine import ell, hexes, line, paint, poly, px, vol, limb
import creatures, doll, looks
from PIL import Image

W, H, FLOOR = 240, 100, 84
VIEW = 183                                   # visible width on a 390 pt phone


def rect(x0, y0, x1, y1):
    return {(x, y) for x in range(int(x0), int(x1)) for y in range(int(y0), int(y1))}


def fill(mask, ramp, fn, dith=.5):
    paint(mask, ramp, fn, dith, outline=False)


def arch(x0, x1, top, bottom):
    """Round-arched opening."""
    r = (x1 - x0) / 2
    return {p for p in ell(x0 + r, top + r, r, r) if p[1] < top + r} | rect(x0, top + r, x1, bottom)


def glow(lights, x, y):
    """Warm light received at a point: 0..1."""
    return min(1, sum(max(0, 1 - math.hypot(x - lx, (y - ly) * 1.1) / r) ** 1.4 for lx, ly, r in lights))


def masonry(mask, cold, warm, lights, base=.45, bw=12, bh=6, seed=1):
    """Stone blocks: bevel per block, random tint, warm tones near the lights."""
    def lvl(x, y):
        row = int(y // bh)
        ox = x + (bw / 2 if row % 2 else 0)
        col = int(ox // bw)
        u, v = ox % bw, y % bh
        tint = random.Random(row * 977 + col * 31 + seed).uniform(-.09, .09)
        edge = -.26 if v < 1 or u < 1 else .10 if v < 2 or u > bw - 1 else 0
        return base + tint + edge
    lit = {p for p in mask if glow(lights, *p) > (.24 if (p[0] + p[1]) % 2 else .34)}
    fill(mask - lit, cold, lambda x, y: lvl(x, y) + .3 * glow(lights, x, y))
    fill(lit, warm, lambda x, y: lvl(x, y) - .2 + .85 * glow(lights, x, y))


def flags(cold, warm, lights, seed=5):
    """Flagstone floor in perspective, brighter at its front edge."""
    rows = [FLOOR, FLOOR + 2, FLOOR + 5, FLOOR + 9, H + 1]

    def lvl(x, y):
        i = max(j for j in range(4) if y >= rows[j])
        w = 13 + i * 5
        u = (x - W / 2) / (1 + (y - FLOOR) * .035) + (w / 2 if i % 2 else 0)
        tint = random.Random(i * 71 + int(u // w) * 13 + seed).uniform(-.1, .1)
        edge = -.3 if y - rows[i] < 1 and i or u % w < 1 else .1 if y - rows[i] < 2 else 0
        return .5 + tint + edge
    m = rect(0, FLOOR, W, H)
    lit = {p for p in m if glow(lights, *p) > (.2 if (p[0] + p[1]) % 2 else .3)}
    fill(m - lit, cold, lvl)
    fill(lit, warm, lambda x, y: lvl(x, y) - .12 + .7 * glow(lights, x, y))
    line(cold[-1], 0, FLOOR, W, FLOOR)


FIRE = hexes('7a2413', 'c4491c', 'f08a2c', 'ffc95a', 'fff0b8')


def flame(x, y, s=1):
    fill(poly((x - 3 * s, y), (x - 2.6 * s, y - 4 * s), (x - .6 * s, y - 9 * s), (x + .6 * s, y - 5.4 * s), (x + 2 * s, y - 7 * s), (x + 3 * s, y - 2 * s), (x + 1.6 * s, y + 1)),
         FIRE, lambda a, b: .95 - math.hypot(a - x, (b - y + 1.5 * s) * .55) / (4 * s))


IRON = hexes('0d0e14', '1a1c25', '2b2f3b', '474e5e', '6d7788')


def brazier(x, y):
    vol(rect(x - 1, y, x + 1, FLOOR + 3), IRON, .4, outline=False)
    vol(poly((x - 6, FLOOR + 4), (x, FLOOR), (x + 6, FLOOR + 4)), IRON, .4, outline=False)
    flame(x, y - 3, 1.15)
    vol(poly((x - 6, y - 4), (x + 6, y - 4), (x + 3, y + 1), (x - 3, y + 1)), IRON, .5, outline=False)


def torch(x, y):
    vol(rect(x - 1, y, x + 1, y + 8), hexes('1c100b', '3a2115', '5f3a20', '86552e'), .5, outline=False)
    vol(rect(x - 2, y - 1, x + 2, y + 2), IRON, .5, outline=False)
    flame(x, y - 2, .9)


def banner(x, y, w, h, ramp, trim, tear=0):
    pts = [(x, y), (x + w, y), (x + w, y + h), (x + w * .75, y + h - 4), (x + w / 2, y + h + 3 - tear), (x + w * .25, y + h - 5), (x, y + h - 1)]
    m = poly(*pts)
    fill(m, ramp, lambda a, b: .5 + .26 * math.sin((a - x) * 1.15 + b * .05) - .25 * (b - y) / h)
    for s in (1, w - 2):
        for yy in range(int(y) + 1, int(y + h) - 5):
            if (x + s, yy) in m:
                px(trim, (x + s, yy))
    cx, cy = x + w // 2, y + h // 2 - 2          # anvil-and-hammer sigil
    for a, b in ((-3, 0), (-2, 0), (-1, 0), (0, 0), (1, 0), (2, 0), (3, 0), (-1, 1), (0, 1), (1, 1), (0, 2), (-1, 3), (0, 3), (1, 3), (-2, 4), (-1, 4), (0, 4), (1, 4), (2, 4), (0, -2), (0, -3), (0, -4), (-1, -5), (0, -5), (1, -5)):
        px(trim, (cx + a, cy + b))


def chain(x, y0, y1, c=hexes('14161e', '343a48', '5a6476')):
    for y in range(y0, y1):
        px(c[1 + (y % 3 == 0)] if y % 3 else c[0], (x, y), *(((x + 1, y),) if y % 3 == 1 else ()))


def skull(x, y, c=hexes('2a2628', '6d6256', 'a6967c', 'd3c4a0')):
    fill(ell(x, y, 2.6, 2.4), c, lambda a, b: .75 - .16 * (b - y) + .06 * (a - x))
    px(c[0], (x - 2, y), (x, y), (x - 1, y + 2), (x + 1, y + 2))


# --- stages ----------------------------------------------------------------
def colosseum():
    """Arena, duels and tournaments: ruined amphitheatre at blood-red dusk."""
    c = e.begin(W, H)
    sky = hexes('12101f', '1d1630', '33203f', '5a2b42', '8a3a3c', 'b9563a')
    fill(rect(0, 0, W, FLOOR), sky, lambda x, y: .02 + .92 * (y / 62) ** 1.25 - .00002 * (x - 120) ** 2, .9)
    r = random.Random(4)
    for _ in range(46):
        x, y = r.randrange(W), r.randrange(30)
        px((92, 84, 120) if r.random() < .7 else (190, 180, 200), (x, y))
    moon = ell(120, 24, 13, 13)
    fill(moon, hexes('8a3a3c', 'c0653f', 'e39a57', 'f6cd8a'), lambda x, y: .85 - .035 * math.hypot(x - 124, y - 20) - (.22 if min(math.hypot(x - 115, y - 27) - 3, math.hypot(x - 124, y - 19) - 2, math.hypot(x - 122, y - 31) - 1.6) < 0 else 0))
    for y0, x0, w in ((19, 82, 34), (30, 118, 44), (25, 20, 30), (35, 60, 26), (22, 176, 40)):   # cloud bands
        fill(ell(x0 + w / 2, y0, w / 2, 1.8), sky[2:5], lambda x, y: .25 + (y0 - y) * .25)
    # far stands: three broken tiers of arches
    far = hexes('1b1428', '281b33', '3a2540', '54304a')
    crown = lambda x: 38 + 9 * abs(math.sin(x * .021 + 1.1)) + (5 if int(x / 9) % 4 == 1 else 0) + (abs(x - 120) < 26) * 9
    wall = {(x, y) for x in range(W) for y in range(int(crown(x)), FLOOR)}
    fill(wall, far, lambda x, y: .5 + (.3 if y - crown(x) < 1.5 else 0) - .006 * (y - 40) + (.2 if int(y) in (54, 55, 69) else 0))
    for top, bot, n in ((44, 53, 0), (58, 68, 5)):
        for x in range(-4 + n, W, 11):
            if crown(x + 3) < top - 1 and crown(x + 7) < top - 1:
                fill(arch(x, x + 7, top, bot) & wall, sky[0:2] if top == 58 or (x // 11) % 3 else sky[3:5], lambda a, b: .4)
    # crowd of shades on the lower tier
    for x in range(1, W, 4):
        h = r.choice((0, 0, 1, 1, 2))
        fill(ell(x + 1.5, 72 - h, 1.6, 1.7) | rect(x, 73 - h, x + 4, 77), hexes('120d1b', '1d1528', '2c1e36'), lambda a, b: .7 - .12 * (b - 70 + h))
        if r.random() < .13:
            px((226, 92, 60), (x + 1, 72 - h))
    lights = [(34, 50, 34), (206, 50, 34)]
    cold = hexes('16131f', '241e2e', '362d40', '4d4154', '6a5a6a')
    warm = hexes('2c1518', '4d2420', '7a3d2a', 'ab6338', 'd69655')
    masonry(rect(0, 76, W, FLOOR), cold, warm, [(34, 66, 40), (206, 66, 40)], .5, 14, 4)
    for x0, s in ((20, 1), (192, 2)):          # broken columns framing the ring
        top = 22 if s == 1 else 12
        col = {(x, y) for x in range(x0, x0 + 28) for y in range(top, FLOOR) if x0 + 5 <= x < x0 + 23 or y > 78 or (y < 18 and s == 2)}
        col -= {(x, y) for x, y in col if s == 1 and y < 30 + 5 * math.sin(x * 1.7) - (x - x0) * .3 and y < 32}
        lit = {p for p in col if glow(lights, *p) > (.22 if sum(p) % 2 else .32)}
        lv = lambda x, y: .44 + .16 * math.sin((x - x0) * 1.4) + .014 * (x - x0 - 14) - (.3 if int(y) % 17 == 0 else 0)
        fill(col - lit, cold, lv)
        fill(lit, warm, lambda x, y: lv(x, y) - .1 + .7 * glow(lights, x, y))
    red = hexes('2a0d16', '4c131d', '781d25', 'a32c2d')
    wood = hexes('24151a', '3f2620', '65402c')
    for x, tear in ((79, 0), (147, 5)):
        fill(rect(x + 6, 37, x + 8, FLOOR), wood, lambda a, b: .75 if a - x > 7 else .4)
        banner(x, 41, 14, 27, red, (206, 146, 84), tear)
        fill(rect(x - 2, 39, x + 16, 41), wood, lambda a, b: .8 if b < 40 else .3)
    torch(34, 52); torch(206, 52)
    sand = hexes('2b1c22', '45302c', '654739', '8a664a', 'ad8860')
    flags(hexes('241b24', '3a2c32', '554240', '735a50', '927562'), sand, [(34, 84, 46), (206, 84, 46)])
    for x, y in ((96, 95), (148, 90)):
        skull(x, y)
    return c


def crypt():
    """Dungeons: flooded vault lit by braziers."""
    c = e.begin(W, H)
    lights = [(83, 52, 36), (157, 52, 36)]
    cold = hexes('0c1118', '141c25', '1f2b36', '2f3f4a', '465963')
    warm = hexes('24160f', '472817', '774421', 'a96b30', 'd49a4c')
    masonry(rect(0, 0, W, FLOOR), cold, warm, lights, .42, 12, 6)
    deep = hexes('05070b', '0a0e14', '111a22', '1a2731')
    for x0, x1, top in ((92, 148, 16), (12, 48, 30), (192, 228, 30)):
        rim_ = arch(x0 - 4, x1 + 4, top - 4, FLOOR)
        cx, r0 = (x0 + x1) / 2, (x1 - x0) / 2
        def block(x, y):
            ang = math.atan2(top + r0 - y, x - cx) * (r0 + 2) if y < top + r0 else y
            return .62 - (.35 if ang % 7 < 1 else 0)
        lit = {p for p in rim_ if glow(lights, *p) > (.2 if sum(p) % 2 else .3)}
        fill(rim_ - lit, cold, block); fill(lit, warm, lambda x, y: block(x, y) - .15 + .6 * glow(lights, x, y))
        hole = arch(x0, x1, top, FLOOR)
        fill(hole, deep, lambda x, y: .1 + .55 * (y - top) / (FLOOR - top) - .012 * abs(x - cx))
        if x0 == 92:                               # corridor receding to a cold light
            inner = arch(108, 132, 34, FLOOR)
            fill(arch(105, 135, 31, FLOOR), cold[:3], lambda x, y: .55 - (.3 if y % 6 < 1 else 0))
            fill(inner, hexes('0a141b', '12303a', '1d5560', '3b8a8c', '86c9bd'), lambda x, y: .72 - .045 * math.hypot(x - 120, (y - 56) * .55))
            for i in range(6):
                fill(rect(105 - i * 2, 74 + i * 2, 135 + i * 2, 76 + i * 2), cold, lambda x, y: .72 if int(y) % 2 == 0 else .3)
        else:                                      # barred cells with eyes inside
            for x in range(x0 + 4, x1, 6):
                fill(rect(x, top, x + 2, FLOOR) & hole, IRON, lambda a, b: .75 if a - x < 1 else .4)
            for y in (top + 18, top + 38):
                fill(rect(x0, y, x1, y + 2) & hole, IRON, lambda a, b: .75 if b - y < 1 else .35)
            ex = x0 + 13
            px((226, 178, 70), (ex, 46), (ex + 1, 46), (ex + 5, 46), (ex + 6, 46))
    r = random.Random(9)
    moss = hexes('14231a', '20382a', '33553a', '4e7548')
    for _ in range(26):                            # moss drips
        x, y = r.randrange(W), r.choice((0, 6, 12, 18, 24, 66, 72))
        if e.get(x, y) in cold:
            for k in range(r.randrange(2, 6)):
                h = r.randrange(1, 6)
                fill(rect(x + k, y, x + k + 1, y + h), moss, lambda a, b: .8 - .12 * (b - y))
    for x, y in ((56, 22), (82, 13), (158, 13), (184, 25)):
        chain(x, 0, y)
        fill(ell(x + .5, y + 2, 2.2, 2.2) - ell(x + .5, y + 2, 1.1, 1.1), IRON, lambda a, b: .7)
    flags(hexes('10171e', '1a252d', '293840', '3c4f56', '58706f'), hexes('2a1a12', '4a2d1b', '734a29', '9c6f3c', 'c79a59'), [(83, 88, 34), (157, 88, 34)])
    for x0, y0, w in ((104, 92, 17), (20, 95, 14), (206, 90, 12)):   # puddles mirroring the corridor
        fill(ell(x0 + w, y0, w, 2.4), hexes('0f2a33', '1b4a55', '2f7479', '6fb3aa'), lambda x, y: .35 + .3 * math.sin(x * .7) * (y - y0) + (.3 if y < y0 - 1 else 0))
    brazier(83, 62); brazier(157, 62)
    for x, y in ((50, 87), (55, 88), (189, 87)):
        skull(x, y)
    return c


def throne():
    """Weekly Scourges: cathedral with a rose window and an empty throne."""
    c = e.begin(W, H)
    lights = [(80, 50, 26), (160, 50, 26)]
    cold = hexes('0e0b18', '181226', '261c38', '382a4e', '52406a')
    warm = hexes('2a1420', '4e2230', '7c3d3c', 'aa6646', 'd79a5c')
    masonry(rect(0, 0, W, FLOOR), cold, warm, lights, .36, 16, 8, 3)
    cx, cy = 120, 27
    # light shafts falling from the window
    shaft = {p for p in poly((104, 30), (136, 30), (176, FLOOR), (64, FLOOR)) if sum(p) % 2 == 0 and (p[0] - 120) / (p[1] - 6) * 9 % 2 < 1.1}
    fill(shaft, hexes('3a2444', '55304f', '74405a'), lambda x, y: .9 - .012 * (y - 30))
    fill(ell(cx, cy, 25, 25), cold, lambda x, y: .8 - .012 * (y - 2) - (.3 if math.atan2(y - cy, x - cx) * 24 % 6 < 1 else 0))
    glass = ell(cx, cy, 21.5, 21.5)
    pal = [hexes('4c1020', '8e1f2c', 'cf4438', 'f58a5a'), hexes('281650', '4a2c86', '7a55bd', 'b598e6'), hexes('5a3410', '9c6420', 'dba23c', 'ffdf8e')]
    lead = (20, 13, 28)
    for p in glass:
        x, y = p[0] + .5 - cx, p[1] + .5 - cy
        d, a = math.hypot(x, y), (math.atan2(y, x) + math.pi) / math.tau * 12
        ring = 0 if d < 5.5 else 1 if d < 14 else 2
        edge = min(abs(d - 5.5), abs(d - 14), 9)
        f = a % 1
        spoke = min(f, 1 - f) * d * .52 if ring == 1 else min(abs(f - .5), 1) * d * .52 if ring == 2 else 9
        if edge < .7 or spoke < .55:
            px(lead, p); continue
        rmp = pal[2] if ring == 0 else pal[int(a) % 2] if ring == 1 else pal[(int(a + .5) + 1) % 3]
        v = 1.02 - d * .024 + (.12 if (p[0] + p[1]) % 2 else 0) - (.25 if y > 0 and x < 0 else 0)
        px(rmp[max(0, min(3, int(v * 4)))], p)
    # side windows
    for x0 in (52, 174):
        fill(arch(x0 - 2, x0 + 16, 8, 50), cold, lambda x, y: .8)
        fill(arch(x0, x0 + 14, 10, 48), pal[1], lambda x, y: .5 - .008 * (y - 10) + (.22 if int((y + abs(x - x0 - 7)) // 5) % 2 else 0))
        for k in (4, 9):
            fill(rect(x0 + k, 10, x0 + k + 1, 48), [lead], lambda x, y: 0)
        for y in (22, 35):
            fill(rect(x0, y, x0 + 14, y + 1), [lead], lambda x, y: 0)
    # pillars
    for x0 in (22, 200):
        m = rect(x0, 0, x0 + 18, FLOOR) | rect(x0 - 3, 76, x0 + 21, FLOOR) | rect(x0 - 3, 4, x0 + 21, 10)
        fill(m, cold, lambda x, y: .56 + .2 * math.sin((x - x0) * 1.05 + .4) + .012 * (x - x0 - 9) - (.3 if int(y) in (10, 75, 79) else 0))
    # dais and throne
    for i in range(3):
        w, y = 44 + i * 9, 72 + i * 4
        fill(rect(cx - w, y, cx + w, y + 4), cold, lambda a, b: .92 if b - y < 1 else .5)
    gold = hexes('3c220f', '6d451a', 'a8742c', 'dcae52')
    fill(poly((108, 73), (108, 46), (111, 40), (115, 45), (120, 34), (125, 45), (129, 40), (132, 46), (132, 73)), gold, lambda x, y: .5 + .02 * (x - 120) + .01 * (52 - y))
    fill(poly((111, 72), (111, 49), (120, 44), (129, 49), (129, 72)), hexes('220a14', '40101c', '661a26', '8c2a2e'), lambda x, y: .55 + (.25 if (x + y) % 5 < 1 or (x - y) % 5 < 1 else 0) - .015 * (y - 50))
    fill(rect(105, 60, 135, 63), gold, lambda x, y: .8 if y < 61 else .4)
    fill(rect(105, 63, 108, 73) | rect(132, 63, 135, 73), gold, lambda x, y: .4)
    # candelabra
    for x in (80, 160):
        fill(rect(x, 56, x + 1, 78), gold, lambda a, b: .6)
        for dx, h in ((-6, 54), (0, 50), (6, 54)):
            line(gold[1], x, 60, x + dx, 57)
            fill(rect(x + dx - 1, h, x + dx + 1, h + 4), hexes('8c7a62', 'd8c8a0'), lambda a, b: .7)
            flame(x + dx, h - 1, .45)
    flags(hexes('150f20', '221931', '332646', '49385f', '665180'), hexes('2c1822', '4c2a34', '75473f', 'a06c50', 'c99868'), [(80, 86, 30), (160, 86, 30)])
    fill({p for p in poly((104, FLOOR), (136, FLOOR), (150, H), (90, H))}, hexes('2c0a14', '4e111d', '761c26', '9c2d2e'), lambda x, y: .55 + .1 * math.sin(y * 2.2))
    for s in (-1, 1):
        for y in range(FLOOR, H):
            px(gold[2 + y % 2], (120 + s * int(14.5 + (y - FLOOR) * .87), y))
    return c


STAGES = {'coliseu': colosseum, 'cripta': crypt, 'catedral': throne}


# --- icons -----------------------------------------------------------------
GOLD = hexes('5a3312', '96601f', 'd3963c', 'f4c766', 'fff0b8')
STEEL = hexes('20232f', '3d4454', '667084', '98a5b3', 'dfe8ec')
RED = hexes('3f0f18', '6b1826', '9e2a2b', 'd1493f', 'f58a6a')
WOOD = hexes('3b2114', '5f371d', '8a5628', 'b57a3c')
PAPER = hexes('6b4a2c', 'a57f4e', 'd6b77c', 'f1dfae')
BLUE = hexes('162848', '25508a', '3f86c9', '86c8f0')
GREEN = hexes('123a28', '1f6a42', '35a35f', '7fdc8c')


def icons():
    out = {}

    def new(n):
        out[n] = e.begin(20, 20)
    new('swords')
    for s in (1, -1):
        X = lambda x: x if s == 1 else 20 - x
        paint(poly((X(6), 12.5), (X(16), 2.5), (X(18.5), 1.5), (X(17.5), 4), (X(7.5), 14)), STEEL, lambda x, y: .92 if y < (19 - x if s == 1 else x - 1) else .62, .1)
        limb([(X(6), 14), (X(3), 17)], [2, 2], WOOD, .7)
        limb([(X(3.6), 10.6), (X(9.4), 16.4)], [1.8, 1.8], GOLD, .65)
        vol(ell(X(2.6), 17.4, 1.3, 1.3), GOLD, .7)
    new('helm')                                    # hero tab
    vol(poly((4, 17), (3, 8), (6, 3), (10, 1.5), (14, 3), (17, 8), (16, 17), (12, 18), (8, 18)), STEEL, .55)
    px(e.K, *[(x, 9) for x in range(5, 15)], *[(x, 10) for x in range(6, 14)], *[(10, y) for y in range(10, 17)], *[(9, y) for y in range(10, 17)])
    px((255, 190, 90), (7, 9), (12, 9)); line(GOLD[3], 10, 2, 10, 7); line(GOLD[2], 9, 2, 9, 7)
    new('dumbbell')
    vol(rect(5, 9, 15, 12), STEEL, .6)
    for x0, x1, y0, y1 in ((4, 7, 4, 17), (13, 16, 4, 17), (1, 4, 6, 15), (16, 19, 6, 15)):
        vol(rect(x0, y0, x1, y1), IRON[1:], .6)
    new('hourglass')
    vol(poly((5, 4), (15, 4), (14.5, 7), (11, 10), (14.5, 13), (15, 16), (5, 16), (5.5, 13), (9, 10), (5.5, 7)), BLUE, .7)
    fill(poly((7, 6), (13, 6), (10, 9.5)) | poly((6, 16), (10, 11.5), (14, 16)) | rect(10, 9, 11, 13), GOLD, lambda x, y: .75)
    vol(rect(4, 2, 16, 4), GOLD, .6); vol(rect(4, 16, 16, 18), GOLD, .45)
    new('scroll')
    vol(rect(5, 3, 15, 17), PAPER, .75)
    vol(rect(3, 2, 17, 5), PAPER, .6); vol(rect(3, 15, 17, 18), PAPER, .5)
    for y, w in ((7, 13), (9, 12), (11, 13)):
        line(WOOD[1], 7, y, w, y)
    vol(ell(13, 14, 2, 2), RED, .7, outline=False)
    new('trophy')
    limb([(5, 5), (2.5, 6), (4, 10), (7, 11)], [1.6] * 4, GOLD, .5); limb([(15, 5), (17.5, 6), (16, 10), (13, 11)], [1.6] * 4, GOLD, .6)
    vol(poly((5, 2), (15, 2), (14.5, 8), (12, 12), (8, 12), (5.5, 8)), GOLD, .65)
    vol(rect(9, 12, 11, 15), GOLD, .5); vol(rect(5, 15, 15, 18), WOOD, .5)
    px(GOLD[4], (12, 4), (13, 4), (13, 5)); px(RED[3], (9, 6), (10, 6), (9, 7), (10, 7))
    new('flame')
    paint(poly((10, 18.5), (5, 17), (3, 12), (5, 7), (7, 9), (9, 1), (13, 6), (14, 9), (15.5, 7), (17, 12), (15, 17)), FIRE, lambda x, y: .98 - math.hypot(x - 10, (y - 14) * .62) / 7.6)
    new('star')
    pts = [(10 + (9 if i % 2 == 0 else 4) * math.sin(i * math.pi / 5), 10.4 - (9 if i % 2 == 0 else 4) * math.cos(i * math.pi / 5)) for i in range(10)]
    vol(poly(*pts), GOLD, .6)
    new('shield')
    m = vol(poly((3, 3), (10, 1.5), (17, 3), (16.5, 11), (10, 18.5), (3.5, 11)), STEEL, .6)
    vol(poly((5, 5), (10, 3.5), (15, 5), (14.5, 10.5), (10, 16), (5.5, 10.5)), RED, .55, outline=False)
    line(GOLD[3], 10, 5, 10, 14); line(GOLD[3], 7, 8, 13, 8)
    new('heart')
    vol(ell(6.6, 7, 4.2, 4.2) | ell(13.4, 7, 4.2, 4.2) | poly((2.6, 8), (17.4, 8), (10, 17.5)), RED, .6)
    px(RED[4], (14, 5), (15, 5), (15, 6))
    new('gear')
    m = ell(10, 10, 6.4, 6.4)
    for i in range(8):
        a = i * math.pi / 4
        m |= ell(10 + 7 * math.cos(a), 10 + 7 * math.sin(a), 1.9, 1.9)
    vol(m - ell(10, 10, 2.6, 2.6), STEEL, .55)
    new('check')
    limb([(4, 11), (8, 15), (16, 5)], [3.4, 3.4, 3], GREEN, .65)
    new('plus')
    vol(rect(8, 3, 12, 17) | rect(3, 8, 17, 12), GREEN, .65)
    new('back')
    vol(poly((2, 10), (9, 3), (9, 8), (18, 8), (18, 12), (9, 12), (9, 17)), GOLD, .6)
    return out


# --- sheets ----------------------------------------------------------------
def scene(bg, hero, foe, scale=4):
    """Backdrop cropped to a phone, with real fighters on it."""
    x0 = (W - VIEW) // 2
    im = Image.new('RGB', (VIEW, H))
    for (x, y), c in bg.items():
        if x0 <= x < x0 + VIEW:
            im.putpixel((x - x0, y), c)
    layers, cr = doll.catalog(), creatures.catalog()
    p = looks.PRESETS[hero]
    pal, cv = looks.palette(p), doll.compose(layers, looks.look(p), 'idle')
    for (x, y), c in cv.items():
        im.putpixel((x + 4, y + H - 72), pal[c])
    cv, w, h = cr[foe + '.idle']
    for (x, y), c in cv.items():
        X, Y = VIEW - 5 - x, y + H - 8 - h
        if 0 <= X < VIEW and Y >= 0:
            im.putpixel((X, Y), (8, 7, 10) if c == e.K else c)
    return im.resize((VIEW * scale, H * scale), 0)


if __name__ == '__main__':
    d = sys.argv[1]
    g = 12
    o = Image.new('RGB', (VIEW * 4 + 2 * g, 3 * (H * 4 + g) + g), (15, 15, 18))
    for i, (n, hero, foe) in enumerate((('coliseu', 'blackSwordsman', 'npc_iron_sentinel'), ('cripta', 'blackSwordsman', 'ghoul'), ('catedral', 'blackSwordsman', 'boss_vegor'))):
        o.paste(scene(STAGES[n](), hero, foe), (g, g + i * (H * 4 + g)))
    o.save(d + '/palcos.png')
    ic = icons()
    o = Image.new('RGB', (7 * 132 + 12, 2 * 132 + 110), (15, 15, 18))
    ink = lambda c: (8, 7, 10) if c == e.K else c
    for i, cv in enumerate(ic.values()):
        o.paste(e.render(cv, 6, ink, (24, 26, 32), wh=(20, 20)), (12 + i % 7 * 132, 12 + i // 7 * 132))

    def off(c):                                    # unselected tab: ashen version
        l = int(.3 * ink(c)[0] + .59 * ink(c)[1] + .11 * ink(c)[2])
        return tuple(int(l * k + b) for k, b in ((.55, 12), (.56, 13), (.62, 17)))
    for i, n in enumerate(('helm', 'dumbbell', 'hourglass', 'scroll', 'swords')):    # tab bar at 2x density
        for x0, f in ((40, off), (500, ink)):
            o.paste(e.render(ic[n], 3, f, (24, 26, 32), wh=(20, 20)), (x0 + i * 78, 294))
    o.save(d + '/icones.png')
