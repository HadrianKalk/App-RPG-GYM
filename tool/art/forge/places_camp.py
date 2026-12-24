"""Places of the Camp of the Grey: tents and warm ash, always at dusk."""
from backdrops import brazier
from scenery import *  # noqa: F403

SKY = hexes('17141d', '27202b', '3d2f38', '5a4346', '7f5d52', 'a87d62')
FAR = hexes('1d1a22', '29242c', '38313a', '4a4148')
ASH = hexes('1c1a1e', '2c292d', '423e41', '5d5757', '7b736f')
EARTH = hexes('2a1812', '4a2b1c', '74452a', 'a3683a', 'd39a58')
CANVAS = hexes('211d1f', '37302f', '564b45', '7a6b5e', 'a08f7b')
HOTCANVAS = hexes('38190e', '66301a', '9b5427', 'cf8a40', 'f2c274')
EMBER = [(196, 84, 34), (240, 150, 60), (120, 60, 44)]
FLAKES = [(116, 108, 108), (84, 78, 82), (150, 140, 134)]


def tent(x, y, w, h, lights, opened=False, glow_in=False, patch=None, seed=1):
    peak = (x + w * .5, y - h)
    m = poly((x, y), (x + w * .12, y - h * .42), peak, (x + w * .88, y - h * .42), (x + w, y))
    r = random.Random(seed)
    folds = [r.uniform(0, 6) for _ in range(3)]
    lit(m, CANVAS, HOTCANVAS, lights, lambda a, q: .48 + .16 * (a - peak[0]) / w * 2 + .1 * math.sin((a - peak[0]) / (q - peak[1] + 14) * 16 + folds[0]) - .05 * ((int(q) + seed) % 9 < 1))
    line(WOOD[2], peak[0] - 3, peak[1] - 5, peak[0] + 2, peak[1] + 2); line(WOOD[2], peak[0] + 3, peak[1] - 5, peak[0] - 2, peak[1] + 2)
    if patch:
        fill(poly((x + w * .66, y - h * .5), (x + w * .8, y - h * .44), (x + w * .8, y - h * .22), (x + w * .64, y - h * .26)), CLOTH[patch], lambda a, q: .5)
    if opened:
        d = poly((peak[0] - w * .17, y), (peak[0], y - h * .72), (peak[0] + w * .15, y))
        fill(d, hexes('4a200e', '934818', 'd98a34', 'f8cf7a') if glow_in else hexes('070609', '110e12', '1c171a'), lambda a, q: .3 + .55 * (q - y + h * .7) / (h * .7))
    else:
        line(CANVAS[0], peak[0], peak[1] + 4, peak[0] - 1, y)
        for k in range(4):
            px(WOOD[3], (peak[0] - 2, y - h * .6 + k * h * .15), (peak[0] + 1, y - h * .6 + k * h * .15))


def bonfire(x, y, s=1.0):
    for k in range(-3, 4):
        vol(ell(x + k * 4.4 * s, y + 1 - abs(k) * .5, 2.8 * s, 2 * s), ASH, .6, outline=False)
    for a, b_ in ((-9, 7), (9, -7), (-6, 3), (7, -2)):
        line(WOOD[2], x + a * s, y, x + b_ * s, y - 6 * s); line(WOOD[1], x + a * s, y + 1, x + b_ * s, y - 5 * s)
    for dx, k in ((-6, 1.3), (5, 1.4), (0, 2.3)):
        flame(x + dx * s, y - 1, k * s)


def evening(seed, moon=None):
    sky(SKY, 76, 1.05, 12, seed)
    clouds(SKY[2:5], ((50, 22, 46), (170, 16, 60), (110, 34, 40)), seed)
    ridge(FAR, 50, 8, seed)


def ashen_camp():
    """Acampamento dos Cinzentos: hidden among dead trees."""
    c = e.begin(W, H)
    evening(3)
    for x, h, s in ((10, 70, 2), (66, 50, 5), (176, 54, 9), (228, 74, 4)):
        deadtree(x, FLOOR, h, s, FAR + FAR[-1:])
    lights = [(178, 72, 40)]
    for x, w, h, k in ((22, 44, 34, 3), (150, 46, 36, 6), (198, 40, 30, 8)):
        tent(x, FLOOR - 2, w, h, lights, k != 8, k == 6, None if k == 3 else 'red', k)
    fill(rect(28, 26, 30, FLOOR), WOOD, lambda a, q: .5)       # lookout post
    person('hood', 74, 86); person('villager', 204, 87, True)
    ground(ASH, EARTH, [(172, 88, 38)], 4)
    bonfire(172, 88, .85)
    particles(EMBER, 16, 3, 20, 84, 2, -4)
    particles(FLAKES, 34, 7)
    return c


