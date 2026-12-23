"""Paper-doll layers (64x64; resting poses use only the first 48 columns, facing right), painted with material tokens so the
app can recolour them. `catalog()` returns {layer key: canvas}.

Upper-body layers are authored in the resting stance; in the fighting stance
the compositor shifts them by `FIGHT_LEAN`.
"""
import math
import engine as e
from engine import (K, at, begin, blade, crease, ell, limb, limb_mask, line, lock, on,
                    oriented, paint, poly, px, rim, vol)

LEVELS = 5
FIGHT_LEAN = (2, 1)


def mat(name):
    return [(name, i) for i in range(LEVELS)]


SKIN, HAIR, BEARD, ARMOR, LEATHER, CLOTH, CAPE, STEEL, GOLD, LINEN = map(mat, (
    'skin', 'hair', 'beard', 'primary', 'secondary', 'cloth', 'cape', 'steel', 'accent', 'linen'))
WHITE, EYE, GLOW = ('white', 0), ('eye', 0), ('glow', 0)
ARM_POSES = ('rest', 'flex', 'twoHand', 'staff', 'daggers', 'bow', 'martial', 'shield')
STANCES = ('rest', 'fight')
sin = math.sin


# --- legs ------------------------------------------------------------------
def _leg_joints(stance):
    """(far leg, near leg): hip, knee, ankle, plus the boot origin."""
    if stance == 'rest':
        return (((26, 38), (32, 46.5), (30.5, 55)), (28, 51)), (((20.5, 37), (20.8, 46), (18, 55)), (15, 51))
    return (((27, 38), (36.5, 45), (36.5, 55)), (34, 51)), (((20, 37), (16.5, 46), (11.5, 55)), (8, 51))


def legs(style, stance):
    far, near = _leg_joints(stance)
    for (j, _), b, ws in ((far, .36, [8.5, 6.4, 5]), (near, .58, [10, 7.6, 5.8])):
        h, k, a = j
        shin = [(k[0] + (a[0] - k[0]) * .25, k[1] + 2.4), a]
        if style == 'trainingPants':
            limb([h, k, a], [w + s for w, s in zip(ws, (1, 2, 2.4))], CLOTH, b + .1, .14)
        elif style == 'monkWraps':
            limb([h, k, a], [w + s for w, s in zip(ws, (.6, 1.6, -.6))], CLOTH, b + .06, .12)
            m = limb(shin, [ws[1] - 1, ws[2] - .4], LINEN, b + .08)
            for i in range(0, 9, 2):
                y = int(shin[0][1]) - 1 + i
                for x in range(64):
                    if (x, y + (x % 4 == 0)) in m:
                        px(LINEN[1], (x, y + (x % 4 == 0)))
        elif style == 'platedGreaves':
            limb([h, k, a], ws, CLOTH, b - .1)
            limb([(h[0], h[1] + 3), (k[0], k[1] - 1)], [ws[0] - .6, ws[1] + .4], STEEL, b + .04)
            limb(shin, [ws[1] - .4, ws[2] + .4], STEEL, b)
            vol(ell(k[0] + .6, k[1] + .6, 3.7, 2.7), STEEL, b + .14)
            on(GOLD[3], (round(k[0]), round(k[1]) + 1), (round(k[0]) + 1, round(k[1])))
        elif style == 'crimsonCuisses':
            limb([h, k, a], ws, CLOTH, b, .08)
            limb([(h[0], h[1] + 3), (k[0], k[1] - 1.5)], [ws[0] - 1, ws[1] + .2], LEATHER, b + .08)
            y = round(h[1] + 6)
            crease(LEATHER[0], h[0] - 6, y, h[0] + 9, y - 1)
            on(GOLD[2], (round((h[0] + k[0]) / 2), y - 2), (round((h[0] + k[0]) / 2) + 1, y + 1))
        else:  # darkBreeches, scholarTunic
            limb([h, k, a], ws, CLOTH, b, .1)
            crease(CLOTH[0], k[0] - 3, k[1], k[0] + 1, k[1] - 1)


def boots(style, stance):
    far, near = _leg_joints(stance)
    for ((_, k, a), (ox, oy)), b in ((far, .32), (near, .5)):
        at(ox, oy)
        shaft = [(k[0] + (a[0] - k[0]) * .78 - ox, 2.4), (a[0] - ox + .2, 7)]
        foot = poly((0, 5), (6, 5), (8, 6), (11, 7.5), (11.5, 10), (0, 10))
        light = lambda x, y, b=b: b + x / 22 - (y - 5) / 14
        if style == 'cuffedMercenaryBoots':
            limb(shaft, [7.4, 6], LEATHER, b)
            crease(LEATHER[4], 0, 2, 7, 2)
            paint(foot, LEATHER, light)
            crease(LEATHER[0], 0, 9, 12, 9)
        elif style == 'ironSabaton':
            limb([(shaft[0][0], .6), shaft[1]], [7, 6], STEEL, b - .1)
            paint(poly((0, 5), (6, 5), (9, 6), (13, 8.6), (13, 10), (0, 10)), STEEL, lambda x, y: light(x, y) - .06)
            for x in (4, 7, 9):
                crease(STEEL[0], x, 6, x - 1, 9)
        elif style == 'strappedSandals':
            limb([(shaft[0][0], 3.6), shaft[1]], [5, 4.6], SKIN, b + .1)
            paint(poly((0.6, 5.4), (5, 5), (8, 6.8), (10.6, 8), (10.6, 9), (.6, 9)), SKIN, lambda x, y: light(x, y) + .1)
            crease(LEATHER[2], 0, 4, 6, 6); crease(LEATHER[1], 0, 6, 6, 4); crease(LEATHER[2], 5, 5, 8, 8)
            line(LEATHER[1], 0, 9, 10, 9)
        elif style == 'shadowBoots':
            limb([(shaft[0][0], .8), shaft[1]], [6.4, 5.4], CLOTH, b)
            paint(poly((.6, 5), (5.6, 5), (8, 6.4), (11.6, 8.6), (11.6, 10), (.6, 10)), CLOTH, light)
            for y in (1, 4):
                crease(LEATHER[2], 0, y + 1, 8, y)
            crease(CLOTH[0], 0, 9, 12, 9)
        elif style == 'crimsonGreaves':
            limb([(shaft[0][0], -.6), shaft[1]], [7.6, 6], ARMOR, b + .06)
            crease(GOLD[3], -1, 0, 8, 0)
            crease(ARMOR[4], 5, 1, 4, 5)
            paint(poly((0, 5), (6, 5), (9, 6.4), (12, 8.4), (12, 10), (0, 10)), LEATHER, light)
            crease(LEATHER[0], 5, 6, 5, 9)
        else:  # gildedBoots
            limb([(shaft[0][0], .2), shaft[1]], [7.4, 6], LEATHER, b)
            crease(GOLD[3], -1, 1, 9, 1); crease(GOLD[2], -1, 2, 9, 2)
            paint(foot, LEATHER, light)
            crease(GOLD[2], 0, 9, 12, 9); crease(GOLD[4], 8, 7, 10, 8); crease(GOLD[3], 9, 9, 11, 9)
        at()


