"""Pixel-art engine: volumes lit from the upper right, thick black outlines and
ordered checker dithering between tones.

A "ramp" is a list of colours from dark to light. Colours are opaque values:
the paper-doll uses (material, level) tuples, creatures use (r, g, b).
Every primitive paints on the current canvas (`begin()` starts a new one).
"""
import math

K = 'K'                      # outline token
GROUND = 62                  # first row below the feet
img = {}                     # current canvas: (x, y) -> colour
size = [64, 64]              # current canvas size
_off = [0, 0]                # translation applied by `at()`
_base = [0, 0]               # constant margin of the current canvas


def begin(w=64, h=64, margin=(0, 0)):
    """Start an empty canvas; `margin` leaves room left/above the origin."""
    global img
    img = {}
    size[:] = [w, h]
    _base[:] = margin
    _off[:] = _base
    return img


def at(dx=0, dy=0):
    """Translate everything painted from now on."""
    _off[:] = [_base[0] + dx, _base[1] + dy]


def _put(x, y, c):
    x, y = math.floor(x + _off[0] + .5), math.floor(y + _off[1] + .5)
    if 0 <= x < size[0] and 0 <= y < size[1]:
        img[(x, y)] = c


def has(x, y):
    return (math.floor(x + _off[0] + .5), math.floor(y + _off[1] + .5)) in img


def get(x, y):
    return img.get((math.floor(x + _off[0] + .5), math.floor(y + _off[1] + .5)))


# --- masks -----------------------------------------------------------------
def poly(*pts):
    """Pixels whose centre lies inside the polygon."""
    x0, x1 = min(p[0] for p in pts), max(p[0] for p in pts)
    y0, y1 = min(p[1] for p in pts), max(p[1] for p in pts)
    out = set()
    for y in range(int(y0) - 1, int(y1) + 2):
        for x in range(int(x0) - 1, int(x1) + 2):
            r, px_, py = False, x + .5, y + .5
            for i in range(len(pts)):
                (ax, ay), (bx, by) = pts[i], pts[i - 1]
                if (ay > py) != (by > py) and px_ < (bx - ax) * (py - ay) / (by - ay) + ax:
                    r = not r
            if r:
                out.add((x, y))
    return out


def ell(cx, cy, rx, ry):
    return {(x, y) for x in range(int(cx - rx) - 1, int(cx + rx) + 2)
            for y in range(int(cy - ry) - 1, int(cy + ry) + 2)
            if ((x + .5 - cx) / rx) ** 2 + ((y + .5 - cy) / ry) ** 2 <= 1}


def limb_mask(pts, ws):
    """Tapered tube through joints -> {pixel: (normal x, normal y, position 0..1)}."""
    out, n, m = {}, len(pts) - 1, max(ws)
    xs, ys = [p[0] for p in pts], [p[1] for p in pts]
    for x in range(int(min(xs) - m), int(max(xs) + m) + 1):
        for y in range(int(min(ys) - m), int(max(ys) + m) + 1):
            best = None
            for i in range(n):
                (ax, ay), (bx, by) = pts[i], pts[i + 1]
                dx, dy = bx - ax, by - ay
                L = dx * dx + dy * dy or 1
                t = max(0, min(1, ((x + .5 - ax) * dx + (y + .5 - ay) * dy) / L))
                r = (ws[i] + (ws[i + 1] - ws[i]) * t) / 2
                ox, oy = x + .5 - ax - t * dx, y + .5 - ay - t * dy
                d = math.hypot(ox, oy) / r
                if d <= 1 and (best is None or d < best[0]):
                    best = (d, ox / r, oy / r, (i + t) / n)
            if best:
                out[(x, y)] = best[1:]
    return out


# --- painting --------------------------------------------------------------
def paint(mask, ramp, fn, dith=.5, outline=True, clip=None):
    """Fill `mask` with `ramp`; fn(x, y) -> 0..1 light level."""
    if clip is not None:
        mask = {p for p in mask if p in clip}
    if outline:
        for x, y in mask:
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if (x + dx, y + dy) not in mask:
                    _put(x + dx, y + dy, K)
    n = len(ramp)
    for x, y in mask:
        v = max(0, min(.999, fn(x + .5, y + .5))) * n
        t = int(v)
        f = v - t
        if f > 1 - dith / 2 and (x + y) % 2 == 0:
            t += 1
        elif f < dith / 2 and (x + y) % 2 == 1:
            t -= 1
        _put(x, y, ramp[max(0, min(n - 1, t))])
    return mask


