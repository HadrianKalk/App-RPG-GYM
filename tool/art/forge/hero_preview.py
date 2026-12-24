"""Dresses the new hero with the pieces of tool/art/imported/heroi (prototype).

    python3 tool/art/forge/hero_preview.py out.png <pose> <piece> [<piece> ...]

Pieces are drawn in the order given: legs, boots, hair. The rules here are the
ones the game's HeroPaperDoll will need once the art is approved:
  * head and legs have their own offset in each pose (HEAD, LEGS);
  * an arm or a weapon in front of the body stays in front of the piece;
  * a leg one pixel wider than the standing one gets the cloth beside it.
Needs Pillow and numpy.
"""
import os
import sys

import numpy as np
from PIL import Image

HERO = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../imported/heroi')
MARGIN = 8  # Same as import_hero.py.
PAD = 9     # Free pixels around the pose, for tall hair and capes.
HIDE = (255, 0, 255)
LEG_ROWS = 9
# Where the standing pose's pixels are in each pose: (x, y).
HEAD = {'idle': (0, 0), 'flex': (1, 0), 'greatsword': (-2, 0), 'staff': (1, 0), 'daggers': (9, 0),
        'bow': (1, 0), 'martial': (0, 0), 'holyBlade': (1, 8), 'shield': (1, 0)}
LEGS = {**HEAD, 'greatsword': (-4, 0), 'bow': (0, 0)}


def load(name):
    return np.array(Image.open(os.path.join(HERO, name + '.png')).convert('RGBA')).astype(int)


def is_skin(c):
    return c[0] > 150 and c[0] > c[2] + 25


def dress(pose, pieces, outfit='couraca'):
    idle, body = load(f'{outfit}_idle'), load(f'{outfit}_{pose}')
    h, w = body.shape[:2]
    out = np.zeros((h + PAD, w + 2 * PAD, 4), int)
    out[PAD:, PAD:PAD + w] = body
    cloth = np.zeros(out.shape[:2], bool)
    low = idle.shape[0] - LEG_ROWS
    lx, ly = LEGS[pose]
    for name in pieces:
        leg = name.startswith(('legs', 'boots'))
        ox, oy = LEGS[pose] if leg else HEAD[pose]
        piece = load(name)
        for y, x in zip(*np.where(piece[..., 3] > 0)):
            iy, ix = y - MARGIN, x - MARGIN
            by, bx = iy + oy, ix + ox
            if not (0 <= by + PAD < h + PAD and 0 <= bx + PAD < w + 2 * PAD):
                continue
            if 0 <= by < h and 0 <= bx < w and body[by, bx, 3]:
                own = body[by, bx]
                inside = 0 <= iy < idle.shape[0] and 0 <= ix < idle.shape[1] and idle[iy, ix, 3]
                same = inside and abs(own[:3] - idle[iy, ix, :3]).sum() < 130
                shorts = own[0] > own[2] + 30 and not (pose == 'greatsword' and iy < low + 3)
                bare = leg and iy >= low and (is_skin(own) or shorts)
                face = pose == 'flex' and iy < 17 and ix < 20  # Closed eyes, same head.
                if not (same or bare or face):
                    continue  # An arm or a weapon is in front.
            hidden = tuple(piece[y, x, :3]) == HIDE
            out[by + PAD, bx + PAD] = 0 if hidden else piece[y, x]
            cloth[by + PAD, bx + PAD] |= leg and not hidden
    if any(p.startswith('boots') for p in pieces):
        for y in range(low + ly + PAD, idle.shape[0] + ly + PAD - 1):
            for x in range(lx + PAD + 2, lx + PAD + 23):
                if not (0 <= x - PAD < w) or cloth[y, x]:
                    continue
                own = body[y - PAD, x - PAD]
                if own[3] and is_skin(own) and own[2] > 90:
                    near = [u for u in range(max(0, x - 3), min(out.shape[1], x + 4))
                            if cloth[y, u] and out[y, u, :3].sum() > 90]
                    if near:
                        out[y, x] = out[y, min(near, key=lambda u: abs(u - x))]
    return Image.fromarray(out.astype('uint8'))


if __name__ == '__main__':
    picture = dress(sys.argv[2], sys.argv[3:])
    picture.resize((picture.width * 8, picture.height * 8), Image.NEAREST).save(sys.argv[1])