# --- torso -----------------------------------------------------------------
CHEST = ((15, 24), (20, 22), (27, 22), (30.5, 24.5), (32, 28), (31, 32), (29, 36), (28.5, 39), (17.5, 39), (17, 34), (14.5, 29))
HEM = ((17, 38), (28.5, 38), (31, 42), (28, 43), (25, 42.5), (21, 44.5), (18, 43), (14.5, 44.5), (15.5, 41))


def hem(ramp, pts=HEM, b=.5):
    m = paint(poly(*pts), ramp, lambda x, y: b + (x - 15) / 34 - (y - 38) / 18 + .17 * sin(x * .95 - y * .25))
    crease(ramp[0], 21, 41, 21, 43); crease(ramp[0], 25, 40, 25, 41)
    return m


def torso(style):
    chest = poly(*CHEST)
    if style == 'mercenaryArmor':
        hem(CAPE)
        paint(chest, LEATHER, lambda x, y: .08 + (x - 15) / 27 - (y - 23) / 50, .6)
        paint(poly((24, 22.5), (29.5, 24), (31, 28), (29, 34), (27, 35), (27, 28)), LINEN,
              lambda x, y: .62 + (x - 27) / 14 - (y - 23) / 26, .5, False)
        line(LEATHER[0], 23, 23, 26, 29); line(LEATHER[0], 26, 29, 26, 35)
        line(LINEN[1], 28, 27, 29, 30); line(LINEN[0], 28, 33, 29, 32)
        px(SKIN[2], (27, 24), (28, 24), (28, 25)); px(SKIN[1], (27, 25))
    elif style == 'trainingTunic':
        hem(ARMOR, b=.45)
        paint(chest, ARMOR, lambda x, y: .3 + (x - 15) / 34 - (y - 23) / 46 + .09 * sin(x * .8 + y * .5), .6)
        paint(poly((24, 22), (30, 23.5), (28.6, 29.5)), SKIN, lambda x, y: .8 - (y - 22) / 13, .5, False)
        line(LINEN[3], 24, 22, 28, 30); line(LINEN[3], 30, 24, 29, 30); line(LINEN[1], 23, 22, 27, 30)
        line(ARMOR[0], 28, 31, 24, 36); line(ARMOR[1], 21, 31, 24, 35)
    elif style == 'bareChestWraps':
        hem(LEATHER, ((17, 38), (28.5, 38), (30, 42), (27, 44), (25, 41.5), (22, 45), (19, 42), (16, 44)), .5)
        paint(chest, SKIN, lambda x, y: .36 + (x - 15) / 30 - (y - 23) / 44, .5)
        # pectoral, ribs and abdomen
        crease(SKIN[0], 23, 29, 30, 30); crease(SKIN[4], 27, 26, 30, 27); crease(SKIN[4], 28, 25, 30, 26)
        crease(SKIN[0], 26, 31, 26, 34); crease(SKIN[1], 23, 23, 22, 28)
        on(SKIN[3], (28, 32), (28, 33), (24, 32), (24, 33)); crease(SKIN[1], 28, 34, 24, 34)
        crease(CAPE[3], 25, 24, 29, 28)                    # old scar
        paint(poly((17, 34.5), (29.5, 34.5), (28.5, 39), (17.4, 39)), LINEN, lambda x, y: .4 + (x - 17) / 28, .4)
        crease(LINEN[1], 17, 36, 28, 35); crease(LINEN[0], 17, 38, 28, 37)
    elif style == 'crimsonBrigandine':
        coat = hem(ARMOR, ((17, 38), (28.5, 38), (32, 46), (28, 48), (26, 43), (23, 48.5), (15, 48), (15.5, 41)), .42)
        rim(coat, LEATHER[2])
        paint(chest, ARMOR, lambda x, y: .16 + (x - 15) / 28 - (y - 23) / 56, .6)
        for r, y in enumerate((25, 28, 31, 34)):           # rivets on hidden plates
            crease(ARMOR[0], 15, y + 1, 31, y + 1)
            on(GOLD[3], *[(x + r % 2, y) for x in range(18, 31, 3)])
        line(LEATHER[1], 27, 23, 26, 38); line(LEATHER[3], 28, 24, 27, 38)
    elif style == 'arcaneRobes':
        robe = hem(ARMOR, ((17, 38), (28.5, 38), (31.5, 47), (26, 48.5), (20, 47.5), (14, 48.5), (15.5, 41)), .46)
        rim(robe, lambda x, y: GOLD[2 if x > 21 else 1])
        paint(chest, ARMOR, lambda x, y: .3 + (x - 15) / 30 - (y - 23) / 60 + .1 * sin(x * .9 - y * .3), .6)
        line(GOLD[2], 26, 23, 28, 30); line(GOLD[3], 28, 30, 28, 47); line(GOLD[1], 27, 31, 27, 46)
        px(GOLD[4], (27, 28), (28, 28), (27, 29)); px(EYE, (28, 29))       # amulet
        paint(poly((20, 19), (30, 20), (31, 24), (26, 25.5), (19, 24)), ARMOR, lambda x, y: .4 + (x - 20) / 20, .4)
        crease(GOLD[3], 20, 20, 30, 21)
    else:  # royalPlate: steel plates under a tabard in the primary colour
        paint(poly((16, 38), (22, 38), (21, 46), (14.4, 44)), STEEL, lambda x, y: .4 + (x - 18) / 20 - (y - 38) / 18)
        crease(STEEL[0], 14, 41, 22, 42)
        paint(poly((27, 38), (29.5, 38), (32.6, 43), (28, 45)), STEEL, lambda x, y: .6 - (y - 38) / 18)
        paint(chest, STEEL, lambda x, y: .16 + (x - 14) / 24 - (y - 23) / 34, .6)
        crease(STEEL[4], 30, 25, 31, 28); crease(STEEL[0], 15, 32, 22, 33)
        t = paint(poly((22, 23), (29, 23.4), (30, 30), (28.6, 38), (30, 48), (26, 46), (22, 49), (22, 38), (21, 30)), ARMOR,
                  lambda x, y: .5 + (x - 25) / 20 - (y - 34) / 60 + .08 * sin(x * 1.2))
        rim(t, GOLD[2])
        px(GOLD[3], (26, 26), (26, 27), (26, 28), (26, 29), (26, 30), (25, 27), (27, 27), (24, 27), (28, 27)); px(GOLD[4], (26, 27))  # crest


