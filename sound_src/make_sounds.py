"""Makes every Pen Fighters sound from scratch: no recordings, samples or outside files.

    cd sound_src && uv run --with numpy --with scipy python make_sounds.py

Writes 16-bit mono WAV files into game/sound/ (44.1 kHz). Each hit sound comes in several
versions (name_1.wav, name_2.wav, ...) so the game never plays the same one twice in a row.
Every sound is built from simple parts: resonances that ring and fade (plastic, wood, tile,
metal), filtered noise (slides, chalk, paper, fan), and simple voices pushed through vowel
filters (the class reacting). The random seed is fixed, so the files come out the same
every time.

Sounds are kept bright (most of their energy between 1 and 5 kHz) so they stay clear on a
phone speaker, which plays almost nothing below 300 Hz.
"""

import os
import numpy as np
from scipy import signal
from scipy.io import wavfile

RATE = 44100
OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "game", "sound")
rng = np.random.default_rng(20261226)


# --- Building blocks -----------------------------------------------------------------

def t_axis(seconds):
    return np.arange(int(seconds * RATE)) / RATE


def modes(freqs, decays, amps, seconds, jitter=0.0):
    """Damped sine waves: the ringing of a struck object. decays are in seconds (to 1/e)."""
    t = t_axis(seconds)
    out = np.zeros_like(t)
    for f, d, a in zip(freqs, decays, amps):
        f = f * (1.0 + rng.uniform(-jitter, jitter))
        phase = rng.uniform(0, 2 * np.pi)
        out += a * np.sin(2 * np.pi * f * t + phase) * np.exp(-t / d)
    return out


def noise(seconds):
    return rng.standard_normal(int(seconds * RATE))


def band(x, lo, hi, order=2):
    sos = signal.butter(order, [lo, hi], btype="bandpass", fs=RATE, output="sos")
    return signal.sosfilt(sos, x)


def high(x, f, order=2):
    return signal.sosfilt(signal.butter(order, f, btype="highpass", fs=RATE, output="sos"), x)


def low(x, f, order=2):
    return signal.sosfilt(signal.butter(order, f, btype="lowpass", fs=RATE, output="sos"), x)


def env_exp(n, decay_s):
    return np.exp(-np.arange(n) / RATE / decay_s)


def click(seconds=0.004, lo=2000, hi=9000):
    """A very short noise burst: the moment two hard things meet."""
    n = noise(seconds)
    return band(n, lo, hi) * env_exp(len(n), seconds / 4)


def place(dst, src, at_s, gain=1.0):
    i = int(at_s * RATE)
    j = min(len(dst), i + len(src))
    if i < len(dst):
        dst[i:j] += src[: j - i] * gain
    return dst


def mix(a, b, gain=1.0):
    """a plus b, padding the shorter one with silence."""
    n = max(len(a), len(b))
    out = np.zeros(n)
    out[: len(a)] += a
    out[: len(b)] += b * gain
    return out


def pad(x, seconds):
    return np.concatenate([x, np.zeros(int(seconds * RATE))])


def fade(x, in_s=0.002, out_s=0.01):
    x = x.copy()
    a, b = int(in_s * RATE), int(out_s * RATE)
    if a:
        x[:a] *= np.linspace(0, 1, a)
    if b:
        x[-b:] *= np.linspace(1, 0, b)
    return x


def normalize(x, peak_db=-1.0):
    m = np.max(np.abs(x))
    return x if m == 0 else x / m * 10 ** (peak_db / 20)


def loop_blend(x, overlap_s=0.25):
    """Makes the end run smoothly into the start, for sounds that loop."""
    k = int(overlap_s * RATE)
    head, body, tail = x[:k], x[k:-k], x[-k:]
    ramp = np.linspace(0, 1, k)
    return np.concatenate([body, tail * (1 - ramp) + head * ramp])


def write(name, x, peak_db=-1.0):
    os.makedirs(OUT, exist_ok=True)
    x = normalize(x, peak_db)
    wavfile.write(os.path.join(OUT, name + ".wav"), RATE, (x * 32767).astype(np.int16))
    print(f"{name}.wav  {len(x) / RATE:.2f} s")


# --- Pens and desk -------------------------------------------------------------------

