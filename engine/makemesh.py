"""Sculpts smooth props (animals without facial features, hands, shoe) as signed distance fields -> engine/meshes.js. Run: python3 engine/makemesh.py
Units: metres, y up, facing +z. Animals never get eyes or a mouth (faceless rule, Adhil 2026-12-24)."""
import numpy as np, base64, json
from pathlib import Path
from skimage import measure
OUT = Path(__file__).parent / "meshes.js"; V = np.array
def cap(a, b, r1, r2=None, c=(1, 1, 1), sc=(1, 1, 1)): return ("cap", V(a, float), V(b, float), r1, r1 if r2 is None else r2, V(c, float), V(sc, float))
def ell(p, r, c=(1, 1, 1)): return ("ell", V(p, float), V(r, float), 0, 0, V(c, float), None)
def sd(P, q):
    if q[0] == "ell": k = np.linalg.norm((P - q[1]) / q[2], axis=-1); return (k - 1) * q[2].min() * np.where(k > 1, 1, 1)
    a, b = q[1], q[2]; s = q[6]; p, a2, b2 = P * s, a * s, b * s; d = b2 - a2; h = np.clip(((p - a2) @ d) / max(d @ d, 1e-9), 0, 1); return np.linalg.norm(p - a2 - h[..., None] * d, axis=-1) - (q[3] + (q[4] - q[3]) * h)
def build(parts, res, k):
    lo, hi = V([1e9] * 3), V([-1e9] * 3)
    for q in parts:
        for p in ([q[1] - q[2], q[1] + q[2]] if q[0] == "ell" else [q[1] - max(q[3], q[4]) * 1.3, q[2] - max(q[3], q[4]) * 1.3, q[1] + max(q[3], q[4]) * 1.3, q[2] + max(q[3], q[4]) * 1.3]): lo, hi = np.minimum(lo, p), np.maximum(hi, p)
    lo -= 3 * res; hi += 3 * res; ax = [np.arange(lo[i], hi[i], res) for i in range(3)]; P = np.stack(np.meshgrid(*ax, indexing="ij"), -1)
    def field(P):
        ds = np.stack([sd(P, q) for q in parts], -1); m = ds.min(-1, keepdims=True); w = np.exp(-(ds - m) / k); return m[..., 0] - k * np.log(w.sum(-1)), w
    f, _ = field(P); v, t, _, _ = measure.marching_cubes(f, 0, spacing=(res,) * 3); v += lo; e = res * .5
    n = np.stack([field(v + e * np.eye(3)[i])[0] - field(v - e * np.eye(3)[i])[0] for i in range(3)], -1); n /= np.linalg.norm(n, axis=1, keepdims=True)
    ds = np.stack([sd(v, q) for q in parts], -1); w = np.exp(-(ds - ds.min(-1, keepdims=True)) / (k * .45)); w /= w.sum(-1, keepdims=True); c = w @ np.stack([q[5] for q in parts]); return v, n, c, t
D, D2, D3 = (.72, .52, .32), (.86, .72, .52), (.42, .28, .18)
def dog(head):  # head: neck base -> head centre -> nose
    h, nz = head; ear = V(h, float); return [cap((0, .5, -.3), (0, .53, .2), .13, .155, D), ell((0, .5, .2), (.15, .19, .2), D), ell((0, .46, .02), (.12, .13, .26), D2), cap((0, .6, .3), h, .1, .095, D), ell(h, (.115, .11, .13), D), cap(h, nz, .07, .045, D2), ell(nz, (.035, .03, .03), (.2, .14, .12)),
        *[cap(ear + [s * .08, .05, -.03], ear + [s * .135, -.07, -.02], .035, .03, D3) for s in (-1, 1)], cap((0, .56, -.38), (0, .72, -.62), .04, .025, D), *[q for s in (-1, 1) for q in (cap((s * .085, .48, .24), (s * .085, .22, .23), .06, .042, D), cap((s * .085, .22, .23), (s * .085, .04, .25), .04, .036, D), ell((s * .085, .035, .28), (.048, .035, .07), D2), ell((s * .09, .46, -.3), (.075, .13, .12), D), cap((s * .09, .4, -.3), (s * .09, .22, -.38), .058, .038, D), cap((s * .09, .22, -.38), (s * .09, .04, -.33), .036, .034, D), ell((s * .09, .035, -.29), (.046, .035, .07), D2))]]
