"""Places of Cold Anvil: steel blue, soot and furnaces that serve the Crown."""
from places_slag import METAL
from scenery import *  # noqa: F403

SKY = hexes('0f141f', '19212e', '273342', '3b4a58', '56656d', '7f8583')
COLD = hexes('11151d', '1c232e', '2c3643', '434f5d', '616e7a')
WARM = hexes('2e140a', '5c2811', '97491b', 'd58532', 'fccb70')
SOOT = hexes('0d0f14', '171a21', '242831', '363b45', '4d535d')
ROOF = hexes('0f1218', '1b2029', '2b323d', '404955')
EMBER = [(214, 92, 34), (252, 164, 66), (150, 62, 40)]
LAVA = hexes('5a1a0c', 'b8431a', 'f49a3a', 'ffe09a')


def chimney(x, y, w, h, smoke=True, seed=1):
    vol(rect(x, y - h, x + w, y), SOOT, .5, outline=False, tex=lambda a, q: -.15 if int(q) % 5 == 0 else 0)
    fill(rect(x - 1, y - h - 2, x + w + 1, y - h + 1), SOOT, lambda a, q: .85)
    if smoke:
        r = random.Random(seed)
        for k in range(9):
            a, q, s = x + w / 2 + k * 3.4 + r.uniform(-1, 1) + phase() * .7, y - h - 4 - k * 2.6, 2 + k * .9
            fill({p for p in ell(a, q, s * 1.4, s) if (p[0] + p[1]) % 2 or k < 3}, SKY[1:4], lambda i, j: .3 + .05 * k + .06 * (a - i))


def cold_anvil():
    """Bigorna Fria: chimneys along the river of cold metal."""
    c = e.begin(W, H)
    sky(SKY, 72, 1.05)
    ridge(hexes('161c27', '212936', '303a47'), 46, 7, 15)
    for x, h, s in ((26, 34, 1), (92, 46, 2), (160, 40, 3), (208, 30, 4)):
        chimney(x, 60, 9, h, True, s)
    lights = [(64, 62, 26), (188, 62, 26)]
    for i, (x, w, h, sl) in enumerate(((-8, 50, 42, 6), (40, 48, 36, 7), (150, 42, 38, 7), (190, 58, 44, 6))):
        house(x, FLOOR - 2, w, h, COLD, ROOF, lights, WARM, sl, (i % 3,), seed=i)
    for x in (54, 178):                               # forge mouths lighting the street
        fill(arch(x, x + 20, 52, FLOOR - 2), WARM, lambda a, q, x=x: .35 + .03 * (q - 52) + .1 * (phase() == x % 3))
        for k in range(4, 20, 5):
            fill(rect(x + k, 52, x + k + 1, FLOOR - 2) & arch(x, x + 20, 52, FLOOR - 2), IRON, lambda a, q: .3)
    vol(poly((96, 48), (150, 48), (144, 53), (132, 55), (134, 66), (142, 72), (104, 72), (112, 66), (114, 55), (94, 53)), IRON, .5, outline=False)  # the stone anvil of the square
    masonry(rect(98, 72, 148, FLOOR), COLD, WARM, (), .5, 10, 6, 3)
    person('smith', 80, 86); person('villager', 212, 87, True)
    cobbles(SOOT, WARM, [(64, 88, 26), (188, 88, 26)])
    particles(EMBER, 14, 5, 20, 80, 3, -3)
    return c


def olga_forge():
    """Forja de Olga: the grate is too narrow for firewood."""
    c = e.begin(W, H)
    lights = [(188, 58, 50), (54, 18, 26)]
    masonry(rect(0, 0, W, FLOOR), SOOT, WARM, lights, .44, 14, 7, 4)
    for x in (0, 134, 232):
        beam(x, 0, x + 7, FLOOR, lights, DARKWOOD)
    beam(0, 5, W, 11, lights, DARKWOOD)
    masonry(rect(158, 50, 222, FLOOR), COLD, WARM, [(190, 52, 40)], .55, 10, 6, 8)
    fill(poly((154, 32), (226, 32), (206, 12), (206, 0), (174, 0), (174, 12)), SOOT, lambda x, y: .5 + .006 * (x - 190)); fill(rect(152, 30, 228, 34), IRON, lambda x, y: .75 if y < 31 else .4)
    fill(rect(162, 46, 218, 51), LAVA, lambda x, y: .5 + .3 * math.sin(x * 1.2 + phase() * 2))
    for x, s in ((172, 1.3), (184, 1.9), (197, 1.7), (209, 1.2)):
        flame(x, 47, s)
    # the grate, hanging: bars the width of a shoulder
    for x in (24, 86):
        chain(x, 11, 26)
    fill(rect(18, 26, 94, 30) | rect(18, 62, 94, 66), IRON, lambda x, y: .8 if int(y) % 4 < 2 else .4)
    for x in range(20, 94, 12):
        fill(rect(x, 28, x + 4, 64), IRON, lambda a, q, x=x: .85 if a > x + 2.5 else .5)
    lantern(54, 17, 11)
    person('smith', 146, 86, True, .32, (26, 14, 12)); person('woman', 78, 86, False, .5)
    flags(SOOT, WARM, [(188, 88, 44)])
    vol(rect(30, 82, 48, 94), WOOD, .5, outline=False)
    vol(poly((22, 70), (56, 70), (56, 75), (46, 78), (46, 83), (32, 83), (32, 78), (14, 73)), IRON, .6, outline=False)
    line(WOOD[3], 44, 69, 58, 64); fill(rect(38, 66, 46, 71), IRON, lambda a, q: .75)
    barrel(218, 97)
    particles(EMBER, 26, 7, 4, 60, 2, -4)
    return c


