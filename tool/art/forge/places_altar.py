"""Places of the Altar of the Sovereigns: the first Furnace, gone out."""
from backdrops import brazier
from scenery import *  # noqa: F403

SKY = hexes('1d1e26', '30313b', '484853', '66646b', '8b8583', 'b3a698')
COLD = hexes('17171c', '29292f', '404045', '5f5d5e', '868079')
WARM = hexes('2a1812', '4c2e1e', '7c4f2e', 'b07c45', 'dcb06a')
DUST = hexes('24242a', '37363b', '504e50', '706b69', '948c84')
FAINT = [(150, 144, 138), (112, 108, 106)]


def column(x, w, top, broken=0, lights=()):
    m = rect(x, top, x + w, FLOOR)
    if broken:
        m = {p for p in m if p[1] > top + 4 * abs(math.sin(p[0] * 1.3 + broken))}
    lit(m, COLD, WARM, lights, lambda a, q: .42 + .22 * math.sin((a - x) / w * 3.1) + .1 * math.sin((a - x) * 1.8) - (.22 if int(q) % 19 == 0 else 0))
    fill(rect(x - 2, FLOOR - 5, x + w + 2, FLOOR), COLD, lambda a, q: .85 if q < FLOOR - 4 else .5)
    if not broken:
        fill(rect(x - 2, top, x + w + 2, top + 4), COLD, lambda a, q: .85 if q < top + 1 else .5)


def sovereign_altar():
    """Altar dos Soberanos: a temple with eighteen empty places."""
    c = e.begin(W, H)
    sky(SKY, 76, 1.0)
    disc(120, 26, 12, hexes('6f6a6a', '8f8782', 'aba096', 'cabda8'), False)
    ridge(hexes('2a2a32', '3a3a42', '4c4b52'), 50, 10, 33)
    for i in range(6):                                # the climb
        fill(rect(44 - i * 9, 60 + i * 4, 196 + i * 9, 64 + i * 4), COLD, lambda x, y, i=i: (.95 if y < 61 + i * 4 else .5) - .02 * abs(x % 23 - 11) / 11)
    fill(rect(66, 24, 174, 60), COLD, lambda x, y: .2 + .003 * y)
    fill(poly((58, 22), (120, 2), (182, 22)), COLD, lambda x, y: .6 + (.2 if y > 20 else 0) - .002 * abs(x - 120))
    fill(rect(58, 20, 182, 25), COLD, lambda x, y: .9 if y < 21 else .5)
    for i in range(7):
        x = 68 + i * 16
        fill(rect(x, 25, x + 8, 60), COLD, lambda a, q, x=x: .45 + .3 * math.sin((a - x) / 8 * 3.1) - (.2 if i == 5 and 38 < q < 42 else 0))
    fill(arch(112, 128, 34, 60), hexes('050506', '0c0c0f'), lambda x, y: .4)
    for i, x in enumerate((14, 32, 200, 218)):         # Scourge pedestals without statues
        fill(rect(x, 68, x + 12, FLOOR), COLD, lambda a, q: .9 if q < 69 else .5)
        fill(rect(x + 3, 65, x + 9, 68), COLD, lambda a, q: .6)   # only the feet are left
    person('monk', 176, 86, True, .5, (28, 28, 34))
    flags(DUST, WARM, ())
    particles(FAINT, 46, 4, 0, 90, 2, 2)
    return c


