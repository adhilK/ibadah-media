#!/usr/bin/env python3
"""Light, non-musical sound effects for the flat cartoon engine (Adhil 2026-12-20: voice + light SFX, never music).
usage: python3 engine/sfx.py <reel_dir>   -> <reel_dir>/sfx.wav, then mixes it under vo.wav into <reel_dir>/<name>_sfx.mp4
Footsteps on every step (same step times as flat.html's walkModel), a soft whoosh on scene changes, faint outdoor air.
Everything is synthesized from filtered noise: no tones, no instruments."""
import json, sys, subprocess
from pathlib import Path
import numpy as np

SR = 48000
rng = np.random.default_rng(7)


def lp(x, a):  # one-pole low-pass
    y = np.empty_like(x); s = 0.0
    for i, v in enumerate(x):
        s += a * (v - s); y[i] = s
    return y


def env(n, att, dec):
    t = np.arange(n) / SR
    return np.minimum(1, t / max(att, 1e-4)) * np.exp(-t / dec)


def step(fast):
    n = int(SR * .12)
    x = lp(rng.standard_normal(n), .05) * env(n, .002, .025) * 3.2
    x += lp(rng.standard_normal(n), .35) * env(n, .0005, .006) * .35  # heel click
    return x * (.45 if fast else 1.0)


def whoosh():
    n = int(SR * .7); t = np.arange(n) / n
    a = .02 + .25 * np.sin(np.pi * t) ** 2
    x = rng.standard_normal(n); y = np.empty_like(x); s = 0.0
    for i, v in enumerate(x):
        s += a[i] * (v - s); y[i] = s
    return y * np.sin(np.pi * t) ** 1.5 * 1.1


def rumble(sec, depth=.004):
    n = int(SR * sec); t = np.arange(n) / n
    x = lp(rng.standard_normal(n), depth) * 6
    return x * np.minimum(1, t * 8) * (1 - t) ** 1.2


def thud():
    n = int(SR * .9)
    return lp(rng.standard_normal(n), .006) * env(n, .003, .18) * 9


def crackle(sec):
    n = int(SR * sec); x = np.zeros(n)
    for _ in range(int(sec * 7)):
        i = rng.integers(0, n - 400); x[i:i + 300] += lp(rng.standard_normal(300), .5) * env(300, .0002, .002) * rng.uniform(.2, 1)
    return x * .5


def world3d_cues(TL, add, N):
    """Cues for the 3D cave pilot: footsteps while walking, the rock rolling + impact, the rock grinding open
    three times, a lamp crackle inside the cave."""
    bg = TL["bg"]; L = TL["caps"]
    span = {b["scene"]: (b["start"], bg[k + 1]["start"] if k + 1 < len(bg) else TL["duration"]) for k, b in enumerate(bg)}
    for sc, off in ((11, -.4), (19, 1.2)):
        if sc in span:
            a, b = span[sc]; t = a + max(off, 0) + .2
            while t < b - .2:
                for j in range(3): add(step(False), t + j * .11, .45)
                t += .38
    if 12 in span:
        a, _ = span[12]; add(rumble(2.8, .003), a + .3, .9); add(thud(), a + 3.0, 1.0)
    for t in ([L[6]["start"] + 3.6] if len(L) > 6 else []) + ([L[8]["start"] + .2] if len(L) > 8 else []) + ([span[19][0]] if 19 in span else []):
        add(rumble(1.4, .006), t, .7)
    for sc in (13, 15, 17):
        if sc in span:
            a, b = span[sc]; add(crackle(b - a), a, .5)


def walk_steps(TL):
    bg = TL["bg"]; cfg = TL.get("walk") or {}
    def at(i):
        k = next((j for j, b in enumerate(bg) if b["scene"] == i), None)
        if k is None: return None
        return bg[k]["start"], (bg[k + 1]["start"] if k + 1 < len(bg) else TL["duration"])
    p1, p2 = cfg.get("p1", .5), cfg.get("p2", .13)
    a, b, c = at(12), at(13), at(14)
    w0 = a[0] + .6 if a else 1e9; w1 = b[1] if b else (a[1] if a else w0)
    f0 = c[0] if c else w1; f1 = c[1] - .6 if c else f0
    out = []; s = w0
    while s < w1: out.append((s, False)); s += p1
    s = f0
    while s < f1: out.append((s, True)); s += p2
    return out


def main(d):
    d = Path(d); TL = json.loads((d / "timeline.json").read_text())
    N = int(SR * TL["duration"]) + SR; mix = np.zeros(N)
    def add(x, t, g=1.0):
        i = int(t * SR); j = min(N, i + len(x)); mix[i:j] += x[:j - i] * g
    if TL.get("engine") == "world3d":
        world3d_cues(TL, add, N)
    else:
        for t, fast in walk_steps(TL):
            add(step(fast), t, .9)
    for b in TL["bg"][1:]:
        add(whoosh(), max(0, b["start"] - .25), .35)
    # faint outdoor air while outside (not in the mosque interior scene 15)
    air = lp(rng.standard_normal(N), .01) * 1.5
    inside = np.zeros(N)
    bg = TL["bg"]
    for k, b in enumerate(bg):
        if b["scene"] == 15 or (TL.get("engine") == "world3d" and b["scene"] in (13, 14, 15, 16, 17)):
            e = bg[k + 1]["start"] if k + 1 < len(bg) else TL["duration"]
            inside[int(b["start"] * SR):int(e * SR)] = 1
    inside = lp(inside, .0002)
    mix += air * (1 - inside) * .25
    mix = mix[:int(SR * TL["duration"])]
    import wave
    pk = np.max(np.abs(mix)) or 1; mix = mix / pk * .5
    with wave.open(str(d / "sfx.wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR); w.writeframes((mix * 32767).astype("<i2").tobytes())
    src = d / (d.name + ".mp4"); out = d / (d.name + "_sfx.mp4")
    # SFX about 20 dB under the voice, then the usual -15 LUFS loudness
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", str(src), "-i", str(d / "vo.wav"), "-i", str(d / "sfx.wav"),
                    "-filter_complex", "[2]loudnorm=I=-35:TP=-8[s];[1][s]amix=inputs=2:normalize=0,loudnorm=I=-15:TP=-1.5:LRA=7[a]",
                    "-map", "0:v:0", "-map", "[a]", "-c:v", "copy", "-c:a", "aac", "-b:a", "192k", "-ar", "48000", "-shortest", str(out)], check=True)
    print("wrote", out)


if __name__ == "__main__":
    main(sys.argv[1])