def common_fire():
    """Fogueira Comum: where nobody asks who is going cold."""
    c = e.begin(W, H)
    evening(11)
    lights = [(176, 74, 58)]
    deadtree(44, FLOOR, 78, 12, DARKWOOD, .08)
    tent(-12, FLOOR - 1, 48, 38, lights, False, False, 'ochre', 2); tent(196, FLOOR - 1, 56, 44, lights, True, False, None, 7)
    person('elder', 146, 86, False, .4, (30, 16, 14)); person('woman', 206, 87, True, .4, (30, 16, 14)); person('hood', 70, 87, False, .55)
    ground(ASH, EARTH, [(176, 88, 52)], 8)
    bonfire(176, 89, 1.25)
    beam(20, 90, 56, 95, [(176, 80, 40)], DARKWOOD)
    line(IRON[3], 160, 58, 176, 48); line(IRON[3], 192, 58, 176, 48)     # tripod with a pot
    line(IRON[3], 160, 58, 156, 88); line(IRON[3], 192, 58, 196, 88); line(IRON[2], 176, 48, 176, 58)
    vol({p for p in ell(176, 61, 8, 6) if p[1] > 58}, IRON, .5, outline=False)
    particles(EMBER, 26, 5, 10, 84, 2, -4)
    particles(FLAKES, 26, 9)
    return c


def eldon_forge():
    """Forja de Eldon: an anvil under a canvas roof."""
    c = e.begin(W, H)
    evening(17)
    lights = [(58, 58, 46), (182, 20, 24)]
    deadtree(228, FLOOR, 62, 6, FAR + FAR[-1:])
    back = rect(22, 24, 206, FLOOR)
    planks(back, lights, DARKWOOD, w=8, base=.42, seed=5)
    fill(poly((10, 26), (30, 6), (200, 4), (220, 24)), CANVAS, lambda x, y: .45 + .12 * math.sin(x * .22) + .01 * (y - 10))
    for x in (20, 204):
        beam(x, 22, x + 5, FLOOR, lights)
    # hearth with hood and bellows
    masonry(rect(34, 56, 82, FLOOR), ASH, EARTH, [(58, 56, 40)], .55, 9, 6, 3)
    fill(poly((40, 40), (76, 40), (66, 22), (66, 6), (52, 6), (52, 22)), ASH, lambda x, y: .4 + .01 * (x - 40))
    fill(rect(38, 52, 78, 57), hexes('5a1a0c', 'b8431a', 'f49a3a', 'ffe09a'), lambda x, y: .5 + .3 * math.sin(x * 1.3 + phase() * 2))
    for x, s in ((48, 1.2), (58, 1.7), (68, 1.1)):
        flame(x, 53, s)
    vol(poly((84, 62), (104, 56), (104, 72), (84, 66)), CLOTH['ochre'], .4, outline=False)
    # tool rack
    beam(142, 34, 198, 37, lights)
    for i, x in enumerate((148, 157, 166, 175, 184, 193)):
        line(WOOD[3], x, 37, x, 52)
        if i % 3 == 0:
            fill(rect(x - 3, 50, x + 4, 55), IRON, lambda a, q: .7)
        elif i % 3 == 1:
            fill(rect(x - 1, 46, x + 1, 64), IRON, lambda a, q: .85 if a > x else .5)
        else:
            fill(ell(x, 54, 3.4, 4) - ell(x, 54, 2, 2.6), IRON, lambda a, q: .7)
    lantern(182, 20, 6)
    person('smith', 192, 86, True, .42, (30, 16, 14))
    ground(ASH, EARTH, [(58, 88, 40)], 14)
    vol(rect(162, 82, 178, 92), WOOD, .5, outline=False)                   # anvil on a stump
    vol(poly((156, 72), (184, 72), (184, 76), (175, 78), (175, 83), (164, 83), (164, 78), (150, 74)), IRON, .6, outline=False)
    barrel(202, 94)
    particles(EMBER, 18, 2, 10, 60, 2, -4)
    return c


