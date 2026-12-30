"""Procedural, tileable materials for engine/world.js -> engine/tex/*.jpg (albedo) and *_n.jpg (normal). Run once: python3 engine/maketex.py"""
import numpy as np
from pathlib import Path
from PIL import Image
from scipy import ndimage as ni
from scipy.spatial import cKDTree
OUT = Path(__file__).parent / "tex"; OUT.mkdir(exist_ok=True); N = 1024
R = np.random.default_rng(7)
def fbm(n=N, beta=1.8, lo=1, hi=None, seed=0, ax=1., ay=1.):
    r = np.random.default_rng(seed); f = np.fft.fftfreq(n) * n; X, Y = np.meshgrid(f * ax, f * ay); k = np.hypot(X, Y); k[0, 0] = 1
    a = k ** -beta; a[(k < lo)] = 0
    if hi: a[k > hi] = 0
    z = np.fft.ifft2(np.fft.fft2(r.standard_normal((n, n))) * a).real; z -= z.mean(); return z / (z.std() + 1e-9)
def u(z): return np.clip(z * .22 + .5, 0, 1)
def st(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def warp(z, d, s): Y, X = np.mgrid[0:N, 0:N].astype(float); return ni.map_coordinates(z, [Y + d * fbm(seed=s, beta=2), X + d * fbm(seed=s + 1, beta=2)], order=1, mode="wrap")
def voro(cells, seed, sx=1., sy=1.):
    r = np.random.default_rng(seed); g = int(cells ** .5); p = np.array([[(i + r.random()) / g, (j + r.random()) / g] for i in range(g) for j in range(g)]) * N
    P = np.concatenate([p + [a * N, b * N] for a in (-1, 0, 1) for b in (-1, 0, 1)]); Y, X = np.mgrid[0:N, 0:N].astype(float)
    X = X + 14 * fbm(seed=seed + 5, beta=2, lo=3); Y = Y + 14 * fbm(seed=seed + 6, beta=2, lo=3)
    d, i = cKDTree(P * [sx, sy]).query(np.stack([X.ravel() * sx, Y.ravel() * sy], 1), k=2); return d[:, 0].reshape(N, N), d[:, 1].reshape(N, N), (i[:, 0] % len(p)).reshape(N, N), len(p)
def col(stops, t): t = np.clip(t, 0, 1); xs = np.linspace(0, 1, len(stops)); c = np.array([[int(s[i:i + 2], 16) for i in (1, 3, 5)] for s in stops], float); return np.stack([np.interp(t, xs, c[:, k]) for k in range(3)], -1)
def save(name, rgb, h, k=2.5, ao=True):
    if ao: c = h - ni.gaussian_filter(h, 10, mode="wrap"); rgb = rgb * (1 + np.clip(c / (h.std() + 1e-6) * .16, -.45, .25))[..., None]
    Image.fromarray(np.clip(rgb, 0, 255).astype("uint8")).save(OUT / f"{name}.jpg", quality=90)
    h = ni.gaussian_filter(h, .8, mode="wrap"); gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * k * 8; gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * k * 8
    n = np.stack([-gx, gy, np.ones_like(h)], -1); n /= np.linalg.norm(n, axis=-1, keepdims=True); Image.fromarray(((n * .5 + .5) * 255).astype("uint8")).save(OUT / f"{name}_n.jpg", quality=90); print(name)

def sand():
    a, b, g = fbm(seed=1, beta=2.2), fbm(seed=2, beta=.5, lo=60), fbm(seed=3, beta=1.4, lo=6); rip = np.sin((np.mgrid[0:N, 0:N][0] / N * 2 * np.pi * 26) + 2.5 * fbm(seed=4, beta=2)) * .5
    peb = st(2.3, 2.9, ni.gaussian_filter(fbm(seed=9, beta=.2, lo=90), 1.6, mode="wrap") * 2.1)
    h = .16 * a + .05 * b + .12 * g + .1 * rip * u(fbm(seed=8, beta=2)) + .5 * peb
    c = col(["#c08a50", "#d2a067", "#dcae76", "#e6bd88"], u(.6 * a + .7 * g + .45 * b)); c = c * (1 - .35 * peb[..., None]); save("sand", c, h, 1.6)
def dirt():
    a, b, g = fbm(seed=11, beta=2), fbm(seed=12, beta=.6, lo=40), fbm(seed=13, beta=1.3, lo=8); s = np.maximum(0, g - 1.2); h = .2 * a + .12 * b + .3 * g + .5 * s
    save("dirt", col(["#5d3d22", "#8a5c33", "#a97846", "#c2935c"], u(.7 * a + .6 * g + .5 * b)), h, 1.6)
def mud():
    d1, d2, i, n = voro(90, 21); e = d2 - d1; cr = st(1, 6 + 2 * fbm(seed=24, beta=1.5), e); D1, D2, _, _ = voro(700, 22); fine = st(.5, 3, D2 - D1); m = u(fbm(seed=23, beta=2)); fine = 1 - (1 - fine) * st(.42, .6, m) * .7
    g = fbm(seed=25, beta=1.3, lo=6); h = 1.0 * cr + .35 * fine + .18 * g + .25 * np.random.default_rng(3).random(n)[i]
    c = col(["#9a6c46", "#c08e62", "#d3a577", "#e2bb8f"], u(.8 * fbm(seed=26, beta=1.8) + .5 * g)); c = c * (.5 + .5 * cr * (.7 + .3 * fine))[..., None]; save("mud", c, h, 1.3)
def blocks(name, rows, cols, stops, seed, rough=1., gapc=.42):
    r = np.random.default_rng(seed); Y, X = np.mgrid[0:N, 0:N].astype(float); X = X + 3 * fbm(seed=seed, beta=1.8, lo=4); Y = Y + 3 * fbm(seed=seed + 1, beta=1.8, lo=4)
    rh = N / rows; row = np.floor(Y / rh).astype(int) % rows; fy = (Y / rh) % 1; off = r.random(rows)[row]; w = N / cols; xx = X / w + off * 1.0 + .5 * (row % 2); cx = np.floor(xx).astype(int) % cols; fx = xx % 1
    dx = np.minimum(fx, 1 - fx) * w; dy = np.minimum(fy, 1 - fy) * rh; e = np.minimum(dx, dy); ed = st(1.5, 9, e); idv = r.random((rows, cols))[row, cx]; idh = r.random((rows, cols))[row, cx]
    g = fbm(seed=seed + 3, beta=1.5, lo=5); f = fbm(seed=seed + 4, beta=.8, lo=30); h = 1.1 * ed + rough * (.3 * g + .12 * f) + .35 * idh
    c = col(stops, .25 + .5 * idv + .16 * g + .06 * f); save(name, c * (gapc + (1 - gapc) * ed)[..., None], h, 1.4)
def rubble():
    d1, d2, i, n = voro(190, 41, .55, 1.25); e = d2 - d1; ed = st(1, 9, e); r = np.random.default_rng(5); v = r.random(n)[i]; q = r.random(n)[i]; g = fbm(seed=43, beta=1.5, lo=5)
    h = 1.5 * ed * (.6 + .5 * q) + .3 * g; c = col(["#6d5238", "#a07c55", "#bd9a6e", "#8f7a66", "#cdb086"], v * .9 + .12 * g); save("rubble", c * (.2 + .8 * ed)[..., None], h, 1.4)
def rock():
    g = fbm(seed=51, beta=2); rg = 1 - np.abs(fbm(seed=52, beta=1.7, lo=3)); f = fbm(seed=53, beta=1.2, lo=12); h = .5 * g + .6 * rg + .25 * f
    save("rock", col(["#6e4a30", "#a3744a", "#c59463", "#ddb485"], u(.9 * g + .5 * rg - .3 + .4 * f)), h, 1.6)
def wood():
    Y, X = np.mgrid[0:N, 0:N].astype(float); k = 6; w = N / k; p = np.floor(X / w).astype(int); fx = (X / w) % 1; r = np.random.default_rng(6); gr = fbm(seed=61, beta=1.6, ax=.12 * 8, ay=6.); gr = np.stack([np.roll(gr[:, x], int(r.integers(0, N)) if x % int(w) == 0 else 0) for x in range(N)], 1) if False else gr
    fine = fbm(seed=62, beta=1., ax=.6, ay=9., lo=8); e = np.minimum(fx, 1 - fx) * w; ed = st(1, 7, e); h = .9 * ed + .22 * gr + .2 * fine
    save("wood", col(["#3f2614", "#6b4325", "#8c5c35", "#a97648"], u(.8 * gr + .7 * fine) * .75 + .25 * r.random(k)[np.clip(p, 0, k - 1)]) * (.25 + .75 * ed)[..., None], h, 1.4)
def bark():
    Y, X = np.mgrid[0:N, 0:N].astype(float); y = Y + 26 * np.abs(((X / N * 12) % 1) - .5) * 2 + 6 * fbm(seed=71, beta=1.8, lo=3); f = (y / N * 16) % 1; v = fbm(seed=72, beta=1.2, ax=5, ay=.8, lo=8); h = 1.4 * f ** 1.5 + .25 * v
    save("bark", col(["#3a2817", "#6d4d2e", "#94704a", "#b48d62"], .15 + .6 * f + .12 * v), h, 1.5)
def thatch():
    z = np.zeros((N, N)); 
    for s in range(5): z = np.maximum(z, u(fbm(seed=80 + s, beta=.9, ax=7, ay=.35, lo=10)) + .1 * s * 0)
    lay = (np.mgrid[0:N, 0:N][0] / N * 5 + .06 * fbm(seed=88, beta=1, ay=.3, ax=3)) % 1; h = 1.2 * z + .8 * lay; save("thatch", col(["#5c4119", "#9a7230", "#c99c4c", "#e6c47a"], z * 1.0 * (.55 + .45 * lay)), h, 1.3)
def cloth():
    Y, X = np.mgrid[0:N, 0:N]; w = np.sin(X / N * 2 * np.pi * 128) * np.sin(Y / N * 2 * np.pi * 128); g = fbm(seed=91, beta=1.8, ax=3, ay=.6); c = np.full((N, N, 3), 240.) * (1 + .03 * w + .035 * g)[..., None]; save("cloth", c, .12 * w + .1 * g, 1., ao=False)
def grass():
    a, b = fbm(seed=95, beta=2), fbm(seed=96, beta=.8, lo=20); save("grass", col(["#38491c", "#5a7028", "#7d8f38", "#a3a853"], u(.7 * a + .7 * b)), .3 * a + .3 * b, 1.6)
def rug():
    im = np.zeros((N, N, 3)); Y, X = (np.mgrid[0:N, 0:N] / N - .5) * 2; pal = [np.array(x, float) for x in ([150, 45, 38], [233, 205, 150], [40, 70, 105], [196, 120, 60])]; m = np.maximum(abs(X), abs(Y)); im[:] = pal[0]
    r = np.hypot(X, Y); th = np.arctan2(Y, X); im[r < .62 + .05 * np.cos(12 * th)] = pal[1]; im[r < .55 + .05 * np.cos(12 * th)] = pal[2]; im[r < .36 + .05 * np.cos(8 * th)] = pal[1]; im[r < .3 + .05 * np.cos(8 * th)] = pal[3]; im[r < .14] = pal[1]
    im[m > .8] = pal[1]; im[m > .83] = pal[2]; dz = (m > .84) & (m < .95) & ((abs(((X + Y) * 9) % 1 - .5) + 0 * r) < .22); im[dz] = pal[1]; im[m > .96] = pal[0]; w = np.sin(Y * np.pi * 180); save("rug", im * (1 + .05 * w + .05 * fbm(seed=99, beta=1.2, lo=8))[..., None], .15 * w, 1., ao=False)
def plaster():
    """old lime plaster over brick: smooth cream coat, stains, hairline cracks, patches fallen off showing brick"""
    g = fbm(seed=201, beta=2.1); f = fbm(seed=202, beta=1.1, lo=20); st1 = fbm(seed=203, beta=1.7, lo=3); d1, d2, _, _ = voro(40, 204); crk = 1 - st(.6, 2.6, d2 - d1); crk *= st(.35, .7, u(fbm(seed=205, beta=2)))
    hole = st(1.38, 1.5, fbm(seed=206, beta=2.0, lo=2) + .16 * f); lip = st(1.2, 1.38, fbm(seed=206, beta=2.0, lo=2) + .16 * f) * (1 - hole); Y, X = np.mgrid[0:N, 0:N].astype(float); row = np.floor(Y / 64).astype(int); fx = (X / 128 + .5 * (row % 2)) % 1; fy = (Y / 64) % 1; ed = st(1, 7, np.minimum(np.minimum(fx, 1 - fx) * 128, np.minimum(fy, 1 - fy) * 64))
    c = col(["#b08a62", "#d3b58d", "#e6cda6", "#f0dcb9"], u(.7 * g + .35 * st1 + .25 * f) * 1.05); c = c * (1 - .16 * st(.6, 1.8, st1))[..., None]; c = c * (1 - .4 * crk)[..., None]; b = col(["#7d4a30", "#a0623f", "#b9805a"], u(f + .6 * g)) * (.45 + .55 * ed)[..., None]; c = c * (1 - hole[..., None]) + b * hole[..., None]; c = c * (1 + .12 * lip)[..., None]
    save("plaster", c, 1.1 * (1 - hole) + .3 * hole * ed + .22 * g + .1 * f - .35 * crk, 1.5)
def lime():
    """smooth limewash: soft brush clouds, a few hairline cracks, no bricks (2026-12-30)"""
    a, b, f = fbm(seed=301, beta=2.1), fbm(seed=302, beta=1.5, ax=2.2, ay=.8, lo=4), fbm(seed=303, beta=.8, lo=30); crk = st(.035, .0, np.abs(fbm(seed=304, beta=1.7, lo=2) - .55)) * st(.6, 1.1, fbm(seed=305, beta=2))
    save("lime", col(["#dcc9a8", "#ecdfc4", "#f5ecd8", "#fbf5e6"], u(.7 * a + .55 * b + .25 * f)) * (1 - .3 * crk)[..., None], .25 * b + .12 * f - .4 * crk, 1.2)
def zig(X, n, amp): return amp * (2 * np.abs((X * n) % 1 - .5) - .5)
def weave(name, bands, seed=0, n=8):
    """flat-woven striped rug: bands = [(height share, ground, motif, kind)], tileable in x"""
    Y, X = np.mgrid[0:N, 0:N] / N; S = 128; qx = np.floor(X * S) / S; qy = np.floor(Y * S) / S; im = np.zeros((N, N, 3)); tot = sum(b[0] for b in bands); y0 = 0.
    h2 = lambda q: np.array([int(q[i:i + 2], 16) for i in (1, 3, 5)], float)
    for w, a, b, k in bands:
        w = w / tot; m = (qy >= y0 - 1e-9) & (qy < y0 + w - 1e-9); v = (qy - y0) / w; p = (qx * n) % 1; d = np.abs(p - .5) * 2; r = np.abs(v - .5) * 2
        q = {"plain": np.zeros_like(X, bool), "dia": (d + r < .92) & ~((d + r < .62) & (d + r > .34)), "zig": np.abs(v - .5 - .5 * (d - .5)) < .17, "tri": v > d * .9 + .05, "chk": ((np.floor(qx * n * 4) + np.floor(v * 3)) % 2 == 0), "x": (np.abs(d - r) < .2) | (d + r < .3)}[k]
        im[m] = h2(a); im[m & q] = h2(b); y0 += w
    th = np.sin(X * 2 * np.pi * 256) * .5 + np.sin(Y * 2 * np.pi * 128) * .5; g = fbm(seed=220 + seed, beta=1.6, lo=3); save(name, im * (1 + .07 * th + .06 * g)[..., None], .22 * th + .05 * g, 1., ao=False)
def sadu(): weave("sadu", [(3, "#1f4a40", "#ead9b4", "dia"), (1, "#ead9b4", "#1c2b2a", "chk"), (1.6, "#b5562f", "#ead9b4", "zig"), (.7, "#1c2b2a", "#1c2b2a", "plain"), (3, "#c8923c", "#1f4a40", "x"), (.7, "#1c2b2a", "#1c2b2a", "plain"), (1.6, "#b5562f", "#ead9b4", "tri"), (1, "#ead9b4", "#1c2b2a", "chk")])
def kilim(): weave("kilim", [(2, "#e9dcc0", "#4f6b5e", "zig"), (.6, "#4f6b5e", "#4f6b5e", "plain"), (2.4, "#d9c39a", "#a34f2e", "dia"), (.6, "#a34f2e", "#a34f2e", "plain"), (2, "#e9dcc0", "#2d4a57", "x"), (.8, "#2d4a57", "#e9dcc0", "chk")], 1, 6)
def coil():
    """round coiled palm-leaf mat, alpha outside the circle is handled by the geometry (disc uv)"""
    Y, X = (np.mgrid[0:N, 0:N] + .5) / N * 2 - 1; r = np.hypot(X, Y); th = np.arctan2(Y, X); k = r * 19; ri = np.floor(k); fr = k % 1; nseg = np.maximum(6, np.round(ri * 6.3)); a = (th / (2 * np.pi) * nseg + .5 * (ri % 2)) % 1; e = np.minimum(np.minimum(a, 1 - a) * 2.2, np.minimum(fr, 1 - fr) * 3); ed = st(.02, .6, e)
    c = col(["#b98a45", "#d8ad63", "#ecc986"], .5 + .3 * fbm(seed=231, beta=1.2, lo=6) * .5); ring = np.isin(ri, [4, 5, 9, 13, 14, 17]); alt = ring & ((np.floor(th / (2 * np.pi) * nseg) % 4) < np.where(np.isin(ri, [9, 17]), 4, 2)); c[alt] = c[alt] * 0 + np.array([44., 92, 78]); c[ri == 11] = np.array([172., 84, 46]); save("coil", c * (.42 + .58 * ed)[..., None], .9 * ed, 1.4)
def paint():
    """old painted planks, near white so the material colour tints it; chips show wood"""
    Y, X = np.mgrid[0:N, 0:N].astype(float); w = N / 5; fx = (X / w) % 1; ed = st(1, 8, np.minimum(fx, 1 - fx) * w); gr = fbm(seed=241, beta=1.4, ax=1., ay=7., lo=5); ch = st(1.35, 1.6, fbm(seed=242, beta=1.3, ax=1.6, ay=.5, lo=6)); c = np.full((N, N, 3), 232.) * (1 + .07 * gr)[..., None]; c = c * (1 - ch[..., None]) + np.array([150., 105, 78]) * ch[..., None]; save("paint", c * (.3 + .7 * ed)[..., None], .9 * ed + .1 * gr - .35 * ch, 1.3)
def earth():
    a, b, g = fbm(seed=251, beta=2.1), fbm(seed=252, beta=.7, lo=40), fbm(seed=253, beta=1.4, lo=6); d1, d2, _, _ = voro(16, 254); crk = (1 - st(.4, 2.2, d2 - d1)) * st(.4, .75, u(fbm(seed=255, beta=2))); peb = st(2.5, 3, ni.gaussian_filter(fbm(seed=256, beta=.2, lo=90), 1.6, mode="wrap") * 2.1)
    save("earth", col(["#a98660", "#c6a47b", "#d8ba92", "#e5cda9"], u(.8 * a + .4 * g + .25 * b)) * (1 - .35 * crk - .2 * peb)[..., None], .2 * a + .1 * g + .05 * b - .5 * crk + .5 * peb, 1.4)
def frond():
    """palm frond, alpha in PNG: midrib with ~46 leaflets each side"""
    from PIL import ImageDraw; W, H = 512, 1024; S = 2; im = Image.new("RGBA", (W * S, H * S), (70, 100, 40, 0)); d = ImageDraw.Draw(im); r = np.random.default_rng(4)
    for i in range(54):
        t = i / 54; y = H * (1 - .02 - t * .93); ln = W * .47 * (np.sin(np.pi * min(1, .12 + t * .95)) ** .7) * (.85 + .15 * r.random())
        for s in (-1, 1):
            a = .5 + .55 * t + r.normal(0, .06); x2, y2 = W / 2 + s * ln * np.cos(a * .7), y - ln * np.sin(a) * .8; w = 5.5 + 3 * (1 - t); c = np.array([[88, 128, 48], [110, 148, 58], [70, 108, 44], [140, 158, 72]][r.integers(0, 4)]) * (.8 + .3 * r.random())
            mx, my = (W / 2 + x2) / 2 + 0, (y + y2) / 2 - 6; d.polygon([(W / 2 * S, (y + w) * S), (mx * S, (my + w) * S), (x2 * S, y2 * S), (mx * S, (my - w) * S), (W / 2 * S, (y - w) * S)], fill=tuple(int(v) for v in c) + (255,))
    d.polygon([((W / 2 - 7) * S, H * S), ((W / 2 + 7) * S, H * S), ((W / 2 + 1) * S, H * .03 * S), ((W / 2 - 1) * S, H * .03 * S)], fill=(150, 140, 72, 255)); im = im.resize((W, H), Image.LANCZOS); im.save(OUT / "frond.png"); print("frond")
def tuft():
    from PIL import ImageDraw; W = 512; S = 2; im = Image.new("RGBA", (W * S, W * S), (110, 130, 50, 0)); d = ImageDraw.Draw(im); r = np.random.default_rng(8)
    for i in range(95):
        x = W / 2 + r.normal(0, 75); h = W * (.35 + .6 * r.random()) * np.exp(-((x - W / 2) / 190) ** 2); b = (x - W / 2) * .7 + r.normal(0, 45); c = np.array([[96, 120, 40], [138, 150, 56], [172, 172, 84], [74, 100, 34]][r.integers(0, 4)])
        pts = [(x - 5, W), (x - 3 + b * .3, W - h * .55), (x + b, W - h), (x + 4 + b * .3, W - h * .5), (x + 5, W)]; d.polygon([(p[0] * S, p[1] * S) for p in pts], fill=tuple(int(v) for v in c) + (255,))
    im.resize((W, W), Image.LANCZOS).save(OUT / "tuft.png"); print("tuft")
def sky(name, top, mid, hor, cl, sh, cover, sun=None, stars=0, seed=0):
    """equirect dome strip: u wraps, v = 0 (horizon) .. 1 (zenith); cumulus with flat bases, lit from upper right"""
    W, H = 2048, 1024; n = 2048; el = np.linspace(1, 0, H)[:, None] * np.ones((1, W)); c = np.where((el < .25)[..., None], col([hor, mid], (el / .25)), col([mid, top], (el - .25) / .75))
    big = fbm(n, 1.75, lo=3, seed=100 + seed)[:H]; det = fbm(n, 1.25, lo=14, seed=101 + seed)[:H]; env = st(.03, .16, el) * (1 - st(.5, .95, el)); z = big * .85 + det * .34; dn = st(cover, cover + .75, z) * env
    lit = z - np.roll(np.roll(z, 22, 0), -16, 1); lit = ni.gaussian_filter(lit, 4, mode="wrap"); L = np.clip(.62 + lit * .75 + .12 * det, 0, 1); cc = col([sh, cl, "#ffffff" if stars == 0 else cl], L); a = (dn * .97)[..., None]; c = c * (1 - a) + cc * a
    if stars:
        r = np.random.default_rng(3)
        for _ in range(stars): x, y, s = int(r.integers(2, W - 2)), int(r.integers(2, int(H * .85))), r.random() ** 4; g = 90 + 165 * s; c[y, x] += g; c[y, x + 1] += g * .5 * s; c[y + 1, x] += g * .5 * s
    Image.fromarray(np.clip(c, 0, 255).astype("uint8")).save(OUT / f"sky_{name}.jpg", quality=92); print("sky", name)
if __name__ == "__main__":
    import sys; only = sys.argv[1:]
    J = {"sand": sand, "dirt": dirt, "mud": mud, "sandstone": lambda: blocks("sandstone", 12, 6, ["#a87c4c", "#c79a63", "#dcb47c", "#e9c999"], 31), "brick": lambda: blocks("brick", 14, 7, ["#8f5233", "#b06f49", "#c58a62", "#d2a17a"], 35, 1.2), "rubble": rubble, "rock": rock, "wood": wood, "bark": bark, "thatch": thatch, "cloth": cloth, "grass": grass, "rug": rug, "plaster": plaster, "lime": lime, "sadu": sadu, "kilim": kilim, "coil": coil, "paint": paint, "earth": earth, "frond": frond, "tuft": tuft,
         "sky_day": lambda: sky("day", "#1c5fae", "#4a94d8", "#b9d9ea", "#f4f4f6", "#9db0c8", .25), "sky_golden": lambda: sky("golden", "#2f6fae", "#8db4c8", "#ffd9a0", "#ffe9c8", "#c79a86", .3, seed=4), "sky_dusk": lambda: sky("dusk", "#2a3a78", "#94648e", "#f7a56a", "#f0a88c", "#6a4f80", .3, seed=8), "sky_night": lambda: sky("night", "#071538", "#14306a", "#3a5a94", "#33508a", "#12224c", .75, stars=520, seed=12)}
    for k, f in J.items():
        if not only or k in only: f()
