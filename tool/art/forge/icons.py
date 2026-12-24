"""The app's 20x20 icons. To add one: draw it here, run build.py and add the
entry (with its small one-colour glyph) to `PixelIcons` in pixel_icon.dart."""
import math

import engine as e
from backdrops import FIRE, IRON, fill, rect
from engine import ell, hexes, limb, line, paint, poly, px, vol

GOLD = hexes('5a3312', '96601f', 'd3963c', 'f4c766', 'fff0b8')
STEEL = hexes('20232f', '3d4454', '667084', '98a5b3', 'dfe8ec')
RED = hexes('3f0f18', '6b1826', '9e2a2b', 'd1493f', 'f58a6a')
WOOD = hexes('3b2114', '5f371d', '8a5628', 'b57a3c')
PAPER = hexes('6b4a2c', 'a57f4e', 'd6b77c', 'f1dfae')
BLUE = hexes('162848', '25508a', '3f86c9', '86c8f0')
BONE = hexes('4a4038', '8a7a66', 'c4b59a', 'efe6cf')
GREEN = hexes('123a28', '1f6a42', '35a35f', '7fdc8c')



def catalog():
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
    new('grimoire')                                # story tab: a tome that looks back
    vol(rect(4, 3, 18, 18), PAPER, .55)
    vol(poly((2, 3), (4, 1.5), (16, 1.5), (16, 16), (4, 16), (2, 17.5)), RED, .42)
    line(RED[0], 4, 2, 4, 15)
    for x, y in ((14, 2), (14, 14), (5, 2), (5, 14)):
        fill(rect(x, y, x + 2, y + 2), GOLD, lambda x, y: .6)
    vol(poly((5.5, 9), (10, 5.5), (14.5, 9), (10, 12.5)), GOLD, .5)
    px((255, 214, 120), (9, 8), (10, 8), (9, 9), (10, 9), (9, 10), (10, 10)); px(e.K, (10, 8), (10, 9), (10, 10))
    new('brand')                                   # Marks: a branded palm
    SKIN = hexes('5a2f22', '8e5138', 'c07f58', 'e5b48a')
    for x, y in ((5.5, 4.5), (8.6, 2.6), (11.6, 2.8), (14.4, 4.8)):
        limb([(x, y), (7 + (x - 5.5) * .72, 11)], [2.3, 2.5], SKIN, .6)
    limb([(2.8, 10), (7, 14)], [2.3, 3], SKIN, .5)
    vol(ell(10, 13.4, 4.8, 4.8), SKIN, .6)
    paint(poly((10, 9.6), (13, 13.4), (10, 17), (7, 13.4)) - poly((10, 11.8), (11.4, 13.4), (10, 15), (8.6, 13.4)), FIRE, lambda x, y: .8)
    new('people')                                  # People: two hooded strangers
    for cx, top, cloth in ((13.6, 3, BLUE[:3]), (7, 4.6, RED[:4])):
        vol(poly((cx - 5, 19), (cx - 4.2, 12), (cx, 9.5), (cx + 4.2, 12), (cx + 5, 19)), cloth, .5)
        vol(ell(cx, top + 4.6, 3.8, 4.6), cloth, .62)
        fill(ell(cx, top + 5.6, 2.1, 2.7), IRON, lambda x, y: .08)
        px((255, 190, 90), (int(cx) - 1, int(top) + 5), (int(cx) + 1, int(top) + 5))
    new('map')                                     # Realm: a worn map with a route
    vol(poly((2, 4), (7, 2.5), (13, 4.5), (18, 3), (18, 16), (13, 17.5), (7, 15.5), (2, 17)), PAPER, .68)
    line(PAPER[1], 7, 3, 7, 15); line(PAPER[1], 12, 5, 12, 16)
    px(RED[2], (4, 13), (5, 12), (6, 11), (8, 11), (9, 10), (10, 9), (11, 8))
    px(RED[3], (13, 6), (15, 6), (14, 7), (13, 8), (15, 8)); px(WOOD[1], (4, 6), (5, 6), (4, 7), (15, 13), (16, 13), (9, 14))
    new('skull')                                   # Boss: a skull with burning eyes
    vol(poly((6, 11), (14, 11), (13.6, 18), (6.4, 18)), BONE, .5)
    vol(ell(10, 8, 7.4, 6.8), BONE, .62)
    fill(ell(6.9, 9, 2.1, 2.3) | ell(13.1, 9, 2.1, 2.3) | poly((10, 11), (11.3, 13.4), (8.7, 13.4)), IRON, lambda x, y: .08)
    px(RED[3], (6, 9), (7, 9), (13, 9), (12, 9)); px(RED[4], (7, 8), (13, 8))
    line(BONE[0], 8, 15, 8, 17); line(BONE[0], 10, 15, 10, 17); line(BONE[0], 12, 15, 12, 17)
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
    fight(new)
    return out


