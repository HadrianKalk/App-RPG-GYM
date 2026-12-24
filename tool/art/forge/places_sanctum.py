"""Places of the Sanctum of Runes: the Crown's archive, blue glyphs, torn pages."""
from backdrops import banner, brazier
from scenery import *  # noqa: F403

COLD = hexes('0d1020', '171c32', '242c49', '374265', '55638a')
WARM = hexes('241a1c', '4b3022', '805429', 'b98a3c', 'e8c66e')
RUNE = hexes('16325a', '2a63a0', '4f9ed6', 'a8e2f6')
FLAG = hexes('10131f', '1b2033', '2b334c', '414c69', '5e6b8a')
PAPER = CLOTH['bone']
BLUE = CLOTH['blue']


def glyph(x, y, s=1, seed=0, on=True):
    """One rune: a few strokes inside a 5x7 box, some of them breathing."""
    r = random.Random(seed)
    pts = [(0, 0), (4, 0), (2, 3), (0, 6), (4, 6), (2, 0), (2, 6), (0, 3), (4, 3)]
    c = RUNE[(2 + ((phase() + seed) % 3 == 0)) if on else 0]
    for _ in range(3 + seed % 2):
        a, q = r.sample(pts, 2)
        line(c, x + a[0] * s, y + a[1] * s, x + q[0] * s, y + q[1] * s)


def runed_sanctum():
    """Santuário das Runas: terraces of shelves under a rune tower."""
    c = e.begin(W, H)
    sky(hexes('090c1c', '101630', '1b2448', '2c3a66', '46588a', '7384ab'), 78, 1.1, 34, 21)
    disc(196, 20, 9, hexes('5a6a96', '92a4c4', 'c9d6e4', 'f2f4ee'))
    ridge(hexes('0e1224', '161c34', '202946'), 54, 9, 13)
    lights = [(88, 66, 22), (152, 66, 22)]
    masonry(rect(20, 46, 220, FLOOR), COLD, WARM, lights, .44, 14, 7, 3)
    fill(rect(16, 42, 224, 47), COLD, lambda x, y: .9 if y < 43 else .5)
    masonry(rect(82, 8, 158, FLOOR), COLD, WARM, lights, .54, 14, 7, 5)
    fill(poly((78, 9), (120, -16), (162, 9)), COLD, lambda x, y: .4 + .006 * (x - 80))
    for x in (30, 52, 172, 194):
        fill(arch(x, x + 14, 52, 78), hexes('080b18', '10162a', '1c2542'), lambda a, q: .5)
        for y in (59, 66, 73):
            fill(rect(x + 1, y, x + 13, y + 1), COLD, lambda a, q: .8)
            for k in range(2, 12, 2):
                px(CLOTH[('red', 'blue', 'ochre', 'grey')[(k + y + x) % 4]][2], (x + k, y - 1), (x + k, y - 2), (x + k, y - 3))
    fill(arch(99, 141, 24, FLOOR), COLD, lambda x, y: .85)
    hole = arch(103, 137, 28, FLOOR)
    fill(hole, hexes('0a0e1c', '132039', '1f3a61', '37699a'), lambda x, y: .75 - .03 * math.hypot(x - 120, (y - 60) * .6))
    for i, (x, y) in enumerate(((88, 14), (100, 12), (112, 11), (124, 11), (136, 12), (148, 14), (88, 32), (88, 46), (147, 32), (147, 46))):
        glyph(x, y, 1, i)
    person('scribe', 74, 86); person('crown', 168, 86, True)
    flags(FLAG, WARM, [(88, 86, 18), (152, 86, 18)])
    brazier(88, 68); brazier(152, 68)
    return c


def hall_of_gaps():
    """Sala das Lacunas: shelves where the torn pages used to be."""
    c = e.begin(W, H)
    lights = [(70, 44, 30), (170, 44, 30)]
    masonry(rect(0, 0, W, FLOOR), COLD, WARM, lights, .4, 14, 7, 7)
    for i, x in enumerate((-4, 40, 156, 200)):
        shelf(x, 82, 42, 'books', i + 4, 6, 12, lights=lights)
        r = random.Random(i)
        for _ in range(3):                            # whole rows missing
            row, a = r.randrange(6), x + r.randrange(4, 22)
            fill(rect(a, 82 - row * 12 - 13, a + 15, 82 - row * 12 - 2), hexes('05060c', '0a0c16'), lambda p, q: .5)
    fill(arch(92, 148, 8, FLOOR), COLD, lambda x, y: .8)
    fill(arch(96, 144, 12, FLOOR), COLD, lambda x, y: .22 + .004 * y)
    for i in range(12):                              # the wall of names, some scratched out
        x, y = 101 + i % 4 * 11, 24 + i // 4 * 12
        glyph(x, y, 1, i + 20, i % 5 != 2)
    lantern(70, 40, 0); lantern(170, 40, 0)
    person('scribe', 72, 86); person('elder', 186, 86, True)
    flags(FLAG, WARM, [(70, 88, 20), (170, 88, 20)])
    rug(40, 200, FLOOR + 1, H, BLUE)
    r = random.Random(3)
    for _ in range(9):
        x, y = r.choice((r.randrange(42, 92), r.randrange(150, 200))), r.randrange(88, 97)
        fill(rect(x, y, x + 5, y + 2), PAPER, lambda a, q: .8)
    return c


