"""Roads and places without a name: wherever else the story may lead."""
from backdrops import torch
from scenery import *  # noqa: F403

DUSK = hexes('141320', '231d2e', '3a2c3d', '5a414b', '835d55', 'b18664')
NIGHT = hexes('0b0d16', '131826', '1f2637', '30394c', '475162', '666f78')
GREY = hexes('23252d', '363942', '4e515a', '6b6c71', '8b8883', 'aea594')
STREET = hexes('17161b', '27252b', '3c393f', '56514f', '736b64')
EARTH = hexes('1d1a1a', '302a27', '4a3f38', '685849', '87745d')
GRASS = hexes('23291d', '3a4329', '5b6339')
FAR = hexes('171824', '222433', '313445')
CAVE = hexes('0b0c12', '15171f', '232630', '363a45', '4f535d')
WALL = hexes('1d1816', '32281f', '4d3c2c', '6d553d', '8f7352')
LEAF = hexes('0c100f', '151b17', '212a21', '313d2c')


def crown_road():
    """Estrada da Coroa: fast, watched, known by everybody."""
    c = e.begin(W, H)
    sky(GREY, 70, 1.0)
    clouds(GREY[2:5], ((60, 14, 60), (170, 22, 70), (110, 30, 40)), 3)
    ridge(hexes('32363f', '444850', '595b61'), 46, 9, 7); ridge(hexes('24272d', '33363b', '46484a'), 58, 5, 19)
    fill(poly((112, 60), (130, 60), (164, FLOOR), (76, FLOOR)), STREET, lambda x, y: .85 - .01 * (y - 60) - (.2 if int(y) % 4 == 0 else 0))
    for x, h in ((70, 12), (90, 7), (152, 7), (172, 12)):    # mile stones and the Crown's posts
        beam(x, 62 - h, x + 2, 66, (), DARKWOOD); fill(rect(x + 2, 63 - h, x + 5 + h // 3, 63 - h + h // 2), CLOTH['red'], lambda a, q: .6)
    lights = [(34, 38, 22)]
    beam(32, 34, 36, FLOOR + 6, lights); beam(24, 32, 44, 35, lights); lantern(34, 42)
    masonry(arch(196, 216, 56, FLOOR + 5), STONE, WARMSTONE, (), .6, 11, 6, 4)
    for k in (0, 4, 8):
        fill(rect(202 + k, 66, 204 + k, 73), STONE, lambda a, q: .1)
    ground(EARTH, WARMSTONE, [(34, 88, 16)], 6, GRASS, True)
    return c


def hidden_trail():
    """Trilha escondida: somebody has to show it."""
    c = e.begin(W, H)
    sky(NIGHT, 70, 1.1, 20, 4)
    disc(132, 20, 8, hexes('6a7684', '9ca6aa', 'cbd0c6', 'f0eeda'))
    fill(rect(0, 64, W, FLOOR), LEAF, lambda x, y: .75 - .02 * (y - 64))
    for y, h, k in ((62, 48, 0), (72, 62, 1)):
        for x in range(-6 + k * 9, W + 10, 21 - k * 2):
            if abs(x - 124) > 17 - k * 4:
                pine(x, y + 8, h * (.75 + .3 * math.sin(x)), [mix(v, NIGHT[2], .45 - k * .3) for v in LEAF], x)
    fill(poly((116, 70), (134, 70), (150, FLOOR), (92, FLOOR)), EARTH, lambda x, y: .4 + .1 * math.sin(x * .3 + y))
    for x in (20, 214):                               # big trunks in front
        deadtree(x, FLOOR + 4, 100, x, LEAF + [LEAF[3]])
    for x, y in ((62, 66), (64, 66), (178, 58), (180, 58)):    # somebody small is looking
        if phase() != 2 or x > 100:
            px((206, 178, 88), (x, y))
    fill(rect(84, 60, 86, 72), CLOTH['ochre'], lambda a, q: .7); fill(rect(80, 63, 90, 65), CLOTH['ochre'], lambda a, q: .8)   # knot that marks the way
    ground(hexes('121613', '1e241d', '2e3629', '444d38', '5d6547'), WARMSTONE, (), 9, GRASS)
    mist([(76, 88, 96), (58, 68, 78)], 76, 9, .4, 5)
    return c


def closed_road():
    """Caminho fechado: opens only for those close to the power that keeps it."""
    c = e.begin(W, H)
    sky(NIGHT, 66, 1.0, 16, 11)
    lights = [(66, 44, 28), (174, 44, 28)]
    ridge(FAR, 58, 5, 16)
    for x0, d in ((0, 1), (W, -1)):                   # canyon
        m = {(x, y) for x in range(W) for y in range(FLOOR) if (x - x0) * d < 62 + 10 * math.sin(y * .1) + 6 * math.sin(y * .31) - (FLOOR - y) * .22}
        lit(m, CAVE, WARMSTONE, lights, lambda x, y: .45 + .16 * math.sin(x * .16 + math.sin(y * .13) * 2) - .1 * math.sin(y * .4 + x * .05))
    planks({(x, y) for x, y in rect(66, 26, 176, FLOOR) if y > 28 + abs(x % 11 - 5)}, lights, DARKWOOD, WARMWOOD, .5, 11, seed=8)
    for y in (42, 66):
        beam(62, y, 180, y + 4, lights, DARKWOOD)
    for x in range(72, 176, 11):
        px(IRON[4], (x, 43), (x, 67))
    vol(ell(121, 55, 9, 9), IRON, .5, outline=False); fill(ell(121, 55, 6, 6), CLOTH['red'], lambda a, q: .6)
    chain(98, 48, 52); line(IRON[3], 90, 56, 112, 54); line(IRON[3], 130, 54, 152, 56)
    torch(66, 44); torch(174, 44)
    person('crown', 78, 86); person('monk', 168, 86, True)
    ground(EARTH, WARMSTONE, [(66, 88, 22), (174, 88, 22)], 2, None, True)
    return c


def boar_stream():
    """Riacho da estrada: where something thirsty comes to drink."""
    c = e.begin(W, H)
    sky(GREY, 60, 1.0); ridge(hexes('353b3d', '464d4a', '5a6058'), 40, 8, 14)
    for x in range(0, W, 17):
        pine(x + 3 * math.sin(x), 66, 30 + 8 * math.sin(x * .7), hexes('1d2622', '2a362d', '3b4a3a', '505f46'), x)
    fill(rect(0, 62, W, FLOOR), GRASS, lambda x, y: .5 + .1 * math.sin(x * .2 + y))
    bank = {(x, y) for x in range(W) for y in range(66, FLOOR + 1) if abs(y - 75 - 3 * math.sin(x * .04)) < 7}
    fill(bank, hexes('1c2a30', '2c3f45', '42595c', '64807d'), lambda x, y: .4 + .16 * math.sin(x * .11 + y * 1.4 + phase()))
    r = random.Random(4)
    for _ in range(26):
        x, y = r.randrange(W), 71 + r.randrange(9)
        px((150, 172, 166), *[((x + k + phase() * 2) % W, y) for k in range(4)])
    for x, y, s in ((40, 78, 7), (92, 72, 5), (196, 80, 8), (214, 74, 5), (150, 70, 4)):
        vol(ell(x, y, s, s * .6), STONE, .6, outline=False)
    ground(EARTH, WARMSTONE, (), 12, GRASS)
    for x, y in ((60, 91), (74, 94), (170, 90), (184, 93), (198, 91)):   # hoof prints too big for a pig
        fill(ell(x, y, 3, 1.6) | ell(x + 5, y, 3, 1.6), EARTH, lambda a, q: .1)
    for x in (16, 226):                               # broken fence
        beam(x, 66, x + 4, 92, (), WOOD); line(WOOD[3], x - 12, 76, x + 13, 80); line(WOOD[2], x - 12, 77, x + 13, 81)
    return c


def roadside_inn():
    """Taverna de beira de estrada."""
    c = e.begin(W, H)
    lights = [(46, 62, 40), (150, 18, 34), (208, 18, 26)]
    planks(rect(0, 0, W, FLOOR), lights, WALL, WARMWOOD, .42, 10, True, 9)
    for x in (0, 78, 166, 234):
        beam(x, 0, x + 6, FLOOR, lights)
    beam(0, 7, W, 13, lights)
    masonry(rect(22, 36, 70, FLOOR), STREET, WARMSTONE, [(46, 70, 38)], .55, 9, 6, 6); fill(arch(30, 62, 48, FLOOR), hexes('0c0608', '1c0b0a', '3a1610'), lambda x, y: .3 + .6 * (y - 48) / 36); beam(18, 32, 74, 37, lights)
    for x, s in ((40, 1.5), (48, 2.0), (55, 1.4)):
        flame(x, 82, s)
    vol(ell(46, 22, 7, 6), hexes('3a2a20', '5e4632', '876a4c'), .5, outline=False)     # a stuffed boar head
    for d in (-1, 1):
        line(BONE[3], 46 + d * 3, 25, 46 + d * 6, 20)
    fill(rect(96, 26, 124, 50), DARKWOOD, lambda x, y: .7); fill(rect(98, 28, 122, 48), NIGHT, lambda x, y: .2 + .03 * (y - 28)); fill(rect(109, 28, 111, 48) | rect(98, 37, 122, 39), DARKWOOD, lambda x, y: .5)
    shelf(178, 50, 50, 'bottles', 11, 2, 13, lights=lights)
    person('merchant', 204, 70, True, .4, keep=.62)
    planks(rect(174, 64, W, FLOOR + 3), lights, WOOD, WARMWOOD, .5, 8); beam(170, 59, W, 65, lights)
    lantern(150, 19, 13); lantern(208, 17, 13)
    person('villager', 92, 86); person('hood', 154, 86, True)
    boards_floor([(46, 88, 38), (150, 90, 28)])
    barrel(18, 95); stool(188, 97)
    return c


def back_street():
    """Rua qualquer, tarde da noite."""
    c = e.begin(W, H)
    sky(NIGHT, 66, 1.0, 20, 6)
    ridge(FAR, 44, 4, 8)
    lights = [(64, 40, 26), (186, 44, 24)]
    for i, (x, w, h, on) in enumerate(((-10, 44, 60, (1,)), (34, 40, 52, ()), (154, 42, 56, (0,)), (198, 52, 64, (1, 2)))):
        house(x, FLOOR, w, h, WALL, hexes('15131a', '252129', '3a333b', '534a4e'), lights, slant=8, lit_windows=on, seed=i + 12)
        door(x + w // 2 - 7, FLOOR - 28, 13, 28, WOOD, lights)
    fill(rect(74, 62, 154, FLOOR), STREET, lambda x, y: .35 + (.1 if int(y) % 6 == 0 else 0))
    beam(62, 38, 65, FLOOR, lights, DARKWOOD); lantern(64, 36); beam(184, 42, 187, FLOOR, lights, DARKWOOD); lantern(186, 40)
    person('hood', 204, 87, True); person('villager', 44, 87)
    cobbles(STREET, WARMSTONE, [(64, 88, 20), (186, 88, 20)])
    barrel(142, 86); crate(84, 87, 15, 12)
    return c


def dead_forest():
    """Mata morta: the trees went cold first."""
    c = e.begin(W, H)
    haze = hexes('1d2126', '2c3237', '414849', '5a605b', '757a6e')
    sky(haze, 76, .9)
    fill(rect(0, 74, W, FLOOR), hexes('2b2f2c', '3f443d', '565a4f'), lambda x, y: .8 - .06 * (y - 74))
    for k, t in ((0, .7), (1, .4), (2, 0)):
        ramp = [mix(v, haze[3], t) for v in (DARKWOOD[:4] + [DARKWOOD[4]])]
        r = random.Random(k + 5)
        for i in range(8 - k * 2):
            x = r.randrange(W)
            if k < 2 or abs(x - 120) > 34:
                deadtree(x, 70 + k * 7, 52 + k * 16, r.randrange(99), ramp)
        mist([haze[3], haze[4]], 62 + k * 8, 10, .3, k)
    ground(hexes('191b1a', '282b28', '3b3f39', '54564c', '6e6e5e'), WARMSTONE, (), 15, GRASS)
    skull(196, 91); line(DARKWOOD[3], 22, 92, 66, 95); line(DARKWOOD[2], 22, 93, 66, 96); line(DARKWOOD[3], 44, 93, 50, 86)
    return c


def ash_plain():
    """Planície de cinza: nine days of this between two cities."""
    c = e.begin(W, H)
    sky(DUSK, 66, 1.05)
    disc(168, 48, 10, hexes('83503f', 'bd7a4c', 'e8ab62', 'fbdc98'), False)
    ridge(hexes('2c2430', '3d313b', '52414a'), 54, 9, 44); ridge(hexes('2b282d', '3e3a3d', '565051'), 66, 4, 23)
    for x, h in ((26, 22), (66, 13), (212, 26)):       # chimneys of a village under the ash
        vol(rect(x, 74 - h, x + 7, 76), STREET, .5, outline=False, tex=lambda a, q: -.15 if int(q) % 4 == 0 else 0)
    ground(hexes('27242a', '3b373b', '545051', '706a68', '8d8580'), WARMSTONE, (), 21)
    fill({(x, y) for x in range(W) for y in range(70, FLOOR + 1) if y > 76 - 3 * math.sin(x * .05)}, hexes('27242a', '3b373b', '545051', '706a68'), lambda x, y: .6 + .2 * math.sin(x * .05 + 1) - .02 * (y - 70))
    for k in range(9):                                # footprints that end
        fill(ell(40 + k * 9, 92 - k * 1.1 + (k % 2) * 2, 2, 1), hexes('27242a'), lambda a, q: 0)
    particles([(148, 138, 132), (112, 104, 104), (176, 166, 156)], 80, 3, 0, 98, 4, 2)
    return c


def ruins():
    """Ruínas: somebody's city, before the cold."""
    c = e.begin(W, H)
    sky(DUSK, 70, 1.0, 10, 5)
    ridge(FAR, 50, 6, 2)
    r = random.Random(9)
    for x0, x1, top, s in ((0, 74, 30, 1), (160, 240, 22, 2), (90, 146, 52, 3)):
        edge = {}
        h = top
        for x in range(x0, x1):
            if x % 5 == 0:
                h = max(10, min(72, h + r.choice((-6, -3, 0, 3, 7))))
            edge[x] = h
        masonry({(x, y) for x in edge for y in range(int(edge[x]), FLOOR)}, STONE, WARMSTONE, (), .48, 14, 7, s)
    for x, y0, y1 in ((22, 40, 66), (180, 36, 64), (212, 44, 66)):
        fill(arch(x, x + 14, y0, y1), DUSK, lambda a, q: .3 + .008 * q)
    ring = arch(94, 146, 18, FLOOR) - arch(101, 139, 25, FLOOR)
    masonry({p for p in ring if not (p[0] > 126 and p[1] < 32)}, STONE, WARMSTONE, (), .6, 9, 6, 7)    # half an arch still up
    ivy = hexes('1b2a1b', '2f4527', '4d6636')
    for x in (4, 40, 66, 166, 200, 232):
        for k in range(7):
            fill(rect(x + k, 40, x + k + 1, 48 + r.randrange(4, 26)), ivy, lambda a, q: .5 + .1 * math.sin(q))
    ground(EARTH, WARMSTONE, (), 11, GRASS)
    for x, y, s in ((36, 90, 8), (60, 94, 5), (184, 92, 9), (206, 95, 5)):
        vol(poly((x - s, y), (x - s * .8, y - s * .8), (x + s * .4, y - s), (x + s, y - s * .3), (x + s * .9, y)), STONE, .6, outline=False)
    return c


def road_shrine():
    """Capela de estrada: a place to pray, for those who still can."""
    c = e.begin(W, H)
    lights = [(120, 58, 34), (40, 48, 22), (200, 48, 22)]
    masonry(rect(0, 0, W, FLOOR), STONE, WARMSTONE, lights, .4, 13, 7, 23)
    fill(poly((0, 0), (66, 0), (0, 30)) | poly((W, 0), (W - 66, 0), (W, 30)), DARKWOOD, lambda x, y: .4 + (.2 if int(x + y * 2.2) % 12 < 2 else 0))
    fill(arch(90, 150, 6, FLOOR), STONE, lambda x, y: .75); fill(arch(94, 146, 10, FLOOR), CAVE, lambda x, y: .35 + .004 * y)
    vol(poly((108, 60), (110, 34), (105, 24), (113, 17), (127, 17), (135, 24), (130, 34), (132, 60)), STONE, .6, outline=False)      # hooded saint holding a flame
    fill(ell(120, 24, 4, 5), CAVE, lambda x, y: .1); flame(120, 44, .9)
    fill(rect(98, 60, 142, FLOOR), STONE, lambda x, y: .9 if y < 62 else .5)
    for x, h in ((101, 4), (106, 6), (111, 3), (129, 3), (134, 6), (139, 4)):
        candle(x, 60, h)
    for x in (40, 200):
        fill(rect(x - 7, 46, x + 8, 48), STONE, lambda a, q: .9); candle(x - 4, 46, 3); candle(x + 1, 46, 5); candle(x + 5, 46, 3)
        for k in (-5, 0, 5):                          # ribbons with requests
            fill(rect(x + k, 49, x + k + 2, 62 + k), CLOTH[('red', 'bone', 'blue')[k // 5 + 1]], lambda a, q: .6)
    person('crone', 66, 86); person('monk', 184, 86, True)
    flags(STREET, WARMSTONE, [(120, 88, 34)])
    return c


def audience_hall():
    """Salão de quem manda: carpets, banners and nobody sitting down."""
    c = e.begin(W, H)
    lights = [(62, 36, 32), (178, 36, 32)]
    masonry(rect(0, 0, W, FLOOR), STONE, WARMSTONE, lights, .4, 15, 8, 29)
    for x in (4, 46, 182, 224):
        pillar(x, 12, 0, lights)
    for x, k in ((22, 'blue'), (76, 'red'), (150, 'red'), (202, 'blue')):
        fill(poly((x, 8), (x + 15, 8), (x + 15, 48), (x + 7.5, 42), (x, 48)), CLOTH[k], lambda a, q, x=x: .55 + .18 * math.sin((a - x) * 1.1) - .004 * q); fill(rect(x - 1, 6, x + 16, 8), GOLD, lambda a, q: .7); fill(ell(x + 7.5, 24, 3.5, 3.5), GOLD, lambda a, q: .7)
    fill(arch(99, 141, 6, 56), STONE, lambda x, y: .8); g = arch(102, 138, 9, 54)
    fill(g, DUSK, lambda x, y: .3 + .012 * y); fill({p for p in g if p[0] % 9 == 3 or p[1] % 11 == 0}, STONE, lambda x, y: .15)
    for i in range(2):
        fill(rect(86 - i * 8, 76 + i * 4, 154 + i * 8, 80 + i * 4), STONE, lambda x, y: .9 if y % 4 < 1 else .5)
    fill(poly((110, 76), (110, 44), (120, 38), (130, 44), (130, 76)), WOOD, lambda x, y: .6); fill(rect(113, 48, 127, 72), CLOTH['red'], lambda x, y: .5 + .1 * math.sin(x))
    torch(62, 38); torch(178, 38)
    person('noble', 78, 86); person('guard', 172, 86, True); person('guard', 34, 86)
    flags(STREET, WARMSTONE, [(62, 88, 24), (178, 88, 24)])
    fill(poly((104, FLOOR), (136, FLOOR), (152, H), (88, H)), CLOTH['red'], lambda x, y: .55 + .1 * math.sin(y * 2.2))
    return c


def road_camp():
    """Acampamento de estrada: one fire, one watch, no names."""
    from places_camp import bonfire, tent
    c = e.begin(W, H)
    sky(NIGHT, 72, 1.0, 46, 13)
    disc(56, 18, 7, hexes('6a7684', '9ca6aa', 'cbd0c6', 'f0eeda'))
    ridge(FAR, 52, 9, 5)
    lights = [(170, 76, 44)]
    for x in (6, 24, 96, 222, 236):
        pine(x, FLOOR + 1, 50 + x % 17, LEAF, x)
    tent(44, FLOOR, 50, 34, lights, True, False, None, 4)
    ground(hexes('151815', '22261f', '34392d', '4b4f3e', '656650'), WARMSTONE, [(170, 88, 42)], 17, GRASS)
    bonfire(170, 89, 1.0)
    beam(190, 86, 222, 92, lights); beam(134, 90, 152, 95, lights)
    sack(108, 95); line(IRON[3], 196, 66, 200, 87); line(GOLD[2], 194, 72, 200, 71)
    particles([(196, 84, 34), (240, 150, 60)], 16, 4, 20, 84, 2, -4)
    return c


def humble_house():
    """Casa de gente comum: one room for everything."""
    c = e.begin(W, H)
    lights = [(52, 64, 38), (168, 50, 22)]
    lit(rect(0, 0, W, FLOOR), WALL, WARMWOOD, lights, lambda x, y: .48 + random.Random(int((x + int(y // 9) * 5) // 13) * 11 + int(y // 9)).uniform(-.08, .08))
    for x in (0, 84, 146, 234):
        beam(x, 0, x + 5, FLOOR, lights, DARKWOOD)
    beam(0, 9, W, 14, lights, DARKWOOD); beam(0, 48, 84, 51, lights, DARKWOOD)
    masonry(rect(28, 52, 76, FLOOR), STREET, WARMSTONE, [(52, 70, 34)], .55, 9, 6, 2); fill(arch(37, 67, 58, FLOOR), hexes('0c0608', '1c0b0a', '3a1610'), lambda x, y: .3 + .03 * (y - 58)); flame(47, 82, 1.3); flame(56, 82, 1.7)
    vol({p for p in ell(52, 67, 7, 5) if p[1] > 64}, IRON, .5, outline=False)
    for i, x in enumerate((90, 97, 104, 111, 118, 126, 134)):   # herbs and onions drying
        line(CLOTH['ochre'][1], x, 14, x, 19); fill(ell(x, 22 + i % 2 * 2, 2.6, 4), CLOTH[('green', 'ochre', 'bone')[i % 3]], lambda a, q: .55)
    window(100, 34, 30, 20, False)
    fill(rect(96, 54, 134, 56), WOOD, lambda x, y: .8); fill(rect(110, 49, 116, 54), CLOTH['red'], lambda x, y: .6); line(GRASS[2], 113, 49, 112, 43); line(GRASS[2], 113, 49, 116, 44)
    fill(rect(156, 72, 232, 82), CLOTH['blue'], lambda x, y: .5 + .1 * math.sin(x * .5)); fill(rect(156, 68, 172, 74), CLOTH['bone'], lambda x, y: .7); beam(154, 80, 234, 84, lights); beam(230, 60, 234, FLOOR, lights)
    fill(rect(160, 50, 178, 52), WOOD, lambda x, y: .8); candle(168, 50, 4); fill(rect(173, 46, 177, 50), CLOTH['ochre'], lambda x, y: .6)
    fill(rect(192, 24, 216, 46), CLOTH['green'], lambda x, y: .4 + .1 * math.sin(x * .8))
    person('woman', 92, 86, False, .45)
    boards_floor([(52, 88, 34)])
    table(16, 96, 36, 14, lights=lights); fill(ell(34, 81, 6, 2.5), WOOD, lambda x, y: .8)
    stool(62, 97); rug(150, 214, 89, 98, CLOTH['ochre'])
    return c


def cellar():
    """Porão: whatever people do not want upstairs."""
    c = e.begin(W, H)
    lights = [(98, 26, 34)]
    masonry(rect(0, 0, W, FLOOR), CAVE, WARMSTONE, lights, .44, 12, 6, 27)
    beam(0, 0, W, 6, lights, DARKWOOD)
    for x in range(12, W, 44):
        beam(x, 6, x + 5, 12, lights, DARKWOOD)
    m = poly((186, 6), (240, 6), (240, FLOOR), (150, FLOOR)); fill(m, CAVE, lambda x, y: .25)
    for i in range(8):
        beam(152 + i * 9, 78 - i * 9, 240, 81 - i * 9, lights); fill(rect(152 + i * 9, 81 - i * 9, 240, 87 - i * 9), WOOD, lambda a, q: .22)
    fill(poly((214, 6), (240, 6), (240, 30)), hexes('6a6a74', '9c988f'), lambda x, y: .5)      # daylight at the top
    shelf(2, 62, 52, 'bottles', 6, 3, 14, lights=lights)
    for y, xs in ((FLOOR, (12, 33, 54)), (FLOOR - 13, (22, 44))):
        for x in xs:
            barrel(x, y, 1.15)
    lantern(98, 28, 6)
    ground(CAVE, WARMSTONE, [(98, 90, 30)], 14)
    sack(76, 90, CLOTH['ochre']); sack(88, 93); crate(150, 94, 20, 14)
    for x, y in ((190, 92), (196, 95)):
        fill(ell(x, y, 2.4, 1.4), CLOTH['grey'], lambda a, q: .4)
    return c


def tunnel():
    """Túnel: under every city there is another way out."""
    c = e.begin(W, H)
    lights = [(74, 38, 28)]
    masonry(rect(0, 0, W, FLOOR), CAVE, WARMSTONE, lights, .4, 13, 6, 31)
    for k, (a, t) in enumerate(((78, 2), (60, 12), (44, 22), (30, 31))):
        fill(arch(120 - a, 120 + a, t, FLOOR), CAVE, lambda x, y, k=k: .62 - k * .1 - (.25 if (math.atan2(80 - y, x - 120) * a if y < 80 else y) % 8 < 1 else 0))
        fill(arch(120 - a + 6, 120 + a - 6, t + 6, FLOOR), CAVE, lambda x, y, k=k: .3 - k * .07)
    slime = hexes('0e1612', '1a2a1e', '2d4730', '55774a')
    for x in (96, 104, 138, 146):                     # drips
        y = 30 + (phase() * 17 + x) % 46
        px(slime[3], (x, y), (x, y + 1))
    vol(ell(28, 60, 13, 13), CAVE, .6, outline=False); fill(ell(28, 60, 10, 10), hexes('050608', '0c0e12'), lambda x, y: .4)
    for x in range(20, 38, 4):
        fill(rect(x, 50, x + 1, 70) & ell(28, 60, 10, 10), IRON, lambda a, q: .6)
    fill(poly((24, 70), (34, 70), (38, FLOOR), (18, FLOOR)), slime, lambda x, y: .5 + .1 * math.sin(x + y * .5 + phase()))
    torch(74, 40)
    ground(CAVE, WARMSTONE, [(74, 88, 24)], 6)
    fill(poly((104, FLOOR), (136, FLOOR), (170, H), (70, H)), slime[:3], lambda x, y: .4 + .12 * math.sin(x * .2 + y * 2 + phase()))
    for x, y in ((200, 90), (206, 91)):
        px((214, 176, 80), (x, y))
    return c


def cave():
    """Caverna."""
    c = e.begin(W, H)
    blue = hexes('122033', '1f3b57', '356a8c', '74b4cc')
    lights = [(196, 72, 26)]
    lit(rect(0, 0, W, FLOOR), CAVE, WARMSTONE, lights, lambda x, y: .38 + .13 * math.sin(x * .09 + math.sin(y * .11) * 2.2) + .08 * math.sin(y * .23 + x * .04))
    fill(ell(122, 62, 62, 44) & rect(0, 0, W, FLOOR), CAVE[:3], lambda x, y: .15 + .1 * math.sin(x * .07 + y * .1))
    r = random.Random(12)
    for _ in range(26):                               # stalactites, near and far
        x, l = r.randrange(W), r.randrange(8, 34); w = l * .17 + 1
        fill(poly((x - w, 0), (x + w, 0), (x, l)), CAVE, lambda a, q, x=x, w=w: .5 + .2 * (a - x) / w)
    for _ in range(16):
        x, l = r.choice((r.randrange(0, 84), r.randrange(156, 240))), r.randrange(6, 24); w = l * .22 + 1
        fill(poly((x - w, FLOOR), (x + w, FLOOR), (x, FLOOR - l)), CAVE, lambda a, q, x=x, w=w: .55 + .2 * (a - x) / w)
    for x, y, s in ((36, 70, 1.2), (46, 76, .8), (28, 78, .8), (204, 40, .8), (150, 78, .7)):    # crystals
        for d, h in ((-4, 9), (0, 15), (4, 8)):
            fill(poly((x + d * s - 2 * s, y), (x + d * s * 1.8, y - h * s), (x + d * s + 2 * s, y)), blue, lambda a, q: .55 + .1 * (a - x) / s + .1 * ((phase() + int(x)) % 3 == 0))
    ground(CAVE, WARMSTONE, [(196, 88, 22)], 8)
    lantern(196, 82); puddle(66, 93, 24, 3, hexes('0d1622', '182a3c', '2a4a64', '74b4cc'), 3)
    return c


def battlefield():
    """Campo de batalha: yesterday's."""
    c = e.begin(W, H)
    red = hexes('1a1118', '301a21', '4e272a', '743b33', '9e5a43', 'c78658')
    sky(red, 68, 1.0); clouds(red[2:5], ((60, 18, 60), (180, 12, 70), (120, 30, 60)), 9)
    ridge(hexes('241a20', '34262a', '473435'), 54, 6, 12)
    for x, s in ((186, 0), (52, 1)):                  # smoke
        for k in range(12):
            fill({p for p in ell(x + k * 3 + phase(), 62 - k * 5, 3 + k * .8, 3 + k * .5) if sum(p) % 2}, red[1:4], lambda a, q: .3)
    r = random.Random(7)
    for i in range(18):
        x, y = r.randrange(W), r.randrange(66, 84)
        if 98 < x < 142:
            continue
        a = r.uniform(-9, 9); line(WOOD[2], x, y, x + a, y - 26); fill(poly((x + a - 1.5, y - 25), (x + a * 1.1, y - 31), (x + a + 1.5, y - 25)), IRON, lambda p, q: .8)
        if i % 5 == 0:
            sw = (phase() + i) % 3 - 1
            fill(poly((x + a * .9, y - 24), (x + a * .9 + 13 + sw, y - 22), (x + a * .9 + 9, y - 18), (x + a * .9 + 12 + sw, y - 12), (x + a * .8, y - 14)), CLOTH[('red', 'grey')[i // 5 % 2]], lambda p, q: .55)
    ground(hexes('1f1819', '332727', '4d3a35', '6a5145', '876b57'), WARMSTONE, (), 25)
    for x, y in ((30, 88), (66, 93), (176, 90), (214, 94)):
        vol(ell(x, y, 7, 3.4), IRON, .5, outline=False); line(IRON[3], x + 6, y, x + 15, y - 3)
    skull(152, 94); skull(90, 90)
    for x, y in ((200, 60), (150, 40), (92, 34)):      # crows
        k = (phase() + x) % 2
        px((16, 12, 16), (x, y), (x + 1, y), (x - 1, y - k), (x - 2, y - 1 - k), (x + 2, y - k), (x + 3, y - 1 - k))
    return c


def gallows():
    """Praça da forca: the Crown writes its sentences in wood."""
    c = e.begin(W, H)
    sky(GREY, 66, 1.0); clouds(GREY[1:4], ((70, 14, 70), (170, 24, 60)), 2)
    fill(rect(0, 62, W, FLOOR), STREET, lambda x, y: .6)
    for i, (x, w, h) in enumerate(((-8, 44, 46), (32, 34, 38), (180, 34, 40), (210, 44, 50))):
        house(x, FLOOR - 4, w, h, [mix(v, GREY[2], .25) for v in WALL], hexes('24232b', '34323a', '494549', '605a5b'), (), slant=8, lit_windows=(), seed=i)
    planks(rect(74, 66, 172, FLOOR), (), WOOD, w=8, base=.45); beam(70, 62, 176, 67)
    beam(84, 6, 89, 63); beam(156, 6, 161, 63); beam(78, 4, 167, 9)
    line(WOOD[3], 89, 20, 99, 9); line(WOOD[3], 156, 20, 146, 9)
    for x in (104, 138):
        sw = (phase() + x) % 3 - 1
        line(CLOTH['ochre'][3], x, 9, x + sw, 28); fill(ell(x + sw + .5, 32, 3.4, 4.4) - ell(x + sw + .5, 32, 2, 3), CLOTH['ochre'], lambda a, q: .85)
    for i in range(4):
        fill(rect(176 + i * 4, 66 + i * 4.5, 184 + i * 4, 70 + i * 4.5), WOOD, lambda a, q: .7)
    person('crown', 62, 86); person('villager', 204, 88, True); person('woman', 222, 88, True); person('crone', 24, 88)
    cobbles(STREET, WARMSTONE, ())
    return c


def mountain_pass():
    """Passo gelado: the wind reads names out loud."""
    c = e.begin(W, H)
    cold = hexes('1c2536', '2c3a50', '455672', '697b93', '98a6b3', 'c8d0d2')
    sky(cold, 70, 1.0)
    snow = hexes('4b5a72', '73839a', 'a5b3c0', 'd8e0e2')
    for y, a, s, t in ((42, 20, 5, .55), (56, 13, 9, .25)):
        r = random.Random(s); pk = [(x, y - r.uniform(.4, 1.1) * a) for x in range(-10, W + 30, 26)]
        rock = [mix(v, cold[3], t) for v in CAVE]
        for (x, q) in pk:
            fill(poly((x - 24, FLOOR), (x, q), (x + 26, FLOOR)), rock, lambda p, k, x=x: .65 if p > x + 4 * math.sin(k * .4) else .35)
            fill({p for p in poly((x - 24, FLOOR), (x, q), (x + 26, FLOOR)) if p[1] < q + 9 + 4 * math.sin(p[0] * 1.1)}, [mix(v, cold[3], t) for v in snow], lambda p, k, x=x: .85 if p > x else .5)
    for x0, d in ((0, 1), (W, -1)):
        m = {(x, y) for x in range(W) for y in range(20, FLOOR + 1) if (x - x0) * d < 40 + 8 * math.sin(y * .12) - (FLOOR - y) * .4}
        fill(m, CAVE, lambda x, y: .55 + .15 * math.sin(x * .2 + y * .1))
        fill({(x, y) for x, y in m if (x, y - 3) not in m}, snow, lambda x, y: .8)
    fill(rect(0, FLOOR, W, H), snow, lambda x, y: .62 + .1 * math.sin(x * .06 + y * .4) - (.16 if abs(x - 120 - 5 * math.sin(y)) < 26 and (int(x) + int(y) * 3) % 9 < 3 else 0)); line(snow[3], 0, FLOOR, W, FLOOR)
    for x in (58, 184):                               # stone piles to find the way
        for k, w in enumerate((7, 5.5, 4, 2.6)):
            vol(ell(x, FLOOR + 2 - k * 5, w, 3), CAVE, .7, outline=False)
        fill(rect(x, 54, x + 1, 68), WOOD, lambda a, q: .6); fill(poly((x + 1, 54), (x + 11 + phase(), 56), (x + 1, 60)), CLOTH['red'], lambda a, q: .7)
    particles([(216, 224, 228), (170, 184, 198)], 90, 6, 0, H, 5, 3)
    return c


def rooftops():
    """Telhados: the city from where thieves see it."""
    c = e.begin(W, H)
    sky(NIGHT, 78, 1.0, 40, 17)
    disc(170, 26, 13, hexes('6a7684', '9ca6aa', 'cbd0c6', 'f0eeda'))
    clouds(NIGHT[2:5], ((60, 20, 60), (190, 34, 50)), 4)
    from places_kindling import skyline
    skyline(60, 31, FAR); skyline(76, 12, hexes('14131b', '201e28', '302c37'))
    tile = hexes('18141b', '2a232c', '43363d', '5f4c4d', '7d6660')
    fill(rect(0, FLOOR - 4, W, H), tile, lambda x, y: .5 + (.2 if (y - FLOOR) % 5 < 1 else 0) - (.28 if (x + (int((y - FLOOR) // 5) % 2) * 5) % 10 < 1 else 0) + .01 * (y - 90)); fill(rect(0, FLOOR - 6, W, FLOOR - 3), tile, lambda x, y: .9)
    for x, w, h in ((30, 16, 32), (194, 18, 38)):
        masonry(rect(x, FLOOR - h, x + w, FLOOR), STREET, WARMSTONE, (), .55, 8, 5, x); fill(rect(x - 2, FLOOR - h - 3, x + w + 2, FLOOR - h + 1), STREET, lambda a, q: .85)
        for k in range(8):
            s = 2 + k * .8; fill({p for p in ell(x + w / 2 + k * 3 + phase(), FLOOR - h - 6 - k * 4, s * 1.3, s) if sum(p) % 2}, NIGHT[2:5], lambda a, q: .5)
    fill(poly((70, FLOOR - 4), (70, 62), (86, 52), (102, 62), (102, FLOOR - 4)), WALL, lambda x, y: .4); fill(poly((66, 64), (86, 48), (106, 64), (103, 66), (86, 53), (69, 66)), tile, lambda x, y: .7); window(80, 63, 12, 13, True)
    px((16, 14, 18), *[(150 + a, 78 + q) for a, q in ((0, 0), (1, 0), (2, 0), (3, 0), (4, -1), (4, -2), (3, -3), (5, -3), (4, -3), (-1, -1), (-2, -2), (-2, -3), (0, 1), (3, 1))])   # cat
    return c


def sickroom():
    """Enfermaria: rows of beds and one candle each."""
    c = e.begin(W, H)
    lights = [(40, 58, 20), (100, 58, 20), (160, 58, 20), (220, 58, 20)]
    lime = hexes('24262a', '373a3d', '505352', '6d6f69', '8d8d81')
    lit(rect(0, 0, W, FLOOR), lime, WARMSTONE, lights, lambda x, y: .46 + random.Random(int(x // 15) * 13 + int(y // 9)).uniform(-.05, .05) - (.2 if y > 60 and int(y) == 61 else 0))
    beam(0, 6, W, 10, (), DARKWOOD)
    for x in (22, 82, 142, 202):
        fill(arch(x, x + 18, 16, 44), lime, lambda a, q: .85); fill(arch(x + 2, x + 16, 18, 42), GREY, lambda a, q: .3 + .02 * (q - 18)); fill(rect(x + 8, 18, x + 10, 42), DARKWOOD, lambda a, q: .5)
    for i, x in enumerate((-10, 50, 146, 204)):
        beam(x + 2, 60, x + 5, 88, (), DARKWOOD); beam(x + 45, 66, x + 48, 88, (), DARKWOOD)
        fill(rect(x + 4, 74, x + 46, 81), CLOTH['bone'], lambda a, q: .6 - .03 * (q - 74)); fill(ell(x + 11, 72, 6, 3.4), CLOTH['bone'], lambda a, q: .85)
        if i != 1:
            fill(ell(x + 13, 69, 4, 3.6), hexes('4a3c38', '7c675c', 'a68e7c'), lambda a, q: .6)
            fill(ell(x + 30, 75, 15, 5.5), CLOTH[('blue', 'bone', 'green', 'grey')[i]], lambda a, q: .55 - .05 * (q - 74))
    for x in (40, 100, 160, 220):
        fill(rect(x - 4, 62, x + 5, 64), WOOD, lambda a, q: .8); candle(x, 62, 4)
    person('crone', 178, 86, True, .45); person('woman', 88, 86, True, .45)
    boards_floor([(120, 90, 20)], hexes('1c1a1a', '2e2a28', '464039', '625a4e', '817766'))
    for x in (30, 206):
        vol(poly((x, 90), (x + 12, 90), (x + 10, 97), (x + 2, 97)), IRON, .5, outline=False); fill(ell(x + 6, 90, 6, 1.4), CLOTH['red'], lambda a, q: .3)
    return c


PLACES = {
    'crownRoad': crown_road,
    'hiddenTrail': hidden_trail,
    'closedRoad': closed_road,
    'boarStream': boar_stream,
    'roadsideInn': roadside_inn,
    'backStreet': back_street,
    'deadForest': dead_forest,
    'ashPlain': ash_plain,
    'ruins': ruins,
    'roadShrine': road_shrine,
    'audienceHall': audience_hall,
    'roadCamp': road_camp,
    'humbleHouse': humble_house,
    'cellar': cellar,
    'tunnel': tunnel,
    'cave': cave,
    'battlefield': battlefield,
    'gallows': gallows,
    'mountainPass': mountain_pass,
    'rooftops': rooftops,
    'sickroom': sickroom,
}
