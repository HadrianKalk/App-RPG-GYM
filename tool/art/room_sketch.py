"""PROTOTYPE of the hero's room with one trophy. Not used by the app yet.

Usage: python3 tool/art/room_sketch.py OUT_DIR   (needs Pillow)
"""
import math
import os
import sys

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'forge'))
import engine as e, doll, looks, backdrops as b
from backdrops import rect, fill, arch, glow, flame, IRON
from engine import ell, hexes, limb, line, oriented, paint, poly, px, vol

W, H, F = 190, 150, 116
WOOD = hexes('1a0f0b', '2f1b12', '4a2c1b', '6b4327', '8f6038')
STEEL = hexes('171a24', '323846', '596273', '8a96a5', 'd3dde0')
GOLD = hexes('3c220f', '6d451a', 'a8742c', 'dcae52', 'f6dc92')
RED = hexes('2c0a14', '4e111d', '7c1e28', 'a83a34')
LIGHTS = [(28, 104, 66)]

def plank(m, bb=.5):
    vol(m, WOOD, bb, .25, tex=lambda x, y: .1 * math.sin(y * 2.1 + x * .15), outline=True)

def mount(cx, cy, full):
    """Shield-shaped plaque; the empty ones only keep the outline of what is missing."""
    shape = poly((cx - 13, cy - 16), (cx + 13, cy - 16), (cx + 13, cy + 6), (cx, cy + 19), (cx - 13, cy + 6))
    inner = poly((cx - 10, cy - 13), (cx + 10, cy - 13), (cx + 10, cy + 5), (cx, cy + 15), (cx - 10, cy + 5))
    if full:
        plank(shape, .55); fill(inner, WOOD, lambda x, y: .3 + .1 * math.sin(y * 2))
    else:
        dim = hexes('120e14', '1c1519', '271c1e', '33251f')
        paint(shape, dim, lambda x, y: .62 + .1 * math.sin(y * 2.1)); fill(inner, dim, lambda x, y: .2)
        vol(rect(cx - 1, cy - 6, cx + 1, cy), IRON, .7, outline=False); px(IRON[4], (cx, cy), (cx + 1, cy - 1))

def brannoc_trophy(cx, cy):
    """Warhammer crossed behind his cracked half shield, with a strip of the banner."""
    paint(poly((cx - 12, cy - 4), (cx - 4, cy - 6), (cx - 3, cy + 17), (cx - 6, cy + 13), (cx - 9, cy + 18), (cx - 12, cy + 12)), RED, lambda x, y: .6 + .25 * math.sin(x * 1.2))
    limb([(cx - 11, cy + 14), (cx + 9, cy - 12)], [2.6, 2.6], WOOD, .7)
    P, _, _ = oriented(cx + 9, cy - 12, 20, -26)
    vol(poly(P(-4, -8), P(5, -8), P(5, 8), P(-4, 8)), STEEL, .6, .36); vol(poly(P(-5, -2), P(6, -2), P(6, 2), P(-5, 2)), GOLD, .6)
    m = poly((cx - 9, cy - 9), (cx + 1, cy - 11), (cx + 4, cy - 5), (cx + 1, cy - 1), (cx + 6, cy + 4), (cx + 2, cy + 8), (cx - 1, cy + 13), (cx - 7, cy + 7))
    vol(m, STEEL, .56, .34)
    for x, y in m:
        if (x - 1, y) not in m or (x, y - 1) not in m: px(GOLD[3 if y < cy else 2], (x, y))
    line((8, 7, 10), cx - 3, cy - 9, cx - 1, cy - 3); line((8, 7, 10), cx - 1, cy - 3, cx - 5, cy + 2)
    vol(ell(cx - 2, cy + 2, 2.6, 2.6), GOLD, .7)

def dumbbell(cx, cy, r=5):
    vol(rect(cx - 5, cy - 1, cx + 6, cy + 1), STEEL, .7)
    for s in (-1, 1):
        x = cx + s * 6
        vol(rect(x - 2, cy - r, x + 3, cy + r), IRON, .72, .4)

