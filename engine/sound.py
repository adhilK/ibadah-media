#!/usr/bin/env python3
"""Sound bed for the story reels: python3 engine/sound.py work/<dir>
Writes <name>_hum.mp4 (voice + effects + a soft hum of voices, no instruments) and <name>_fx.mp4 (voice + effects only).
script "cues": [{"bg": 24, "k": "puff", "at": .5, "g": 1}], "hum": {"mute": [28], "lift": [34, 37]}. Everything is synthesized here."""
import json, subprocess, sys, wave
from pathlib import Path
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
SR = 48000; R = np.random.default_rng(5)
def bp(x, a, b, o=2): return sosfilt(butter(o, [a, b], "band", fs=SR, output="sos"), x)
def lp(x, a, o=2): return sosfilt(butter(o, a, "low", fs=SR, output="sos"), x)
def T(s): return np.arange(int(SR * s)) / SR
def noise(s): return R.standard_normal(int(SR * s))
def ex(t, a, d): return np.minimum(1, t / a) * np.exp(-t / d)
def step(): t = T(.2); return lp(noise(.2), 260) * ex(t, .004, .035) * 3 + bp(noise(.2), 900, 3200) * ex(t, .002, .018) * .5
def clink(f=1850): t = T(.6); return sum(a * np.sin(2 * np.pi * f * k * t) * np.exp(-t / d) for k, a, d in ((1, .5, .13), (2.32, .3, .07), (3.85, .2, .04), (.52, .3, .06))) * np.minimum(1, t / .001) + lp(noise(.6), 500) * ex(t, .002, .03) * 1.5
def rustle(s=.6): t = T(s); return bp(noise(s), 1400, 6500) * np.sin(np.pi * t / s) ** 2 * (.6 + .4 * np.sin(2 * np.pi * 9 * t + R.random() * 6)) * .5
def knock(): t = T(.25); return (np.sin(2 * np.pi * 175 * t) * np.exp(-t / .03) + lp(noise(.25), 900) * ex(t, .001, .015) * 1.6)
def puff(): t = T(.7); return bp(noise(.7), 350, 2600) * (np.minimum(1, t / .03) * np.exp(-t / .12)) * 1.6 + lp(noise(.7), 160) * ex(t, .01, .12) * 3
def thump(): t = T(1.4); return np.sin(2 * np.pi * (46 * t + 7 * (1 - np.exp(-t / .07)))) * ex(t, .004, .35) * 1.6
def whoosh(s=.55): t = T(s) / s; x = noise(s); return (bp(x, 250, 900) * (1 - t) + bp(x, 900, 3600) * t) * np.sin(np.pi * t) ** 2 * .9
def cricket(s): 
    t = T(s); y = np.zeros(len(t)); q = R.random()
    while q < s - .3:
        for k in range(3): i = int((q + k * .042) * SR); e = T(.03); y[i:i + len(e)] += np.sin(2 * np.pi * 4350 * e) * np.sin(np.pi * e / .03) ** 2
        q += .62 + R.random() * .5
    return y * np.minimum(1, np.minimum(t, s - t) / .4)
def birds(s):
    y = np.zeros(int(SR * s)); q = .1
    while q < s - .4:
        for k in range(R.integers(2, 5)): e = T(.07); f = 2700 + 900 * R.random(); i = int((q + k * .11) * SR); w = np.sin(2 * np.pi * (f * e + 5200 * e ** 2)) * np.sin(np.pi * e / .07) ** 2; j = min(len(y), i + len(w)); y[i:j] += w[:j - i]
        q += .9 + R.random() * .8
    return y