def waist(style):
    """Belts and sashes, drawn over the torso hem."""
    def belt(ramp, w=2.6, b=.75):
        m = limb_mask([(17, 37), (23, 39), (29, 37.6)], [w] * 3)
        paint(set(m), ramp, lambda x, y: b - m[(int(x), int(y))][1] * .3, .3)

    def buckle():
        paint(poly((24, 36.5), (28, 36.5), (28, 40.5), (24, 40.5)), GOLD, lambda x, y: .95 - (y - 37) / 5, .3)
        px(K, (25, 38), (26, 38))
    if style == 'trainingPants':
        belt(CAPE, 3.4, .6)
        limb([(27, 39), (29.5, 44), (28.5, 48)], [3, 3, 2.2], CAPE, .6)
        limb([(25.5, 39), (25.5, 45)], [2.6, 2], CAPE, .45)
    elif style == 'monkWraps':
        belt(LINEN, 2.8, .7)
        for i in range(17, 30, 2):
            on(LINEN[1], (i, 38), (i, 39))
        limb([(26, 39), (27, 46)], [2, 2], LINEN, .55)
        px(LEATHER[1], (27, 46), (26, 46))
    elif style == 'platedGreaves':
        belt(LEATHER); buckle()
    elif style == 'scholarTunic':
        belt(LEATHER, 2.8)
        px(GOLD[3], (27, 38), (27, 39), (26, 39)); px(GOLD[2], (26, 38))
        vol(poly((16, 40), (22, 41), (22, 48), (16, 47)), LEATHER, .6)      # spell book
        line(LINEN[4], 22, 42, 22, 47); on(GOLD[3], (18, 44), (19, 44), (20, 44), (19, 43), (19, 45))
    elif style == 'crimsonCuisses':
        belt(LEATHER, 3.2, .7); buckle()
        on(GOLD[3], (18, 38), (21, 39))
    else:
        belt(LEATHER); buckle()
        paint(poly((16, 39), (20.5, 40), (20.5, 43.5), (16, 43)), LEATHER, lambda x, y: .9 - (y - 39) / 7)
        line(LEATHER[0], 16, 41, 19, 41); px(GOLD[3], (18, 42))


def skirt(stance):
    """Long robe skirt of the scholar tunic (covers the legs)."""
    pts = ((16.5, 38), (29, 38), (32.5, 46), (35, 55), (30, 57), (28, 50), (25, 58), (17, 58), (11, 56), (13.5, 46)) \
        if stance == 'rest' else \
        ((16.5, 38), (29, 38), (38, 46), (41, 54), (35, 56), (29, 49), (24, 56), (15, 57), (6, 55), (11, 46))
    m = paint(poly(*pts), ARMOR, lambda x, y: .46 + (x - 20) / 34 - (y - 38) / 70 + .15 * sin((x - 20) / (1.1 + (y - 38) * .05)), .6)
    rim(m, lambda x, y: GOLD[2 if x > 22 else 1])
    crease(ARMOR[0], 18, 44, 15, 54); crease(ARMOR[0], 23, 44, 22, 55)


# --- arms ------------------------------------------------------------------
NEAR = {   # shoulder, elbow, wrist, hand centre
    'rest': ((18, 27), (16.2, 34.5), (19.6, 40.4), (21.8, 43.4)),
    'flex': ((19, 27), (27.5, 34.5), (35.5, 30), (38, 25.6)),
    'twoHand': ((19, 27), (24, 35), (33, 35), (36.4, 34)),
    'staff': ((19, 27), (26, 34.6), (37, 32.4), (41, 31.4)),
    'daggers': ((19, 27), (22, 36), (31, 38.6), (34.8, 38.8)),
    'bow': ((19, 27), (23, 34), (31, 30.6), (34.4, 28.4)),
    'martial': ((18, 27), (14.6, 34.6), (22, 37.4), (25.6, 37)),
    'shield': ((19, 27), (25, 35), (35, 34), (38, 33)),
}
FAR = {
    'flex': ((29, 27), (33, 33), (32, 38), (32, 41)),
    'twoHand': ((28, 27), (34, 32), (37.6, 30.4), (39.4, 28.6)),
    'daggers': ((28, 27), (35, 31.6), (40.6, 28), (43.4, 25.6)),
    'bow': ((28, 27), (35, 28.6), (42, 28.4), (46, 28.2)),
    'martial': ((28, 27), (36, 28.6), (44, 27.2), (47.6, 26.6)),
}


def hand(cx, cy, ramp, b):
    vol(ell(cx, cy, 2.9, 2.7), ramp, b + .12)
    on(ramp[0], (round(cx) + 1, round(cy)), (round(cx), round(cy) + 1)) if b > .4 else None


def arm(style, pose, near):
    s, el, w, h = (NEAR if near else FAR)[pose]
    b = .56 if near else .3
    k = 1 if near else .86
    mid = ((el[0] + w[0]) / 2, (el[1] + w[1]) / 2)
    W = lambda *a: [v * k for v in a]
    if style == 'mercenaryArmor':
        limb([s, el, w], W(8.6, 7, 6), LINEN, b, .11)
        hand(*h, SKIN, b)
        limb([mid, w], W(6, 5), LEATHER, b)
    elif style in ('trainingTunic', 'bareChestWraps'):
        big = .9 if style == 'bareChestWraps' else 0
        limb([s, ((s[0] + el[0]) / 2, (s[1] + el[1]) / 2), el, w], W(8 + big, 7.4 + big, 6 + big, 4.8), SKIN, b + .04)
        hand(*h, SKIN, b)
        limb([mid, w], W(5.8, 5), LINEN, b + .08)
        on(LINEN[1], (round(mid[0]), round(mid[1])), (round(mid[0]) + 1, round(mid[1]) + 1), (round(w[0]), round(w[1]) + 1))
        if style == 'trainingTunic':
            vol(ell(s[0] + .3, s[1] - 1, 4.8 * k, 3.6 * k), ARMOR, b)
        elif near:
            limb([(s[0] - 3.6, s[1] + 3.4), (s[0] + 3, s[1] + 4)], [2.2, 2.2], LEATHER, .6)
    elif style == 'crimsonBrigandine':
        limb([s, el, w], W(8.4, 6.8, 5.6), ARMOR, b - .08, .08)
        hand(*h, LEATHER, b)
        limb([mid, w], W(6.2, 5.4), LEATHER, b)
        on(GOLD[3], (round(mid[0]), round(mid[1])), (round(w[0]), round(w[1])))
    elif style == 'arcaneRobes':
        hand(*h, SKIN, b)
        limb([s, el, w], W(8.4, 8.2, 9.4), ARMOR, b, .1)
        # gold cuff at the sleeve mouth
        dx, dy = w[0] - el[0], w[1] - el[1]
        d = math.hypot(dx, dy)
        ex, ey = w[0] + dx / d * 3, w[1] + dy / d * 3
        limb([(ex - dy / d * 3.4 * k, ey + dx / d * 3.4 * k), (ex + dy / d * 3.4 * k, ey - dx / d * 3.4 * k)], [1.9, 1.9], GOLD, b, outline=False)
        vol(ell(h[0] + dx / d * .8, h[1] + dy / d * .8, 2.5, 2.4), SKIN, b + .12)
    else:  # royalPlate
        limb([s, el, w], W(7.6, 6, 5), CLOTH, b)
        limb([((s[0] * 2 + el[0]) / 3, (s[1] * 2 + el[1]) / 3), el], W(7.6, 6.6), STEEL, b)
        hand(*h, STEEL, b)
        limb([mid, w], W(6.4, 5.8), STEEL, b)
        vol(ell(el[0], el[1], 3.4 * k, 3.2 * k), STEEL, b + .06)
        on(GOLD[3], (round(el[0]), round(el[1])))
    if near:
        pauldron(style)


