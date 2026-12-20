"""Cut a one-take narration into its script lines (Adhil 2026-12-20: "use voice B but line by line").
The same lines are also voiced one by one (cheap reference takes). Their concatenation has known line boundaries;
MFCC + DTW maps those boundaries onto the one take, and each cut snaps to the nearest pause there."""
import numpy as np, librosa


def _feat(y, sr):
    m = librosa.feature.mfcc(y=y, sr=sr, n_mfcc=20, hop_length=160, n_fft=512)[1:]
    return (m - m.mean(1, keepdims=True)) / (m.std(1, keepdims=True) + 1e-6)


def cut_points(take_wav, line_wavs, silences):
    y, sr = librosa.load(str(take_wav), sr=16000)
    refs = [librosa.load(str(f), sr=16000)[0] for f in line_wavs]
    bounds_ref = np.cumsum([len(r) for r in refs])[:-1] / 160  # frame index of each line end in the reference
    A = _feat(np.concatenate(refs), sr); B = _feat(y, sr)
    _, wp = librosa.sequence.dtw(X=A, Y=B, metric="cosine")
    wp = wp[::-1]
    n = len(y) / sr; out = []
    mids = [((a + b) / 2, b - a) for a, b in silences if a > 0.05 and b < n - 0.05]
    for br in bounds_ref:
        j = wp[np.argmin(np.abs(wp[:, 0] - br)), 1] * 160 / sr
        cand = [(abs(m - j) - 0.25 * w, m) for m, w in mids if not out or m > out[-1] + 0.4]
        out.append(min(cand)[1] if cand and min(cand)[0] < 0.8 else j)
    return out
