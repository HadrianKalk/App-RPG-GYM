"""Places of the Obsidian Gate: black stone, crimson cloth, torches."""
import math
import random

from backdrops import banner, brazier, torch
from scenery import *  # noqa: F403

COLD = hexes('0d0c14', '171622', '252434', '383749', '515066')
WARM = hexes('26110f', '4a2016', '7a3b20', 'ad6532', 'dd9c55')
FLAG = hexes('121019', '1e1c29', '302e3f', '474558', '64627a')
RED = CLOTH['red']
DUSK = hexes('0e0d1b', '1a1629', '2b2039', '452c46', '6b3d4a', '97554a')


def garrison_cells():
    """Celas da Guarnição: the hero inside, the corridor beyond the bars."""
    c = e.begin(W, H)
    lights = [(68, 34, 34), (172, 34, 34)]
    masonry(rect(0, 0, W, FLOOR), COLD, WARM, lights, .4, 13, 7, 11)
    hole = arch(48, 192, 6, FLOOR)
    fill(arch(43, 197, 1, FLOOR), COLD, lambda x, y: .74 - (.3 if (math.atan2(70 - y, x - 120) * 48 if y < 70 else y) % 8 < 1 else 0))
    masonry(hole, COLD, WARM, [(68, 36, 40), (172, 36, 40)], .32, 11, 6, 5)
    fill(arch(96, 144, 14, 80), COLD, lambda x, y: .72)
    fill(arch(99, 141, 17, 80), hexes('050509', '0b0a12', '14121d'), lambda x, y: .15 + .6 * (y - 17) / 60)
    for x in range(103, 141, 6):
        fill(rect(x, 17, x + 2, 80) & arch(99, 141, 17, 80), IRON, lambda a, q: .5 if a - x < 1 else .3)
    fill(rect(48, 80, 192, FLOOR), COLD, lambda x, y: .75 if y < 81 else .4)
    person('guard', 164, 84, True, .6)
    torch(68, 34); torch(172, 34)
    for x in list(range(52, 88, 8)) + list(range(156, 190, 8)):
        fill(rect(x, 6, x + 2, FLOOR) & hole, IRON, lambda a, q: .85 if a - x > 1 else .5)
    for y in (30, 60):
        fill((rect(48, y, 86, y + 2) | rect(156, y, 192, y + 2)) & hole, IRON, lambda a, q: .8 if q - y < 1 else .4)
    planks(rect(2, 72, 40, 75), (), base=.6); fill(rect(3, 68, 39, 72), CLOTH['bone'], lambda x, y: .4 + .1 * math.sin(x))
    for x in (5, 36):
        chain(x, 40, 72)
    for g in range(4):
        x0, y0 = 202 + g % 2 * 17, 20 + g // 2 * 10
        for i in range(4 if g < 3 else 2):
            line(COLD[4], x0 + i * 3, y0, x0 + i * 3, y0 + 5)
        if g < 3:
            line(COLD[4], x0 - 2, y0 + 5, x0 + 11, y0)
    for x in (206, 224):
        chain(x, 44, 62)
        fill(ell(x + .5, 64, 3, 3) - ell(x + .5, 64, 1.8, 1.8), IRON, lambda a, q: .7)
    flags(FLAG, WARM, [(68, 84, 28), (172, 84, 28)])
    straw = hexes('3a2a14', '6b4e22', 'a07c38')
    r = random.Random(3)
    for _ in range(90):
        x, y = r.gauss(30, 16), r.uniform(86, 97)
        line(straw[r.randrange(3)], x, y, x + r.uniform(-5, 5), y + r.uniform(-1, 1))
    skull(212, 91); vol(rect(196, 84, 205, 91), IRON, .5, outline=False)
    return c


