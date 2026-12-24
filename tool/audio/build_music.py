"""Composes the game's music and writes assets/music/*.mp3.

Usage: python3 tool/audio/build_music.py [OUT_DIR]   (needs numpy and ffmpeg)

Everything is synthesised here: no samples, no third-party material. Notes and
reverb wrap around the end of the piece, so each track loops with no seam. MP3
adds a little silence at both ends; `PAD` seconds of the loop are repeated on
each side, and the player loops only the middle (see MusicTrack in Dart).
"""
import os
import subprocess
import sys
from concurrent.futures import ProcessPoolExecutor

import numpy as np

SR = 44100
PAD = 0.5          # keep equal to MusicTrack.pad
RNG = np.random.default_rng(7)
NOTE = {n: i for i, n in enumerate(['C', 'C#', 'D', 'Eb', 'E', 'F', 'F#', 'G', 'Ab', 'A', 'Bb', 'B'])}


def hz(name):
    return 440 * 2 ** ((NOTE[name[:-1]] + 12 * (int(name[-1]) + 1) - 69) / 12)


class Track:
    """One looping stereo piece, counted in beats."""

    def __init__(self, bpm, bars):
        self.beat = 60 / bpm
        self.n = int(round(bars * 4 * self.beat * SR))
        self.dry = np.zeros((2, self.n))
        self.wet = np.zeros((2, self.n))

    def add(self, sound, beat, gain=1.0, pan=0.0, send=0.25):
        """Mixes `sound` at `beat`; what passes the end continues at the start."""
        at = (int(round(beat * self.beat * SR)) + np.arange(len(sound))) % self.n
        for ch, side in ((0, np.cos((pan + 1) * np.pi / 4)), (1, np.sin((pan + 1) * np.pi / 4))):
            np.add.at(self.dry[ch], at, sound * gain * side * 1.414)
            np.add.at(self.wet[ch], at, sound * gain * side * 1.414 * send)

    def master(self, room=2.6, level=0.13):
        """Hall reverb, gentle low cut, soft limiter, loudness."""
        t = np.arange(int(room * 1.4 * SR)) / SR
        out = []
        for ch in range(2):
            ir = RNG.standard_normal(len(t)) * np.exp(-6.9 * t / room) * np.minimum(1, t / 0.012)
            ir = band(ir, 120, 4200)
            ir /= np.sqrt((ir ** 2).sum())
            full = np.zeros(self.n)
            np.add.at(full, np.arange(len(ir)) % self.n, ir)
            hall = np.fft.irfft(np.fft.rfft(self.wet[ch]) * np.fft.rfft(full), self.n)
            out.append(tilt(band(self.dry[ch] + hall, 48, 15000)))
        mix = np.array(out)
        mix *= level / np.sqrt((mix ** 2).mean())
        return np.tanh(mix * 1.15) / 1.15 * 0.98


def band(x, low, high, order=2):
    """Smooth band filter done in one pass over the spectrum."""
    f = np.fft.rfftfreq(len(x), 1 / SR) + 1e-6
    g = 1 / np.sqrt(1 + (low / f) ** (2 * order)) / np.sqrt(1 + (f / high) ** (2 * order))
    return np.fft.irfft(np.fft.rfft(x) * g, len(x))


def tilt(x):
    """Moves weight from the lows to the mids: phone speakers play nothing deep."""
    f = np.fft.rfftfreq(len(x), 1 / SR)
    ramp = np.clip(np.log2(np.maximum(f, 1) / 90) / np.log2(700 / 90), 0, 1)
    return np.fft.irfft(np.fft.rfft(x) * 10 ** ((-7 + 13 * ramp) / 20), len(x))


def env(n, attack, release, hold=None):
    """Attack, slow fall and release, in seconds."""
    t = np.arange(n) / SR
    e = np.minimum(1, t / attack) * np.minimum(1, (n / SR - t) / release)
    return np.clip(e, 0, 1) * (np.exp(-t / hold) if hold else 1)


def saw(f, t, phase=0.0):
    return 2 * ((f * t + phase) % 1) - 1