def plastic_hit(hard):
    """Two plastic pens knocking: bright modes that die quickly."""
    base = rng.uniform(1700, 2600)
    ratios = [1.0, 1.53, 2.41, 3.12, 4.3]
    decays = [0.035, 0.025, 0.018, 0.012, 0.008] if hard else [0.022, 0.015, 0.01, 0.007, 0.005]
    amps = [1.0, 0.7, 0.5, 0.35, 0.25] if hard else [1.0, 0.5, 0.25, 0.12, 0.06]
    x = modes([base * r for r in ratios], decays, amps, 0.18, jitter=0.03)
    x = mix(x, click(0.003 if hard else 0.002), 1.4 if hard else 0.6)
    return fade(x, 0.0005, 0.02)


def flick():
    """A fingertip snapping against a pen: a soft thud of skin, then the pen's tick."""
    thud = band(noise(0.04), 300, 1800) * env_exp(int(0.04 * RATE), 0.008)
    tick = modes([rng.uniform(2200, 3000), rng.uniform(3600, 4400)], [0.015, 0.009], [0.6, 0.3], 0.06)
    x = np.zeros(int(0.12 * RATE))
    place(x, thud, 0.0, 0.9)
    place(x, tick, 0.003, 1.0)
    place(x, click(0.002, 3000, 10000), 0.003, 0.5)
    return fade(x, 0.0005, 0.02)


def desk_tap():
    """A pen dropping back onto the wooden desk top: a dull wooden knock with a tick."""
    wood = modes([rng.uniform(620, 780), rng.uniform(1300, 1600), rng.uniform(2400, 2900)],
                 [0.03, 0.02, 0.012], [0.8, 0.7, 0.45], 0.15, jitter=0.04)
    x = mix(wood, click(0.003, 1500, 7000), 0.8)
    return fade(high(x, 250), 0.0005, 0.02)


def floor_fall():
    """A pen landing on the tiled floor: a hard bright hit, then a few small bounces."""
    x = np.zeros(int(0.9 * RATE))
    t = 0.0
    gain = 1.0
    for k in range(rng.integers(3, 6)):
        base = rng.uniform(2300, 3400)
        hit = modes([base, base * 1.71, base * 2.63, base * 3.9], [0.03, 0.02, 0.012, 0.008],
                    [1.0, 0.7, 0.45, 0.3], 0.2, jitter=0.05)
        hit = mix(hit, click(0.003, 2500, 12000), 1.2)
        place(x, hit, t, gain)
        t += rng.uniform(0.07, 0.16) * (0.8 ** k)
        gain *= rng.uniform(0.35, 0.55)
    return fade(x, 0.0005, 0.05)


def slide_loop():
    """A pen sliding over wood: a fine hiss with a slight grainy wobble (loops)."""
    n = noise(3.0)
    hiss = band(n, 900, 5000, 3)
    grain = 1.0 + 0.35 * low(rng.standard_normal(len(n)), 18)
    x = hiss * grain + 0.25 * band(noise(3.0), 300, 900)
    return loop_blend(x)


# --- Board and paper ---------------------------------------------------------------

def chalk():
    """A short chalk stroke on the board: a scratchy squeak-hiss with a few strokes."""
    x = np.zeros(int(0.8 * RATE))
    t = 0.0
    for k in range(rng.integers(2, 4)):
        dur = rng.uniform(0.12, 0.22)
        n = noise(dur)
        stroke = band(n, 2500, 7000, 3) * (1 + 0.6 * np.sin(2 * np.pi * rng.uniform(25, 45) * t_axis(dur)))
        stroke *= np.sin(np.linspace(0, np.pi, len(stroke))) ** 0.7
        place(x, stroke, t, rng.uniform(0.7, 1.0))
        t += dur + rng.uniform(0.04, 0.09)
    return fade(x, 0.002, 0.05)


def paper():
    """A paper card sliding in: a light rustle with a few crackles."""
    dur = rng.uniform(0.25, 0.35)
    n = noise(dur)
    rustle = band(n, 1500, 8000) * np.sin(np.linspace(0, np.pi, len(n))) ** 1.5
    for k in range(rng.integers(4, 9)):
        place(rustle, click(0.004, 3000, 10000), rng.uniform(0.02, dur - 0.02), rng.uniform(0.6, 1.5))
    return fade(rustle, 0.003, 0.04)


