"""Places of High Crest: a rich house with somebody else's crest on the door."""
from scenery import *  # noqa: F403

SKY = hexes('181526', '2a2139', '45304a', '6d4653', '9c6756', 'd09a68')
COLD = hexes('18151f', '272230', '3b3444', '554c5b', '766b77')
WARM = hexes('2e180f', '56301a', '8a552a', 'c08640', 'f0c574')
PANEL = hexes('1f1216', '351f20', '53322b', '764a38', '9c6a4c')
ROOF = hexes('1a1220', '2e1e32', '482f45', '66475a')
AUTUMN = hexes('3a1a14', '6e3018', 'a5521e', 'd4832f')
WALLP = hexes('1f1524', '32213a', '4a3352', '664a6b')
GRASS = hexes('2c2c1e', '4a452a', '6d6136')


def leafy(x, y, h, seed):
    deadtree(x, y, h, seed)
    r = random.Random(seed)
    for _ in range(10):
        a, q, s = x + r.gauss(0, h * .2), y - h * r.uniform(.55, 1.05), r.uniform(4, 8)
        fill({p for p in ell(a, q, s, s * .7) if (p[0] * 3 + p[1] * 5 + seed) % 7}, AUTUMN, lambda i, j: .5 + .06 * (i - a) - .08 * (j - q))


def scraped_crest(x, y, s=1.0, ramp=COLD):
    """The old crest: a shield whose drawing was scraped away in a hurry."""
    m = poly((x - 9 * s, y - 10 * s), (x + 9 * s, y - 10 * s), (x + 9 * s, y + 2 * s), (x, y + 12 * s), (x - 9 * s, y + 2 * s))
    vol(m, ramp, .6, outline=False)
    r = random.Random(3)
    for _ in range(int(14 * s)):
        a, q = x + r.uniform(-7, 7) * s, y + r.uniform(-8, 5) * s
        line(ramp[r.choice((0, 1, 4))], a, q, a + r.uniform(-4, 4) * s, q + r.uniform(-3, 3) * s)