def copyists_yard():
    """Pátio dos Copistas: desks in the open and pages hung to dry."""
    c = e.begin(W, H)
    dawn = hexes('141830', '232a4a', '3a4468', '5e6686', '8f8f9c', 'c4b09a')
    sky(dawn, 64, 1.0, 8, 14)
    ridge(hexes('1a2038', '252d4a', '323c5c'), 44, 6, 27)
    masonry(rect(0, 40, W, FLOOR), COLD, WARM, (), .46, 14, 7, 13)
    fill(rect(0, 36, W, 41), COLD, lambda x, y: .95 if y < 37 else .55)
    for x in range(-6, W, 42):                         # cloister arches
        fill(arch(x, x + 30, 44, FLOOR), COLD, lambda a, q: .8)
        fill(arch(x + 3, x + 27, 47, FLOOR), hexes('0a0d1a', '121829', '1d2640'), lambda a, q: .3 + .008 * (q - 47))
    for y0, x0, x1 in ((20, 0, 100), (24, 140, 240)):
        for x in range(x0, x1):
            px(DARKWOOD[3], (x, y0 + 5 * math.sin((x - x0) / (x1 - x0) * math.pi)))
        for i, x in enumerate(range(x0 + 6, x1 - 8, 15)):
            y = y0 + 5 * math.sin((x + 4 - x0) / (x1 - x0) * math.pi)
            sway = (phase() + i) % 3 - 1
            m = poly((x, y), (x + 10, y), (x + 10 + sway, y + 14), (x + sway, y + 14))
            fill(m, PAPER, lambda a, q: .85 - .02 * (q - y))
            for k in range(3, 12, 2):
                line(BLUE[2], x + 2 + sway * k / 14, y + k, x + 8 - k % 3 + sway * k / 14, y + k)
    person('scribe', 52, 80); person('monk', 192, 80, True)
    flags(FLAG, WARM, ())
    for x in (38, 172):
        planks(poly((x, 72), (x + 32, 68), (x + 32, 72), (x, 77)), (), WOOD, w=30, base=.7)
        beam(x + 3, 76, x + 6, 93); beam(x + 27, 72, x + 30, 91)
        fill(poly((x + 6, 71), (x + 22, 69), (x + 24, 71), (x + 8, 73)), PAPER, lambda a, q: .85)
    line(BONE[3], 62, 70, 67, 60); line(BONE[3], 196, 70, 201, 60)
    return c


def sealed_cellar():
    """Porão Selado: what the archive does not list."""
    c = e.begin(W, H)
    lights = [(184, 30, 28)]
    masonry(rect(0, 0, W, FLOOR), COLD, WARM, lights, .32, 15, 8, 19)
    for x0 in (0, 160):                               # low ribs
        fill(arch(x0 - 20, x0 + 100, 2, 130) - arch(x0 - 14, x0 + 94, 8, 130), COLD, lambda x, y: .6)
    gate = ell(120, 46, 36, 36)
    fill(ell(120, 46, 41, 41), COLD, lambda x, y: .75 - (.3 if math.atan2(y - 46, x - 120) * 38 % 9 < 1 else 0))
    fill(gate, IRON, lambda x, y: .42 + .1 * math.sin(math.hypot(x - 120, y - 46) * .7) + .006 * (x - 120 - y + 46))
    for i in range(12):                              # seal: a ring of runes, breathing
        a = i / 12 * math.tau
        glyph(int(118 + 27 * math.cos(a)), int(43 + 27 * math.sin(a)), 1, i + 3, i not in (4, 9))
    for k, r_ in ((0, 17), (1, 18)):
        for i in range(120):
            a = i / 120 * math.tau
            px(RUNE[1 + ((i // 8 + phase()) % 3 == 0)], (120 + r_ * math.cos(a), 46 + r_ * math.sin(a)))
    for x, y0, y1 in ((86, 10, 84), (154, 10, 84)):
        chain(x, y0, y1)
    for x, y, w in ((12, 84, 26), (34, 84, 22), (20, 71, 22), (196, 84, 28)):
        crate(x, y, w, 13, DARKWOOD)
        fill(rect(x + w // 2 - 2, y - 9, x + w // 2 + 3, y - 4), CLOTH['red'], lambda a, q: .75)   # Crown seal
    lantern(184, 30, 0)
    flags(FLAG, WARM, [(184, 88, 24)])
    for i, x in enumerate((92, 104, 132, 146)):
        glyph(x, 88, 1, i + 40)
    return c


PLACES = {
    'runedSanctum': runed_sanctum,
    'hallOfGaps': hall_of_gaps,
    'copyistsYard': copyists_yard,
    'sealedCellar': sealed_cellar,
}
