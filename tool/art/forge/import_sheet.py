"""Turns a sheet drawn by an image AI into clean pixel sprites.

Usage: python3 tool/art/forge/import_sheet.py tool/art/imported/<sheet>.json IMAGE
Writes tool/art/imported/<id>.png, one true pixel per pixel of the drawing;
then run build.py. Needs Pillow and numpy.

These sheets only look like pixel art: every "pixel" is a blurry square a few
image pixels wide. The size of that square and where the grid starts are found
for each picture, and each square becomes one flat colour.
"""
import json
import os
import sys

import numpy as np
from PIL import Image

OUTLINE = (8, 7, 10)
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../imported')


def grid(edges, lo, hi):
    """(period, offset) whose lines fall on the strongest colour changes."""
    pos = np.arange(1, len(edges) + 1)
    weight = edges - edges.mean()
    best = max((abs(np.sum(weight * np.exp(-2j * np.pi * pos / p))), p) for p in np.arange(lo, hi, .002))
    period = best[1]
    phase = np.angle(np.sum(weight * np.exp(-2j * np.pi * pos / period)))
    return period, (-phase / (2 * np.pi) * period) % period


def cells(offset, period, size):
    """Middle of every square, as a range of image pixels."""
    out, start = [], offset - period
    while start < size:
        a, b = start + period * .3, start + period * .7
        mid = int(start + period / 2)
        out.append([v for v in range(max(0, int(np.ceil(a - .5))), min(size, int(b + .5))) or [mid] if 0 <= v < size] or [min(max(mid, 0), size - 1)])
        start += period
    return out


def flood(mask, seeds):
    """Cells of [mask] reachable from [seeds], walking on the four sides."""
    seen, stack = set(), [s for s in seeds if mask[s]]
    while stack:
        y, x = stack.pop()
        if (y, x) in seen:
            continue
        seen.add((y, x))
        for v in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)):
            if 0 <= v[0] < mask.shape[0] and 0 <= v[1] < mask.shape[1] and mask[v] and v not in seen:
                stack.append(v)
    return seen


def trim(g, ink, thin):
    """Squares half paper, half outline leave a pale rim: drop or darken them.

    [thin] keeps light details one or two squares wide, such as blades."""
    h, w = ink.shape
    light = g @ (.3, .59, .11)
    around = lambda y, x: [(b, a) for b, a in ((y - 1, x), (y + 1, x), (y, x - 1), (y, x + 1)) if 0 <= b < h and 0 <= a < w]
    pale = []
    for y, x in zip(*np.where(ink)):
        near = around(y, x)
        inside = [v for v in near if ink[v]]
        if len(inside) == 4 or not inside:
            continue
        dark = min(inside, key=lambda v: light[v])
        # A real light part has other light parts beside it.
        friends = sum(light[v] > light[y, x] - 45 and (thin or all(ink[n] for n in around(*v))) for v in inside)
        if light[dark] < 75 and light[y, x] > light[dark] + 45 and friends == 0:
            pale.append((y, x, dark))
    for y, x, dark in pale:
        if light[y, x] > 150:
            ink[y, x] = False
        else:
            g[y, x] = g[dark]


def cut(image, box, spec, period, colours):
    x0, y0, x1, y1 = box
    a = np.asarray(image.crop(box)).astype(float)
    edge = lambda axis: np.abs(np.diff(a, axis=axis)).sum(2).sum(1 - axis)
    (px, ox), (py, oy) = grid(edge(1), *period), grid(edge(0), *period)
    xs, ys = cells(ox, px, a.shape[1]), cells(oy, py, a.shape[0])
    g = np.array([[np.median(a[np.ix_(r, c)].reshape(-1, 3), axis=0) for c in xs] for r in ys])
    # The paper around the drawing, and the holes the drawing closes.
    paper = g.min(2) > spec.get('paper', 236)
    h, w = paper.shape
    border = [(y, x) for y in range(h) for x in range(w) if y in (0, h - 1) or x in (0, w - 1)]
    empty = flood(paper, border)
    holes, left = [], {(y, x) for y in range(h) for x in range(w) if paper[y, x]} - empty
    while left:
        region = flood(paper, [next(iter(left))])
        left -= region
        holes.append(region)
    ink = np.ones((h, w), bool)
    for y, x in empty:
        ink[y, x] = False
    # Crumbs of compression noise touching nothing.
    left = {(y, x) for y in range(h) for x in range(w) if ink[y, x]}
    while left:
        part = flood(ink, [next(iter(left))])
        left -= part
        if len(part) < spec.get('crumbs', 6):
            for y, x in part:
                ink[y, x] = False
    ys_, xs_ = np.where(ink)
    top, left_, bottom, right = ys_.min(), xs_.min(), ys_.max() + 1, xs_.max() + 1
    holes = sorted((int(min(r)[0] - top), int(min(r)[1] - left_), len(r)) for r in holes)
    for y, x in spec.get('holes', []):
        for v in flood(paper, [(y + top, x + left_)]):
            ink[v] = False
    g, ink = g[top:bottom, left_:right], ink[top:bottom, left_:right]
    for y0, x0, y1, x1 in spec.get('erase', []):
        ink[y0:y1, x0:x1] = False
    for y0, x0, y1, x1 in spec.get('shadow', []):
        g[y0:y1, x0:x1] = OUTLINE
    trim(g, ink, spec.get('thin', False))
    flat = Image.fromarray(g[ink].round().astype('uint8')[None]).quantize(colours, kmeans=2, dither=0).convert('RGB')
    out = np.zeros((*ink.shape, 4), 'uint8')
    out[ink, :3], out[ink, 3] = np.asarray(flat)[0], 255
    return Image.fromarray(out), (px, py), holes


def main(sheet, picture):
    spec = json.load(open(sheet))
    image = Image.open(picture).convert('RGB')
    for name, one in spec['sprites'].items():
        out, period, holes = cut(image, one['box'], one, spec['period'], spec.get('colours', 40))
        out.save(os.path.join(OUT, name + '.png'))
        print(f"{name}: {out.size} grid {period[0]:.2f}x{period[1]:.2f} holes {holes}")


if __name__ == '__main__':
    main(*sys.argv[1:])