def counting_yard():
    """Pátio da Contagem: where the Crown measures the Ember of each one."""
    c = e.begin(W, H)
    sky(DUSK, 60, 1.1, 20, 2)
    ridge(hexes('17131f', '221b2c', '30253a'), 40, 5, 3)
    lights = [(66, 40, 28), (174, 40, 28)]
    masonry({p for p in rect(0, 24, W, FLOOR) if p[1] > 29 or (p[0] // 9) % 2}, COLD, WARM, lights, .44, 14, 7, 21)
    tower = rect(78, 6, 162, FLOOR) | {p for p in rect(76, 0, 164, 7) if (p[0] // 7) % 2}
    masonry(tower, COLD, WARM, lights, .52, 14, 7, 9)
    fill(arch(93, 147, 18, FLOOR), COLD, lambda x, y: .85)
    gate = arch(96, 144, 21, FLOOR)
    fill(gate, hexes('060509', '0d0b12', '171320'), lambda x, y: .2 + .5 * (y - 21) / 60)
    for x in range(100, 144, 6):
        fill(rect(x, 21, x + 2, 42) & gate, IRON, lambda a, q: .75 if a - x > 1 else .45)
        px(IRON[4], (x, 42), (x, 43))
    fill(rect(96, 32, 144, 34) & gate, IRON, lambda a, q: .7)
    banner(80, 12, 12, 26, RED, GOLD[2]); banner(148, 12, 12, 26, RED, GOLD[2], 4)
    torch(66, 42); torch(174, 42)
    person('scribe', 30, 80); table(4, FLOOR + 3, 48, 17)
    fill(rect(8, 67, 20, 70) | rect(36, 66, 46, 70), CLOTH['bone'], lambda x, y: .8 if y < 69 else .4)
    candle(26, 70)
    person('crown', 66, 85)
    for i, (x, k) in enumerate(((176, 'woman'), (195, 'elder'), (213, 'villager'), (231, 'hood'))):
        person(k, x, 86 + i % 2, True)
    flags(FLAG, WARM, [(66, 86, 26), (174, 86, 26)])
    return c


def last_shift_tavern():
    """Taverna do Último Turno: guards coming off duty."""
    c = e.begin(W, H)
    lights = [(34, 66, 44), (120, 16, 34), (206, 14, 30)]
    masonry(rect(0, 0, W, FLOOR), COLD, WARM, lights, .42, 14, 7, 31)
    for x in (0, 62, 172, 234):
        beam(x, 0, x + 6, FLOOR, lights)
    beam(0, 5, W, 11, lights)
    masonry(rect(8, 30, 60, FLOOR), COLD, WARM, [(34, 70, 40)], .55, 9, 6, 2)
    fill(arch(16, 52, 42, FLOOR), hexes('0c0608', '1c0b0a', '3a1610'), lambda x, y: .3 + .6 * (y - 42) / 40)
    beam(5, 27, 63, 32, lights)
    for x, s in ((26, 1.6), (34, 2.2), (43, 1.5)):
        flame(x, 82, s)
    fill(rect(20, 80, 48, 83), WOOD, lambda a, q: .6)
    shelf(182, 48, 50, 'bottles', 4, 2, 13, lights=lights)
    person('villager', 210, 68, True, .4, keep=.62)
    planks(rect(178, 63, W, FLOOR), lights, w=7, base=.5); beam(174, 59, W, 64, lights)
    for x in (184, 192, 230):
        fill(rect(x, 53, x + 5, 59), IRON, lambda a, q: .8 if a - x > 3 else .5)
    lantern(120, 17, 11); lantern(206, 15, 11)
    banner(96, 20, 13, 24, RED, GOLD[2], 5)
    for x in (134, 156):
        vol(ell(x, 32, 9, 10), IRON, .5, outline=False); fill(ell(x, 32, 6.5, 7.5), RED, lambda a, q: .7 - .04 * math.hypot(a - x - 2, q - 29))
        px(GOLD[3], (x, 32), (x - 1, 32), (x, 31), (x - 1, 31))
    person('guard', 80, 83); person('smith', 158, 83, True)
    boards_floor([(36, 86, 42), (120, 92, 30)])
    table(56, 90, 32, 16, lights=lights); candle(66, 74); barrel(228, 95)
    return c


def obsidian_gate():
    """Portão de Obsidiana: the fortress seen from the road."""
    c = e.begin(W, H)
    sky(DUSK, 78, 1.0, 26, 4)
    disc(52, 20, 9, hexes('6b3d4a', 'a86a52', 'dca06a', 'f6d79a'))
    clouds(DUSK[2:5], ((64, 25, 40), (150, 15, 50), (20, 32, 34)), 2)
    ridge(hexes('17131f', '201a2b', '2b2236'), 52, 9, 8)
    lights = [(92, 62, 24), (148, 62, 24)]
    glass = hexes('08070d', '121019', '1f1c2b', '33304a', '56527a')
    # black glass towers: facets instead of blocks
    def facet(m, x0, seed):
        r = random.Random(seed)
        f = [(r.uniform(-1.4, 1.4), r.randrange(8, 17)) for _ in range(4)]
        lit(m, glass, WARM, lights, lambda x, y: .4 + sum(.13 if ((x - x0) + k * y) % (2 * n) < n else -.1 for k, n in f) * .55 + .003 * (60 - y))
    for x0, w, top, tip in ((6, 26, 40, 24), (36, 24, 30, 12), (182, 24, 26, 8), (212, 26, 42, 25)):
        m = rect(x0, top, x0 + w, FLOOR) | poly((x0 - 2, top), (x0 + w * .55, tip), (x0 + w + 2, top))
        facet(m, x0, x0)
        for y in (top + 9, top + 22):
            window(x0 + w // 2 - 2, y, 4, 7, (x0 + y) % 3 == 0, False)
    facet(rect(58, 36, 184, FLOOR) | {p for p in rect(58, 31, 184, 37) if (p[0] // 7) % 2}, 58, 77)
    facet(rect(82, 16, 160, FLOOR) | poly((79, 16), (92, 2), (103, 13), (120, -8), (138, 13), (150, 2), (163, 16)), 82, 5)
    fill(arch(98, 144, 28, FLOOR), glass, lambda x, y: .9)
    hole = arch(101, 141, 31, FLOOR)
    fill(hole, hexes('1a0a0a', '3c150e', '7a2c14', 'b8521e', 'eb9238'), lambda x, y: .8 - .035 * math.hypot(x - 121, (y - 76) * .6) + .05 * (phase() == 1))   # the Furnace burns behind it
    for x in range(104, 141, 6):
        fill(rect(x, 31, x + 2, 48) & hole, IRON, lambda a, q: .35)
    for x in (84, 146):
        banner(x, 30, 12, 24, RED, GOLD[2])
    person('crown', 84, 86); person('crown', 160, 86, True)
    flags(FLAG, WARM, [(121, 84, 34)])
    return c


def repose_village():
    """Vila do Repouso: everybody sits still, and iron bleeds rust."""
    c = e.begin(W, H)
    pale = hexes('24222e', '363240', '4f4853', '6d6165', '8d7b74')
    sky(pale, 74, 1.0)
    ridge(hexes('242029', '322c36', '433b44'), 46, 5, 12)
    lights = [(120, 40, 1)]
    wall = hexes('1f1a1d', '332a2b', '4c3f3c', '685750', '857165')
    for x, w, h, sl, on, sd in ((-6, 50, 50, 8, (), 1), (48, 40, 42, 9, (0,), 2), (150, 40, 44, 8, (), 3), (194, 52, 52, 8, (1,), 4)):
        house(x, FLOOR, w, h, wall, hexes('1a1419', '2a2026', '3d2f35', '54424a'), (), slant=sl, lit_windows=on, seed=sd)
        door(x + w // 2 - 7, FLOOR - 27, 13, 27)
    rust = hexes('3c140c', '6b2814', '9c4520')
    r = random.Random(5)                            # rust running down the walls
    for _ in range(40):
        x, y = r.choice((r.randrange(0, 86), r.randrange(152, 240))), r.randrange(40, 70)
        for k in range(r.randrange(4, 14)):
            if (x + y + k) % 2 or r.random() < .5:
                px(rust[min(2, k // 4)], (x, y + k))
    deadtree(119, FLOOR, 56, 7)
    for x, k, f in ((30, 'elder', False), (70, 'woman', False), (168, 'villager', True), (206, 'elder', True)):
        person(k, x, 100, f, .55, (30, 26, 34), keep=.62)   # sitting on the kerb
    fill(rect(14, 89, 86, 92) | rect(152, 89, 222, 92), WOOD, lambda x, y: .7 if y < 90 else .4)
    ground(hexes('1f1a1f', '2f282c', '463c3d', '5f5250', '786860'), WARMSTONE, (), 6)
    for x, k, f in ((30, 'elder', False), (70, 'woman', False), (168, 'villager', True), (206, 'elder', True)):
        person(k, x, 90, f, .5, (30, 26, 34), keep=.66)
    fill(rect(10, 86, 90, 90) | rect(150, 86, 226, 90), WOOD, lambda x, y: .75 if y < 87 else .4)
    for x in (16, 82, 156, 218):
        beam(x, 90, x + 3, 95)
    particles([(120, 104, 96), (92, 80, 78)], 40, 8, 0, 84, 1, 2)
    return c


def enclosure():
    """Recinto: inside the wall that closed over eight families."""
    c = e.begin(W, H)
    grey = hexes('16171d', '23252d', '363943', '4f535e', '6e727c')
    lights = [(76, 72, 30)]
    masonry(rect(0, 0, W, FLOOR), grey, WARMSTONE, lights, .4, 20, 11, 4)
    # the wall leans in and only a strip of sky is left
    strip = poly((60, 0), (184, 0), (168, 13), (80, 11))
    fill(strip, hexes('4a5266', '76809a', 'aab2c2'), lambda x, y: .8 - .04 * y)
    r = random.Random(9)
    for x0, y0, n in ((104, 11, 26), (148, 13, 34), (204, 0, 30), (24, 0, 24)):   # cracks
        x = x0
        for k in range(n):
            px(grey[0], (x, y0 + k)); px(grey[4], (x + 1, y0 + k))
            x += r.choice((-1, 0, 0, 1))
    for cx, cy, rr in ((210, 40, 12), (30, 30, 9)):    # stones like shoulders pushing out
        vol(ell(cx, cy, rr, rr * .8), grey, .55, outline=False)
    wall = hexes('231a16', '3a2a22', '574031', '755843')
    for x, w, sd in ((4, 44, 1), (52, 34, 2), (160, 38, 3), (202, 44, 4)):   # huts against it
        m = rect(x, 46, x + w, FLOOR)
        planks(m, lights, wall, w=6, seed=sd); beam(x - 3, 42, x + w + 3, 47, lights)
        door(x + w // 2 - 7, 54, 14, 30, WOOD, lights, sd == 2)
    window(170, 56, 7, 8, True); window(10, 56, 7, 8, True)
    line(DARKWOOD[1], 86, 48, 160, 46)               # washing line
    for x, k in ((98, 'bone'), (110, 'red'), (136, 'grey'), (148, 'blue')):
        fill(rect(x, 48, x + 9, 60), CLOTH[k], lambda a, q: .5 + .2 * math.sin(a) - .02 * (q - 48))
    person('elder', 58, 87); person('woman', 188, 87, True)
    ground(hexes('17161a', '26242a', '3a363b', '534d4f', '6b6462'), WARMSTONE, [(76, 88, 24)], 9)
    brazier(82, 74)
    for x, y in ((212, 94), (222, 96)):
        vol(ell(x, y - 3, 6, 4), grey, .6, outline=False)
    return c


def enclosure_wall():
    """The north face of the wall, outside: battle scars and a narrow slit."""
    c = e.begin(W, H)
    sky(hexes('2b3040', '3f465a', '5d6478', '858a98', 'aaa9a8'), 60, 1.0)
    ridge(hexes('262b38', '333949', '454c5e'), 40, 8, 31)
    grey = hexes('191b22', '282b34', '3d414c', '585d69', '7b808a')
    top = lambda x: 12 + 4 * math.sin(x * .05) + (3 if int(x // 13) % 3 == 0 else 0) - 5 * (90 < x < 150)
    m = {(x, y) for x in range(0, W) for y in range(int(top(x)), FLOOR) if x > 20 - (y - 10) * .3}
    masonry(m, grey, WARMSTONE, (), .5, 22, 11, 8)
    for x, y, w in ((40, 34, 12), (196, 30, 14), (72, 58, 10), (176, 62, 11)):   # hammer craters
        fill(ell(x, y, w, w * .7), grey, lambda a, q: .3 + .035 * ((a - x) - (q - y)))
        for k in range(7):
            ang = k * .9 + x
            line(grey[0], x + math.cos(ang) * w * .7, y + math.sin(ang) * w * .5, x + math.cos(ang) * w * 1.7, y + math.sin(ang) * w * 1.1)
    # the face that is not quite a face
    for x in (106, 130):
        fill(rect(x, 24, x + 9, 27), grey, lambda a, q: .1)
        fill(rect(x - 1, 21, x + 10, 24), grey, lambda a, q: .85)
    fill(rect(118, 26, 124, 36), grey, lambda a, q: .8 - .1 * (a - 118)); fill(rect(108, 42, 134, 44), grey, lambda a, q: .12)
    fill(rect(214, 46, 216, 62), hexes('d6a050'), lambda a, q: 0)    # the slit where somebody watches the road
    for x, y, d in ((52, 72, 1), (160, 66, -1), (206, 70, -1)):      # old spears and arrows
        line(WOOD[3], x, y, x - 14 * d, y + 15); line(IRON[4], x, y, x + 2 * d, y - 2)
    ground(hexes('22242a', '32343a', '484a4e', '646462', '82807a'), WARMSTONE, (), 12, hexes('2f3a2c', '46543c', '5f6c4c'))
    for x, y, s in ((24, 90, 9), (208, 92, 10), (186, 88, 6), (54, 88, 5)):
        vol(ell(x, y - s * .4, s, s * .6), grey, .6, outline=False)
    return c


def voteless_fort():
    """Forte Sem-Voto: a yard of men who swore to nobody."""
    c = e.begin(W, H)
    sky(hexes('120f1c', '1d1829', '2d2436', '463343', '6a4a4c'), 60, 1.0, 14, 6)
    ridge(hexes('15121c', '1f1a27', '2b2433'), 40, 6, 17)
    lights = [(48, 62, 34), (192, 62, 34)]
    brown = hexes('141114', '231c1e', '382d2d', '52433f', '6e5b53')
    stakes = {(x, y) for x in range(W) for y in range(26 + abs(x % 9 - 4) + (x // 9 * 5) % 4, FLOOR)}
    lit(stakes, DARKWOOD, WARMWOOD, lights, lambda x, y: .5 + .22 * math.sin((x % 9) / 9 * 3.1) - .2 + .06 * math.sin(y * .4 + x // 9) - (.2 if x % 9 < 1 else 0))
    beam(0, 44, W, 47, lights, DARKWOOD); beam(0, 72, W, 75, lights, DARKWOOD)
    # the gate that never closes again
    fill(rect(92, 18, 150, FLOOR), hexes('1d1829', '35293a', '58404a', '8a6056'), lambda x, y: .1 + .012 * (y - 18))
    ridge_ = {p for p in rect(92, 60, 150, FLOOR) if p[1] > 66 + 3 * math.sin(p[0] * .2)}
    fill(ridge_, brown, lambda x, y: .35)
    for x in (86, 148):
        beam(x, 8, x + 8, FLOOR, lights)
    beam(80, 10, 162, 16, lights)
    planks(poly((94, 20), (106, 26), (106, 80), (94, FLOOR)), lights, w=5)   # leaf hanging from one hinge
    # forty-one names carved on the beam and on shields without any crest
    for i in range(20):
        px(WOOD[0], (90 + i * 3.4, 12), (91 + i * 3.4, 12), (90 + i * 3.4, 14))
    for x, y in ((24, 56), (66, 58), (176, 58), (216, 56)):
        vol(ell(x, y, 8, 9), IRON, .5, outline=False); line(IRON[0], x - 5, y - 5, x + 5, y + 6)
    for x in (12, 40, 200, 230):
        line(WOOD[3], x, 20, x + 2, FLOOR); fill(poly((x - 3, 21), (x, 11), (x + 3, 21)), IRON, lambda a, q: .8)
    person('guard', 64, 86); person('smith', 178, 86, True); person('hood', 206, 87, True)
    ground(brown, WARMSTONE, [(48, 86, 30), (192, 86, 30)], 5, ruts=True)
    brazier(48, 70); brazier(192, 70)
    return c


def obsidian_palace():
    """Palácio de Obsidiana: the Crown's hall above the Furnace."""
    c = e.begin(W, H)
    glass = hexes('07060c', '110f19', '1d1a29', '302c44', '544f74')
    lights = [(64, 46, 30), (176, 46, 30), (120, 60, 26)]
    def wall(x, y):
        k = ((x * .5 + y) % 26 < 13) * .1 + ((x * .5 - y) % 34 < 17) * .1
        return .28 + k
    lit(rect(0, 0, W, FLOOR), glass, WARM, lights, wall)
    # tall windows over the red glow of the Furnace
    for x in (22, 78, 142, 198):
        fill(arch(x - 2, x + 22, 6, 60), GOLD, lambda a, q: .35)
        fill(arch(x, x + 20, 8, 58), hexes('1c0a12', '3f1218', '7a2320', 'b8481f', 'e88a34'), lambda a, q: .1 + .017 * (q - 8) + .04 * (phase() == (x // 20) % 3))
        for k in (6, 13):
            fill(rect(x + k, 8, x + k + 1, 58), glass, lambda a, q: .1)
        for y in (24, 41):
            fill(rect(x, y, x + 20, y + 1), glass, lambda a, q: .1)
    for x in (4, 54, 178, 226):
        pillar(x, 11, 0, lights, glass, WARM)
        fill(rect(x - 2, 4, x + 13, 5) | rect(x - 2, 79, x + 13, 80), GOLD, lambda a, q: .8)
    # the throne of iron crowns
    for i in range(3):
        fill(rect(92 - i * 7, 72 + i * 4, 150 + i * 7, 76 + i * 4), glass, lambda a, q: .95 if q % 4 < 1 else .5)
    vol(poly((102, 73), (99, 22), (106, 30), (111, 10), (116, 24), (121, 2), (126, 24), (131, 10), (136, 30), (143, 22), (140, 73)), IRON, .45, outline=False, tex=lambda a, q: .12 if int(a + q * .4) % 7 < 2 else -.05)
    fill(poly((108, 70), (108, 34), (121, 26), (134, 34), (134, 70)), RED, lambda a, q: .5 + .1 * math.sin(a * .8))
    person('crown', 74, 86); person('crown', 168, 86, True)
    flags(hexes('0b0a12', '161420', '262338', '3a3654', '5a5580'), WARM, [(64, 88, 26), (176, 88, 26)])
    fill(poly((104, FLOOR), (138, FLOOR), (156, H), (86, H)), RED, lambda x, y: .6 + .1 * math.sin(y * 2.2))
    for sgn in (-1, 1):
        for y in range(FLOOR, H):
            px(GOLD[2 + y % 2], (121 + sgn * int(16 + (y - FLOOR) * 1.05), y))
    brazier(56, 66); brazier(186, 66)
    return c


PLACES = {
    'obsidianGate': obsidian_gate,
    'lastShiftTavern': last_shift_tavern,
    'countingYard': counting_yard,
    'garrisonCells': garrison_cells,
    'reposeVillage': repose_village,
    'enclosure': enclosure,
    'enclosureWall': enclosure_wall,
    'votelessFort': voteless_fort,
    'obsidianPalace': obsidian_palace,
}
