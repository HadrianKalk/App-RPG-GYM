"""Places of Sunken Bell: green swamp, rotten wood and a bell under the water."""
from scenery import *  # noqa: F403

SKY = hexes('0f1513', '19231e', '28372d', '3e5041', '5d6d55', '8b936f')
COLD = hexes('101513', '1b2420', '2b3831', '414f45', '5e6b5c')
WARM = hexes('24190d', '473015', '76511f', 'aa7d32', 'e0b75a')
ROT = hexes('13120e', '222017', '383424', '534c34', '726948')
WATER = hexes('0a110e', '122019', '1e3427', '324f39', '86a070')
REED = hexes('27331f', '44552e', '6d7d42')
FAR = hexes('151d19', '202b24', '2f3d32')


def reeds(xs, seed, y=H, h=(12, 28)):
    r = random.Random(seed)
    for x in xs:
        for _ in range(5):
            a, k, t = x + r.randrange(-5, 6), r.randrange(*h), r.randrange(3)
            sw = ((phase() + a) % 3 - 1) * .8
            line(REED[t], a, y, a + r.uniform(-2, 2) + sw, y - k)
            if r.random() < .35:
                fill(rect(a + sw - 1, y - k - 4, a + sw + 1, y - k), WOOD, lambda p, q: .6)


def swamp_trees(seed):
    r = random.Random(seed)
    for _ in range(7):
        x = r.choice((r.randrange(0, 80), r.randrange(160, 240)))
        deadtree(x, 66 + r.randrange(6), r.randrange(34, 58), r.randrange(99), FAR + FAR[-1:])