# --- instruments ------------------------------------------------------------
def war_drum(size=1.0, long=1.1):
    t = np.arange(int(long * SR)) / SR
    pitch = 44 / size + 95 * np.exp(-t * 26)
    body = np.sin(2 * np.pi * np.cumsum(pitch) / SR) * np.exp(-t * 4.2 / long)
    knock = np.sin(2 * np.pi * (190 / size + 120 * np.exp(-t * 50)) * t) * np.exp(-t * 17) * .8
    skin = band(RNG.standard_normal(len(t)), 150, 2200) * np.exp(-t * 34) * 1.3
    return np.tanh((body + knock + skin) * 1.6)


def snare():
    t = np.arange(int(.42 * SR)) / SR
    crack = band(RNG.standard_normal(len(t)), 700, 6500) * np.exp(-t * 13)
    return np.tanh(1.6 * (crack + .7 * np.sin(2 * np.pi * (150 + 90 * np.exp(-t * 40)) * t) * np.exp(-t * 20)))


def chain():
    """Metallic tick used in place of a hi-hat."""
    t = np.arange(int(.09 * SR)) / SR
    ring = sum(np.sin(2 * np.pi * f * t) for f in (3120, 4470, 6230))
    return (band(RNG.standard_normal(len(t)), 4500, 11000) + .12 * ring) * np.exp(-t * 60)


def anvil():
    t = np.arange(int(1.6 * SR)) / SR
    return sum(a * np.sin(2 * np.pi * f * t) * np.exp(-t * d) for f, a, d in
               ((523, .5, 3), (1187, .8, 4.2), (1893, .6, 6), (2741, .5, 8), (4210, .3, 13)))


def bass(f, sec, bite=1100):
    n = int(sec * SR)
    t = np.arange(n) / SR
    x = .6 * saw(f, t) + .5 * saw(f * 1.004, t, .3) + .9 * np.sin(2 * np.pi * f * t)
    return np.tanh(band(x, 30, bite) * 1.5) * env(n, .008, .05, 1.4)


def strings(f, sec, attack=.05, bright=1500, hold=None):
    n = int(sec * SR)
    t = np.arange(n) / SR
    wob = 1 + .0016 * np.sin(2 * np.pi * 4.7 * t)
    x = sum(2 * ((np.cumsum(f * d * wob) / SR + p) % 1) - 1 for d, p in ((.9955, .1), (1, .45), (1.0052, .8)))
    return band(x, f * .7, bright) * env(n, attack, min(.35, sec / 3), hold) / 3


def choir(f, sec):
    """Male voices on a dark vowel, from resonances over a saw."""
    n = int(sec * SR)
    t = np.arange(n) / SR
    x = 0
    for d in (.994, 1, 1.007):
        vib = 1 + .004 * np.sin(2 * np.pi * (4.6 + d) * t + d * 40)
        x = x + 2 * ((np.cumsum(f * d * vib) / SR + d * 7) % 1) - 1
    vowel = band(x, 280, 460, 3) + .55 * band(x, 700, 900, 3) + .12 * band(x, 2300, 2700, 3)
    return (vowel + .35 * band(x, 80, 240)) * env(n, .7, .9) / 2


def bell(f, sec=4.0):
    t = np.arange(int(sec * SR)) / SR
    parts = ((.5, .5, .7), (1, 1, 1), (1.19, .55, 1.4), (1.5, .3, 1.8), (2, .5, 2.2), (2.74, .25, 3.2), (4.1, .1, 5))
    return sum(a * np.sin(2 * np.pi * f * m * t) * np.exp(-t * d) for m, a, d in parts) * np.minimum(1, t / .003) / 2.4


def pulse(f, sec):
    """The one 8-bit voice, to match the pixel art."""
    n = int(sec * SR)
    t = np.arange(n) / SR
    vib = 1 + .005 * np.sin(2 * np.pi * 5.4 * t) * np.minimum(1, t / .35)
    x = np.where((np.cumsum(f * vib) / SR) % 1 < .27, 1.0, -1.0)
    return band(x, 180, 3300) * env(n, .012, min(.12, sec / 3), 1.8) * .55


def horn(f, sec):
    n = int(sec * SR)
    t = np.arange(n) / SR
    x = sum(saw(f * d, t, d) for d in (.997, 1, 1.004))
    swell = band(x, f * .6, 700) + band(x, f * .6, 2400) * np.exp(-t * 5)
    return np.tanh(swell * .8) * env(n, .03, min(.2, sec / 3), 1.1) * .6