def metal_dock():
    """Cais do Metal: barges on a river that forgot how to flow."""
    c = e.begin(W, H)
    sky(SKY, 58, 1.0, 8, 4)
    ridge(hexes('19202b', '252e3a', '343f4b'), 40, 6, 8)
    for x, h, s in ((150, 22, 7), (176, 28, 8), (204, 20, 9)):
        chimney(x, 52, 7, h, s != 8, s)
    skyline_ = rect(140, 44, 232, 56); fill(skyline_, SOOT, lambda x, y: .5 + (.2 if int(x) % 13 < 1 else 0))
    for x in (146, 166, 186, 214):
        px((226, 142, 58), (x, 49), (x + 1, 49))
    water(METAL, 54, FLOOR + 2, 12)
    # crane
    beam(38, 6, 44, FLOOR, (), DARKWOOD); beam(18, 12, 104, 17, (), DARKWOOD); line(WOOD[2], 41, 30, 76, 16); line(WOOD[3], 42, 30, 77, 16)
    chain(98, 17, 36); crate(89, 50, 19, 14, DARKWOOD)
    fill(rect(96, 40, 101, 45), CLOTH['red'], lambda a, q: .75)
    vol(poly((136, 66), (226, 64), (216, 80), (146, 80)), DARKWOOD, .5, outline=False)   # barge with sealed crates
    for x, w in ((154, 18), (174, 22), (198, 16)):
        crate(x, 66, w, 13, DARKWOOD); fill(rect(x + w // 2 - 2, 57, x + w // 2 + 2, 61), CLOTH['red'], lambda a, q: .75)
    lights = [(70, 58, 26)]
    beam(68, 56, 71, FLOOR, lights); lantern(70, 54)
    person('crown', 62, 87); person('villager', 186, 84, True)
    planks(rect(0, FLOOR, W, H), [(70, 88, 26)], DARKWOOD, WARM, .52, 14, seed=2)
    for x in (22, 104, 160, 222):
        beam(x, 78, x + 5, 91, (), DARKWOOD); fill(rect(x, 81, x + 5, 83) | rect(x, 85, x + 5, 86), CLOTH['bone'], lambda a, q: .5)
    return c


def orders_yard():
    """Pátio das Encomendas: carts leave full and nobody writes where to."""
    c = e.begin(W, H)
    sky(SKY, 60, 1.0, 10, 9)
    ridge(hexes('19202b', '252e3a', '343f4b'), 36, 5, 19)
    lights = [(110, 30, 26), (214, 34, 24)]
    masonry(rect(0, 28, W, FLOOR), COLD, WARM, lights, .44, 14, 7, 12)
    fill(rect(0, 24, W, 29), SOOT, lambda x, y: .85 if y < 25 else .5)
    fill(rect(76, 36, 146, FLOOR), hexes('0a0c11', '12151c', '1c212a'), lambda x, y: .3 + .006 * y)   # warehouse door
    beam(72, 32, 150, 37, lights, DARKWOOD); beam(72, 32, 77, FLOOR, lights, DARKWOOD); beam(145, 32, 150, FLOOR, lights, DARKWOOD)
    for x, y in ((80, 84), (98, 84), (86, 72), (128, 84)):
        crate(x, y, 17, 12, DARKWOOD)
    lantern(110, 40, 36)
    # the sealed cart of the Crown
    planks(rect(8, 42, 62, 74), (), DARKWOOD, w=6, base=.55); fill(rect(6, 39, 64, 43) | rect(6, 72, 64, 76), IRON, lambda x, y: .65)
    for x in (12, 34, 56):
        fill(rect(x, 43, x + 2, 72), IRON, lambda a, q: .7)
    fill(rect(20, 48, 32, 53), hexes('05060a'), lambda x, y: 0)
    for x in (22, 26, 30):
        fill(rect(x, 48, x + 1, 53), IRON, lambda a, q: .7)
    fill(ell(45, 58, 4, 4), CLOTH['red'], lambda a, q: .8)
    person('scribe', 170, 86, True); person('crown', 204, 86, True)
    cobbles(SOOT, WARM, [(110, 88, 30), (214, 88, 24)])
    for x in (18, 52):
        shade(x, 92, 9)
        vol(ell(x, 82, 10, 10) - ell(x, 82, 7, 7), WOOD, .5, outline=False); line(WOOD[2], x - 8, 82, x + 8, 82); line(WOOD[2], x, 74, x, 90); fill(ell(x, 82, 2.4, 2.4), IRON, lambda a, q: .7)
    line(IRON[2], 216, 34, 216, 20); lantern(216, 36)
    return c


PLACES = {
    'coldAnvil': cold_anvil,
    'olgaForge': olga_forge,
    'metalDock': metal_dock,
    'ordersYard': orders_yard,
}