def sunken_bell():
    """Sino Afundado: only the roof of the temple is still above the water."""
    c = e.begin(W, H)
    sky(SKY, 66, 1.0)
    disc(66, 28, 9, hexes('6c7a58', '98a272', 'c6ca90', 'ecebb4'), False)
    ridge(FAR, 48, 6, 4)
    swamp_trees(3)
    water(WATER, 62, FLOOR + 2, 7)
    roof = poly((140, 66), (150, 40), (206, 36), (222, 66)); fill(roof, COLD, lambda x, y: .45 + (.16 if int(y + x * .06) % 4 else -.1))
    spire = poly((166, 40), (172, 12), (180, 11), (188, 38)); masonry(spire, COLD, WARM, (), .6, 8, 5, 2)
    fill(arch(171, 183, 20, 34), hexes('060a08', '0d1310'), lambda x, y: .5)       # empty: the bell is below
    fill(ell(176, 74, 12, 3), WATER, lambda x, y: .9 - .1 * (phase() == 1))        # rings on the surface above the bell
    fill(ell(176, 74, 9, 2), WATER, lambda x, y: .3)
    for x, w, h in ((8, 36, 30), (84, 34, 28)):       # huts on stilts
        for k in (x + 3, x + w // 2, x + w - 5):
            beam(k, 60, k + 2, 78, (), ROT)
        house(x, 64, w, h, ROT, hexes('1a1c14', '2b2e20', '43472f', '616640'), (), slant=6, lit_windows=(0,), seed=x)
    person('monk', 74, 87); person('villager', 212, 87, True)
    planks(rect(0, FLOOR, W, H), (), ROT, base=.5, w=15, seed=4)
    line(ROT[4], 0, FLOOR, W, FLOOR)
    reeds((10, 226, 238), 5)
    mist([(112, 128, 98), (86, 104, 80)], 70, 9, .4, 2)
    return c


def temple_steps():
    """Degraus do Templo: they go down, and so does everybody who prays."""
    c = e.begin(W, H)
    sky(SKY, 60, 1.0)
    ridge(FAR, 44, 5, 12)
    swamp_trees(8)
    lights = [(66, 50, 26), (174, 50, 26)]
    masonry(rect(56, 14, 184, 62), COLD, WARM, lights, .5, 13, 7, 5)
    fill(poly((48, 16), (120, -8), (192, 16)), COLD, lambda x, y: .5 + .004 * (x - 100))
    for x in (60, 88, 142, 170):
        pillar(x, 10, 14, lights, COLD, WARM, 62)
    fill(arch(104, 136, 22, 62), hexes('050807', '0a100d', '121b16'), lambda x, y: .2 + .01 * y)
    fill(rect(110, 52, 114, 56) | rect(126, 50, 130, 54), WARM, lambda x, y: .8)     # candles far inside
    for i in range(5):
        y = 62 + i * 4.6
        fill(rect(52 - i * 8, y, 188 + i * 8, y + 5), COLD, lambda a, q, y=y: .92 if q - y < 1.4 else .4)
    water(WATER, 72, FLOOR + 1, 4, 0, 28); water(WATER, 72, FLOOR + 1, 5, 212, 240)
    for x in (66, 174):
        lantern(x, 48)
    person('monk', 88, 86); person('crone', 172, 86, True)
    flags(COLD, WARM, [(66, 88, 20), (174, 88, 20)])
    moss_ = hexes('22331c', '3a5229', '5d7a3c')
    r = random.Random(4)
    for _ in range(40):
        x, y = r.randrange(20, 220), r.choice((62, 66, 71, 76, 80, 84))
        fill(rect(x, y, x + r.randrange(2, 6), y + r.randrange(1, 4)), moss_, lambda a, q: .5)
    reeds((8, 20, 224, 236), 9)
    return c


def temple_hall():
    """Dentro do Templo do Sino: the door of the altar is locked from outside."""
    c = e.begin(W, H)
    lights = [(74, 48, 32), (166, 48, 32)]
    masonry(rect(0, 0, W, FLOOR), COLD, WARM, lights, .4, 14, 7, 21)
    for x in (12, 212):
        pillar(x, 15, 0, lights, COLD, WARM)
    for x in (40, 184):
        fill(arch(x, x + 16, 14, 50), COLD, lambda a, q: .8); fill(arch(x + 2, x + 14, 16, 48), SKY, lambda a, q: .3 + .015 * (q - 16)); fill(rect(x + 7, 16, x + 8, 48), COLD, lambda a, q: .1)
    fill(arch(92, 148, 6, FLOOR), COLD, lambda x, y: .8 - (.3 if (math.atan2(34 - y, x - 120) * 26 if y < 34 else y) % 7 < 1 else 0))
    planks(arch(96, 144, 10, FLOOR), lights, ROT, WARM, .5, 8, seed=3)
    for y in (26, 50, 74):
        fill(rect(96, y, 144, y + 3), IRON, lambda a, q: .7 if int(q) % 3 else .4)
    for x, s in ((104, 1), (130, 2)):                 # scratches that came through
        for k in range(4):
            line(ROT[0], x + k * 3, 56, x + k * 3 + 3, 68)
    for x in (74, 166):                               # candle stands
        fill(rect(x, 56, x + 1, FLOOR), GOLD, lambda a, q: .6); fill(rect(x - 8, 54, x + 9, 56), GOLD, lambda a, q: .7)
        for k in (-7, 0, 7):
            candle(x + k, 54, 4 + abs(k) % 3)
    person('woman', 88, 86); person('monk', 190, 86, True)
    flags(COLD, WARM, [(74, 88, 28), (166, 88, 28)])
    puddle(40, 94, 26, 3, WATER, 3); puddle(196, 96, 22, 2.6, WATER, 5)
    return c


def rotten_walkways():
    """Passarelas Podres: planks over the swamp, some of them only look whole."""
    c = e.begin(W, H)
    sky(SKY, 60, 1.0)
    disc(176, 24, 8, hexes('6c7a58', '98a272', 'c6ca90', 'ecebb4'), False)
    ridge(FAR, 46, 7, 30)
    swamp_trees(17)
    water(WATER, 60, H, 11)
    lights = [(48, 50, 22)]
    for x0, y, x1 in ((0, 66, 104), (138, 63, 240)):  # far walkway, broken in the middle
        for x in range(x0 + 6, x1, 22):
            beam(x, y, x + 2, y + 12, lights, ROT)
        for x in range(x0, x1, 7):
            if (x * 5) % 11 != 3:
                fill(rect(x, y + (x % 3 == 0), x + 6, y + 3), ROT, lambda a, q: .75)
    beam(46, 44, 49, FLOOR + 4, lights, ROT); lantern(48, 46)
    reeds((74, 86, 150, 166), 4, 82, (10, 22))
    person('hood', 206, 84, True)
    for x in range(-4, W, 13):                        # near walkway
        y = FLOOR + (x * 7 % 5 == 0)
        lit(rect(x, y, x + 12, y + 11), ROT, WARM, [(48, 86, 24)], lambda a, q, x=x: .56 + random.Random(x).uniform(-.1, .1) + .05 * math.sin(q * 1.3 + a * .3) + (.2 if q - y < 1 else 0) - (.3 if a - x > 11 else 0))
    fill(rect(0, 95, W, 97), ROT, lambda x, y: .25)
    for x in (20, 100, 148, 224):
        beam(x, 74, x + 4, H, lights, ROT)
    reeds((4, 236), 12)
    mist([(112, 128, 98), (86, 104, 80)], 72, 10, .45, 7)
    return c


def ferrymen_house():
    """Casa dos Barqueiros: oars on the wall and water under the floor."""
    c = e.begin(W, H)
    lights = [(120, 18, 36), (42, 62, 26)]
    planks(rect(0, 0, W, FLOOR), lights, ROT, WARM, .42, 10, True, 6)
    for x in (0, 66, 168, 234):
        beam(x, 0, x + 6, FLOOR, lights, ROT)
    beam(0, 5, W, 10, lights, ROT)
    for x in (78, 86, 154, 162):                      # oars
        line(WOOD[3], x, 16, x, 62); line(WOOD[2], x + 1, 16, x + 1, 62); fill(ell(x + .5, 68, 3, 8), WOOD, lambda a, q: .7)
    fill(rect(102, 30, 140, 60), ROT, lambda x, y: .8); fill(rect(105, 33, 137, 57), SKY, lambda x, y: .15 + .025 * (y - 33)); fill(rect(120, 33, 122, 57), ROT, lambda x, y: .6)
    vol(poly((178, 26), (232, 22), (228, 36), (186, 38)), WOOD, .5, outline=False)           # a small boat hung up to dry
    line(CLOTH['ochre'][2], 188, 10, 188, 26); line(CLOTH['ochre'][2], 222, 10, 222, 24)
    for x in range(178, 232):                         # fishing net
        for y in range(44, 66):
            if ((x + y) % 6 == 0 or (x - y) % 6 == 0) and y < 48 + 16 * math.sin((x - 178) / 54 * math.pi):
                px(CLOTH['bone'][1], (x, y))
    masonry(rect(22, 54, 62, FLOOR), COLD, WARM, [(42, 66, 30)], .5, 9, 6, 3)
    fill(arch(29, 55, 60, FLOOR), hexes('0c0608', '1c0b0a', '3a1610'), lambda x, y: .3 + .03 * (y - 60)); flame(38, 82, 1.3); flame(46, 82, 1.6)
    beam(18, 51, 66, 55, lights, ROT)
    lantern(120, 20, 10)
    person('villager', 92, 86, False, .45); person('crone', 186, 86, True, .5)
    boards_floor([(42, 88, 28), (120, 92, 26)], ROT, WARM)
    puddle(160, 96, 22, 2.4, WATER, 2); barrel(218, 95)
    return c


PLACES = {
    'sunkenBell': sunken_bell,
    'templeSteps': temple_steps,
    'templeHall': temple_hall,
    'rottenWalkways': rotten_walkways,
    'ferrymenHouse': ferrymen_house,
}