# --- pieces -----------------------------------------------------------------
def realm():
    """Story: slow, heavy march in D minor."""
    k = Track(74, 16)
    chords = [('D', ('D3', 'F3', 'A3')), ('Bb', ('D3', 'F3', 'Bb3')), ('G', ('D3', 'G3', 'Bb3')), ('A', ('C#3', 'E3', 'A3')),
              ('D', ('D3', 'F3', 'A3')), ('Eb', ('Eb3', 'G3', 'Bb3')), ('G', ('D3', 'G3', 'Bb3')), ('A', ('C#3', 'E3', 'A3'))]
    low = {'D': 'D2', 'Bb': 'Bb1', 'G': 'G1', 'A': 'A1', 'Eb': 'Eb2'}
    span = 8 * k.beat
    for i, (root, notes) in enumerate(chords):
        b = i * 8
        for j, note in enumerate(notes):
            k.add(strings(hz(note), span + .6, .9, 900), b, .20, (-.5, 0, .5)[j], .5)
            if i >= 2:
                k.add(choir(hz(note), span + .8), b, .16, (.4, -.4, 0)[j], .7)
        f = hz(low[root])
        for at, length in ((0, 1.4), (1.5, .45), (2, 1.8), (4, 1.4), (5.5, .45), (6, .9), (7, .9)):
            k.add(bass(f, length * k.beat), b + at, .30, 0, .05)
    for bar in range(16):
        b = bar * 4
        k.add(war_drum(1.15, 1.5), b, .95, 0, .35)
        k.add(war_drum(1, .9), b + 1.5, .5, -.15, .3)
        k.add(war_drum(1, .9), b + 2.75, .42, .15, .3)
        if bar >= 2:
            k.add(snare(), b + 2, .42, .05, .6)
        if bar % 4 == 3:                         # drum roll into the next phrase
            for s in range(4):
                k.add(war_drum(.8, .5), b + 3 + s / 4, .28 + .1 * s, (s - 1.5) * .25, .4)
        if bar >= 4:
            for s in range(8):
                k.add(chain(), b + s / 2, .10 if s % 2 else .055, .45 if s % 2 else -.45, .15)
        if bar % 8 == 0:
            k.add(anvil(), b, .16, .2, .8)
    for at, note in ((0, 'D4'), (8, 'F4'), (16, 'G4'), (24, 'E4'), (32, 'D4'), (40, 'Eb4'), (48, 'Bb3'), (56, 'C#4')):
        k.add(bell(hz(note)), at, .22, -.25, .8)
    theme = [(16, 'A4', 1.5), (17.5, 'Bb4', .5), (18, 'G4', 2), (20, 'D4', 3), (24, 'E4', 1.5), (25.5, 'F4', .5), (26, 'E4', 1), (27, 'C#4', 3),
             (32, 'D4', 1.5), (33.5, 'F4', .5), (34, 'A4', 3), (38, 'G4', 1), (39, 'F4', 1), (40, 'G4', 1.5), (41.5, 'Eb4', .5), (42, 'Bb3', 4),
             (48, 'D5', 1.5), (49.5, 'C5', .5), (50, 'Bb4', 2), (52, 'G4', 2), (54, 'Bb4', 2), (56, 'A4', 3), (59, 'G4', .5), (59.5, 'F4', .5), (60, 'E4', 2), (62, 'C#4', 1.8)]
    for at, note, length in theme:
        k.add(pulse(hz(note), length * k.beat), at, .15, .15, .6)
        k.add(pulse(hz(note), length * k.beat), at + .75, .045, -.5, .6)
        if at >= 32:
            k.add(strings(hz(note), length * k.beat + .2, .06, 2200), at, .17, -.1, .5)
    return k.master(3.0, .125)