def pauldron(style):
    if style == 'mercenaryArmor':
        m = ell(17.5, 26, 5.4, 4)
        paint(m, ARMOR, lambda x, y: .6 + (x - 17.5) / 15 - (y - 26) / 8)
        rim(m, lambda x, y: GOLD[2 if x > 15 else 1])
        px(ARMOR[4], (19, 23), (20, 24)); px(ARMOR[1], (16, 26), (17, 27))
    elif style == 'royalPlate':
        paint(ell(17.6, 29.6, 5, 3.4), STEEL, lambda x, y: .42 + (x - 17.5) / 16 - (y - 29) / 9)
        m = ell(17.6, 25.6, 6.4, 4.8)
        paint(m, STEEL, lambda x, y: .6 + (x - 17.5) / 17 - (y - 25.6) / 10)
        rim(m, lambda x, y: GOLD[3 if x > 18 else 2])
        px(STEEL[4], (20, 22), (21, 23)); px(GOLD[3], (17, 25), (18, 24), (18, 26), (19, 25)); px(GOLD[4], (18, 25))
    elif style == 'crimsonBrigandine':
        m = ell(17.6, 26, 5, 3.8)
        vol(m, LEATHER, .6)
        rim(m, LEATHER[1])
        px(GOLD[3], (16, 26), (19, 25))


# --- weapons ---------------------------------------------------------------
def greatsword(p, d, length, holy=False, w=6):
    """Blade, guard, grip and pommel; p is the pommel."""
    P, _, along = oriented(*p, *d)
    blade(p, d, length, w, STEEL, start=9)
    paint(poly(P(1, -1.4), P(9, -1.4), P(9, 1.4), P(1, 1.4)), LEATHER, lambda x, y: .35 if int(along(x, y)) % 2 else .75, 0)
    g = 6 if not holy else 5.4
    c = P(9, 0)
    paint(poly(P(8, -g), P(10.2, -g), P(10.2, g), P(8, g)), GOLD, lambda x, y: .7 - (y - c[1]) / 12, .3)
    if holy:
        q = P(9.2, 0)
        px(EYE, (int(q[0]), int(q[1])))
        vol(ell(q[0], q[1], 2, 2), GOLD, .7); px(WHITE, (int(q[0]), int(q[1])))
    c = P(0, 0)
    vol(ell(c[0], c[1], 1.8, 1.8), GOLD, .7)


def dagger(p, d):
    P, _, _ = oriented(*p, *d)
    blade(p, d, 14, 3, STEEL, start=3)
    limb([P(-2.4, 0), P(2, 0)], [2, 2], LEATHER, .5)
    limb([P(3, -2.4), P(3, 2.4)], [1.8, 1.8], GOLD, .6)


def staff(p, q):
    """Crooked wooden staff from foot p to head q holding a crystal."""
    dx, dy = q[0] - p[0], q[1] - p[1]
    lerp = lambda t, o=0: (p[0] + dx * t + o, p[1] + dy * t)
    limb([lerp(0), lerp(.35, -.4), lerp(.7, .5), lerp(1)], [2.8, 2.8, 3, 3.2], LEATHER, .5)
    limb([q, (q[0] - 3.8, q[1] - 4.6), (q[0] - 2.8, q[1] - 9.5)], [3, 2.7, 1.8], LEATHER, .42)
    limb([q, (q[0] + 4, q[1] - 4), (q[0] + 3, q[1] - 10)], [3, 2.7, 1.8], LEATHER, .62)
    cx, cy = q[0] + .3, q[1] - 6.6
    paint(poly((cx, cy - 5), (cx + 2.4, cy), (cx, cy + 4.6), (cx - 2.4, cy)), [('eye', 0), ('eye', 0), ('glow', 0)],
          lambda x, y: .5 + (x - cx) / 5 - (y - cy) / 12, .3)
    px(WHITE, (int(cx), int(cy) - 2), (int(cx), int(cy) - 1))


def weapon(kind, front):
    """Weapon in hand. `front` pieces are drawn over the near arm."""
    if front:
        if kind == 'shield':
            m = poly((33.5, 24), (41, 22), (47.5, 24.5), (47.6, 36), (45, 43), (40.5, 47.5), (35.6, 42.5), (33.2, 35))
            vol(m, STEEL, .5, .36)
            inner = poly((35.6, 26.4), (41, 24.8), (45.4, 26.6), (45.4, 36), (43.4, 41), (40.5, 44.2), (37.4, 41), (35.4, 35))
            paint(inner, CAPE, lambda x, y: .6 + (x - 40) / 18 - (y - 34) / 30, .5, False)
            line(GOLD[3], 40, 27, 40, 42); line(GOLD[3], 37, 32, 44, 32); px(GOLD[4], (40, 32), (41, 32), (40, 31), (41, 31))
            line(GOLD[2], 41, 27, 41, 42)
            for q in ((34, 26), (46, 27), (45, 40), (36, 41)):
                on(STEEL[4], q)
        return
    if kind == 'greatsword':
        greatsword((33.6, 38.6), (.62, -.86), 37, w=7)
    elif kind == 'holyBlade':
        greatsword((34.4, 38), (.42, -.9), 36, holy=True)
        for q in ((50, 6), (44, 14), (54, 12), (52, 20)):
            px(GLOW, q)
    elif kind == 'staff':
        staff((40, 60), (43, 18))
    elif kind == 'daggers':
        dagger((34.8, 38.8), (1, .28)); dagger((43.4, 25.6), (.55, -.84))
    elif kind == 'bow':
        bow = [(43.6, 8.5), (47.4, 13), (49, 20), (48.2, 28), (49, 36), (47.4, 43), (43.6, 47.5)]
        line(LINEN[4], 43, 9, 34, 28); line(LINEN[4], 34, 28, 43, 47)
        limb(bow, [1.8, 2.6, 3, 3.4, 3, 2.6, 1.8], LEATHER, .55)
        limb([(48.2, 26), (48.2, 31)], [3.4, 3.4], CAPE, .6)
        line(K, 36, 27, 52, 27); line(K, 36, 29, 52, 29); line(LEATHER[3], 35, 28, 52, 28)
        paint(poly((51, 26), (55.6, 28.5), (51, 31)), STEEL, lambda x, y: .85 - (y - 26) / 8, 0)
    elif kind == 'martial':
        for q in ((52, 21), (54, 25), (55, 29), (53, 33), (50, 18)):
            px(GLOW, q)
        for a in range(-60, 61, 12):
            r = math.radians(a)
            px(GLOW if a % 24 == 0 else WHITE, (round(46 + 7.5 * math.cos(r)), round(26.6 + 9 * sin(r))))