def fight(new):
    """Blows of the enemies and answers of the hero."""
    SKIN = hexes('5a2f22', '8e5138', 'c07f58', 'e5b48a')
    LEATHER = hexes('2a1810', '4c2d1c', '75482b', 'a06b41')
    new('blow_quick')                              # a dagger with the wind behind it
    paint(poly((8, 9), (16.5, 1.5), (18.5, 1.5), (18.5, 3.5), (11, 12)), STEEL, lambda x, y: .92 if x + y < 20.5 else .6, .1)
    limb([(6.4, 8.6), (11.4, 13.6)], [2, 2], GOLD, .65)
    limb([(7.6, 12.4), (3.6, 16.4)], [2.6, 2.6], WOOD, .6); vol(ell(3, 17, 1.5, 1.5), GOLD, .7)
    px(STEEL[3], (2, 5), (3, 5), (4, 5), (5, 5), (4, 2), (5, 2), (6, 2), (7, 2), (8, 2), (1, 8), (2, 8), (3, 8))
    new('blow_heavy')                              # a war hammer coming down
    limb([(9, 11), (4, 18)], [2.4, 2.4], WOOD, .6)
    vol(poly((4.5, 5.5), (10, 1.5), (18, 10), (13, 15)), STEEL, .6)
    vol(poly((10, 1.5), (12.5, .8), (19, 8), (18, 10)), IRON[1:], .7)
    line(GOLD[3], 8, 4, 15, 12)
    px(FIRE[-2], (18, 14), (17, 16), (15, 18), (19, 16)); px(FIRE[-1], (16, 17), (18, 15))
    new('blow_sweep')                              # a wide arc
    vol(ell(9, 11, 8.6, 8.6) - ell(6.4, 13.4, 8, 8), STEEL, .7)
    m = ell(9, 11, 8.6, 8.6) - ell(7.6, 12.4, 8, 8)
    fill(m, FIRE, lambda x, y: .9)
    limb([(8, 13), (3, 18)], [2.4, 2.4], WOOD, .6)
    new('blow_grab')                               # an open claw
    for pts in (((5, 9), (2.5, 5.5), (4, 2)), ((8.4, 7.6), (7.6, 3.6), (9.4, .8)), ((11.8, 7.8), (12.8, 3.8), (15.4, 1.8)), ((14.4, 10.4), (17, 8), (18.4, 5))):
        limb(list(pts), [2.6, 2.2, 1.2], RED, .55)
    limb([(6, 14), (2, 12.4)], [2.6, 1.6], RED, .5)
    vol(ell(10, 12, 5.2, 4.8), RED, .5); vol(poly((6.5, 14), (13.5, 14), (13, 19), (7, 19)), IRON[1:], .5)
    new('blow_charge')                             # strength being gathered
    paint(ell(10, 10, 5, 5), FIRE, lambda x, y: 1 - math.hypot(x - 10, y - 10) / 7)
    for i in range(8):
        a = i * math.pi / 4
        line(FIRE[-2] if i % 2 else FIRE[-1], round(9.5 + 7 * math.cos(a)), round(9.5 + 7 * math.sin(a)), round(9.5 + 9 * math.cos(a)), round(9.5 + 9 * math.sin(a)))
    new('blow_counter')                            # an eye that waits
    vol(poly((1, 10), (5, 5.5), (10, 4), (15, 5.5), (19, 10), (15, 14.5), (10, 16), (5, 14.5)), BONE, .7)
    vol(ell(10, 10, 3.9, 4.4), BLUE, .6, outline=False)
    px(e.K, *[(9, y) for y in range(7, 13)], *[(10, y) for y in range(7, 13)]); px((255, 255, 255), (11, 7))
    limb([(1.6, 6.6), (10, 1.8), (18.4, 6.6)], [1.7, 1.7, 1.7], IRON[1:], .5)
    new('dodge')                                   # a boot that is already gone
    vol(poly((7, 1.5), (13, 1.5), (12.8, 10), (17.6, 13), (18.4, 16), (7, 16)), LEATHER, .6)
    vol(rect(6.6, 1, 13.4, 4), GOLD, .5); vol(rect(6.6, 16, 18.6, 18), IRON[1:], .4)
    px(STEEL[3], (1, 7), (2, 7), (3, 7), (4, 7), (2, 11), (3, 11), (4, 11), (0, 15), (1, 15), (2, 15), (3, 15), (4, 15))
    new('parry')                                   # two blades and a spark
    paint(poly((8, 18.6), (10.4, 18.6), (10.4, 3), (9.2, .8), (8, 3)), STEEL, lambda x, y: .9 if x < 9 else .6, .1)
    limb([(5.6, 15), (13, 15)], [1.9, 1.9], GOLD, .65)
    paint(poly((19, 6), (12, 9.6), (11, 8), (18.6, 3.6)), RED, lambda x, y: .75, .1)
    px(FIRE[-1], (10, 8), (11, 7), (11, 9), (12, 5), (13, 11), (8, 5), (7, 11), (6, 8), (5, 8), (9, 4))
