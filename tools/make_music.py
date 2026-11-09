# /// script
# dependencies = ["numpy"]
# ///
# Generates an original, upbeat chiptune-ish loop for Boomtown Tycoon (written from scratch -> no license issues).
import numpy as np, wave
SR = 22050; BPM = 116; beat = 60 / BPM; bars = 8
N = int(SR * beat * 4 * bars)
t_all = np.arange(N) / SR
out = np.zeros(N)
def note(f, start, dur, kind="sq", vol=0.2, duty=0.25):
    a = int(start * SR); b = min(N, a + int(dur * SR))
    t = np.arange(b - a) / SR
    ph = (f * t) % 1.0
    if kind == "sq": w = np.where(ph < duty, 1.0, -1.0)
    elif kind == "tri": w = 4 * np.abs(ph - 0.5) - 1
    else: w = np.sin(2 * np.pi * ph)
    env = np.minimum(1, t / 0.005) * np.exp(-t * (3.0 if kind != "tri" else 1.5))
    rel = np.minimum(1, (dur - t) / 0.02).clip(0, 1)
    out[a:b] += w * env * rel * vol
def mid(n): return 440 * 2 ** ((n - 69) / 12)
# I - vi - IV - V in C, two passes; second pass melody variation
chords = [[48, 52, 55], [45, 48, 52], [41, 45, 48], [43, 47, 50]] * 2
mel = [  # (step in 8ths, midi, len in 8ths) per bar
    [(0, 72, 1), (1, 76, 1), (2, 79, 2), (4, 76, 1), (5, 79, 1), (6, 84, 2)],
    [(0, 81, 2), (2, 79, 1), (3, 76, 1), (4, 72, 2), (6, 76, 2)],
    [(0, 77, 1), (1, 81, 1), (2, 84, 2), (4, 81, 1), (5, 77, 1), (6, 76, 2)],
    [(0, 74, 1), (1, 77, 1), (2, 79, 2), (4, 83, 2), (6, 79, 2)],
    [(0, 72, 1), (1, 76, 1), (2, 79, 2), (4, 84, 1), (5, 83, 1), (6, 84, 2)],
    [(0, 81, 1), (1, 84, 1), (2, 88, 2), (4, 84, 2), (6, 81, 2)],
    [(0, 77, 1), (1, 76, 1), (2, 74, 2), (4, 77, 1), (5, 81, 1), (6, 79, 2)],
    [(0, 79, 1), (1, 77, 1), (2, 76, 1), (3, 74, 1), (4, 72, 4)],
]
e8 = beat / 2
for bar, ch in enumerate(chords):
    t0 = bar * 4 * beat
    root = ch[0] - 12
    for k, n in enumerate([root, root + 12, root + 7, root + 12] * 2):  # bouncy bass in 8ths
        note(mid(n), t0 + k * e8, e8 * 0.9, "tri", 0.28)
    for k in range(8):  # arpeggio
        note(mid(ch[k % 3] + 12), t0 + k * e8, e8 * 0.8, "sq", 0.045, 0.5)
    for (s, n, l) in mel[bar]:
        note(mid(n), t0 + s * e8, l * e8 * 0.95, "sq", 0.10, 0.25)
    # hats + kick
    for k in range(8):
        a = int((t0 + k * e8) * SR); L = int(0.03 * SR)
        out[a:a + L] += np.random.uniform(-1, 1, L) * np.exp(-np.arange(L) / (0.006 * SR)) * (0.08 if k % 2 else 0.04)
    for k in (0, 2):
        a = int((t0 + k * beat) * SR); L = int(0.12 * SR); tt = np.arange(L) / SR
        out[a:a + L] += np.sin(2 * np.pi * (110 - 400 * tt) * tt) * np.exp(-tt * 25) * 0.35
out = out / np.max(np.abs(out)) * 0.7
with wave.open("/workspace/idle-tycoon/project/audio/music.wav", "wb") as w:
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((out * 32767).astype(np.int16).tobytes())
print("frames", N, "seconds", N / SR)