def manor(x0, x1, top, lights):
    masonry(rect(x0, top, x1, FLOOR), COLD, WARM, lights, .5, 13, 7, 4)
    fill(poly((x0 - 6, top + 1), (x0 + 12, top - 20), (x1 - 12, top - 20), (x1 + 6, top + 1)), ROOF, lambda a, q: .45 + .1 * ((a - x0) / (x1 - x0)) - (.26 if int(q + (int(a // 5) % 2)) % 4 == 0 else 0))


def high_crest():
    """Alto Brasão: the house on the hill, still with the lights on."""
    c = e.begin(W, H)
    sky(SKY, 74, 1.0, 8, 3)
    disc(44, 40, 11, hexes('9c6756', 'c98a5e', 'efb978', 'ffe6a8'), False)
    clouds(SKY[2:5], ((70, 24, 60), (190, 14, 60), (120, 34, 40)), 8)
    ridge(hexes('2a2030', '3b2c3e', '503c4c'), 56, 8, 6)
    hill = {(x, y) for x in range(W) for y in range(int(62 - 14 * math.exp(-((x - 156) / 52) ** 2)), FLOOR)}
    fill(hill, GRASS, lambda x, y: .5 - .008 * (y - 50))
    lights = [(156, 40, 30)]
    m = rect(118, 26, 194, 56); masonry(m, COLD, WARM, lights, .55, 9, 5, 2)
    fill(poly((112, 27), (126, 13), (186, 13), (200, 27)), ROOF, lambda x, y: .5 - (.25 if int(y) % 3 == 0 else 0))
    for x in (106, 188):
        masonry(rect(x, 18, x + 18, 58), COLD, WARM, lights, .6, 9, 5, 3); fill(poly((x - 2, 19), (x + 9, 0), (x + 20, 19)), ROOF, lambda a, q: .5)
        window(x + 6, 26, 6, 9, True, True, True)
    for x in (130, 142, 164, 176):
        window(x, 32, 6, 8, True); window(x, 45, 6, 7, x == 142)
    fill(arch(151, 161, 42, 57), DARKWOOD, lambda a, q: .5)
    for k in range(30):                              # the drive winding down
        y = 57 + k * .95; x = 156 - k * 1.4 + 9 * math.sin(k * .22)
        fill(rect(x - 2 - k * .22, y, x + 2 + k * .22, y + 1), WARMSTONE, lambda a, q: .5)
    for x in (66, 176):                               # gate posts
        pillar(x, 9, 44, (), COLD, WARM); vol(ell(x + 4.5, 40, 5, 5), COLD, .6, outline=False)
    for x in range(77, 98, 4):
        fill(rect(x, 50 + (x - 77) // 5, x + 1, FLOOR), IRON, lambda a, q: .7)
    fill(rect(76, 56, 99, 58) | rect(76, 76, 99, 78), IRON, lambda a, q: .6)
    leafy(22, FLOOR, 60, 5); leafy(222, FLOOR, 66, 9)
    person('villager', 206, 87, True)
    ground(hexes('241e20', '3a3030', '564743', '776358', '998070'), WARMSTONE, (), 4, GRASS, True)
    particles([AUTUMN[2], AUTUMN[3], AUTUMN[1]], 18, 6, 10, 98, 3, 3)
    return c


def crest_house():
    """Casa do Alto Brasão: another family eats at the old table."""
    c = e.begin(W, H)
    lights = [(120, 14, 46), (58, 44, 20), (190, 44, 20)]
    lit(rect(0, 0, W, 54), WALLP, WARM, lights, lambda x, y: .42 + (.14 if (abs(x % 14 - 7) + abs((y + (x // 14 % 2) * 7) % 14 - 7)) < 3.5 else 0))
    planks(rect(0, 54, W, FLOOR), lights, PANEL, WARM, .45, 14); beam(0, 51, W, 55, lights, PANEL)
    for x in (18, 206):                               # tall windows with curtains
        fill(rect(x, 6, x + 18, 50), SKY, lambda a, q: .2 + .014 * q); fill(rect(x + 8, 6, x + 10, 50) | rect(x, 26, x + 18, 27), PANEL, lambda a, q: .7)
        for k in (x - 7, x + 15):
            fill(rect(k, 3, k + 9, 74), CLOTH['violet'], lambda a, q: .5 + .22 * math.sin(a * 1.3))
    for x, k in ((64, 'red'), (150, 'blue')):         # portraits of people who never lived here
        fill(rect(x, 12, x + 24, 44), GOLD, lambda a, q: .55); fill(rect(x + 2, 14, x + 22, 42), hexes('14100f', '2a201b', '44352b'), lambda a, q: .5)
        vol(ell(x + 12, 24, 4.5, 5.5), hexes('4a3428', '7c5a44', 'ad8464'), .5, outline=False); vol(poly((x + 3, 42), (x + 7, 31), (x + 17, 31), (x + 21, 42)), CLOTH[k], .5, outline=False)
    chain(120, 0, 8); fill(ell(120, 13, 22, 2.6), GOLD, lambda x, y: .75)
    for x in (100, 110, 120, 130, 140):
        candle(x, 11, 3)
    fill(arch(104, 136, 30, FLOOR), PANEL, lambda x, y: .85); fill(arch(107, 133, 33, FLOOR), hexes('0d090c', '1a1115', '291b1e'), lambda x, y: .3 + .006 * y)
    person('noble', 74, 84); person('noble', 176, 84, True); person('crone', 206, 86, True)
    boards_floor([(120, 90, 44)], PANEL, WARM)
    rug(62, 186, 87, H, CLOTH['red'])
    for x0 in (14, 170):                              # long table set for dinner, cut by the frame
        table(x0, 95, 58, 20, PANEL, lights); fill(rect(x0 + 2, 75, x0 + 56, 80), CLOTH['bone'], lambda a, q: .75 - .05 * (q - 75))
        candle(x0 + 28, 75, 6)
        for k in (8, 18, 40):
            fill(rect(x0 + k, 73, x0 + k + 7, 75), GOLD, lambda a, q: .8)
    return c


def lands_yard():
    """Pátio das Terras: the queue forms under the old oak."""
    c = e.begin(W, H)
    sky(SKY, 66, 1.0, 5, 5)
    clouds(SKY[2:5], ((50, 14, 50), (150, 22, 64)), 4)
    ridge(hexes('2a2030', '3b2c3e', '503c4c'), 44, 6, 26)
    lights = [(174, 40, 24)]
    manor(136, 246, 32, lights)
    for x in (146, 168, 214):
        window(x, 40, 9, 12, x != 168)
    door(188, FLOOR - 40, 20, 40, PANEL, lights); vol(poly((192, 34), (204, 34), (204, 40), (198, 45), (192, 40)), GOLD, .5, outline=False)      # the new crest, too bright
    masonry(rect(0, 56, 88, FLOOR), COLD, WARM, (), .45, 12, 6, 9); fill(rect(0, 53, 90, 57), COLD, lambda x, y: .85 if y < 54 else .5)
    leafy(48, FLOOR, 84, 21)
    vol(rect(92, 68, 118, FLOOR), COLD, .5, outline=False, tex=lambda a, q: -.2 if int(q) % 6 == 0 else 0); fill(ell(105, 68, 13, 3), COLD, lambda a, q: .85); fill(ell(105, 68, 9, 1.8), hexes('07070b', '101018'), lambda a, q: .5)
    beam(94, 40, 96, 68, (), WOOD); beam(114, 40, 116, 68, (), WOOD); fill(poly((88, 42), (105, 32), (122, 42)), ROOF, lambda a, q: .5); line(CLOTH['ochre'][2], 105, 42, 105, 66)
    person('crown', 158, 86, True); person('villager', 30, 87); person('crone', 62, 87); 
    cobbles(hexes('1c181f', '2f2830', '483e44', '65585a', '857470'), WARMSTONE, [(174, 88, 20)])
    particles([AUTUMN[2], AUTUMN[3], AUTUMN[1]], 26, 9, 10, 98, 3, 4)
    return c


def scraped_chapel():
    """Capela Raspada: the family's names were taken off the stones."""
    c = e.begin(W, H)
    lights = [(68, 60, 26), (172, 60, 26)]
    masonry(rect(0, 0, W, FLOOR), COLD, WARM, lights, .42, 14, 7, 17)
    for x in (20, 64, 154, 198):                      # stained glass with the faces broken out
        fill(arch(x, x + 24, 6, 52), COLD, lambda a, q: .8)
        g = arch(x + 2, x + 22, 8, 50)
        for p in g:
            k = (int(p[0] - x) // 7 * 5 + int(p[1] + p[0] % 3) // 8 * 3 + x) % 4
            px(((58, 28, 66), (104, 40, 48), (52, 60, 100), (142, 94, 44))[k] if (p[0] + p[1]) % 2 else ((78, 40, 84), (134, 54, 58), (72, 84, 126), (178, 124, 60))[k], p)
        fill({p for p in g if (p[0] - x) % 7 == 2 or (p[1] % 8) == 0}, COLD[:1], lambda a, q: 0)
        fill(poly((x + 8, 16), (x + 15, 14), (x + 18, 22), (x + 11, 27), (x + 6, 22)), SKY, lambda a, q: .75)
    fill(arch(96, 144, 4, FLOOR), COLD, lambda x, y: .3 + .003 * y); scraped_crest(120, 26, 1.25)
    fill(rect(98, 62, 142, FLOOR), COLD, lambda x, y: .9 if y < 64 else .5); fill(rect(96, 60, 144, 63), CLOTH['bone'], lambda x, y: .7)
    for x in (100, 138):
        candle(x, 60, 6)
    for x in (68, 172):
        fill(rect(x, 66, x + 1, FLOOR), GOLD, lambda a, q: .6); fill(rect(x - 6, 64, x + 7, 66), GOLD, lambda a, q: .7)
        for k in (-5, 0, 5):
            candle(x + k, 64, 4)
    person('crone', 88, 86, False, .5)
    flags(COLD, WARM, [(68, 88, 24), (172, 88, 24)])
    for x in (4, 188):                               # pews and tomb slabs with scraped names
        planks(rect(x, 76, x + 46, 95), (), PANEL, w=46, base=.5); beam(x - 1, 73, x + 47, 77, lights, PANEL)
    r = random.Random(6)
    for x in (76, 132):
        for _ in range(9):
            a = x + r.randrange(2, 30); line(COLD[r.choice((1, 4))], a, 91 + r.randrange(4), a + r.randrange(2, 6), 91 + r.randrange(4))
    return c


PLACES = {
    'highCrest': high_crest,
    'crestHouse': crest_house,
    'landsYard': lands_yard,
    'scrapedChapel': scraped_chapel,
}
