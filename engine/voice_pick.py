"""Prosody measures for picking the most natural one-take narration (Adhil 2026-12-21: wants the lively "voice B" take,
not the flat/robotic ones). expressiveness = pitch movement (semitone std of voiced frames) + pause variety."""
import numpy as np, librosa


def measure(path):
    y, sr = librosa.load(str(path), sr=16000)
    f0, vflag, _ = librosa.pyin(y, fmin=70, fmax=300, sr=sr, frame_length=1024, hop_length=160)
    f = f0[vflag & ~np.isnan(f0)]
    st = 12 * np.log2(f / np.median(f))
    # local pitch movement: std of semitone deltas over ~0.1 s windows (flat delivery -> small)
    d = np.abs(np.diff(st[::10])) if len(st) > 20 else np.array([0])
    words_s = None
    return {"st_std": float(np.std(st)), "move": float(np.mean(d)), "dur": len(y) / sr}