def stamp():
    """A rubber stamp hitting paper on a desk: a soft thump and a slap."""
    thump = modes([rng.uniform(480, 620), rng.uniform(950, 1200)], [0.035, 0.02], [0.8, 0.5], 0.2)
    slap = band(noise(0.05), 800, 5000) * env_exp(int(0.05 * RATE), 0.01)
    x = np.zeros(int(0.25 * RATE))
    place(x, thump, 0.0)
    place(x, slap, 0.0, 2.5)
    return fade(x, 0.0005, 0.03)


def tin():
    """A tin pencil box tapped: thin metal that rings for a while."""
    base = rng.uniform(1100, 1500)
    ratios = [1.0, 1.59, 2.14, 2.92, 3.61, 4.8]
    x = modes([base * r for r in ratios], [0.35, 0.25, 0.18, 0.12, 0.09, 0.06],
              [1.0, 0.8, 0.6, 0.5, 0.35, 0.25], 0.9, jitter=0.02)
    return fade(mix(x, click(0.003, 2000, 9000)), 0.0005, 0.08)


# --- Room ----------------------------------------------------------------------------

def fan_loop():
    """A ceiling fan: a soft whoosh pulsing with the blades, and a faint motor hum (loops)."""
    seconds = 8.0
    t = t_axis(seconds)
    blade = 1.0 + 0.25 * np.sin(2 * np.pi * 3.75 * t)       # 3 blades at 75 rpm
    whoosh = band(noise(seconds), 400, 2500) * blade
    hum = sum(0.05 / k * np.sin(2 * np.pi * 100 * k * t) for k in (1, 2, 3, 4))
    return loop_blend(whoosh + hum, 0.5)


def school_bell():
    """An electric school bell heard from down the corridor: a fast rattling ring."""
    seconds = 2.2
    t = t_axis(seconds)
    partials = [(1180, 1.0), (2950, 0.6), (4120, 0.35), (5600, 0.2)]
    tone = sum(a * np.sin(2 * np.pi * f * t) for f, a in partials)
    hammer = 0.55 + 0.45 * np.sign(np.sin(2 * np.pi * 22 * t))     # the clapper rattling
    shape = np.minimum(1, t / 0.03) * np.minimum(1, (seconds - t) / 0.25)
    x = tone * hammer * shape
    return low(x, 3500)                                             # far away: duller


# --- Voices --------------------------------------------------------------------------

VOWELS = {  # formant frequencies and widths, roughly a child's voice
    "a": [(950, 110), (1600, 130), (3200, 200)],
    "e": [(600, 90), (2500, 150), (3500, 200)],
    "o": [(600, 90), (1000, 110), (3000, 200)],
    "u": [(420, 80), (1000, 110), (2800, 200)],
    "ee": [(350, 70), (2900, 160), (3700, 220)],
}


def formant(x, vowel):
    out = np.zeros_like(x)
    for f, bw in VOWELS[vowel]:
        b, a = signal.iirpeak(f, f / bw, fs=RATE)
        out += signal.lfilter(b, a, x)
    return out


def voice(seconds, f0_curve, vowel, breath=0.15):
    """One voice: a buzzing source shaped by a vowel. f0_curve maps 0..1 to a pitch."""
    n = int(seconds * RATE)
    u = np.linspace(0, 1, n)
    f0 = f0_curve(u) * (1 + 0.012 * np.sin(2 * np.pi * rng.uniform(4.5, 6.5) * u * seconds))
    phase = np.cumsum(f0) / RATE
    buzz = 2 * (phase % 1.0) - 1.0                       # a sawtooth, like vocal folds
    src = buzz + breath * rng.standard_normal(n)
    return formant(src, vowel)