C, C2 = (.80, .60, .38), (.68, .47, .28)
camel = [ell((0, 1.45, 0), (.36, .38, .72), C), ell((0, 1.86, -.05), (.2, .34, .32), C2), ell((0, 1.42, .55), (.27, .33, .3), C), ell((0, 1.45, -.6), (.28, .32, .28), C), cap((0, 1.42, .78), (0, 1.38, 1.1), .19, .13, C), cap((0, 1.38, 1.1), (0, 1.75, 1.42), .13, .11, C), cap((0, 1.75, 1.42), (0, 2.12, 1.5), .11, .1, C), ell((0, 2.2, 1.56), (.115, .12, .17), C), cap((0, 2.18, 1.62), (0, 2.08, 1.86), .085, .07, C), *[cap((s * .08, 2.28, 1.46), (s * .11, 2.37, 1.43), .03, .018, C2) for s in (-1, 1)], cap((0, 1.5, -.85), (0, 1.05, -.98), .035, .03, C2)]
cleg = [cap((0, 0, 0), (0, -.58, .02), .13, .075, C), ell((0, -.6, .02), (.085, .09, .085), C2), cap((0, -.6, .02), (0, -1.12, 0), .06, .05, C), ell((0, -1.18, .05), (.1, .055, .13), C2)]
W1, W2 = (.95, .92, .85), (.32, .27, .24); r = np.random.default_rng(2)
sheep = [ell((0, .5, 0), (.22, .22, .36), W1), *[ell((.19 * np.cos(a) * (1 - .25 * abs(z)), .52 + .18 * np.sin(a), z * .3), (.085,) * 3, W1) for z in np.linspace(-1, 1, 6) for a in np.linspace(-.6, 3.74, 7)], cap((0, .62, .36), (0, .7, .46), .09, .085, W1), ell((0, .7, .52), (.075, .085, .13), W2), *[cap((s * .06, .74, .46), (s * .16, .7, .45), .026, .02, W2) for s in (-1, 1)], *[cap((s * .11, .34, z), (s * .11, .03, z), .036, .032, W2) for s in (-1, 1) for z in (.22, -.22)]]
# wolf (2027-01-02 reel "twomothers"): leaner and longer than the dog, head low, bushy tail; no eyes, no mouth
F1, F2, F3 = (.40, .37, .35), (.66, .60, .53), (.22, .20, .20)
wolf = [cap((0, .62, -.42), (0, .66, .28), .135, .17, F1), ell((0, .62, .28), (.165, .215, .22), F1), ell((0, .55, .1), (.125, .15, .32), F2), cap((0, .74, -.3), (0, .79, .3), .07, .1, F3), cap((0, .74, .36), (0, .8, .62), .14, .105, F1), ell((0, .72, .44), (.14, .15, .16), F2), ell((0, .81, .68), (.115, .105, .13), F1), cap((0, .79, .74), (0, .745, .95), .068, .04, F2), ell((0, .755, .985), (.032, .028, .026), (.12, .1, .1)),
    *[cap((s * .07, .88, .62), (s * .085, 1.0, .58), .042, .012, F3) for s in (-1, 1)], cap((0, .66, -.5), (0, .5, -.72), .05, .085, F1), cap((0, .5, -.72), (0, .34, -.86), .085, .025, F3),
    *[q for s in (-1, 1) for q in (ell((s * .1, .56, -.38), (.08, .16, .14), F1),)]]
wleg = [cap((0, 0, 0), (0, -.27, .02), .062, .042, F1), cap((0, -.27, .02), (0, -.5, -.01), .04, .034, F2), ell((0, -.525, .03), (.045, .034, .07), F2)]
S, SL = (.80, .58, .40), (.93, .90, .82)
def hand(curl, spread=1.):  # right forearm along +z, palm down (-y); thumb towards -x; curl 0 open .. 1 grip
    o = [cap((0, 0, -.95), (0, 0, -.1), .15, .11, S, (1, 1.12, 1)), ell((0, 0, .08), (.155, .075, .17), S)]
    for i, (x, l) in enumerate([(-.11, .27), (-.038, .31), (.038, .29), (.108, .23)]):
        p = V([x, 0, .2]); a = .1 + curl * .95; q = V([x * spread * 1.15, 0, 0])
        for j, f in enumerate((.42, .33, .25)): n = p + V([(q[0] - x) * .4, -np.sin(a) * l * f, np.cos(a) * l * f]); o.append(cap(p, n, .043 - .004 * j, .039 - .004 * j, S)); p = n; a += curl * .8 + .06
    p = V([-.12, -.01, .03]); a = [(-.09, -.03 - .05 * curl, .1), (-.03 + .06 * curl, -.03 - .07 * curl, .11)]
    for j, d in enumerate(a): n = p + V(d); o.append(cap(p, n, .05 - .006 * j, .044 - .006 * j, S)); p = n
    return o
