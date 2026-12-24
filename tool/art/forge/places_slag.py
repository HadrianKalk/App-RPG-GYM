"""Places of Slag Bridge: rust, cold metal river, the Salt House's money."""
from backdrops import torch
from scenery import *  # noqa: F403

SKY = hexes('150f16', '291a1e', '452a26', '6e4430', 'a0673c', 'cf9654')
RUST = hexes('170f10', '2a1a17', '46291f', '6b4029', '935d38')
HOT = hexes('30130a', '662a12', 'a54e1c', 'de8a34', 'ffcf74')
METAL = hexes('12151a', '20262d', '343d45', '55626a', 'a4b0ae')
SALT = CLOTH['bone']
TEAL = hexes('0e2022', '1b3a3b', '2f5f5c', '50908a')


def awning(x, y, w, h, a, c, lights=()):
    m = poly((x, y), (x + w, y), (x + w + 5, y + h), (x - 5, y + h))
    for i, ramp in ((0, CLOTH[a]), (1, CLOTH[c])):
        fill({p for p in m if int((p[0] - x + 5) // 7) % 2 == i}, ramp, lambda p, q: .7 - .03 * (q - y))
    for k in range(int(x - 5), int(x + w + 5)):
        if (k - x) % 7 not in (0, 6):
            px(CLOTH[a if int((k - x + 5) // 7) % 2 == 0 else c][1], (k, y + h))


def stall(x, y, w, a, c, seed=1, lights=()):
    """Draw the merchant first: the counter goes in front."""
    for k in (x + 1, x + w - 3):
        beam(k, y - 68, k + 2, y, lights)
    awning(x, y - 71, w, 9, a, c)
    planks(rect(x, y - 20, x + w, y), lights, WOOD, w=6, base=.5, seed=seed); beam(x - 2, y - 23, x + w + 2, y - 19, lights)
    r = random.Random(seed)
    for k in range(x + 4, x + w - 6, 8):
        if r.random() < .5:
            fill(ell(k + 2, y - 25, 3, 2.4), CLOTH[r.choice(('red', 'ochre', 'green'))], lambda p, q: .7 - .1 * (q - y + 25))
        else:
            fill(rect(k, y - 28, k + 5, y - 23), IRON, lambda p, q: .7)


def slag_bridge():
    """Ponte de Escória: houses piled on a bridge over cold metal."""
    c = e.begin(W, H)
    sky(SKY, 66, 1.05)
    disc(120, 44, 15, hexes('a0572c', 'd68a3e', 'f3bd62', 'ffe8a4'), False)
    clouds(SKY[2:5], ((60, 18, 60), (180, 26, 54), (130, 10, 40)), 6)
    ridge(hexes('24181a', '322120', '432c28'), 56, 5, 3)
    water(METAL, 60, FLOOR + 1, 3)
    for x0 in (20, 92, 164):                         # arches of slag
        fill(arch(x0, x0 + 56, 62, FLOOR + 1) - arch(x0 + 5, x0 + 51, 67, FLOOR + 1), RUST, lambda x, y: .6)
    fill(rect(0, 58, W, 66), RUST, lambda x, y: .85 if y < 59 else .45 + (.1 if int(x) % 12 < 1 else 0))
    lights = [(52, 44, 20), (196, 42, 20)]
    for i, (x, w, h, sl) in enumerate(((2, 30, 34, 7), (36, 26, 24, 8), (66, 22, 30, 6), (150, 26, 30, 7), (180, 30, 22, 9), (212, 28, 36, 6))):
        house(x, 60, w, h, RUST, hexes('1c1214', '30201e', '4a312a', '694a3a'), lights, slant=sl, lit_windows=(i % 2, ), seed=i)
    for x, y0 in ((34, 66), (110, 66), (206, 66)):
        chain(x, y0, y0 + 12)
    person('merchant', 62, 86); person('hood', 182, 86, True)
    cobbles(RUST, HOT, [(120, 80, 30)])
    fill(rect(0, 80, W, 84), RUST, lambda x, y: .9 if y < 81 else .5)
    for x in range(4, W, 14):
        fill(rect(x, 74, x + 3, 84), RUST, lambda a, q: .7)
    fill(rect(0, 73, W, 75), RUST, lambda x, y: .95)
    person('merchant', 62, 88); person('hood', 182, 88, True)
    return c


def cold_iron_market():
    """Mercado de Ferro Frio: everything has a price."""
    c = e.begin(W, H)
    sky(SKY, 60, 1.0)
    lights = [(66, 40, 30), (178, 40, 30), (120, 26, 22)]
    ridge(hexes('24181a', '322120', '432c28'), 40, 4, 9)
    for i, (x, w, h) in enumerate(((-6, 50, 62), (46, 40, 54), (88, 44, 66), (134, 42, 52), (178, 66, 64))):
        house(x, FLOOR, w, h, RUST, hexes('1c1214', '30201e', '4a312a', '694a3a'), lights, slant=7, lit_windows=(i % 3,), seed=i)
    for x in range(W):
        px(DARKWOOD[1], (x, 14 + 8 * abs(math.sin(x / 40 * math.pi / 1.0 * .5))))
    for x in (20, 66, 120, 178, 222):
        lantern(x, 26, 16)
    person('merchant', 46, 82); person('woman', 196, 82, True)
    stall(22, FLOOR + 3, 54, 'red', 'bone', 3, lights); stall(164, FLOOR + 3, 58, 'green', 'ochre', 8, lights)
    person('villager', 92, 87, True); person('hood', 152, 87)
    cobbles(RUST, HOT, [(66, 90, 24), (178, 90, 24), (120, 92, 20)])
    for x in (8, 230):
        barrel(x, 95)
    sack(84, 95); sack(94, 97, CLOTH['ochre'])
    return c


def pawn_house():
    """Casa de Penhores: what people leave behind, Embers included."""
    c = e.begin(W, H)
    lights = [(120, 20, 40), (30, 50, 22)]
    planks(rect(0, 0, W, FLOOR), lights, RUST, HOT, .4, 10, seed=8)
    shelf(4, 60, 46, 'goods', 2, 4, 13, lights=lights); shelf(54, 60, 34, 'bottles', 6, 4, 13, lights=lights)
    shelf(154, 60, 36, 'books', 3, 4, 13, lights=lights); shelf(194, 60, 42, 'skulls', 5, 4, 13, lights=lights)
    for i, x in enumerate((96, 108, 132, 144)):        # weapons and coats that nobody came back for
        if i % 2:
            fill(poly((x - 6, 62), (x - 4, 32), (x + 4, 32), (x + 6, 62)), CLOTH[('red', 'blue')[i // 2]], lambda a, q: .5 + .15 * math.sin(a * 1.2))
        else:
            line(IRON[4], x, 28, x, 60); line(GOLD[2], x - 3, 54, x + 3, 54); line(IRON[2], x + 1, 28, x + 1, 60)
    lantern(120, 18, 0)
    person('merchant', 176, 74, True, .36, (30, 18, 14), keep=.66)
    planks(rect(36, 64, 226, FLOOR), lights, WOOD, WARMWOOD, .5, 9, seed=4); beam(32, 59, 230, 65, lights)
    for x, col in ((52, HOT), (64, HOT), (76, TEAL)):   # Embers in jars
        fill(rect(x, 48, x + 8, 59), hexes('1c2226', '3a464a'), lambda a, q: .6)
        fill(ell(x + 4, 54, 2.6, 3.2), col, lambda a, q: .75 + .2 * ((phase() + x) % 3 == 0))
        fill(rect(x + 1, 46, x + 7, 48), WOOD, lambda a, q: .7)
    line(GOLD[2], 200, 46, 200, 59); line(GOLD[2], 190, 48, 210, 46)   # scales
    for x, y in ((190, 54), (210, 52)):
        line(GOLD[1], x, y - 6, x - 3, y); line(GOLD[1], x, y - 6, x + 3, y); fill(rect(x - 4, y, x + 5, y + 2), GOLD, lambda a, q: .8)
    boards_floor([(120, 88, 36)], RUST, HOT)
    crate(8, 95, 18, 13)
    return c


def hook_inn():
    """Estalagem do Anzol: nets on the ceiling and no questions."""
    c = e.begin(W, H)
    lights = [(58, 26, 32), (182, 26, 32), (120, 66, 20)]
    planks(rect(0, 0, W, FLOOR), lights, RUST, HOT, .42, 11, seed=3)
    for x in (24, 92, 144, 212):
        beam(x, 0, x + 5, FLOOR, lights)
    beam(0, 6, W, 11, lights)
    for x in range(W):                                # fishing net
        d = 12 + 9 * abs(math.sin(x / 48 * math.pi))
        for y in range(11, int(d) + 1):
            if (x + y) % 5 == 0 or (x - y) % 5 == 0:
                px(SALT[1], (x, y))
    fill(rect(102, 28, 138, 58), DARKWOOD, lambda x, y: .7)
    fill(rect(104, 30, 136, 56), SKY, lambda x, y: .2 + .024 * (y - 30))   # window over the river
    fill(rect(104, 48, 136, 56), METAL, lambda x, y: .4 + .1 * math.sin(x + y * 2 + phase()))
    fill(rect(119, 30, 121, 56) | rect(104, 42, 136, 43), DARKWOOD, lambda x, y: .4)
    for x, y in ((42, 38), (200, 40)):               # the hook of the sign
        fill(ell(x, y, 8, 8) - ell(x, y, 5, 5) - rect(x - 9, y - 9, x, y + 1), IRON, lambda a, q: .75)
        fill(rect(x + 5, y - 15, x + 8, y), IRON, lambda a, q: .7)
    lantern(58, 27, 11); lantern(182, 27, 11)
    person('smith', 66, 86); person('hood', 180, 86, True)
    boards_floor([(58, 88, 30), (182, 88, 30)], RUST, HOT)
    for x in (22, 188):
        table(x, 93, 34, 17, lights=lights); fill(rect(x + 8, 71, x + 13, 77), IRON, lambda a, q: .75 if a > x + 11 else .5); candle(x + 24, 77)
    barrel(224, 86)
    return c


def last_round():
    """Última Rodada: Lúdrigo's hall, hanging from chains, without a clock."""
    c = e.begin(W, H)
    lights = [(120, 14, 46), (44, 34, 22), (196, 34, 22)]
    plush = hexes('1c0a14', '34121f', '56202a', '7d3336', 'a55a46')
    lit(rect(0, 0, W, FLOOR), plush, HOT, lights, lambda x, y: .38 + (.12 if (abs(x % 16 - 8) + abs(y % 16 - 8)) < 4 else 0) - .002 * y)
    beam(0, 56, W, 59, lights); planks(rect(0, 59, W, FLOOR), lights, w=12, base=.42)
    for x in (16, 80, 158, 222):
        chain(x, 0, 56); chain(x + 3, 0, 56)
    for x0, k in ((26, 1), (186, 2)):                 # boards with the odds
        fill(rect(x0, 18, x0 + 30, 46), DARKWOOD, lambda a, q: .5); fill(rect(x0 + 2, 20, x0 + 28, 44), hexes('10130f', '1c211a'), lambda a, q: .5)
        r = random.Random(k)
        for y in range(23, 43, 4):
            for x in range(x0 + 4, x0 + 26, 3):
                if r.random() < .7:
                    line(SALT[2], x, y, x + 1, y + r.randrange(2))
    fill(ell(120, 13, 26, 3), GOLD, lambda x, y: .7)     # chandelier made of dice
    chain(120, 0, 11)
    for x in range(98, 146, 9):
        candle(x, 11, 3); fill(rect(x - 1, 15, x + 3, 19), BONE, lambda a, q: .9 if q < 16 else .7); px((30, 20, 20), (x, 16), (x + 1, 17))
    person('noble', 60, 84); person('elder', 178, 84, True); person('hood', 212, 85, True)
    boards_floor([(120, 90, 50)], hexes('1b1114', '2f1d1d', '4b2f27', '6c4732', '926543'), HOT)
    for cx in (40, 200):                              # gaming tables
        fill(ell(cx, 85, 26, 4.5), WOOD, lambda a, q: .75); fill(ell(cx, 84, 23, 3.4), CLOTH['green'], lambda a, q: .7)
        fill(rect(cx - 3, 89, cx + 3, 97), WOOD, lambda a, q: .5)
        for dx in (-9, -2, 7):
            fill(rect(cx + dx, 81, cx + dx + 4, 85), BONE, lambda a, q: .95 if q < 82 else .7); px((30, 20, 20), (cx + dx + 1, 83), (cx + dx + 2, 84))
        for dx in (13, 15):
            fill(rect(cx + dx, 82, cx + dx + 2, 85), GOLD, lambda a, q: .9)
    return c


def under_bridge():
    """Debaixo da ponte: Rasgo's crossing, over the river of cold metal."""
    c = e.begin(W, H)
    lights = [(52, 52, 30)]
    fill(rect(0, 0, W, FLOOR), hexes('0b0b10', '15151b', '212127', '303036'), lambda x, y: .3 + .006 * y)
    fill(arch(66, 206, 12, FLOOR), SKY, lambda x, y: .15 + .011 * y)
    ridge_ = {p for p in arch(66, 206, 12, FLOOR) if p[1] > 56 + 3 * math.sin(p[0] * .09)}
    fill(ridge_, hexes('24181a', '35231f'), lambda x, y: .5)
    ring = arch(56, 216, 2, FLOOR) - arch(66, 206, 12, FLOOR)
    lit(ring, RUST, HOT, lights, lambda x, y: .6 - (.3 if (math.atan2(82 - y, x - 136) * 76 if y < 82 else y) % 10 < 1 else 0))
    masonry(rect(0, 0, W, FLOOR) - arch(56, 216, 2, FLOOR), RUST, HOT, lights, .4, 14, 7, 4)
    for x, y1 in ((92, 30), (118, 22), (160, 26), (184, 36)):
        chain(x, 12, y1)
        fill(ell(x + .5, y1 + 2, 2.4, 2.4) - ell(x + .5, y1 + 2, 1.2, 1.2), IRON, lambda a, q: .7)
    water(METAL, 66, FLOOR + 2, 8, 0, W)
    vol(poly((150, 72), (204, 70), (196, 81), (158, 81)), WOOD, .5, outline=False)     # flat boat
    line(WOOD[3], 200, 40, 190, 80); person('hood', 172, 76, True, .5, keep=.7)
    vol(poly((150, 73), (204, 71), (196, 81), (158, 81)), WOOD, .5, outline=False)
    lantern(52, 52, 30)
    planks(rect(0, FLOOR, W, H), [(52, 88, 28)], RUST, HOT, .5, 13, seed=6)
    for x in (30, 88, 146, 216):
        beam(x, 78, x + 5, 92, [(52, 80, 24)]); fill(rect(x, 81, x + 5, 83), SALT, lambda a, q: .5)
    barrel(20, 96); crate(218, 97, 16, 11)
    return c


def perpetua_office():
    """Escritório de Dona Perpétua: everybody's debts in one ledger."""
    c = e.begin(W, H)
    lights = [(76, 58, 30), (172, 22, 28)]
    lit(rect(0, 0, W, FLOOR), hexes('121a1b', '1d2a2a', '2c3e3c', '405652', '5c736c'), HOT, lights, lambda x, y: .42 + (.12 if int(x) % 12 < 2 else 0))
    planks(rect(0, 58, W, FLOOR), lights, WOOD, WARMWOOD, .42, 12); beam(0, 55, W, 59, lights)
    shelf(2, FLOOR, 44, 'books', 9, 6, 12, lights=lights); shelf(196, FLOOR, 44, 'scrolls', 4, 6, 12, lights=lights)
    fill(rect(98, 12, 146, 50), GOLD, lambda x, y: .5); fill(rect(101, 15, 143, 47), hexes('15100f', '2c1f1a', '4b382c'), lambda x, y: .5 - .01 * abs(x - 122))
    vol(ell(122, 28, 6, 7), hexes('4a3428', '7c5a44', 'ad8464'), .5, outline=False); vol(poly((110, 47), (114, 36), (130, 36), (134, 47)), CLOTH['violet'], .5, outline=False)
    vol(rect(154, 58, 186, FLOOR), IRON, .5, outline=False)                 # the safe
    fill(ell(170, 70, 6, 6), GOLD, lambda a, q: .7); fill(ell(170, 70, 3.4, 3.4), IRON, lambda a, q: .3); line(GOLD[3], 164, 70, 176, 70); line(GOLD[3], 170, 64, 170, 76)
    lantern(172, 24, 0)
    boards_floor([(76, 88, 30), (172, 90, 24)], WOOD)
    rug(58, 200, 88, H, CLOTH['violet'])
    lit(rect(48, 68, 96, 90), WOOD, WARMWOOD, lights, lambda a, q: .5 - (.2 if int(a) in (62, 80) or int(q) == 79 else 0)); beam(44, 64, 100, 69, lights)
    fill(poly((58, 63), (72, 60), (86, 63), (86, 65), (58, 65)), SALT, lambda a, q: .85 - .1 * (abs(a - 72) < 1)); candle(92, 64, 6)
    for x in (48, 51, 54):
        fill(rect(x, 64 - (x % 5) * 2, x + 2, 64), GOLD, lambda a, q: .85 if int(q) % 2 else .5)
    return c


PLACES = {
    'slagBridge': slag_bridge,
    'coldIronMarket': cold_iron_market,
    'pawnHouse': pawn_house,
    'hookInn': hook_inn,
    'lastRound': last_round,
    'underBridge': under_bridge,
    'perpetuaOffice': perpetua_office,
}
