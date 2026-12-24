"""Every place of the story where the hero can stand, 240x100 each.

One function per place, in the order of the checklist of
`docs/design/cenarios-da-historia.md`. The names are the ids of `ScenePlace`.
"""
import glob
import importlib
import os

PLACES = {}
for _f in sorted(glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'places_*.py'))):
    PLACES.update(importlib.import_module(os.path.basename(_f)[:-3]).PLACES)
