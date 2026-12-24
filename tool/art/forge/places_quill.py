"""Places of Broken Quill: ink blue, parchment and lamps lit all night."""
from places_kindling import skyline
from scenery import *  # noqa: F403

SKY = hexes('10131f', '1a2032', '293149', '3e4860', '5c6474', '898a88')
WALL = hexes('1b1c25', '2b2d38', '42434e', '5e5e66', '7f7d7d')
SEPIA = hexes('221a15', '3a2d23', '574536', '7a634d', 'a1876a')
WARM = WARMWOOD
ROOF = hexes('141827', '20273c', '313b55', '4a5570')
INK = hexes('0a0d18', '141a2e', '223054', '3f5486')
STREET = hexes('14151d', '21232d', '333640', '4a4d57', '656770')
PAPER = CLOTH['bone']


def pages(n, seed, y0=0, y1=90):
    """Loose sheets carried by the wind."""
    r = random.Random(seed)
    for i in range(n):
        x, y = (r.randrange(W) + phase() * 2) % W, r.randrange(y0, y1) + (phase() + i) % 3
        k = (phase() + i) % 3 - 1
        fill(poly((x, y), (x + 5, y + k), (x + 6, y + 5 + k), (x + 1, y + 5)), PAPER, lambda a, q: .8 - .05 * (q - y))


def broken_quill():
    """Pena Quebrada: a village where every window is a desk."""
    c = e.begin(W, H)
    sky(SKY, 72, 1.0, 22, 7)
    disc(50, 18, 7, hexes('6a7084', '9da1a6', 'cfcdbd', 'f0ead2'))
    skyline(50, 8, hexes('161a29', '212739', '2f3750'))
    lights = [(88, 48, 24), (158, 48, 24)]
    for i, (x, w, h, on) in enumerate(((-6, 46, 52, (0, 1)), (42, 38, 44, (1,)), (166, 38, 46, (0, 1)), (204, 46, 56, (0, 2)))):
        house(x, FLOOR, w, h, WALL, ROOF, lights, slant=10, lit_windows=on, seed=i + 2)
        window(x + 6, FLOOR - 24, 11, 13, i % 2 == 0); door(x + w - 18, FLOOR - 27, 12, 27, lights=lights)
    # statue of the hand that broke its own quill
    vol(rect(106, 70, 136, FLOOR), STREET, .55, outline=False)
    vol(poly((114, 70), (113, 56), (118, 50), (128, 52), (130, 70)), STREET, .65, outline=False)
    fill(poly((120, 54), (134, 30), (140, 22), (139, 36), (125, 56)), STREET, lambda a, q: .85 - .01 * (q - 22)); line(STREET[0], 134, 28, 129, 38)
    lantern(88, 48, 40); lantern(158, 48, 40)
    person('scribe', 74, 86); person('monk', 186, 87, True)
    cobbles(STREET, WARMSTONE, [(88, 88, 20), (158, 88, 20)])
    pages(7, 4, 8, 60)
    return c


