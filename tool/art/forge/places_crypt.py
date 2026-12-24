"""Places of the Sunken Crypt: drowned cathedral, black water, cold teal light."""
from scenery import *  # noqa: F403

COLD = hexes('0a1016', '121c24', '1d2c35', '2d424b', '456068')
WARM = hexes('20160f', '3f2917', '6d4522', 'a16e34', 'd2a052')
WATER = hexes('050b10', '0a171e', '12272f', '1f414a', '57908f')
TEAL = hexes('0a1a1f', '123038', '1f5058', '3f8a88', '93cfc0')
MOSS = hexes('14231a', '20382a', '33553a', '4e7548')


def moss(n, seed, y1=78):
    r = random.Random(seed)
    for _ in range(n):
        x, y = r.randrange(W), r.randrange(0, y1)
        if e.get(x, y) in COLD:
            for k in range(r.randrange(2, 7)):
                fill(rect(x + k, y, x + k + 1, y + r.randrange(1, 6)), MOSS, lambda a, q: .75 - .1 * (q - y))


def shaft(x0, x1, x2, x3, y1=FLOOR, colour=hexes('1c3a42', '2a5560', '3d7278')):
    """Beam of pale light."""
    m = {p for p in poly((x0, 0), (x1, 0), (x3, y1), (x2, y1)) if sum(p) % 2 == 0}
    fill(m, colour, lambda x, y: .95 - .009 * y)


def sunken_crypt():
    """Cripta Submersa: a cathedral sinking into the marsh."""
    c = e.begin(W, H)
    sky(hexes('070d13', '0d1820', '162832', '244048', '3b5f62', '5f8a80'), 74, 1.1, 14, 3)
    disc(62, 22, 11, hexes('3f7a78', '7fb3a4', 'b9d8bd', 'e8efd0'))
    ridge(hexes('0c161c', '13222a', '1d323a'), 56, 5, 41)
    # the nave seen from the side, sunk to the windows and leaning
    body = poly((84, FLOOR), (90, 36), (206, 30), (212, FLOOR)); roof = poly((82, 38), (104, 14), (194, 9), (214, 32))
    masonry(body, COLD, WARM, (), .52, 11, 6, 2)
    fill(roof, COLD, lambda x, y: .36 + (.14 if int(y + x * .05) % 4 else -.1))
    tower = poly((196, FLOOR), (199, 18), (230, 16), (234, FLOOR))
    masonry(tower, COLD, WARM, (), .58, 11, 6, 7)
    fill(poly((195, 19), (212, -14), (234, 17)), COLD, lambda x, y: .4 + .012 * (x - 200))
    fill(arch(208, 222, 26, 44), hexes('04080b', '0a1318'), lambda x, y: .5)
    vol(poly((211, 40), (213, 32), (217, 32), (219, 40)), GOLD, .4, outline=False)
    for i, x in enumerate((100, 122, 144, 166)):
        fill(arch(x, x + 12, 46, 74), TEAL, lambda a, q: .25 + .2 * (i == 1) + .05 * (phase() == 1 and i == 1))
        fill(rect(x + 6, 46, x + 7, 74), COLD[:1], lambda a, q: 0)
    fill(ell(186, 48, 7, 7), TEAL, lambda a, q: .5 - .05 * math.hypot(a - 186, q - 48))
    deadtree(24, FLOOR + 1, 66, 8, COLD + COLD[-1:])
    moss(22, 3)
    water(WATER, 78, FLOOR + 1, 6)
    ground(hexes('0f1614', '1a2520', '2a3a31', '41554a', '5d7566'), WARM, (), 5, MOSS)
    puddle(190, 95, 40, 5, WATER)
    mist([(70, 106, 106), (52, 84, 88)], 76, 12, .4, 4)
    return c