def closed_tents():
    """Tendas Fechadas: where the ones going cold are kept."""
    c = e.begin(W, H)
    night = hexes('0c0d15', '151722', '222533', '343847', '4b4f5d', '666874')
    sky(night, 78, 1.0, 26, 9)
    disc(176, 18, 8, hexes('5c6272', '8f95a2', 'c3c6c8', 'eceadf'))
    ridge(hexes('12131b', '1b1d27', '272a36'), 48, 7, 23)
    lights = [(206, 62, 22)]
    for x, w, h, k in ((-14, 62, 52, 3), (40, 60, 56, 5), (138, 60, 56, 8), (188, 66, 50, 9)):
        cold = random.Random(k)
        tent(x, FLOOR + 1, w, h, lights, k == 5, False, None, k)
        for _ in range(26):                           # frost climbing the canvas
            a, q = x + cold.randrange(6, w - 6), FLOOR - cold.randrange(0, 16)
            px((118, 130, 146) if cold.random() < .6 else (160, 172, 184), (a, q))
    fill(rect(52, 82, 92, 85), CLOTH['bone'], lambda x, y: .55)             # feet of somebody lying down
    person('woman', 186, 87, True, .5)
    ground(hexes('16171d', '24262e', '363a43', '4e525c', '6c7079'), EARTH, [(206, 88, 18)], 19)
    lantern(206, 80)
    for x in (30, 100, 134):                          # candles left on the ground
        candle(x, 90, 3)
    particles([(120, 128, 140), (84, 90, 104)], 44, 5)
    return c


def new_bridge():
    """Ponte nova do Acampamento: Alda's work, one mark on every stone."""
    c = e.begin(W, H)
    evening(29)
    disc(204, 26, 8, hexes('8a4a3c', 'c47c52', 'eab06a', 'fbe0a0'), False)
    fill(rect(0, 58, W, FLOOR), FAR, lambda x, y: .75 - .02 * (y - 58) + .1 * math.sin(x * .1))
    fill(poly((62, 58), (178, 58), (196, FLOOR + 1), (44, FLOOR + 1)), hexes('0c0b10', '15131a', '221e27'), lambda x, y: .8 - .02 * (y - 58))
    water(hexes('14161e', '1f232d', '303542', '6d5a55'), 74, FLOOR + 1, 4, 52, 190)
    lights = [(38, 48, 30), (202, 48, 30)]
    deck = lambda x: 66 - 10 * math.sin(max(0, min(1, (x - 26) / 188)) * math.pi)
    arc = {(x, y) for x in range(14, 228) for y in range(int(deck(x)), FLOOR + 1)} - {p for p in ell(120, 92, 62, 26)}
    masonry(arc, ASH, EARTH, lights, .56, 12, 6, 6)
    for x in range(14, 228):
        fill(rect(x, deck(x) - 2, x + 1, deck(x) + 1), ASH, lambda a, q: .9)
        if x % 16 < 4:
            fill(rect(x, deck(x) - 11, x + 1, deck(x) - 2), ASH, lambda a, q: .6 if x % 16 < 2 else .85)
        px(ASH[3], (x, deck(x) - 11), (x, deck(x) - 10))
    for x, y in ((40, 74), (198, 74), (70, 68), (168, 68)):     # her mark: three notches and one
        for k in (0, 2, 4, 8):
            px(ASH[0], (x + k, y), (x + k, y + 1), (x + k, y + 2))
    for x in (38, 202):
        beam(x - 1, 46, x + 2, 66); lantern(x, 46)
    ground(ASH, EARTH, [(38, 88, 22), (202, 88, 22)], 23, hexes('2c3026', '414736', '5a6048'))
    crate(14, 94, 16, 10); sack(222, 95)
    particles(FLAKES, 22, 4)
    return c


PLACES = {
    'ashenCamp': ashen_camp,
    'commonFire': common_fire,
    'eldonForge': eldon_forge,
    'closedTents': closed_tents,
    'newBridge': new_bridge,
}