def vol(mask, ramp, b=.55, k=.32, dith=.5, tex=None, outline=True, clip=None):
    """Paint a mask as one rounded volume lit from the upper right."""
    if not mask:
        return mask
    xs, ys = [p[0] for p in mask], [p[1] for p in mask]
    cx, cy = (min(xs) + max(xs) + 1) / 2, (min(ys) + max(ys) + 1) / 2
    rx, ry = (max(xs) - min(xs) + 1) / 2, (max(ys) - min(ys) + 1) / 2

    def f(x, y):
        v = b + k * .75 * (x - cx) / rx - k * (y - cy) / ry
        return v + (tex(x, y) if tex else 0)
    return paint(mask, ramp, f, dith, outline, clip)


def limb(pts, ws, ramp, b=.5, fold=0, dith=.5, outline=True):
    """Paint a tapered tube; `fold` adds cloth creases along it."""
    m = limb_mask(pts, ws)

    def f(x, y):
        nx, ny, t = m[(int(x), int(y))]
        return b + .3 * nx - .24 * ny + fold * math.sin(t * 17 + nx * 2)
    return paint(set(m), ramp, f, dith, outline)


def px(c, *ps):
    for x, y in ps:
        _put(x, y, c)


def on(c, *ps):
    """Like px, but only over pixels that are already painted (not outline)."""
    for x, y in ps:
        if get(x, y) not in (None, K):
            _put(x, y, c)


def _walk(x0, y0, x1, y1):
    n = max(abs(x1 - x0), abs(y1 - y0), 1)
    n = int(round(n))
    return [(math.floor(x0 + (x1 - x0) * i / n + .5), math.floor(y0 + (y1 - y0) * i / n + .5)) for i in range(n + 1)]


def line(c, *xy):
    px(c, *_walk(*xy))


def crease(c, *xy):
    """Line drawn only over already painted pixels."""
    on(c, *_walk(*xy))


def rim(mask, c, side='bottom', w=1):
    """Recolour the edge row(s) of a mask (trim, hems)."""
    for x in {p[0] for p in mask}:
        ys = sorted(p[1] for p in mask if p[0] == x)
        for y in (ys[-w:] if side == 'bottom' else ys[:w]):
            _put(x, y, c(x, y) if callable(c) else c)


def lock(pts, a, b, ramp, base=.5):
    """One lock of hair: light fades from root `b` to tip `a`."""
    (ax, ay), (bx, by) = a, b
    L = (ax - bx) ** 2 + (ay - by) ** 2

    def f(x, y):
        t = ((x - bx) * (ax - bx) + (y - by) * (ay - by)) / L
        s = ((x - bx) * (ay - by) - (y - by) * (ax - bx)) / L ** .5
        return base - .34 * t - .08 * s
    return paint(poly(*pts), ramp, f, .5)


def oriented(x0, y0, dx, dy):
    """Local frame: P(along, across), across(x, y), along(x, y)."""
    d = math.hypot(dx, dy)
    dx, dy = dx / d, dy / d
    nx, ny = -dy, dx
    return (lambda a, b: (x0 + dx * a + nx * b, y0 + dy * a + ny * b),
            lambda x, y: (x - x0) * nx + (y - y0) * ny,
            lambda x, y: (x - x0) * dx + (y - y0) * dy)


def blade(p, d, length, width, ramp, start=0, curve=0):
    """Double-toned blade from point p along direction d."""
    P, across, along = oriented(*p, *d)
    tip = width * 1.5
    pts = [P(start, -width / 2), P(length - tip, -width / 2 + curve * .6), P(length, curve),
           P(length - tip, width / 2 + curve * .6), P(start, width / 2)]
    # The brighter edge is the one facing the light (up/right).
    _, _, _ = P, across, along
    d_ = math.hypot(*d)
    lit = 1 if (-d[1] / d_ - d[0] / d_) > 0 else -1
    if abs(d[0]) < .1 * d_:
        lit = 1 if -d[1] > 0 else -1

    def f(x, y):
        s, a = across(x, y) * lit, along(x, y)
        v = .82 if s > .5 else .2 if s > -.5 and width >= 5 and a < length - tip else .46
        return v + (.13 if .4 < a / length < .55 else 0)
    return paint(poly(*pts), ramp, f, 0)


def render(canvas, scale, colour=lambda c: c, bg=(74, 76, 84), flip=False, wh=None):
    """Rasterise a canvas with Pillow."""
    from PIL import Image
    w, h = wh or size
    im = Image.new('RGB', (w, h), bg)
    for (x, y), c in canvas.items():
        im.putpixel((w - 1 - x if flip else x, y), colour(c))
    return im.resize((w * scale, h * scale), 0)


def hexes(*a):
    """Ramp of RGB tuples from hex strings."""
    return [tuple(int(c[i:i + 2], 16) for i in (0, 2, 4)) for c in a]