def flooded_nave():
    """Nave Alagada: pews under water; it does not reflect faces."""
    c = e.begin(W, H)
    masonry(rect(0, 0, W, FLOOR), COLD, WARM, (), .34, 14, 7, 5)
    # receding arches towards the altar window
    for k, (x0, x1, top) in enumerate(((52, 188, 4), (74, 166, 14), (91, 149, 24))):
        fill(arch(x0 - 5, x1 + 5, top - 5, FLOOR), COLD, lambda x, y, k=k: .66 - k * .1 - (.3 if (math.atan2(top + 40 - y, x - 120) * 40 if y < top + 40 else y) % 8 < 1 else 0))
        fill(arch(x0, x1, top, FLOOR), COLD[:4], lambda x, y, k=k: .34 - k * .08)
    fill(arch(102, 138, 28, 70), TEAL, lambda x, y: .95 - .02 * math.hypot(x - 120, y - 42))
    for x in (113, 126):
        fill(rect(x, 28, x + 1, 70), COLD[:1], lambda a, q: 0)
    fill(rect(102, 48, 138, 49), COLD[:1], lambda a, q: 0)
    shaft(100, 140, 66, 174)
    for x in (20, 206):
        pillar(x, 15, 0, (), COLD, WARM, FLOOR + 2)
    for x in (4, 40, 196, 226):                      # hanging lamps gone out
        chain(x, 0, 22); fill(ell(x, 25, 4, 3), GOLD, lambda a, q: .35)
    moss(26, 8)
    for x, y in ((34, 82), (62, 79), (164, 79), (190, 82)):   # pews just above the water
        planks(rect(x, y - 13, x + 26, y + 3), (), WOOD, w=26, base=.42); beam(x - 1, y - 15, x + 27, y - 12)
    person('monk', 78, 86, False, .62, (10, 20, 26)); person('monk', 184, 86, True, .62, (10, 20, 26))
    water(WATER, FLOOR - 3, H, 3)
    fill(poly((96, FLOOR + 4), (146, FLOOR + 4), (160, H), (84, H)), COLD, lambda x, y: .55 + (.2 if y < FLOOR + 5 else 0) - (.3 if (x + int(y // 5) * 9) % 17 < 1 or y % 5 < 1 else 0))   # raised aisle
    return c


def drowned_stairs():
    """Escada dos Afogados: steps going down into black water."""
    c = e.begin(W, H)
    lights = [(40, 30, 36), (206, 36, 32)]
    masonry(rect(0, 0, W, FLOOR), COLD, WARM, lights, .42, 13, 7, 9)
    fill(arch(66, 180, 0, FLOOR + 1), COLD, lambda x, y: .72 - (.3 if (math.atan2(57 - y, x - 123) * 60 if y < 57 else y) % 9 < 1 else 0))
    hole = arch(71, 175, 5, FLOOR + 1)
    fill(hole, hexes('04070a', '081015', '0e1a21', '162a33'), lambda x, y: .15 + .007 * y)
    for i in range(9):                                 # steps, wider as they come closer
        y = 34 + i * 5.6
        w = 20 + i * 3.6
        lit(rect(123 - w, y, 123 + w, y + 6) & hole, COLD, WARM, lights, lambda a, q, y=y: .8 if q - y < 1.5 else .32)
    water(WATER, 40, 46, 5, 104, 142)
    for x, y in ((112, 44), (134, 43)):                # hands of the drowned
        for k in (0, 2, 4):
            line(TEAL[3], x + k, y, x + k + (k - 2) * .4, y - 6 - k % 4)
    for x, f in ((40, 28), (206, 34)):
        lantern(x, f, 0)
    moss(30, 12)
    flags(hexes('0d151b', '172229', '24343c', '374c53', '52696c'), WARM, [(40, 88, 26), (206, 88, 26)])
    for x0, w in ((24, 12), (164, 15), (218, 9)):
        puddle(x0, 92, w, 2.6, WATER, x0)
    person('monk', 200, 86, True, .5, (12, 20, 26))
    skull(66, 90); skull(72, 92)
    return c


def ossuary():
    """Ossário: walls built with whoever was left."""
    c = e.begin(W, H)
    lights = [(66, 50, 32), (176, 50, 32)]
    masonry(rect(0, 0, W, FLOOR), COLD, WARM, lights, .32, 12, 6, 14)
    r = random.Random(8)
    for x0, x1 in ((0, 52), (80, 160), (188, 240)):
        fill(rect(x0, 12, x1, 80), hexes('07090b', '0e1214', '171c1d'), lambda x, y: .4)
        for y in range(17, 78, 8):
            for x in range(x0 + 4 + (y // 8 % 2) * 3, x1 - 3, 7):
                g = soft(lights, x, y)
                if r.random() < .16:                    # stacked long bones between skulls
                    fill(rect(x - 2, y - 2, x + 3, y + 2), BONE, lambda a, q: .35 + .4 * g + (.2 if int(q) % 2 else 0))
                else:
                    sh = [mix(k, (12, 22, 28), max(0, .62 - g)) for k in BONE]
                    fill(ell(x, y, 2.8, 2.6), sh, lambda a, q: .75 - .13 * (q - y))
                    px((9, 12, 15), (x - 1, y), (x + 1, y), (x, y + 2))
    for x in (54, 162):
        pillar(x, 24, 0, lights, COLD, WARM, cap=6)
        fill(rect(x + 6, 48, x + 18, 50), COLD, lambda a, q: .9)
        for k in (8, 12, 16):
            candle(x + k, 48, 3 + k % 5)
    fill(rect(0, 8, W, 12), COLD, lambda x, y: .85 if y < 9 else .5)
    person('elder', 196, 86, True, .5, (16, 20, 24))
    flags(hexes('0f1518', '1a2326', '293538', '3e4c4d', '596766'), WARM, [(66, 88, 26), (176, 88, 26)])
    vol(poly((22, 95), (26, 80), (66, 80), (70, 95)), COLD, .5, outline=False)       # an open coffin
    fill(poly((27, 81), (65, 81), (67, 86), (25, 86)), hexes('050708'), lambda x, y: 0)
    skull(33, 83); skull(212, 93); skull(219, 95); skull(206, 95)
    return c


PLACES = {
    'sunkenCrypt': sunken_crypt,
    'floodedNave': flooded_nave,
    'drownedStairs': drowned_stairs,
    'ossuary': ossuary,
}
