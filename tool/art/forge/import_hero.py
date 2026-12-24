"""Reads a hero template (docs/design/gabaritos) that an image AI painted over.

The template repeats the same bald hero, so what changed between it and the
returned sheet IS the piece (hair, beard, boots, cape). The AI tends to paint
with finer pixels than the hero has; each block of the template grid becomes
one pixel here, taking the colour most of the block has.

    python3 tool/art/forge/import_hero.py <sheet> <columns>x<rows> <name,name,...>

Writes tool/art/imported/heroi/<name>.png, a layer on the canvas of the hero:
MARGIN extra pixels at the left, right and top of the standing pose.
Magenta marks where the piece hides the hero without drawing anything.
Needs Pillow and numpy.
"""
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
HERO = os.path.join(HERE, '../imported/heroi')
MARGIN = 8
SCALE = 8  # Template pixels per hero pixel, on a 1920x1080 template.
HIDE = (255, 0, 255)
OUTLINE = (24, 20, 28)
WHITE = 225
CHANGE = 32  # Sum of the RGB differences that counts as paint, not noise.


def colour(px):
    """The colour most of a block has. Lines win when they fill 2/5 of it."""
    dark = px.sum(1) < 170
    if dark.mean() > .42:
        return np.median(px[dark], axis=0)
    near = np.abs(px[:, None] - px[None]).sum(2) < 45
    return np.median(px[near[near.sum(1).argmax()]], axis=0)


def figure(sheet, x0, y0, step, w, h):
    """One hero of the sheet, one pixel per block; None outside or on paper."""
    out = np.zeros((h, w, 4), 'uint8')
    for y in range(h):
        for x in range(w):
            top, left = y0 + (y + .14) * step, x0 + (x + .14) * step
            block = sheet[max(0, round(top)):max(0, round(top + step * .72)),
                          max(0, round(left)):max(0, round(left + step * .72))].reshape(-1, 3)
            if len(block):
                c = colour(block)
                out[y, x] = (*c.astype('uint8'), 255 if c.min() < WHITE else 1)
    return out


def layer(painted, plain, hero):
    """What the AI added to the hero: `painted` against the untouched figure."""
    h, w = painted.shape[:2]
    # Paper is the white that reaches the border; other white belongs to the piece.
    paper, todo = np.zeros((h, w), bool), []
    white = painted[..., 3] <= 1
    todo = [(y, x) for y in range(h) for x in range(w) if white[y, x] and (y in (0, h - 1) or x in (0, w - 1))]
    while todo:
        y, x = todo.pop()
        if not paper[y, x]:
            paper[y, x] = True
            todo += [(v, u) for v, u in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1))
                     if 0 <= v < h and 0 <= u < w and white[v, u] and not paper[v, u]]
    out = np.zeros((h, w, 4), 'uint8')
    diff = np.abs(painted[..., :3].astype(int) - plain[..., :3]).sum(2) > CHANGE
    for y in range(h):
        for x in range(w):
            if paper[y, x]:
                if hero[y, x, 3]:
                    out[y, x] = (*HIDE, 255)
            elif diff[y, x] or not hero[y, x, 3]:
                if hero[y, x, 3] or painted[y, x, 3] > 1:
                    out[y, x] = (*painted[y, x, :3], 255)
    # Specks: a changed pixel with no changed neighbour is compression noise.
    solid = out[..., 3] > 0
    for y, x in zip(*np.where(solid)):
        if solid[max(0, y - 1):y + 2, max(0, x - 1):x + 2].sum() < 3:
            out[y, x] = 0
    # Close the outline wherever the new silhouette meets the paper.
    shown = (hero[..., 3] > 0) & ~(out[..., :3] == HIDE).all(2)
    shown |= (out[..., 3] > 0) & ~(out[..., :3] == HIDE).all(2)
    for y, x in zip(*np.where((out[..., 3] > 0) & shown)):
        edge = any(not (0 <= v < h and 0 <= u < w) or not shown[v, u]
                   for v, u in ((y - 1, x), (y, x - 1), (y, x + 1)))
        if edge and out[y, x, :3].sum() > 150:
            c = out[y, x, :3] * .28 + np.array(OUTLINE) * .72 if out[y, x, :3].sum() < 600 else OUTLINE
            out[y, x, :3] = c
    return out


def main(path, grid, names):
    columns, rows = map(int, grid.split('x'))
    sheet = np.asarray(Image.open(path).convert('RGB')).astype(float)
    zoom = sheet.shape[1] / 1920
    idle = Image.open(os.path.join(HERO, 'couraca_idle.png'))
    w, h = idle.width + 2 * MARGIN, idle.height + MARGIN
    hero = Image.new('RGBA', (w, h))
    hero.alpha_composite(idle, (MARGIN, MARGIN))
    hero, bottom = np.array(hero), 16 if rows == 3 else 90
    figures = []
    for i in range(len(names)):
        cell_w, cell_h = 1920 // columns, 1080 // rows
        x = i % columns * cell_w + (cell_w - idle.width * SCALE) // 2 - MARGIN * SCALE
        y = i // columns * cell_h + cell_h - idle.height * SCALE - bottom - MARGIN * SCALE
        figures.append(figure(sheet, x * zoom, y * zoom, SCALE * zoom, w, h))
    # The template itself is the reference, so the sheet's own noise cancels out.
    plain = hero[..., :3].astype(int)
    for name, painted in zip(names, figures):
        if name != '-':
            Image.fromarray(layer(painted, plain, hero)).save(os.path.join(HERO, name + '.png'))


if __name__ == '__main__':
    main(sys.argv[1], sys.argv[2], sys.argv[3].split(','))