def crowd(kind, seconds, people):
    """A class reacting: many voices with their own pitch, vowel and timing."""
    x = np.zeros(int(seconds * RATE))
    for p in range(people):
        base = rng.uniform(230, 400)
        start = rng.uniform(0, 0.25)
        dur = rng.uniform(0.6, 1.0) * (seconds - start)
        if kind == "cheer":
            vowel = rng.choice(["a", "e", "ee"])
            curve = lambda u, b=base: b * (1.0 + 0.35 * np.sin(np.pi * np.minimum(u * 1.3, 1)))
        elif kind == "groan":
            vowel = rng.choice(["o", "u"])
            curve = lambda u, b=base: b * (1.1 - 0.4 * u)
        else:  # ooh: rises then falls, softer
            vowel = rng.choice(["o", "u"])
            curve = lambda u, b=base: b * (0.95 + 0.25 * np.sin(np.pi * u))
        v = normalize(voice(dur, curve, vowel, 0.25 if kind == "ooh" else 0.12), 0)
        k = len(v)
        shape = np.minimum(1, np.arange(k) / (0.06 * RATE)) * np.linspace(1, 0, k) ** (0.6 if kind == "cheer" else 1.0)
        place(x, v * shape, start, rng.uniform(0.5, 1.0))
    # Claps and stamping for a cheer, a little breath noise for everyone.
    if kind == "cheer":
        for c in range(people * 2):
            clap = normalize(band(noise(0.012), 1000, 6000) * env_exp(int(0.012 * RATE), 0.003), 0)
            place(x, clap, rng.uniform(0.05, seconds * 0.8), rng.uniform(0.4, 1.0))
    x += band(noise(seconds), 1200, 5000) * 0.25 * np.linspace(1, 0.2, len(x))
    x = high(x, 200)
    return fade(x, 0.01, 0.15)


def whispers():
    """A few children whispering: breath through vowel shapes in short bursts."""
    seconds = 1.4
    x = np.zeros(int(seconds * RATE))
    for k in range(rng.integers(8, 14)):
        dur = rng.uniform(0.06, 0.18)
        s = formant(rng.standard_normal(int(dur * RATE)), rng.choice(list(VOWELS)))
        s = high(s, 1500) * np.sin(np.linspace(0, np.pi, len(s)))
        place(x, s, rng.uniform(0, seconds - dur), rng.uniform(0.4, 1.0))
    return fade(x, 0.01, 0.1)


def distant_voices_loop():
    """Children talking in the next room: muffled babble with no words (loops)."""
    seconds = 10.0
    x = np.zeros(int(seconds * RATE))
    for speaker in range(7):
        base = rng.uniform(220, 380)
        t = rng.uniform(0, 0.5)
        while t < seconds - 0.3:
            dur = rng.uniform(0.12, 0.28)                  # a syllable
            v = voice(dur, lambda u, b=base: b * (1 + 0.15 * rng.uniform(-1, 1) * u), rng.choice(list(VOWELS)))
            v *= np.sin(np.linspace(0, np.pi, len(v)))
            place(x, v, t, rng.uniform(0.5, 1.0))
            t += dur + (rng.uniform(0.02, 0.1) if rng.random() > 0.15 else rng.uniform(0.4, 1.2))
    x = band(x, 300, 2600)                                 # through a wall
    return loop_blend(x, 0.5)


# --- Build everything ------------------------------------------------------------------

def main():
    for i in range(1, 5):
        write(f"flick_{i}", flick())
        write(f"pen_hit_soft_{i}", plastic_hit(False))
        write(f"pen_hit_hard_{i}", plastic_hit(True))
        write(f"desk_tap_{i}", desk_tap())
        write(f"floor_fall_{i}", floor_fall())
        write(f"paper_{i}", paper(), -4)
    for i in range(1, 4):
        write(f"chalk_{i}", chalk(), -3)
        write(f"stamp_{i}", stamp())
        write(f"tin_{i}", tin(), -2)
        write(f"cheer_{i}", crowd("cheer", 2.2, 22), -2)
        write(f"groan_{i}", crowd("groan", 1.6, 16), -3)
        write(f"ooh_{i}", crowd("ooh", 1.3, 14), -4)
        write(f"whispers_{i}", whispers(), -6)
    write("slide_loop", slide_loop(), -3)
    write("fan_loop", fan_loop(), -3)
    write("voices_loop", distant_voices_loop(), -3)
    write("school_bell", school_bell(), -2)


if __name__ == "__main__":
    main()