# --- back slot -------------------------------------------------------------
REST = ((15, 23), (24, 23), (22, 40), (20, 49), (17, 53), (14, 51), (11, 55), (8, 52), (4, 54), (3.5, 50), (5, 44), (8, 37), (9.5, 30), (12, 25))
FLOW = ((15, 23), (24, 23), (22, 38), (17, 45), (13, 46), (10, 50), (6.5, 47), (2, 49), (2.5, 45), (-1, 43), (2, 38), (6, 33), (9.5, 28), (12, 25))


def cape_shape(pts, stance, ramp=CAPE, b=.56):
    slope = 9 if stance == 'rest' else 14

    def light(x, y):
        t = (y - 23) / 30
        u = (x - (13.5 - slope * t + 1.5 * sin(t * 5))) / (7 + 6 * t)
        return b - .4 * u + .24 * sin(u * 8 + t * 3) - .12 * t
    return paint(poly(*pts), ramp, light, .6)


def cape(style, stance):
    """Cloth part of the back slot."""
    if style == 'none':
        return
    base = REST if stance == 'rest' else FLOW
    if style == 'tatteredCloak':
        pts = ((13, 23), (24, 23), (23, 42), (21, 52), (18, 57), (15.5, 53), (13, 58), (10, 53), (7, 57.5), (5, 52), (2, 54), (3, 46), (6, 38), (8, 30), (10, 25)) \
            if stance == 'rest' else base
        cape_shape(pts, stance, b=.5)
        crease(K, 12, 36, 9, 48); crease(K, 17, 40, 15, 51); px(K, (8, 44), (8, 45), (19, 47))
        crease(CAPE[0], 13, 40, 11, 50)
    elif style == 'twinDaggersCloak':
        pts = ((14, 23), (24, 23), (22, 36), (19, 43), (16, 40), (13, 45), (10, 41), (6, 43), (7.5, 36), (9.5, 29), (12, 25)) \
            if stance == 'rest' else ((14, 23), (24, 23), (21, 34), (15, 40), (12, 38), (8, 42), (6, 38), (1, 39), (4, 33), (9, 28), (12, 25))
        cape_shape(pts, stance)
        crease(CAPE[0], 13, 32, 11, 40)
    elif style == 'paladinWingedMantle':
        pts = ((13, 22), (24, 22), (23, 42), (21, 55), (14, 57), (7, 56), (3, 53), (5, 43), (8, 33), (10, 25)) if stance == 'rest' else base
        m = cape_shape(pts, stance)
        rim(m, lambda x, y: GOLD[3 if x % 3 else 2], w=2)
        crease(CAPE[0], 13, 34, 10, 50); crease(CAPE[0], 18, 40, 17, 52)
    else:
        m = cape_shape(base, stance)
        crease(K, 13, 37, 10, 47); crease(K, 10, 47, 10, 51); crease(K, 17, 41, 15, 49)
        if style == 'runicStaffCape':
            rim(m, lambda x, y: GOLD[2 if x % 2 else 3])
            for q in ((8, 42), (8, 43), (9, 41), (12, 44), (12, 45), (13, 46), (9, 47)):
                on(GOLD[4], q)


def back_gear(style):
    """Weapon strapped to the back (behind the cape), only when not drawn."""
    if style == 'dragonslayerCape':
        greatsword((6.6, 11.5), (.454, .891), 34)
    elif style == 'runicStaffCape':
        staff((22, 52), (7.4, 17))
    elif style == 'twinDaggersCloak':
        for p in ((8, 18.4), (13.4, 14.6)):
            P, _, _ = oriented(*p, .5, .86)
            limb([P(0, 0), P(6, 0)], [2.4, 2.4], LEATHER, .55)
            limb([P(7, -2.8), P(7, 2.8)], [2, 2], GOLD, .6)
            vol(ell(*P(0, 0), 1.6, 1.6), STEEL, .7)
            limb([P(8.6, 0), P(18, 0)], [3, 3], LEATHER, .3)
    elif style == 'paladinWingedMantle':
        greatsword((6.8, 11), (.44, .9), 34, holy=True)


def strap(style):
    """Baldric crossing the chest."""
    if style in ('dragonslayerCape', 'runicStaffCape', 'paladinWingedMantle', 'twinDaggersCloak'):
        m = limb_mask([(20, 23), (28, 34)], [2.2, 2.2])
        paint(set(m), LEATHER, lambda x, y: .55, 0, clip=poly(*CHEST))
        px(GOLD[3], (25, 30))


def collar(style):
    """Scarf or mantle collar over the shoulders."""
    if style == 'none':
        paint(poly((20, 20), (27, 20), (28, 23.5), (24, 24.6), (20, 23.5)), SKIN, lambda x, y: .3 + (x - 20) / 24, .4)
        return
    if style == 'paladinWingedMantle':
        m = poly((10.5, 15), (15, 18.5), (21, 21), (29, 21), (30, 24), (24, 26), (15, 24.5), (12, 21.5))
        vol(m, CAPE, .5); rim(m, GOLD[3], 'top')
        vol(ell(20.5, 24, 2.2, 2), GOLD, .7)
        px(EYE, (20, 23))
        return
    paint(poly((14.5, 21), (20, 20), (29, 20.5), (30, 23), (25, 25.5), (18, 24.5), (14.5, 23.5)), CAPE,
          lambda x, y: .5 + (x - 15) / 30 - (y - 20) / 11 + .1 * sin(x))
    if style == 'tatteredCloak':
        limb([(19, 24), (15, 28), (14, 33)], [4.6, 5.6, 3], CAPE, .5, .1)
        px(GOLD[3], (20, 24), (21, 24)); px(GOLD[2], (20, 25), (21, 25))