def battle():
    """Fights: driving low ostinato, war drums and horns."""
    k = Track(108, 16)
    riff = ['D2', 'D2', 'F2', 'D2', 'Eb2', 'D2', 'C#2', 'D2']
    shift = {0: 0, 1: 0, 2: -4, 3: -5}           # D, D, Bb, A
    tone = 2 ** (1 / 12)
    for bar in range(16):
        b, up = bar * 4, tone ** shift[(bar // 2) % 4]
        for s, note in enumerate(riff):
            f = hz(note) * up
            k.add(bass(f, .46 * k.beat, 1500), b + s / 2, .40 if s % 4 == 0 else .30, 0, .05)
            k.add(strings(f * 2, .4 * k.beat, .008, 1700, .16), b + s / 2, .30, -.3, .25)
            if bar >= 4:
                k.add(strings(f * 4, .2 * k.beat, .006, 2600, .1), b + s / 2 + .25, .14, .35, .25)
        for at, g in ((0, 1), (.75, .5), (1.5, .75), (2.5, .85), (3.25, .5)):
            k.add(war_drum(1.05, .8), b + at, g * .85, 0, .2)
        k.add(snare(), b + 1, .42, .05, .4)
        k.add(snare(), b + 3, .48, -.05, .4)
        for s in range(8):
            k.add(chain(), b + s / 2 + (.25 if bar % 2 and s == 7 else 0), .11 if s % 2 else .06, .4, .1)
        if bar % 4 == 3:
            for s in range(8):
                k.add(war_drum(.75, .4), b + 2 + s / 4, .22 + .07 * s, np.sin(s) * .5, .3)
        if bar % 8 == 0:
            k.add(anvil(), b, .22, .2, .6)
            k.add(war_drum(1.5, 2.2), b, .7, 0, .7)
    chords = [('D3', 'F3', 'A3'), ('D3', 'F3', 'Bb3'), ('Bb2', 'D3', 'F3'), ('A2', 'C#3', 'E3')] * 2
    for i, notes in enumerate(chords):
        for j, note in enumerate(notes):
            for at, length in ((0, .7), (1.5, .4), (4, .7), (5.5, .4), (6, 1.8)):
                if i >= 2:
                    k.add(horn(hz(note), length * k.beat), i * 8 + at, .15, (-.35, 0, .35)[j], .45)
            if i >= 4:
                k.add(choir(hz(note) * 2, 8 * k.beat + .4), i * 8, .15, (.5, -.5, 0)[j], .6)
    theme = [(32, 'D4', 1), (33, 'F4', .5), (33.5, 'A4', 1.5), (35, 'G4', .5), (35.5, 'F4', .5), (36, 'E4', 1), (37, 'F4', .5), (37.5, 'D4', 2.4),
             (40, 'D4', 1), (41, 'F4', .5), (41.5, 'Bb4', 1.5), (43, 'A4', .5), (43.5, 'G4', .5), (44, 'A4', 3.8),
             (48, 'D5', 1.5), (49.5, 'C5', .5), (50, 'Bb4', 1), (51, 'F4', 1), (52, 'G4', 1), (53, 'F4', 1), (54, 'D4', 2),
             (56, 'E4', 1.5), (57.5, 'F4', .5), (58, 'G4', 1), (59, 'A4', 1), (60, 'Bb4', 1), (61, 'A4', 1), (62, 'C#5', 1.9)]
    for at, note, length in theme:
        k.add(pulse(hz(note), length * k.beat), at, .20, .1, .4)
        k.add(horn(hz(note) / 2, length * k.beat), at, .20, -.2, .5)
    return k.master(1.8, .15)


def write(name, mix, out):
    pad = int(PAD * SR)
    full = np.concatenate([mix[:, -pad:], mix, mix[:, :pad]], axis=1)
    pcm = (np.clip(full, -1, 1).T * 32767).astype('<i2').tobytes()
    path = os.path.join(out, f'{name}.mp3')
    subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 's16le', '-ar', str(SR), '-ac', '2', '-i', '-',
                    '-map_metadata', '-1', '-b:a', '96k', path], input=pcm, check=True)
    print(f'{name}: loop {mix.shape[1] / SR:.6f} s, {os.path.getsize(path) // 1024} KB')
    return path


TRACKS = {'realm': realm, 'battle': battle}


def build(key, folder):
    write(key, TRACKS[key](), folder)


if __name__ == '__main__':
    folder = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../assets/music')
    os.makedirs(folder, exist_ok=True)
    with ProcessPoolExecutor() as pool:
        list(pool.map(build, TRACKS, [folder] * len(TRACKS)))