def swept_steps():
    """Degraus Varridos: Zélia sweeps them every day, for nobody."""
    c = e.begin(W, H)
    sky(SKY, 40, 1.0)
    for i in range(10):
        y = 14 + i * 7
        fill(rect(0, y, W, y + 7), COLD, lambda x, q, y=y, i=i: (.92 if q - y < 2 else .34 + i * .012) + random.Random(int((x + i * 11) // 26) + i * 40).uniform(-.06, .06) - (.2 if (x + i * 11) % 26 < 1 and q - y > 1 else 0))
    for x, w, s in ((10, 20, 0), (208, 22, 4)):
        column(x, w, 0 if not s else 20, s)
    r = random.Random(7)                             # ash piled where the broom has not been yet
    for _ in range(5):
        x, i = r.randrange(150, 208), r.randrange(4, 10)
        fill({p for p in ell(x, 14 + i * 7, 9, 3) if p[1] < 14 + i * 7}, DUST, lambda a, q: .8)
    person('crone', 74, 84, False, .42, (28, 28, 34))
    line(WOOD[3], 88, 46, 98, 84); fill(poly((95, 80), (101, 79), (106, 90), (95, 91)), CLOTH['ochre'], lambda a, q: .5 + .2 * math.sin(a * 2))
    flags(DUST, WARM, ())
    fill({p for p in ell(196, 95, 22, 5) if p[1] < 96}, DUST, lambda a, q: .7 - .06 * (q - 92))
    particles(FAINT, 34, 11, 0, 90, 3, 1)
    return c


def furnace_mouth():
    """Boca da Fornalha: big enough for people to walk in."""
    c = e.begin(W, H)
    lights = [(120, 78, 22)]
    masonry(rect(0, 0, W, FLOOR), COLD, WARM, lights, .36, 18, 9, 6)
    face = ell(120, 46, 74, 60) & rect(0, 0, W, FLOOR)
    masonry(face, COLD, WARM, lights, .56, 15, 8, 9)
    for k in range(9):                               # iron ribs round the mouth
        a = math.pi * (k + .5) / 9
        x, y = 120 + 62 * math.cos(a), 60 - 50 * math.sin(a)
        line(IRON[3], x, y, 120 + 46 * math.cos(a), 62 - 40 * math.sin(a)); line(IRON[1], x + 1, y, 121 + 46 * math.cos(a), 62 - 40 * math.sin(a))
    fill(ell(120, 66, 49, 47) & rect(0, 0, W, FLOOR), IRON, lambda x, y: .55 + .003 * (x - 120))
    mouth = ell(120, 67, 44, 43) & rect(0, 0, W, FLOOR)
    fill(mouth, hexes('040405', '0a090b', '141214', '211c1c'), lambda x, y: .2 + .012 * (y - 30) + .02 * math.sin(x * .7) * (y > 60))
    for i, x in enumerate(range(82, 162, 10)):       # teeth of the grate
        fill(poly((x, 24 + abs(x - 120) * .28), (x + 6, 24 + abs(x - 120) * .28), (x + 3, 37 + abs(x - 120) * .22)), IRON, lambda a, q: .6)
    r = random.Random(2)
    for _ in range(26):                               # bones and ash in the bottom, one last ember
        x = r.gauss(120, 24)
        if abs(x - 120) < 40:
            fill(rect(x, 80 + r.randrange(3), x + r.randrange(3, 8), 82 + r.randrange(2)), BONE[:3], lambda a, q: .6)
    fill({p for p in ell(150, FLOOR, 3, 2.4)}, WARMWOOD, lambda a, q: (.85, .95, .75)[phase()])
    for x in (24, 208):
        chain(x, 0, 60); fill(rect(x - 3, 60, x + 5, 63), IRON, lambda a, q: .7)
    person('woman', 58, 86, False, .52, (24, 24, 30)); person('monk', 196, 87, True, .52, (24, 24, 30))
    flags(DUST, WARM, [(150, 86, 18)])
    particles(FAINT, 24, 9, 0, 90, 1, 2)
    return c


def gallery_of_eighteen():
    """Galeria dos Dezoito: the guardians before they became the Scourges."""
    c = e.begin(W, H)
    lights = [(76, 70, 26), (164, 70, 26)]
    masonry(rect(0, 0, W, FLOOR), COLD, WARM, lights, .36, 16, 8, 3)
    fill(rect(0, 4, W, 9), COLD, lambda x, y: .9 if y < 5 else .5)
    r = random.Random(18)
    for i, x in enumerate(range(-6, W, 36)):
        fill(arch(x, x + 30, 12, 76), COLD, lambda a, q: .78)
        fill(arch(x + 3, x + 27, 15, 76), hexes('0c0c10', '18181d', '26262c'), lambda a, q: .4 + .004 * q)
        cx = x + 15
        body = poly((cx - 8, 74), (cx - 7, 44), (cx - 10, 36), (cx - 3, 32), (cx + 4, 32), (cx + 10, 36), (cx + 7, 44), (cx + 8, 74))
        lit(body, COLD, WARM, lights, lambda a, q: .5 + .025 * (a - cx) + .1 * math.sin(a * 1.1 + q * .1))
        if i in (1, 4):                              # some have lost the head, all have lost the face
            fill(ell(cx, 78, 4, 4), COLD, lambda a, q: .6)
        else:
            lit(ell(cx, 27, 4.4, 5.4), COLD, WARM, lights, lambda a, q: .6 + .03 * (a - cx))
            fill(ell(cx + 1, 27.5, 2.6, 3), COLD, lambda a, q: .2)
        k = i % 4
        if k == 0:
            line(COLD[4], cx + 9, 26, cx + 9, 74); fill(ell(cx + 9, 26, 3, 3), COLD, lambda a, q: .8)
        elif k == 1:
            fill(rect(cx - 1, 44, cx + 2, 74), COLD, lambda a, q: .95 if a > cx else .3)
        elif k == 2:
            vol(ell(cx - 6, 54, 6, 8), COLD, .6, outline=False)
        else:
            fill(rect(cx - 10, 40, cx - 8, 74), COLD, lambda a, q: .85); fill(rect(cx - 14, 36, cx - 4, 42), COLD, lambda a, q: .6)
        fill(rect(x + 2, 76, x + 28, FLOOR), COLD, lambda a, q: .9 if q < 77 else .5)
        for k in range(cx - 6, cx + 7, 3):
            px(COLD[0], (k, 80), (k + 1, 80 + r.randrange(2)))
    flags(DUST, WARM, [(76, 88, 24), (164, 88, 24)])
    brazier(76, 72); brazier(164, 72)
    particles(FAINT, 20, 6, 0, 84, 1, 1)
    return c


PLACES = {
    'sovereignAltar': sovereign_altar,
    'sweptSteps': swept_steps,
    'furnaceMouth': furnace_mouth,
    'galleryOfEighteen': gallery_of_eighteen,
}