def room(phase, lift):
    b._phase[0] = phase
    c = e.begin(W, H)
    b.W, b.H, b.FLOOR = W, H, F
    cold = hexes('0d0c13', '171620', '23222e', '33313e', '474552'); warm = hexes('24140f', '43231a', '6b3b25', '9a5d36', 'cf9355')
    b.masonry(rect(0, 0, W, F), cold, warm, LIGHTS, .4, 16, 8, 7)
    # ceiling beam and posts
    plank(rect(0, 0, W, 8), .5)
    for x in (0, W - 7): plank(rect(x, 8, x + 7, F), .4)
    for x in (30, 95, 160): vol(rect(x, 8, x + 4, 11), IRON, .6)
    # trophy wall
    for i, cx in enumerate((26, 60, 95, 130, 164)): mount(cx, 32, i == 2)
    brannoc_trophy(97, 33)
    # brass name plate, only under the won one
    vol(rect(84, 54, 107, 59), GOLD, .55, .25); line(GOLD[0], 87, 56, 103, 56)
    # hearth
    vol(poly((8, F), (8, 74), (13, 68), (43, 68), (48, 74), (48, F)), hexes('15131a', '2a2730', '423d47', '5f5861', '857b7c'), .45, .3, tex=lambda x, y: -.22 if int(y) % 8 == 0 or int(x + (y // 8 % 2) * 5) % 11 == 0 else 0)
    fill(arch(15, 42, 80, F), hexes('0a0608', '2a0f0c', '57200f', '8f3a14'), lambda x, y: .15 + .75 * max(0, 1 - math.hypot(x - 28, y - F) / 26))
    limb([(18, F - 3), (38, F - 5)], [4, 4], WOOD, .4); limb([(20, F - 6), (37, F - 2)], [4, 4], WOOD, .5)
    for x, s in ((22, 1.1), (28, 1.8), (34, 1.2)): flame(x, F - 6, s)
    plank(rect(5, 65, 51, 69), .7)
    # Iria's spear: a memory of the story, leaning by the hearth
    limb([(55, F + 3), (62, 66)], [2, 2], WOOD, .75); vol(poly((62, 55), (65, 63), (62, 67), (59.5, 62)), STEEL, .75)
    vol(poly((59, 68), (64, 69), (63, 80), (60, 76), (58, 81)), RED, .6)
    # weapon rack with the greatsword
    for x in (143, 178): plank(rect(x, 72, x + 4, F + 2), .5)
    for y in (78, 104): plank(rect(141, y, 184, y + 4), .6)
    e.blade((161, 82), (0, 1), 31, 6, STEEL); vol(rect(153, 79, 170, 82), GOLD, .6); limb([(161, 78), (161, 69)], [2.6, 2.6], WOOD, .6); vol(ell(161, 67, 2.4, 2.4), GOLD, .8)
    # floor
    b.flags(hexes('100e14', '1b1920', '29262e', '3a363e', '504a50'), hexes('24140f', '43271c', '6b432b', '9a6a40', 'c8945c'), [(28, F + 4, 56)])
    rug = poly((62, F + 8), (138, F + 8), (150, F + 28), (50, F + 28))
    fill(rug, RED, lambda x, y: .5 + (.2 if int((x + y) // 4) % 2 else 0)); e.rim(rug, GOLD[2]); e.rim(rug, GOLD[2], 'top')
    # spare weights
    for x, y, r in ((171, F + 12, 6), (174, F + 25, 5)): dumbbell(x, y, r)
    vol(ell(148, F + 22, 6, 5.4), IRON, .7, .4); vol(poly((144, F + 18), (146, F + 11), (150, F + 11), (152, F + 18), (150, F + 18), (149, F + 13), (147, F + 13), (146, F + 18)), IRON, .8)
    # the hero, cape and sword put away
    p = dict(looks.PRESETS['blackSwordsman'], **NOBACK); pal = looks.palette(p)
    body = doll.compose(LAYERS, looks.look(p), 'flex' if lift else 'idle')
    ox, oy = 66, F + 19 - 62
    for (x, y) in ell(ox + 27, F + 19, 20, 4): 
        if (x + y) % 2: px((14, 8, 12), (x, y))
    for (x, y), t in body.items(): c[(x + ox, y + oy)] = pal[t] if t != 'K' else (8, 7, 10)
    hx, hy = ox + HAND[lift][0], oy + HAND[lift][1]
    for s in (-1, 1): vol(rect(hx + s * 5 - 1, hy - 4, hx + s * 5 + 2, hy + 4), IRON, .8, .4)
    skin = [v for v in (pal[('skin', k)] for k in range(5))]
    vol(rect(hx - 2, hy - 2, hx + 3, hy + 2), skin, .7, .3); line(skin[1], hx, hy - 1, hx, hy + 1)
    return c

LAYERS = doll.catalog()
NOBACK = {'backStyle': 'none'}
HAND = {0: (25, 43), 1: (38, 25)}
if __name__ == '__main__':
    out = sys.argv[1]
    K = lambda v: (8, 7, 10) if v == 'K' else v
    fr = [e.render(room(p, l), 5, K, wh=(W, H)) for p, l in ((0, 0), (1, 0), (2, 1), (0, 1))]
    fr[0].save(out + '/quarto-prototipo.gif', save_all=True, append_images=fr[1:], duration=[260, 260, 260, 260], loop=0)
