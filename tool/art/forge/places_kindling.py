"""Places of Last Kindling: the biggest city left, brown timber and lamplight."""
from places_slag import stall
from scenery import *  # noqa: F403

SKY = hexes('12121f', '1f1b2e', '322840', '4f3a4c', '785353', 'a87a5e')
WALL = hexes('1e1816', '33271f', '4f3b2c', '70543c', '957352')
WARM = WARMWOOD
ROOF = hexes('1a1218', '2c1d22', '46302f', '64473f')
STREET = hexes('17151a', '27242a', '3c373c', '565053', '736b68')
FAR = hexes('1c1826', '282233', '372d40')


def skyline(y, seed, ramp=FAR, windows=True):
    r = random.Random(seed)
    x = -4
    while x < W:
        w, h = r.randrange(12, 26), r.randrange(8, 24)
        fill(rect(x, y - h, x + w, FLOOR) | poly((x - 1, y - h), (x + w / 2, y - h - r.randrange(5, 13)), (x + w + 1, y - h)), ramp, lambda a, q: .5 + .1 * (a > x + w / 2) - .004 * (q - y))
        if windows:
            for _ in range(2):
                px((206, 142, 66), (x + r.randrange(3, w - 2), y - r.randrange(1, max(2, h - 2))))
        x += w - 2