L1, L2 = (.55, .33, .18), (.40, .23, .12)
shoe = [cap((-.02, .05, -.22), (0, .05, .2), .1, .115, L1, (1, 1.2, 1)), ell((0, .1, .22), (.11, .085, .15), L1), cap((0, .15, -.2), (0, .24, -.24), .095, .1, L2), cap((-.05, .16, -.12), (.05, .16, -.12), .09, .09, L1)]
CW, CS = (.97, .97, 1.0), (.66, .72, .86); rc = np.random.default_rng(11)
cloud = [ell((x, .75, z), (1.25, .62, .95), CS) for x, z in ((-2.6, 0), (-1.2, .5), (-1.1, -.6), (.4, .4), (.5, -.6), (2.0, .3), (2.1, -.5), (3.1, 0))] + [ell((x, y, z), (r0, r0 * .92, r0), CW) for x, y, z, r0 in ((-2.7, 1.25, .1, .95), (-1.5, 1.75, .25, 1.15), (-.2, 2.25, 0, 1.35), (1.1, 2.0, .2, 1.2), (2.3, 1.45, .1, 1.05), (3.3, 1.05, 0, .7), (-3.6, .95, 0, .65), (-.7, 1.6, .95, .9), (.7, 1.55, 1.0, .95), (-2.0, 1.3, .8, .7), (1.9, 1.25, .85, .75), (-.7, 1.7, -.95, .9), (.8, 1.7, -.95, .95), (-2.0, 1.4, -.8, .75), (2.0, 1.3, -.85, .8))]
G1, G2, G3 = (.26, .46, .15), (.36, .56, .20), (.18, .36, .13)
bush = [ell((0, .36, 0), (.3, .3, .3), G3)] + [ell((np.cos(a) * q, .2 + h, np.sin(a) * q), (.13, .11, .13), (G1, G2, G3)[i % 3]) for i, (a, q, h) in enumerate([(i * 2.4, .33 * np.sqrt(max(.02, 1 - ((i / 33) * 1.0) ** 2)), .55 * i / 33) for i in range(34)])] + [cap((0, 0, 0), (0, .2, 0), .05, .05, (.42, .28, .16))]
J = {"cloud": (cloud, .09, .13), "bush": (bush, .036, .022), "dog": (dog(((0, .82, .42), (0, .77, .62))), .018, .03), "dogdrink": (dog(((0, .47, .6), (0, .36, .76))), .018, .03), "camel": (camel, .04, .05), "camelleg": (cleg, .03, .03), "sheep": (sheep, .022, .02), "handopen": (hand(.12), .015, .014), "handcup": (hand(.42, .8), .015, .014), "handgrip": (hand(1., .9), .015, .014), "shoe": (shoe, .014, .02), "wolf": (wolf, .018, .03), "wolfleg": (wleg, .015, .02)}
o = {}
for name, (p, res, k) in J.items():
    v, n, c, t = build(p, res, k); b = lambda a, ty: base64.b64encode(a.astype(ty).tobytes()).decode(); m = np.abs(v).max(); o[name] = {"s": float(m), "p": b(v / m * 32767, "<i2"), "n": b(n * 127, "i1"), "c": b(np.clip(c, 0, 1) * 255, "u1"), "i": b(t[:, ::-1] if ((np.cross(v[t[:, 1]] - v[t[:, 0]], v[t[:, 2]] - v[t[:, 0]]) * n[t[:, 0]]).sum() < 0) else t, "<u4")}; print(name, len(v), len(t))
OUT.write_text("window.MESHES=" + json.dumps(o) + ";"); print(OUT.stat().st_size // 1024, "KB")