# --- head (authored one pixel up/left, hence at(1, 1)) ---------------------
def head():
    at(1, 1)
    paint(poly((21, 18), (27, 19), (27, 23), (20, 23)), SKIN, lambda x, y: .2, 0)      # neck
    paint(poly((21, 8), (31, 8), (31.4, 12.5), (33, 15.6), (31.4, 16.4), (31, 19), (29, 21), (24, 21), (21, 18)), SKIN,
          lambda x, y: .52 + (x - 21) / 18 - (y - 9) / 60, 0)
    for x in (21, 22, 23, 24):
        for y in range(9, 21):
            if get_on(x, y) and (x < 23 or (x + y) % 2 == 0):
                px(SKIN[1], (x, y))
    px(SKIN[1], (31, 16), (30, 16)); line(SKIN[1], 25, 20, 29, 20)
    px(SKIN[0], (29, 18), (30, 18))                                       # mouth
    px(SKIN[3], (23, 13), (23, 14)); px(SKIN[0], (22, 13), (22, 14), (23, 15))  # ear
    px(HAIR[1], (26, 11), (27, 11), (28, 11), (29, 11), (30, 11))         # brow
    at()


def get_on(x, y):
    return e.get(x, y) not in (None, K)


def eyes(style):
    at(1, 1)
    if style == 'serene':
        line(SKIN[1], 26, 13, 30, 13); line(K, 27, 15, 29, 15); px(K, (26, 14)); px(SKIN[1], (28, 16))
    elif style == 'focused':
        line(HAIR[0], 26, 12, 30, 13); line(K, 27, 14, 29, 14); px(EYE, (28, 14)); px(WHITE, (27, 14)); line(SKIN[1], 27, 15, 29, 15)
    elif style == 'glowing':
        line(SKIN[1], 26, 13, 30, 13); px(EYE, (27, 14), (28, 14), (29, 14), (27, 15), (28, 15), (29, 15)); px(WHITE, (28, 14))
        px(EYE, (25, 15), (24, 14)); line(SKIN[1], 26, 16, 29, 16)
    else:
        line(SKIN[1], 26, 13, 29, 13)
        px(K, (28, 14)); px(EYE, (28, 15)); px(WHITE, (27, 14), (27, 15)); px(SKIN[1], (27, 16), (28, 16)); px(K, (29, 14), (29, 15))
        if style == 'determined':
            line(HAIR[0], 25, 11, 27, 12); line(HAIR[0], 27, 12, 30, 13)
        else:  # scarredOneEye: a pale scar crosses the brow and cheek
            line(HAIR[0], 25, 12, 30, 12)
            px(SKIN[4], (26, 9), (26, 10), (26, 11), (26, 12), (25, 16), (25, 17), (25, 18)); px(SKIN[0], (25, 10), (25, 13), (26, 13), (26, 14), (26, 15), (26, 16), (24, 17), (24, 18))
    at()


def beard(style):
    at(1, 1)
    light = lambda x, y: .55 + (x - 24) / 18 - (y - 17) / 12
    if style == 'stubble':
        for x in range(23, 32):
            for y in range(16, 22):
                if (x + y) % 2 == 0 and (y > 18 or x < 27) and y < 21:
                    px(BEARD[2], (x, y))
    elif style == 'shortBeard':
        m = poly((23.5, 15), (25, 15), (26.5, 18), (29, 17), (32, 17), (32, 20), (30.5, 24), (27.5, 24), (24, 21))
        _beard_edge(paint(m, BEARD, light, .5, False))
        line(BEARD[0], 28, 19, 30, 19); px(BEARD[4], (29, 18), (30, 18), (31, 18)); line(BEARD[0], 27, 21, 28, 23)
    elif style == 'warlordBeard':
        m = poly((23, 14), (25, 15), (26.5, 18), (29, 17), (32.4, 17), (33, 21), (32, 27), (30, 32), (28.6, 28), (27, 30), (25, 25), (23.4, 21))
        _beard_edge(paint(m, BEARD, lambda x, y: light(x, y) + .02 * (y - 17) + .12 * sin(x * 1.6), .5, False), True)
        line(BEARD[0], 28, 19, 30, 19); line(BEARD[0], 27, 21, 28, 27); line(BEARD[1], 30, 21, 30, 28); px(BEARD[4], (29, 18), (30, 18), (31, 18), (32, 18))
        line(GOLD[3], 29, 28, 31, 28)
    elif style == 'goatee':
        m = poly((27, 19), (31.6, 19), (31.4, 22), (30.4, 26), (28.6, 23), (27, 21.4))
        _beard_edge(paint(m, BEARD, light, .5, False), True)
        line(BEARD[2], 28, 17, 32, 17); px(BEARD[1], (28, 18)); line(SKIN[0], 29, 18, 31, 18)
    at()


def _beard_edge(m, full=False):
    for x, y in m:
        for d in ((1, 0), (0, 1), (-1, 0)):
            q = (x + d[0], y + d[1])
            if q not in m and (q[1] > 20 or q[0] > 30) and (full or q[0] > x or q[1] > y):
                px(K, q)


