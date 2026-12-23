"""Contact sheets: presets x poses, and every option of each slot."""
from PIL import Image
import doll
import engine as e
import looks


def sheet(cells, cols, scale=4, wh=(64, 64), bg=(24, 26, 32), pad=6):
    """cells: list of (canvas, colour function)."""
    w, h = wh[0] * scale + pad, wh[1] * scale + pad
    im = Image.new('RGB', (cols * w + pad, -(-len(cells) // cols) * h + pad), bg)
    for i, (c, f) in enumerate(cells):
        im.paste(e.render(c, scale, f, wh=wh), (pad + i % cols * w, pad + i // cols * h))
    return im


def presets(layers, scale=4, poses=None):
    cells = []
    for name, p in looks.PRESETS.items():
        pal = looks.palette(p)
        for pose in poses or doll.POSES:
            cells.append((doll.compose(layers, looks.look(p), pose), pal.__getitem__))
    return sheet(cells, len(poses or doll.POSES), scale)


def options(layers, scale=4):
    base = looks.PRESETS['blackSwordsman']
    cells = []
    for slot, field, names in (('hair', 'hairStyle', doll.HAIRS), ('beard', 'beardStyle', doll.BEARDS), ('eyes', 'eyeStyle', doll.EYES),
                               ('torso', 'torsoStyle', doll.TORSOS), ('legs', 'legsStyle', doll.LEGS), ('boots', 'bootsStyle', doll.BOOTS),
                               ('back', 'backStyle', doll.BACKS)):
        for n in names:
            p = dict(base, **{field: n})
            cells.append((doll.compose(layers, looks.look(p), 'idle'), looks.palette(p).__getitem__))
    return sheet(cells, 11, scale)


def creatures(scale=4):
    """Opponents, bottom aligned: idle and attack side by side."""
    import creatures as cr
    cells = []
    for c, _, h in cr.catalog().values():
        cells.append(({(x, y + 72 - h): v for (x, y), v in c.items()}, lambda v: v))
    return sheet(cells, 8, scale, (84, 72))
