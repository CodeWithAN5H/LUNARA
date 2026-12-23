"""Generate small seamless ambient/music loops for LUNARA (no external assets)."""
import math
import os
import random
import struct
import wave

SR = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "audio")


def write_wav(name, samples):
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, name)
    with wave.open(path, "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        frames = b"".join(
            struct.pack("<h", int(max(-1.0, min(1.0, s)) * 32767)) for s in samples
        )
        w.writeframes(frames)
    print(name, os.path.getsize(path) // 1024, "KB")


def noise_loop(seconds, amp, smoothing, seed):
    """Pink-ish noise with crossfaded loop boundary."""
    rnd = random.Random(seed)
    n = int(SR * seconds)
    raw = [rnd.uniform(-1, 1) for _ in range(n)]
    # simple low-pass smoothing
    out = [0.0] * n
    acc = 0.0
    for i in range(n):
        acc = acc * smoothing + raw[i] * (1 - smoothing)
        out[i] = acc
    # normalise
    peak = max(abs(x) for x in out) or 1.0
    out = [x / peak for x in out]
    # crossfade last 1.5s into first 1.5s for a seamless loop
    fade = int(SR * 1.5)
    for i in range(fade):
        t = i / fade
        out[n - fade + i] = out[n - fade + i] * (1 - t) + out[i] * t
    # trim tail that was blended (keep period consistent by wrapping)
    period = n - fade
    return [out[i % period] * amp for i in range(period)]


def pad_chord(name, seconds, chord, amp, tremolo=0.18, harmonics=(1.0, 0.35, 0.18)):
    n = int(SR * seconds)
    base = SR / seconds  # integer-cycle frequency grid for a seamless loop
    freqs = []
    for f in chord:
        freqs.append(round(f / base) * base)
    out = []
    for i in range(n):
        t = i / SR
        phase = 2 * math.pi * t / seconds
        val = 0.0
        for idx, f in enumerate(freqs):
            for h_idx, h in enumerate(harmonics):
                val += h * math.sin(2 * math.pi * f * (h_idx + 1) * t + idx)
        lfo = 1.0 - tremolo * (0.5 + 0.5 * math.sin(phase))
        env = 0.5 - 0.5 * math.cos(phase)  # slow swell
        out.append(val * lfo * (0.65 + 0.35 * env) * amp / len(freqs) / len(harmonics))
    write_wav(name, out)


def ocean(seconds, amp, seed):
    rnd = random.Random(seed)
    n = int(SR * seconds)
    raw = [0.0] * n
    acc = 0.0
    for i in range(n):
        acc = acc * 0.96 + rnd.uniform(-1, 1) * 0.04
        raw[i] = acc
    peak = max(abs(x) for x in raw) or 1.0
    out = []
    for i in range(n):
        t = i / SR
        # two slow wave swells per loop
        swell = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(2 * math.pi * 2 * t / seconds - 1.2)) ** 2
        out.append(raw[i] / peak * swell * amp)
    fade = int(SR * 2)
    for i in range(fade):
        k = i / fade
        out[n - fade + i] = out[n - fade + i] * (1 - k) + out[i] * k
    write_wav("ocean.wav", out[: n - fade])


def forest(seconds, amp, seed):
    rnd = random.Random(seed)
    base = noise_loop(seconds, amp, 0.985, seed)
    out = list(base)
    # gentle cricket-like chirp clusters
    for _ in range(int(seconds * 1.4)):
        start = rnd.randint(0, len(out) - SR // 2)
        f = rnd.choice([3100, 3400, 3700])
        dur = rnd.randint(SR // 10, SR // 5)
        for i in range(dur):
            env = math.sin(math.pi * i / dur) ** 2
            out[start + i] += math.sin(2 * math.pi * f * i / SR) * 0.03 * env * amp
    write_wav("forest.wav", out)


def rain(seconds, amp, seed):
    rnd = random.Random(seed)
    n = int(SR * seconds)
    raw = [rnd.uniform(-1, 1) for _ in range(n)]
    out = [0.0] * n
    prev = 0.0
    for i in range(n):
        hp = raw[i] - prev * 0.72  # high-pass for rain hiss
        prev = raw[i]
        out[i] = hp
    peak = max(abs(x) for x in out) or 1.0
    out = [x / peak * amp for x in out]
    fade = int(SR * 1.5)
    for i in range(fade):
        k = i / fade
        out[n - fade + i] = out[n - fade + i] * (1 - k) + out[i] * k
    write_wav("rain.wav", out[: n - fade])


if __name__ == "__main__":
    rain(18, 0.42, 11)
    ocean(22, 0.4, 22)
    forest(20, 0.34, 33)
    pad_chord("music_calm.wav", 24, [130.81, 196.0, 261.63, 329.63], 0.20)
    pad_chord("music_night.wav", 26, [98.0, 146.83, 196.0, 246.94], 0.20, tremolo=0.12)
    pad_chord("music_dawn.wav", 24, [164.81, 220.0, 293.66, 369.99], 0.16, tremolo=0.22)