def hair(style):
    at(1, 1)
    L = lambda pts, a, b, base, ramp=HAIR: lock(pts, a, b, ramp, base)
    if style in ('spikyBerserk', 'spikyWhiteStreak'):
        L([(20, 9), (24, 12), (23, 18), (21, 21), (19.5, 25), (17, 22.5), (13.5, 25), (14.5, 21), (11.5, 21.5), (14.5, 15)], (14, 25), (20, 10), .38)
        L([(21, 5), (23, 11), (20, 17), (16.5, 18.5), (14.5, 20.5), (8.5, 20), (12.5, 17), (13.5, 11)], (9, 20), (20, 6), .52)
        L([(23, 4), (22, 10), (18, 13), (14, 15.5), (7.5, 14), (12, 12), (9, 8.5), (14, 8), (18, 3.5)], (8, 13), (22, 4), .6)
        L([(26, 5), (21, 10), (16, 8.5), (13, 4), (17.5, 4.5), (18.5, 0.8), (24, 2.5)], (14, 3), (25, 6), .68)
        white = style == 'spikyWhiteStreak'
        L([(23, 3), (27.5, 0.6), (28, 3), (33, 4), (32, 6), (35, 9.5), (32.5, 9.5), (32.5, 12.5), (30, 10), (28.5, 12), (27, 10), (25.5, 12), (24.5, 17), (22.5, 18.5), (21, 12), (20.5, 7)], (23, 18), (28, 4), .8)
        line(HAIR[1], 25, 4, 23, 8); line(HAIR[1], 23, 8, 23, 14); line(HAIR[1], 28, 4, 26, 8); line(HAIR[2], 31, 5, 29, 9)
        line(HAIR[4], 26, 3, 24, 6); line(HAIR[4], 30, 4, 28, 7)
        line(HAIR[1], 20, 5, 17, 7); line(HAIR[1], 19, 11, 13, 13); line(HAIR[3], 17, 9, 13, 10); line(HAIR[1], 19, 15, 14, 19)
        line(HAIR[2], 18, 14, 15, 16); line(HAIR[0], 19, 18, 18, 22)
        if white:
            streak = [(26, 1.6), (29, 2.6), (32.6, 4), (31.6, 6), (34.6, 9.4), (32.4, 9.4), (32.4, 12.4), (29.6, 9), (27, 6)]
            paint(poly(*streak), LINEN[2:] + [WHITE], lambda x, y: .95 - (y - 2) / 14, .4, False)
            line(LINEN[2], 29, 4, 31, 9)
    elif style == 'shortCrop':
        m = poly((21, 18.5), (18.4, 17), (17, 12), (18, 7), (22, 3.6), (27, 3), (31, 4.6), (33, 7.6), (32.4, 10.6), (30, 9.4), (26, 10), (25, 12), (24, 12.6), (24, 15), (22.6, 15))
        paint(m, HAIR, lambda x, y: .5 + (x - 24) / 26 - (y - 9) / 18 + .1 * sin(x * 1.5 + y), .6)
        for x in range(20, 32, 3):
            crease(HAIR[1], x, 5 + abs(x - 26) // 3, x - 1, 8 + abs(x - 26) // 3)
        px(HAIR[2], (18, 6), (32, 5)); crease(HAIR[4], 27, 4, 30, 5)
        for q in ((19, 16), (20, 15), (20, 17), (21, 14)):
            on(HAIR[0], q)
    elif style == 'longFlowing':
        L([(20, 9), (24.6, 12), (24.6, 19), (23.4, 24), (21, 29), (18, 27), (15, 31.5), (13, 27), (10, 28.5), (12, 22), (13.5, 14)], (13, 32), (20, 10), .5)
        L([(24, 3), (23, 10), (20, 17), (16.6, 24), (12, 27), (9.6, 24), (12, 18), (13, 10), (18, 4)], (10, 25), (22, 4), .66)
        L([(23, 2.5), (29, 3), (32, 6), (33, 10), (32, 12), (30, 9.5), (28, 9), (26.8, 12), (25.8, 18), (24, 23), (22.4, 18), (21, 12), (20, 7)], (24, 24), (27, 3), .82)
        line(HAIR[1], 24, 5, 23, 11); line(HAIR[1], 23, 11, 23, 18); line(HAIR[1], 28, 4, 25, 9); line(HAIR[4], 26, 3, 24, 7); line(HAIR[2], 30, 5, 31, 8)
        line(HAIR[1], 18, 7, 14, 19); line(HAIR[3], 17, 6, 14, 13); line(HAIR[1], 17, 21, 14, 25); line(HAIR[0], 20, 20, 18, 26)
    elif style == 'topknot':
        L([(16, 5), (18.6, 9), (15.6, 14), (15, 20), (11.4, 25), (11.4, 19), (9.4, 20), (10.6, 12), (12.6, 7)], (12, 24), (16, 6), .66)   # tail
        line(HAIR[1], 14, 8, 12, 16); line(HAIR[4], 15, 7, 13, 11)
        vol(ell(16.4, 5.6, 3.3, 3), HAIR, .62)
        m = poly((21, 18.5), (18.6, 16), (17, 11), (18.4, 6), (22, 3.4), (27, 3.4), (31, 5.4), (32.4, 8.4), (29, 8.6), (26, 9.6), (24.6, 12), (24, 15), (22.4, 15.4))
        paint(m, HAIR, lambda x, y: .56 + (x - 24) / 28 - (y - 8) / 18, .6)
        for q in ((29, 6, 20, 5), (30, 8, 20, 7), (25, 10, 19, 9), (23, 14, 19, 11)):
            crease(HAIR[1], *q)
        line(K, 18, 3, 20, 7); line(CAPE[3], 19, 3, 21, 6)
    elif style == 'hooded':
        # Deep cowl: shadowed opening, face still readable below the brow.
        paint(poly((22, 9), (31, 8), (31, 11), (25.4, 12), (25, 20), (22, 20)), [K, ('skin', 0)], lambda x, y: .1 + (x - 22) / 12, .8, False)
        back = poly((29, 5), (32.6, 9), (31, 9.6), (26, 9), (24, 13), (24, 19), (26.4, 23.4), (22, 25), (16, 24), (12.6, 20), (8.4, 20.4), (6.6, 17.6), (11, 14), (13, 8), (18, 3.4), (24, 2.4))
        paint(back, CAPE, lambda x, y: .5 + (x - 18) / 30 - (y - 12) / 26 + .13 * sin(x * .5 - y * .55), .6)
        edge = [(32, 9), (29, 7), (25, 8), (23, 12), (23, 18), (25, 23)]
        for a, b in zip(edge, edge[1:]):
            line(CAPE[4], *a, *b)
        crease(CAPE[0], 20, 6, 15, 13); crease(CAPE[0], 19, 14, 14, 18); crease(CAPE[1], 20, 18, 16, 22); crease(CAPE[3], 23, 4, 18, 6)
    elif style == 'ironHelm':
        plume = poly((26, 2.4), (20, 0.8), (13, 2.6), (8.6, 8), (7, 15), (10, 20), (12, 14), (15, 9.6), (20, 6.4))
        paint(plume, CAPE, lambda x, y: .72 - (y - 2) / 24 + .14 * sin(x * .8 + y * .5))
        m = poly((18, 7), (23, 3.6), (28, 3.6), (32, 6.6), (33.4, 12), (33.4, 13), (25, 13), (25, 16), (33.4, 16), (33, 20), (30, 24), (24, 23.6), (18.6, 20), (16.8, 13))
        paint(m, STEEL, lambda x, y: .46 + (x - 24) / 24 - (y - 12) / 22, .6)
        # dark visor slit; the pixels left unpainted let the eye layer show
        line(K, 25, 12, 33, 12); line(K, 25, 16, 33, 16); line(K, 24, 13, 24, 15); px(K, (25, 13), (25, 14), (25, 15), (33, 13), (33, 14), (33, 15), (26, 13), (30, 13), (31, 13), (32, 13), (31, 14), (32, 14), (31, 15), (32, 15), (30, 14), (30, 15), (26, 14), (26, 15), (27, 13), (28, 13), (29, 13), (27, 15), (28, 15), (29, 15))
        px(EYE, (28, 14), (29, 14)); px(WHITE, (27, 14))
        line(GOLD[3], 22, 4, 28, 4); line(GOLD[2], 28, 4, 32, 7); line(GOLD[2], 28, 17, 28, 23); line(GOLD[3], 29, 17, 29, 23)
        for q in ((31, 18), (31, 20), (32, 18)):
            px(K, q)
        crease(STEEL[0], 19, 17, 24, 21); on(STEEL[4], (30, 7), (31, 8), (31, 9)); on(GOLD[3], (20, 13))
    else:  # bald
        m = poly((21, 18), (18.4, 16), (17.4, 11), (19, 6.6), (23, 4.2), (28, 4.4), (31.4, 7.4), (31.6, 11), (24, 12), (24, 13), (22, 13), (22, 16))
        paint(m, SKIN, lambda x, y: .5 + (x - 24) / 24 - (y - 9) / 16, .5)
        for q in _seam():
            px(SKIN[2 if q[0] < 27 else 3], q)
        on(SKIN[4], (28, 6), (29, 6), (29, 7)); crease(CAPE[3], 21, 7, 19, 12); crease(CAPE[3], 23, 7, 22, 10)   # war paint
        px(SKIN[3], (23, 13), (23, 14)); px(SKIN[0], (22, 14)); px(HAIR[1], (26, 12), (27, 12), (28, 12), (29, 12), (30, 12))
    at()


def _seam():
    """Hides the scalp outline where it meets the forehead."""
    return [(x, y) for x in range(24, 32) for y in (11, 12)]


def aura():
    for q in ((3, 30), (4, 20), (9, 10), (38, 10), (46, 22), (44, 40), (48, 50), (1, 44), (50, 34), (36, 4)):
        px(GLOW, q)
        px(WHITE, (q[0], q[1] - 1))


# --- catalog ---------------------------------------------------------------
TORSOS = ('mercenaryArmor', 'trainingTunic', 'bareChestWraps', 'crimsonBrigandine', 'arcaneRobes', 'royalPlate')
LEGS = ('darkBreeches', 'trainingPants', 'platedGreaves', 'monkWraps', 'scholarTunic', 'crimsonCuisses')
BOOTS = ('cuffedMercenaryBoots', 'ironSabaton', 'strappedSandals', 'shadowBoots', 'crimsonGreaves', 'gildedBoots')
BACKS = ('dragonslayerCape', 'tatteredCloak', 'runicStaffCape', 'twinDaggersCloak', 'paladinWingedMantle', 'none')
EYES = ('scarredOneEye', 'determined', 'focused', 'glowing', 'serene')
BEARDS = ('none', 'stubble', 'shortBeard', 'warlordBeard', 'goatee')
HAIRS = ('spikyBerserk', 'spikyWhiteStreak', 'shortCrop', 'longFlowing', 'topknot', 'hooded', 'ironHelm', 'bald')
WEAPONS = ('greatsword', 'staff', 'daggers', 'bow', 'martial', 'holyBlade', 'shield')


def catalog():
    out = {}

    def add(key, fn, *a):
        canvas = begin()
        fn(*a)
        out[key] = dict(canvas)
    for st in STANCES:
        for s in LEGS:
            add(f'legs.{s}.{st}', legs, s, st)
        for s in BOOTS:
            add(f'boots.{s}.{st}', boots, s, st)
        for s in BACKS:
            add(f'cape.{s}.{st}', cape, s, st)
        add(f'skirt.{st}', skirt, st)
    for s in LEGS:
        add(f'waist.{s}', waist, s)
    for s in TORSOS:
        add(f'torso.{s}', torso, s)
        for p in ARM_POSES:
            add(f'armNear.{s}.{p}', arm, s, p, True)
            if p in FAR:
                add(f'armFar.{s}.{p}', arm, s, p, False)
    for s in BACKS:
        add(f'gear.{s}', back_gear, s)
        add(f'strap.{s}', strap, s)
        add(f'collar.{s}', collar, s)
    add('head', head)
    for s in EYES:
        add(f'eyes.{s}', eyes, s)
    for s in BEARDS:
        add(f'beard.{s}', beard, s)
    for s in HAIRS:
        add(f'hair.{s}', hair, s)
    for s in WEAPONS:
        add(f'weapon.{s}', weapon, s, False)
        add(f'weaponFront.{s}', weapon, s, True)
    add('aura', aura)
    return {k: v for k, v in out.items() if v}


# Pose -> (stance, arm pose, weapon). Mirrored by HeroPaperDoll in the app.
POSES = {
    'idle': ('rest', 'rest', None), 'flex': ('rest', 'flex', None),
    'attackGreatsword': ('fight', 'twoHand', 'greatsword'), 'attackStaff': ('fight', 'staff', 'staff'),
    'attackDaggers': ('fight', 'daggers', 'daggers'), 'attackBow': ('fight', 'bow', 'bow'),
    'attackMartial': ('fight', 'martial', 'martial'), 'attackHolyBlade': ('fight', 'twoHand', 'holyBlade'),
    'guard': ('fight', 'shield', 'shield'),
}


def compose(layers, look, pose):
    """Reference compositor: must match HeroPaperDoll.compose in Dart."""
    st, arm_pose, w = POSES[pose]
    lean = FIGHT_LEAN if st == 'fight' else (0, 0)
    t, b = look['torso'], look['back']
    order = [(f'gear.{b}', lean)] if w is None else []
    order += [(f'cape.{b}.{st}', lean), (f'armFar.{t}.{arm_pose}', lean), (f"legs.{look['legs']}.{st}", (0, 0)), (f"boots.{look['boots']}.{st}", (0, 0))]
    order += [(f'skirt.{st}', (0, 0))] if look['legs'] == 'scholarTunic' else []
    order += [(k, lean) for k in (
        f'torso.{t}', f"waist.{look['legs']}", f'strap.{b}', f'weapon.{w}', f'armNear.{t}.{arm_pose}', f'weaponFront.{w}',
        f'collar.{b}', 'head', f"eyes.{look['eyes']}", f"beard.{look['beard']}", f"hair.{look['hair']}")]
    out = {}
    for k, (dx, dy) in order:
        for (x, y), c in layers.get(k, {}).items():
            if 0 <= x + dx < 64 and 0 <= y + dy < 64:
                out[(x + dx, y + dy)] = c
    return out