def eat(): t = T(.22); return bp(noise(.22), 500, 2400) * ex(t, .02, .05) * .8
def tick(): t = T(.12); return bp(noise(.12), 2500, 7000) * ex(t, .001, .008)
def dig(): t = T(.45); return bp(noise(.45), 500, 3000) * ex(t, .03, .09) * 1.3 + lp(noise(.45), 300) * ex(t, .01, .06) * 2
def rain(s):
    """many small soft drops, not a noise bed"""
    y = np.zeros(int(SR * s)); t = T(.05)
    for q in np.sort(R.random(int(s * 70))) * (s - .06): f = 900 + 2600 * R.random(); w = (np.sin(2 * np.pi * f * t) * .5 + bp(noise(.05), 1500, 6000) * .5) * ex(t, .001, .007) * (.3 + .7 * R.random()); i = int(q * SR); y[i:i + len(w)] += w
    return y * np.minimum(1, np.minimum(T(s)[:len(y)], s - T(s)[:len(y)]) / .4)
def stream(s):
    """small water: rising 'blips'"""
    y = np.zeros(int(SR * s)); q = .02
    while q < s - .15: e = T(.03 + .06 * R.random()); f = 380 + 900 * R.random(); w = np.sin(2 * np.pi * (f * e + f * 3.5 * e ** 2)) * np.sin(np.pi * e / e[-1]) ** 2 * (.3 + .7 * R.random()); i = int(q * SR); y[i:i + len(w)] += w; q += .03 + .09 * R.random()
    return y * np.minimum(1, np.minimum(T(s)[:len(y)], s - T(s)[:len(y)]) / .3)
K = dict(dig=dig, step=step, clink=clink, rustle=rustle, knock=knock, puff=puff, thump=thump, whoosh=whoosh, eat=eat, bowl=lambda: clink(1150), tick=tick)
def hum(D):
    """wordless 'mm / oo' of a small group: every note = 5 slightly detuned throats, shaped by vocal formants, slow swells"""
    prog = [(110., 164.81, 220., 261.63), (87.31, 174.61, 220., 261.63), (98., 146.83, 196., 246.94), (110., 164.81, 196., 246.94)]; L = 6.4; n = int(SR * D); out = np.zeros((2, n))
    for b in range(int(D / L) + 1):
        for vi, f0 in enumerate(prog[b % 4]):
            s = L + 2.6; t = T(s); env = np.sin(np.pi * np.clip(t / s, 0, 1)) ** 1.1
            for v in range(5):
                vib = 1 + .0032 * np.sin(2 * np.pi * (4.7 + .5 * R.random()) * t + 6 * R.random()) * np.minimum(1, t / 1.5) + .0016 * lp(R.standard_normal(len(t)), 3) * 60; ph = 2 * np.pi * np.cumsum(f0 * (1 + .0045 * (R.random() - .5) * 2) * vib) / SR + 6 * R.random(); x = np.zeros(len(t))
                for h in range(1, 13):
                    f = f0 * h; g = h ** -1.15 * (1.3 * np.exp(-((f - 330) / 190) ** 2) + .55 * np.exp(-((f - 780) / 170) ** 2) + .05 * np.exp(-((f - 2350) / 300) ** 2) + .16 * (f < 260)); x += g * np.sin(h * ph)
                x = x * env * (.5 if vi == 0 else .34) * (1 + .1 * lp(R.standard_normal(len(t)), 2) * 70); p = .2 + .6 * R.random(); i = int((b * L - 1.3) * SR); a, e = max(0, i), min(n, i + len(x))
                if e > a: out[0, a:e] += x[a - i:e - i] * np.sqrt(1 - p); out[1, a:e] += x[a - i:e - i] * np.sqrt(p)
    t = T(2.6); ir = np.stack([R.standard_normal(len(t)) * np.exp(-t / .55) for _ in (0, 1)]); ir = np.stack([lp(q, 2600) for q in ir]); wet = np.stack([fftconvolve(out[k], ir[k])[:n] for k in (0, 1)]); return out / out.std() + .75 * wet / wet.std()