def copyist_workshop():
    """Oficina dos Copistas: everything is copied, nothing is read."""
    c = e.begin(W, H)
    lights = [(52, 44, 30), (188, 44, 30), (120, 12, 26)]
    lit(rect(0, 0, W, FLOOR), SEPIA, WARM, lights, lambda x, y: .36 + random.Random(int(x // 11) * 17 + int(y // 7)).uniform(-.04, .04))
    beam(0, 6, W, 11, lights, DARKWOOD)
    for x in (0, 78, 156, 234):
        beam(x, 0, x + 6, FLOOR, lights, DARKWOOD)
    fill(rect(96, 18, 146, 56), DARKWOOD, lambda x, y: .75)          # tall window full of night
    fill(rect(99, 21, 143, 53), SKY, lambda x, y: .05 + .02 * (y - 21)); disc(130, 30, 4, hexes('9da1a6', 'cfcdbd', 'f0ead2'), False)
    for x in (109, 120, 131):
        fill(rect(x, 21, x + 1, 53), DARKWOOD, lambda a, q: .5)
    for y in (31, 42):
        fill(rect(99, y, 143, y + 1), DARKWOOD, lambda a, q: .5)
    shelf(8, 40, 66, 'scrolls', 3, 2, 12, lights=lights); shelf(164, 40, 68, 'books', 9, 2, 12, lights=lights)
    person('scribe', 36, 80, False, .4); person('woman', 206, 80, True, .4)
    boards_floor([(52, 88, 30), (188, 88, 30)], SEPIA, WARM)
    for x in (26, 172):                 # slanted desks, a candle on each
        m = poly((x, 70), (x + 44, 70), (x + 48, 76), (x - 4, 76))
        lit(m, WOOD, WARM, lights, lambda a, q: .75)
        fill(poly((x + 10, 70), (x + 30, 70), (x + 32, 75), (x + 9, 75)), PAPER, lambda a, q: .95 if int(q) % 2 else .75)
        for k in (x, x + 41):
            beam(k, 76, k + 4, 94, lights)
        candle(x + 38, 70, 6); fill(rect(x + 3, 66, x + 7, 70), INK, lambda a, q: .7)
        line(PAPER[3], x + 24, 70, x + 29, 61)
    for x, y in ((92, 94), (104, 97), (146, 95), (158, 92)):
        fill(rect(x, y - 2, x + 8, y), PAPER, lambda a, q: .7)
    return c


def ink_alley():
    """Beco da Tinta: the gutter runs blue."""
    c = e.begin(W, H)
    sky(SKY, 60, .9, 16, 2)
    lights = [(84, 34, 26), (176, 46, 22)]
    skyline(46, 15, hexes('161a29', '212739', '2f3750'))
    for x0, x1, s in ((-4, 88, 3), (152, 246, 6)):    # tall walls closing the alley
        m = rect(x0, 0, x1, FLOOR)
        masonry(m, WALL, WARM, lights, .44, 13, 7, s)
    fill(poly((88, 60), (100, 56), (100, FLOOR), (88, FLOOR)) | poly((152, 60), (140, 56), (140, FLOOR), (152, FLOOR)), WALL, lambda x, y: .2)
    for x, y, w, h, on in ((14, 12, 14, 16, True), (48, 12, 14, 16, False), (176, 8, 14, 16, False), (208, 12, 14, 16, True)):
        window(x, y, w, h, on); fill(rect(x - 2, y + h, x + w + 2, y + h + 2), WALL, lambda a, q: .85)
    r = random.Random(3)
    for x in (18, 23, 54, 180, 184, 212, 219):       # ink poured out of the windows for years
        n = r.randrange(24, 50)
        for y in range(28, 28 + n):
            if r.random() < .93:
                px(INK[2 if y % 5 else 3], (x + (y // 11) % 2, y), *(((x + 1 + (y // 11) % 2, y),) if y < 28 + n * .6 else ()))
    for x0, x1, y in ((88, 152, 18), (84, 156, 34)):
        for x in range(x0, x1):
            px(DARKWOOD[2], (x, y + 4 * math.sin((x - x0) / (x1 - x0) * math.pi)))
        for i, x in enumerate(range(x0 + 5, x1 - 8, 13)):
            yy = y + 4 * math.sin((x + 4 - x0) / (x1 - x0) * math.pi)
            fill(rect(x, yy, x + 8, yy + 10), PAPER if (i + y) % 3 else INK, lambda a, q: .7 - .02 * (q - yy))
    lantern(84, 34); line(IRON[2], 84, 29, 90, 29)
    door(28, FLOOR - 40, 22, 40, WOOD, lights); door(198, FLOOR - 38, 20, 38, WOOD, lights, True)
    person('hood', 170, 86, True)
    cobbles(STREET, WARMSTONE, [(84, 88, 20)])
    for x0, x1 in ((60, 104), (128, 190)):
        puddle((x0 + x1) / 2, 93, (x1 - x0) / 2, 2.2, INK + INK[-1:], x0)
    barrel(16, 95); crate(224, 96, 14, 11)
    return c


def paper_depot():
    """Depósito de Papel: a cathedral of bundles, one spark from the end."""
    c = e.begin(W, H)
    lights = [(120, 22, 40)]
    planks(rect(0, 0, W, FLOOR), lights, SEPIA, WARM, .32, 12, seed=2)
    for x in (30, 206):
        beam(x, 0, x + 6, FLOOR, lights, DARKWOOD)
    beam(0, 8, W, 14, lights, DARKWOOD)
    r = random.Random(5)

    def bundle(x, y, w, h, s):
        lit(rect(x, y - h, x + w, y), hexes('3b342c', '64594a', '8f8068', 'b5a585'), hexes('6b4524', 'a8763a', 'd9ae62', 'f4dca0'), lights,
            lambda a, q: .55 + (.18 if int(q + s) % 2 else 0) + .06 * (a - x) / w - (.2 if a - x < 1 or y - q < 1 else 0))
        fill(rect(x + w // 2, y - h, x + w // 2 + 1, y) | rect(x, y - h // 2, x + w, y - h // 2 + 1), CLOTH['red'], lambda a, q: .5)
    for side in (0, 1):
        for row in range(6):
            x = 0 if side == 0 else W
            for k in range(4 - row // 2):
                w, h = r.randrange(17, 24), 12
                bundle(x if side == 0 else x - w, FLOOR - row * 12, w, h, row + k)
                x += w + 1 if side == 0 else -(w + 1)
    lantern(120, 24, 14)
    person('villager', 172, 86, True)
    boards_floor([(120, 90, 40)], SEPIA, WARM)
    bundle(26, 95, 22, 11, 1); bundle(196, 96, 20, 10, 2)
    vol(rect(88, 84, 96, 92), IRON, .5, outline=False); fill(ell(92, 84, 4, 1.5), METAL_[1:], lambda a, q: .5)       # fire bucket
    for x, y in ((62, 93), (150, 96), (164, 92)):
        fill(rect(x, y - 2, x + 9, y), PAPER, lambda a, q: .75)
    return c


METAL_ = hexes('12151a', '20262d', '343d45', '55626a')

PLACES = {
    'brokenQuill': broken_quill,
    'copyistWorkshop': copyist_workshop,
    'inkAlley': ink_alley,
    'paperDepot': paper_depot,
}
