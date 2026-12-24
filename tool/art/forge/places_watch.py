"""Places of Crooked Watch: a garrison village leaning on the wall."""
from backdrops import torch
from scenery import *  # noqa: F403

SKY = hexes('2a3140', '3c4656', '535e6d', '6f7982', '929796', 'b5b2a5')
COLD = hexes('171a22', '262b35', '3b424e', '57606b', '7b8488')
WARM = hexes('29170f', '4d2c19', '7e4b28', 'b3773a', 'e0ab5c')
MUD = hexes('1f1e20', '312f2f', '484441', '645d55', '837a6c')
GRASS = hexes('252f26', '3a4936', '566349')
ROOF = hexes('1d2027', '2d323b', '444a53', '626769')
SPEAR = hexes('4b525e', '8b959e', 'c6cdcc')


def crooked(y0, seed, lights, lean=.16, ramp=COLD, x0=0, x1=W):
    """A wall whose stones slide sideways as they go down."""
    top = lambda x: y0 + 5 * math.sin(x * .03 + seed) + (5 if int((x + 4) // 11) % 2 else 0)
    m = {(x, y) for x in range(x0, x1) for y in range(int(top(x)), FLOOR)}

    def lvl(x, y):
        k = x + (y - 40) * lean + 3 * math.sin(y * .09)
        row = int((y + 2 * math.sin(x * .04)) // 7)
        u, v = (k + (7 if row % 2 else 0)) % 14, (y + 2 * math.sin(x * .04)) % 7
        return .46 + random.Random(row * 57 + int((k + (7 if row % 2 else 0)) // 14) * 9 + seed).uniform(-.09, .09) + (-.24 if u < 1 or v < 1 else .1 if v < 2 else 0)
    lit(m, ramp, WARM, lights, lvl)


def crooked_watch():
    """Vigia Torta: more graves than houses."""
    c = e.begin(W, H)
    sky(SKY, 72, 1.0)
    clouds(SKY[1:4], ((60, 16, 70), (170, 12, 60), (110, 26, 44)), 2)
    ridge(hexes('343d4a', '434d59', '56606a'), 42, 7, 5)
    crooked(40, 2, ())
    tower = poly((174, FLOOR), (186, 6), (222, 10), (220, FLOOR))      # the tower that gives the name
    masonry(tower, COLD, WARM, (), .56, 13, 7, 6)
    masonry({p for p in poly((182, 8), (184, 0), (226, 4), (224, 12)) if (p[0] // 7) % 2 or p[1] > 5}, COLD, WARM, (), .6, 13, 7, 6)
    window(200, 24, 6, 10, True, False)
    lights = [(66, 60, 16)]
    house(6, FLOOR, 44, 38, MUD, ROOF, lights, slant=8, lit_windows=(1,), seed=3); door(14, FLOOR - 28, 13, 28)
    house(56, FLOOR, 36, 32, MUD, ROOF, lights, slant=8, lit_windows=(0,), seed=5); door(76, FLOOR - 26, 12, 26)
    for i, x in enumerate((142, 156, 168)):
        tomb(x, FLOOR, i, COLD)
    person('guard', 214, 86, True)
    ground(MUD, WARM, (), 8, GRASS, True)
    for x in (12, 226):
        tomb(x, 95, x, COLD)
    return c


def crooked_wall():
    """Muro Torto: everything that crosses it at night has a price."""
    c = e.begin(W, H)
    dusk = hexes('151a26', '222a39', '363f4f', '525a66', '777a7c')
    sky(dusk, 40, 1.0, 14, 5)
    lights = [(58, 40, 32), (186, 36, 32)]
    crooked(16, 9, lights, .3)
    fill(poly((100, FLOOR), (104, 40), (118, 30), (134, 36), (146, 50), (142, FLOOR)), hexes('07090d', '0f1319', '1a2028'), lambda x, y: .3 + .008 * (y - 30))   # the breach
    for x, y, s in ((96, 82, 6), (148, 82, 7), (90, 86, 4), (154, 87, 4)):
        vol(ell(x, y, s, s * .7), COLD, .6, outline=False)
    line(CLOTH['ochre'][2], 164, 18, 160, FLOOR)                         # smugglers' rope
    for y in range(24, FLOOR, 9):
        px(CLOTH['ochre'][3], (163 - y * .03, y), (164 - y * .03, y), (163 - y * .03, y + 1))
    for x0, x1, y in ((14, 84, 58), (178, 236, 62)):                    # props that hold it up
        beam(x0, y, x1, y + 3, lights, DARKWOOD)
        for x in (x0 + 6, x1 - 10):
            line(WOOD[2], x, y + 3, x - 6, FLOOR); line(WOOD[3], x + 1, y + 3, x - 5, FLOOR)
    torch(58, 40); torch(186, 36)
    person('hood', 78, 86); person('guard', 196, 86, True)
    ground(MUD, WARM, [(58, 88, 24), (186, 88, 24)], 3, GRASS)
    sack(20, 95); crate(206, 97, 15, 11)
    return c


def spear_cemetery():
    """Cemitério das Lanças: one spear for each name nobody came to ask for."""
    c = e.begin(W, H)
    sky(SKY, 74, 1.0)
    disc(188, 22, 9, hexes('9a9c98', 'b8b5a8', 'd6cfb8', 'ece4cc'), False)
    clouds(SKY[2:5], ((150, 26, 70), (60, 18, 50)), 5)
    ridge(hexes('3a4450', '4a545e', '5f6870'), 46, 6, 9)
    ridge(hexes('2b332f', '39433a', '4a5547'), 62, 5, 21)
    deadtree(30, FLOOR, 66, 5, hexes('15171b', '1f2227', '2d3135', '40454a', '565b5e'))
    r = random.Random(41)
    for k in range(41):                              # forty-one, the ones farther away smaller
        d = (k * 7 % 41) / 41
        x, y, h = r.randrange(W), 64 + d * 19, 15 + d * 19
        if 104 < x < 138 and d > .6:
            x += 44
        lean = r.uniform(-3, 3)
        line(WOOD[2 + (d > .6)], x + lean, y - h, x, y)
        fill(poly((x + lean - 1.6 - d, y - h + 1), (x + lean, y - h - 5 - d * 3), (x + lean + 1.6 + d, y - h + 1)), SPEAR, lambda a, q: .5 + .3 * d)
        if k % 6 == 0:
            sw = (phase() + k) % 3 - 1
            fill(poly((x + lean, y - h + 3), (x + lean + 7 + sw, y - h + 4), (x + lean + 6, y - h + 9), (x + lean, y - h + 8)), CLOTH[('red', 'bone', 'blue')[k % 3]], lambda a, q: .6)
        fill({p for p in ell(x, y + 1, 4 + d * 2, 2) if p[1] <= y}, MUD, lambda a, q: .7)
    ground(MUD, WARM, (), 5, GRASS)
    for x, lean in ((14, 3), (58, -2), (200, 2), (228, -3)):
        line(WOOD[3], x + lean, 48, x, 94); line(WOOD[1], x + lean + 1, 48, x + 1, 94)
        fill(poly((x + lean - 3, 49), (x + lean + .5, 38), (x + lean + 4, 49)), SPEAR, lambda a, q: .75 if a > x + lean else .4)
        fill({p for p in ell(x, 95, 8, 3) if p[1] < 95}, MUD, lambda a, q: .75)
    mist([(150, 152, 148), (124, 130, 130)], 74, 9, .3, 3)
    return c


def guard_canteen():
    """Cantina da Guarda: cheap beer and different versions of the same night."""
    c = e.begin(W, H)
    lights = [(72, 18, 34), (168, 18, 34), (30, 66, 20)]
    crooked(-20, 4, lights, .2)
    for x in (2, 100, 136, 232):
        beam(x, 0, x + 5, FLOOR, lights)
    beam(0, 6, W, 11, lights)
    fill(rect(108, 20, 134, 46), DARKWOOD, lambda x, y: .7); fill(rect(110, 22, 132, 44), SKY, lambda x, y: .2 + .02 * (y - 22)); fill(rect(120, 22, 122, 44) | rect(110, 32, 132, 34), DARKWOOD, lambda x, y: .5)
    for i, x in enumerate((38, 46, 54, 62)):           # spear rack
        line(WOOD[3], x, 20, x, 82); fill(poly((x - 2, 21), (x + .5, 13), (x + 3, 21)), SPEAR, lambda a, q: .6)
    beam(32, 44, 68, 47, lights)
    for y in range(3):                               # kegs
        for x in range(3 - y):
            cx, cy = 184 + x * 18 + y * 9, 75 - y * 15
            vol(ell(cx, cy, 8.6, 8), WOOD, .5, outline=False); fill(ell(cx, cy, 6.4, 6), WOOD, lambda a, q: .55 + (.15 if int(a) % 4 == 0 else 0)); px(GOLD[3], (cx, cy + 3), (cx, cy + 4))
    lantern(72, 19, 11); lantern(168, 19, 11)
    person('guard', 84, 85, False, .42); person('guard', 156, 85, True, .46); person('villager', 24, 86, False, .5)
    boards_floor([(72, 90, 26), (168, 90, 26)], WOOD)
    table(34, 95, 52, 16, lights=lights)
    for x in (44, 58, 72):
        fill(rect(x, 73, x + 5, 79), WOOD, lambda a, q: .85 if a > x + 3 else .5); fill(rect(x, 72, x + 5, 74), BONE, lambda a, q: .9)
    stool(166, 95); stool(210, 96)
    return c


PLACES = {
    'crookedWatch': crooked_watch,
    'crookedWall': crooked_wall,
    'spearCemetery': spear_cemetery,
    'guardCanteen': guard_canteen,
}