def main(d):
    d = Path(d); TL = json.loads((d / "timeline.json").read_text()); S = json.loads((d / "script.json").read_text()); D = TL["duration"]; n = int(SR * D); w = wave.open(str(d / "vo.wav")); vo = np.frombuffer(w.readframes(w.getnframes()), "<i2").astype(float) / 32768; vo = vo.reshape(-1, w.getnchannels()).mean(1); vo = np.pad(vo, (0, max(0, n - len(vo))))[:n]
    sp = {}; bg = TL["bg"]
    for k, b in enumerate(bg): e = bg[k + 1]["start"] if k + 1 < len(bg) else D; sp.setdefault(b["scene"], [b["start"], e])[1] = e
    fx = np.zeros(n)
    def add(x, t, g):
        i = max(0, int(t * SR)); j = min(n, i + len(x)); fx[i:j] += x[:j - i] * g
    for c in S.get("cues", []):
        a, e = sp[c["bg"]]; q = a + c.get("at", 0) if "u" not in c else a + (e - a) * c["u"]; g = c.get("g", 1.)
        if c["k"] in ("cricket", "birds", "rain", "stream"): add({"cricket": cricket, "birds": birds, "rain": rain, "stream": stream}[c["k"]](min(D, c.get("len", e - q)) if c.get("len") else e - q), q, g * .16); continue
        while True:
            add(K[c["k"]](), q, g); q += c.get("every", 1e9)
            if q > a + c.get("to", e - a): break
    rv = np.sqrt((vo[np.abs(vo) > .02] ** 2).mean()); room = T(.5); ir = lp(R.standard_normal(len(room)) * np.exp(-room / .09), 4200); wet = fftconvolve(fx, ir)[:n]; fx = fx + .35 * wet / (np.abs(wet).max() + 1e-9) * np.abs(fx).max(); fx *= rv / (np.sqrt((fx[np.abs(fx) > .01] ** 2).mean()) + 1e-9) * 10 ** (-25 / 20); fx = np.clip(fx, -.12, .12)
    H = S.get("hum", {}); g = np.ones(n) * 1.; t = np.arange(n) / SR
    for b, k in [(b, .0) for b in H.get("mute", [])] + [(b, 1.7) for b in H.get("lift", [])]: a, e = sp[b]; g[(t >= a) & (t < e)] = k
    m = int(.5 * SR); g = np.convolve(np.pad(g, m, "edge"), np.hanning(m) / np.hanning(m).sum(), "same")[m:-m]; v = np.sqrt(lp(vo ** 2, 3).clip(0)); duck = 1 - .38 * np.clip(v / (np.percentile(v, 90) + 1e-9), 0, 1); fade = np.minimum(1, t / 1.2) * np.minimum(1, (D - t) / 2.5); hm = hum(D); hm *= rv * 10 ** (-22 / 20) / hm.std() * (g * duck * fade)
    src = d / f"{d.name}.mp4"
    for tag, y in (("hum", np.stack([vo + fx + hm[0], vo + fx + hm[1]])), ("fx", np.stack([vo + fx] * 2))):
        y = np.tanh(y * .98 / .95) * .95; f = d / f"{tag}.wav"
        with wave.open(str(f), "wb") as q: q.setnchannels(2); q.setsampwidth(2); q.setframerate(SR); q.writeframes((np.clip(y.T, -1, 1) * 32767).astype("<i2").tobytes())
        if src.exists(): subprocess.run(["ffmpeg", "-nostdin", "-y", "-v", "error", "-i", str(src), "-i", str(f), "-map", "0:v:0", "-map", "1:a:0", "-c:v", "copy", "-af", "loudnorm=I=-15:TP=-1.5:LRA=9", "-ar", "48000", "-c:a", "aac", "-b:a", "192k", "-shortest", "-movflags", "+faststart", str(d / f"{d.name}_{tag}.mp4")], check=True); print("wrote", d / f"{d.name}_{tag}.mp4")
if __name__ == "__main__": main(sys.argv[1])
