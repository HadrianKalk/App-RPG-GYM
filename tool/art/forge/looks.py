"""Reads the appearance catalog (ramps and presets) from the Dart game core, so
previews always use the app's real colours, and derives the 5-tone ramps."""
import os
import re

SRC = os.path.join(os.path.dirname(__file__), '../../../lib/core/game/hero_appearance.dart')
FIXED = {   # materials that do not depend on the player's choices
    'steel': ('20232f', '3d4454', '667084', '98a5b3', 'dfe8ec'),
    'linen': ('2a2a38', '4a4a58', '74706f', 'a59c8c', 'd2c6ac'),
}


def rgb(v):
    return ((v >> 16) & 255, (v >> 8) & 255, v & 255)


def mix(a, b, t):
    return tuple(round(x + (y - x) * t) for x, y in zip(a, b))


def five(shadow, base, high):
    """3-tone ramp -> 5 tones: cold deep shadow ... warm light."""
    return [mix(shadow, (12, 10, 24), .45), shadow, base, high, mix(tuple(min(255, c * 1.22 + 10) for c in high), (255, 240, 210), .08)]


def parse():
    src = open(SRC).read()
    enums = {}
    for m in re.finditer(r'enum (\w+) \{(.*?)\n\}', src, re.S):
        enums[m[1]] = m[2]
    ramp = r'highlight: (0x\w+),\s*base: (0x\w+),\s*shadow: (0x\w+)'

    def three(t):
        return [rgb(int(x, 16)) for x in reversed(t)]
    simple = {e: {n: five(*three((a, b, c))) for n, a, b, c in re.findall(r'(\w+)\(\s*ramp: ToneRamp\(\s*' + ramp, enums[e])}
              for e in ('SkinTone', 'HairColor')}
    eyes = {n: (rgb(int(a, 16)), rgb(int(b, 16))) for n, a, b in re.findall(r'(\w+)\(argb: (0x\w+), glowArgb: (0x\w+)\)', enums['EyeColor'])}
    tints = {}
    for m in re.finditer(r'(\w+)\(\s*primary:(.*?)accentArgb: (0x\w+)', enums['OutfitTint'], re.S):
        r = [three(t) for t in re.findall(ramp, 'primary:' + m[2])]
        tints[m[1]] = dict(zip(('primary', 'secondary', 'cloth', 'cape'), [five(*t) for t in r]), accent=rgb(int(m[3], 16)))
    presets = {}
    for m in re.finditer(r'HeroAppearancePreset\.(\w+) => const HeroAppearance\((.*?)\n        \)', src, re.S):
        presets[m[1]] = dict(re.findall(r'(\w+): \w+\.(\w+)', m[2]))
    return simple, eyes, tints, presets


SIMPLE, EYES, TINTS, PRESETS = parse()


def palette(p):
    """{(material, level): rgb} for a preset dict. Mirrors HeroPaperDoll.buildPalette."""
    out = {'K': (8, 7, 10), ('white', 0): (242, 244, 248), ('glow', 0): (255, 209, 102)}
    t = TINTS[p['outfitTint']]
    a = t['accent']
    ramps = {k: t[k] for k in ('primary', 'secondary', 'cloth', 'cape')}
    ramps['accent'] = [mix(a, (40, 16, 8), .72), mix(a, (70, 30, 4), .45), a, mix(a, (255, 226, 120), .5), mix(a, (255, 248, 210), .75)]
    ramps['skin'] = SIMPLE['SkinTone'][p['skinTone']]
    hair = ramps['hair'] = SIMPLE['HairColor'][p['hairColor']]
    warm = {'darkBrown': .5, 'goldenBlonde': .3, 'emberRed': .15}.get(p['hairColor'], 0)
    ramps['beard'] = [mix(c, w, warm) for c, w in zip(hair, [(65, 24, 15), (107, 42, 22), (150, 67, 33), (192, 103, 47), (226, 146, 84)])]
    for k, v in FIXED.items():
        ramps[k] = [rgb(int(c, 16)) for c in v]
    for k, r in ramps.items():
        for i, c in enumerate(r):
            out[(k, i)] = c
    out[('eye', 0)] = EYES[p['eyeColor']][1 if p['eyeStyle'] == 'glowing' else 0]
    return out


def look(p):
    return {k: p[v] for k, v in dict(torso='torsoStyle', legs='legsStyle', boots='bootsStyle', back='backStyle',
                                     eyes='eyeStyle', beard='beardStyle', hair='hairStyle').items()}