def last_kindling():
    """Última Lenha: the street that every road ends in."""
    c = e.begin(W, H)
    sky(SKY, 72, 1.0, 14, 5)
    clouds(SKY[2:5], ((70, 14, 50), (190, 22, 44)), 3)
    skyline(48, 4)
    lights = [(74, 40, 26), (170, 40, 26)]
    for i, (x, w, h, sl) in enumerate(((-10, 42, 58, 8), (30, 36, 46, 9), (146 + 32, 34, 44, 9), (208, 46, 60, 8))):
        house(x, FLOOR, w, h, WALL, ROOF, lights, slant=sl, lit_windows=(i % 2, 1), seed=i)
        door(x + w // 2 - 7, FLOOR - 29, 13, 29, lights=lights)
    # the city gate, wood nailed over wood
    beam(76, 14, 84, FLOOR, lights); beam(158, 14, 166, FLOOR, lights); planks(rect(70, 10, 172, 24), lights, WOOD, WARM, .5, 7, True); beam(68, 7, 174, 11, lights)
    fill(ell(121, 17, 5, 5), GOLD, lambda x, y: .7); flame(121, 19, .55)
    lantern(80, 40); lantern(162, 40)
    person('villager', 66, 86); person('woman', 176, 87, True); person('hood', 204, 88, True)
    cobbles(STREET, WARMSTONE, [(80, 88, 22), (162, 88, 22)])
    barrel(22, 94); crate(218, 96)
    return c


def berta_inn():
    """Estalagem da Berta: every road passes through this counter."""
    c = e.begin(W, H)
    lights = [(192, 66, 42), (64, 18, 32), (124, 16, 30)]
    lit(rect(0, 0, W, FLOOR), WALL, WARM, lights, lambda x, y: .42 + random.Random(int(x // 9) * 31 + int(y // 6)).uniform(-.05, .05))
    for x in (0, 88, 154, 234):
        beam(x, 0, x + 6, FLOOR, lights)
    beam(0, 8, W, 14, lights); beam(0, 52, 90, 55, lights)
    masonry(rect(164, 34, 220, FLOOR), STREET, WARMSTONE, [(192, 70, 40)], .55, 9, 6, 2)
    fill(arch(172, 212, 44, FLOOR), hexes('0c0608', '1c0b0a', '3a1610'), lambda x, y: .3 + .6 * (y - 44) / 40)
    beam(160, 30, 224, 35, lights)
    for x, s in ((184, 1.6), (193, 2.2), (201, 1.5)):
        flame(x, 82, s)
    vol({p for p in ell(192, 60, 9, 7) if p[1] > 56}, IRON, .5, outline=False); line(IRON[2], 192, 44, 192, 57)
    for i in range(7):                                # stairs to the rooms upstairs
        beam(96 + i * 8, 78 - i * 9, 106 + i * 8, 81 - i * 9, lights); fill(rect(97 + i * 8, 81 - i * 9, 105 + i * 8, 88 - i * 9), WOOD, lambda a, q: .25)
    shelf(8, 48, 74, 'bottles', 7, 2, 13, lights=lights)
    person('woman', 44, 70, False, .3, (34, 20, 12), keep=.62)
    planks(rect(0, 64, 82, FLOOR + 3), lights, WOOD, WARM, .5, 8); beam(-2, 59, 86, 65, lights)
    for x in (10, 18, 68):
        fill(rect(x, 53, x + 5, 59), WOOD, lambda a, q: .8 if a > x + 3 else .5)
    lantern(64, 19, 14); lantern(124, 17, 14)
    person('elder', 160, 85, True, .42)
    boards_floor([(192, 88, 40), (120, 92, 30)], WOOD, WARM)
    table(204, 95, 34, 16, lights=lights); candle(214, 79)
    return c


def berta_room():
    """Quarto de cima da estalagem: one bed, one window, one lock."""
    c = e.begin(W, H)
    lights = [(66, 58, 34)]
    planks(rect(0, 0, W, FLOOR), lights, WALL, WARM, .42, 12, seed=6)
    fill(poly((0, 0), (46, 0), (0, 34)) | poly((W, 0), (W - 46, 0), (W, 34)), ROOF, lambda x, y: .4)
    line(WOOD[3], 46, 0, 0, 34); line(WOOD[3], W - 46, 0, W, 34)
    fill(rect(98, 14, 146, 52), WOOD, lambda x, y: .75)
    fill(rect(101, 17, 143, 49), SKY, lambda x, y: .1 + .024 * (y - 17))
    m = rect(101, 17, 143, 49)
    for x, h in ((101, 12), (111, 18), (123, 9), (132, 15)):
        fill((rect(x, 49 - h, x + 10, 49) | poly((x - 1, 49 - h), (x + 5, 43 - h), (x + 11, 49 - h))) & m, FAR, lambda a, q: .5); px((206, 142, 66), (x + 4, 46 - h // 2))
    fill(rect(121, 17, 123, 49) | rect(101, 32, 143, 34), WOOD, lambda x, y: .6)
    for x in (92, 144):
        fill(rect(x, 12, x + 8, 58), CLOTH['red'], lambda a, q: .5 + .22 * math.sin(a * 1.4))
    beam(88, 10, 156, 13, lights)
    # bed
    beam(160, 50, 164, 90); beam(232, 58, 236, 90); planks(rect(164, 74, 234, 86), (), WOOD, w=12, base=.5)
    fill(rect(164, 66, 234, 75), CLOTH['bone'], lambda x, y: .6 - .03 * (y - 66)); fill(ell(174, 65, 9, 4.5), CLOTH['bone'], lambda x, y: .8 - .05 * (y - 62))
    fill(rect(186, 64, 234, 78), CLOTH['green'], lambda x, y: .5 + .12 * math.sin(x * .4) - .02 * (y - 64))
    boards_floor([(66, 88, 28)], WOOD, WARM)
    rug(82, 160, 88, 98, CLOTH['ochre'])
    planks(rect(48, 68, 82, 88), lights, WOOD, WARM, .5, 17); beam(46, 65, 84, 69, lights); px(GOLD[3], (60, 77), (61, 77), (72, 77), (73, 77))
    candle(66, 65, 6); fill(rect(52, 60, 56, 65), CLOTH['blue'], lambda a, q: .6)
    door(8, 28, 28, 56, WOOD, lights)
    return c


def four_roads_square():
    """Praça das Quatro Estradas: the post that points everywhere."""
    c = e.begin(W, H)
    sky(SKY, 70, 1.0, 12, 8)
    skyline(52, 11)
    lights = [(30, 44, 24), (212, 44, 24)]
    for i, (x, w, h) in enumerate(((-12, 48, 60), (32, 34, 48), (176, 34, 46), (206, 48, 62))):
        house(x, FLOOR, w, h, WALL, ROOF, lights, slant=8, lit_windows=(1 - i % 2,), seed=i + 6)
    beam(160, 14, 164, FLOOR + 4)                     # signpost
    for y, d, col in ((18, 1, 3), (27, -1, 2), (36, 1, 2), (45, -1, 3)):
        fill(poly((162, y), (162 + d * 20, y), (162 + d * 25, y + 3.5), (162 + d * 20, y + 7), (162, y + 7)), WOOD, lambda a, q: .7 - .03 * (q - y))
        for k in range(4, 18, 3):
            px(WOOD[0], (162 + d * k, y + 3), (162 + d * k + 1, y + 3 + k % 2))
    vol(ell(78, 80, 25, 5), STREET, .6, outline=False); vol(rect(56, 80, 100, FLOOR + 5), STREET, .5, outline=False)   # dry fountain
    fill(ell(78, 79.5, 21, 3.2), hexes('0e1016', '191c26'), lambda a, q: .5)
    vol(rect(74, 52, 82, 79), STREET, .55, outline=False); vol(ell(78, 51, 10, 3), STREET, .6, outline=False); vol(poly((74, 49), (75, 36), (81, 36), (82, 49)), STREET, .6, outline=False)
    lantern(30, 44, 36); lantern(212, 44, 36)
    person('villager', 38, 87); person('crown', 196, 87, True)
    cobbles(STREET, WARMSTONE, [(30, 88, 20), (212, 88, 20)])
    return c


def ash_fair():
    """Feira da Cinza: stalls, bunting and grey snow that is not snow."""
    c = e.begin(W, H)
    sky(SKY, 70, .9, 10, 3)
    skyline(46, 21)
    lights = [(56, 36, 34), (184, 36, 34), (120, 20, 24)]
    fill(rect(0, 58, W, FLOOR), WALL[:3], lambda x, y: .5)
    for y0, a, b_ in ((8, 0, 122), (12, 118, 240)):    # bunting
        for x in range(a, b_):
            y = y0 + 9 * math.sin((x - a) / (b_ - a) * math.pi)
            px(DARKWOOD[2], (x, y))
            if (x - a) % 11 == 5:
                k = ('red', 'ochre', 'blue', 'green')[(x // 11) % 4]
                sw = (phase() + x) % 3 - 1
                fill(poly((x - 3, y + 1), (x + 4, y + 1), (x + sw, y + 8)), CLOTH[k], lambda p, q: .8)
    for x in (30, 84, 156, 212):
        lantern(x, 30, 16)
    person('merchant', 54, 82, False, .4); person('villager', 186, 82, True, .4)
    stall(28, FLOOR + 3, 56, 'ochre', 'red', 5, lights); stall(158, FLOOR + 3, 60, 'violet', 'bone', 9, lights)
    person('woman', 100, 86, True); person('smith', 224, 88, True)
    ground(STREET, WARMSTONE, [(56, 90, 28), (184, 90, 28)], 31)
    sack(20, 95, CLOTH['ochre']); barrel(150, 95); crate(206, 97, 14, 10)
    particles([(148, 140, 136), (110, 104, 104)], 50, 12, 0, 96, 2, 4)
    return c


PLACES = {
    'lastKindling': last_kindling,
    'bertaInn': berta_inn,
    'bertaRoom': berta_room,
    'fourRoadsSquare': four_roads_square,
    'ashFair': ash_fair,
}
