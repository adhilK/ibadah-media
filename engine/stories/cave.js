// Story: the three men in the cave (Sahih al-Bukhari 2272) for engine/toon3d.js.
// Scene ids (script "bg"): 10 hook (sealed cave at dusk), 11 the three walk to the mountain, 12 the rock rolls and seals it,
// 13/15/17 inside the cave (dua; the rock shifts at line 6 and line 8), 14 flashback 1 (parents asleep, the bowl of milk
// until dawn), 16 flashback 2 (the gold left on the table, he walks out; the woman is never shown), 18 flashback 3
// (one wage grows into a valley of wealth; no animals drawn), 19 the rock rolls away, they walk out at dawn, 20/21 CTA.
// Everyone is faceless.
W3.story = (function () {
const S = {};
let T, G = {}, MEN = [], BOULDER, BIN, SLITS = [], LAMPG, DUST, MOTES, FLIES, F1 = {}, F2 = {}, F3 = {piles: []}, PATH = [];
const MZ = -30;
function heightAt(x, z) { const W = W3, d = Math.sqrt(x * x + (z + 5) * (z + 5)); return (W.fbm(x * .04, z * .04) - .5) * 1.6 + Math.max(0, d - 70) * .1 * W.fbm(x * .02 + 3, z * .02) }
S.build = function (W, TL) { T = W.T; const {TT, P, rep, mesh, rock, jitter, V3, H} = W;
  for (const k of ['ext', 'cave', 'f1', 'f2', 'f3']) { G[k] = new T.Group(); W.scene.add(G[k]) }
  // ---------- exterior: sand valley, the cave mountain, palms, tents, path ----------
  { const g = new T.PlaneGeometry(800, 800, 120, 120); g.rotateX(-Math.PI / 2); const p = g.attributes.position;
    for (let i = 0; i < p.count; i++) p.setY(i, heightAt(p.getX(i), p.getZ(i))); g.computeVertexNormals();
    const gm = mesh(g, TT({map: rep(P.sand('#e3a565'), 60, 60)}), false); G.ext.add(gm) }
  const stoneT = P.stone('#c08a5e'), stoneD = P.stone('#9a6a48');
  const MOUTH = S.MOUTH = V3(0, 2.2, MZ + 11.4);
  [[0, 9, 0, 13], [-11, 5, 3, 9], [11, 6, 2, 10], [-6, 16, -4, 9], [7, 15, -5, 9], [0, 22, -8, 8], [-17, 3, 6, 6], [16, 3, 6, 6], [0, 4, -14, 12], [-24, 6, -10, 10], [25, 7, -12, 11]]
    .forEach(([x, y, z, r], i) => { const m = rock(r, i % 2 ? stoneT : stoneD, i * 13 + 2, 1); m.position.set(x, y, MZ + z); m.scale.y = .85; G.ext.add(m) });
  for (let i = 0; i < 14; i++) { const a = Math.PI * (i / 13), r = 3.4 + H(i) * .5; const m = rock(.9 + H(i + 5) * .7, stoneD, i * 7 + 50, 0);
    m.position.set(Math.cos(a) * r * .9, Math.sin(a) * r * 1.05 + .2, MOUTH.z - .6 + H(i + 2) * .6); G.ext.add(m) }
  const hole = new T.Mesh(new T.CircleGeometry(3, 24, 0, Math.PI), new T.MeshBasicMaterial({color: 0x070403})); hole.position.set(0, .05, MOUTH.z - .9); hole.scale.set(.95, 1.25, 1); G.ext.add(hole);
  BOULDER = rock(3.1, P.stone('#a08672'), 777, 2); G.ext.add(BOULDER);
  for (let i = 0; i < 30; i++) { const a = (i / 30) * Math.PI * 1.7 - Math.PI * 1.35, r = 260 + H(i) * 140, h = 50 + H(i + 3) * 80;
    const m = mesh(jitter(new T.CylinderGeometry(40 + H(i + 9) * 40, 70 + H(i + 9) * 60, h, 7, 2), 8, i * 3), TT({map: rep(P.stone('#c0806a'), 3, 2)}), false);
    m.position.set(Math.cos(a) * r, h / 2 - 8, Math.sin(a) * r); G.ext.add(m) }
  const palm = S.palm = (x, z, s, seed, parent) => { const g = new T.Group(); let px = 0, py = 0; const tr = TT({map: rep(P.wood('#8a5a36'), 1, 1)});
    for (let i = 0; i < 8; i++) { const seg = mesh(new T.CylinderGeometry(.2 * s, .27 * s, .95 * s, 7), tr); seg.position.set(px, py + .47 * s, 0); seg.rotation.z = -.05 * i; g.add(seg); px += .06 * i * s; py += .9 * s }
    const fl = TT(0x4f9a46), fl2 = TT(0x3f7a3a); for (let k = 0; k < 10; k++) { const f = mesh(jitter(new T.ConeGeometry(.38 * s, 3.4 * s, 4, 3), .12 * s, seed + k), k % 2 ? fl : fl2);
      f.rotation.x = Math.PI / 2; f.position.z = 1.5 * s; const p = new T.Group(); p.add(f); p.rotation.x = .5 + H(seed + k) * .35; const q = new T.Group(); q.add(p); q.position.set(px, py, 0); q.rotation.y = k / 10 * Math.PI * 2; g.add(q) }
    g.position.set(x, heightAt(x, z) - .2, z); g.rotation.y = H(seed) * 6; (parent || G.ext).add(g); return g };
  [[-14, -6, 1.1], [19, -12, 1.25], [-22, 8, 1.0], [24, 12, 1.15], [-11, 24, .95], [30, -14, 1.1], [-30, -16, 1.2], [9, 30, 1.0], [-6, 40, 1.1]].forEach(([x, z, s], i) => palm(x, z, s, i * 11));
  for (let i = 0; i < 70; i++) { const x = (H(i) - .5) * 120, z = (H(i + 40) - .5) * 120; if (Math.abs(x) < 16 && z > -25 && z < 30) continue;
    const b = mesh(jitter(new T.IcosahedronGeometry(.6 + H(i + 3) * .7, 0), .3, i), TT(H(i + 4) > .5 ? 0x6f9a4a : 0x8aa055)); b.position.set(x, heightAt(x, z) + .2, z); b.scale.y = .7; G.ext.add(b) }
  for (let i = 0; i < 28; i++) { const z = 36 - i * 1.85, x = Math.sin(i * .45) * 2.2; PATH.push(V3(x, 0, z));
    const s = mesh(jitter(new T.CylinderGeometry(.55, .6, .2, 7), .12, i + 300), TT({map: P.stone('#d8c0a0')})); s.position.set(x + (H(i) - .5) * .5, heightAt(x, z) + .06, z); G.ext.add(s) }
  for (const [x, z, ry, a, b] of [[-13, 15, .3, '#9a3a2e', '#e8d2a0'], [14, 22, -.4, '#2f5d8a', '#f0e0c0']]) { const t = mesh(new T.ConeGeometry(3.3, 3.6, 6, 1, true), TT({map: rep(P.fabric(a, b), 3, 1), side: T.DoubleSide}));
    t.position.set(x, heightAt(x, z) + 1.8, z); t.rotation.y = ry; G.ext.add(t) }
  // ---------- cave interior ----------
  { const sh = mesh(jitter(new T.SphereGeometry(12, 30, 18, 0, Math.PI * 2, 0, Math.PI * .58), 1.1, 900), TT({map: rep(P.stone('#8a6448'), 4, 3), side: T.BackSide}), false); G.cave.add(sh);
    const fl = mesh(jitter(new T.CircleGeometry(12, 30), .2, 901).rotateX(-Math.PI / 2), TT({map: rep(P.sand('#a8784e'), 4, 4)}), false); G.cave.add(fl);
    for (let i = 0; i < 18; i++) { const a = H(i + 60) * 6.28, r = 9.5 + H(i + 61) * 1.5; const m = rock(.5 + H(i + 62) * .9, P.stone('#7a5840'), i * 5 + 910, 0); m.position.set(Math.cos(a) * r, .2, Math.sin(a) * r); G.cave.add(m) }
    const oil = mesh(new T.CylinderGeometry(.2, .28, .24, 10), TT(0x8a5a2a)); oil.position.set(-2.4, .12, 1.4); G.cave.add(oil) }
  BIN = rock(3.4, P.stone('#6a5040'), 778, 2); G.cave.add(BIN);
  S.lamp = new T.PointLight(0xffa24a, 0, 22, 1.6); S.lamp.castShadow = true; S.lamp.shadow.mapSize.set(512, 512); G.cave.add(S.lamp);
  S.fill = new T.PointLight(0xffe0b0, 0, 30, 1.5); G.cave.add(S.fill);
  LAMPG = W3.glow(0xffb04a, 1.6); G.cave.add(LAMPG);
  for (let i = 0; i < 9; i++) { const s = W3.glow(0xffe6b0, 1.5); G.cave.add(s); SLITS.push(s) }
  MEN = [W3.person(0x2f5d8a, 0xf2ede0, W3.SKIN[0]), W3.person(0x9a3b2e, 0xe9d9b8, W3.SKIN[1], {tail: 1}), W3.person(0x4f7a3a, 0xf6f1e4, W3.SKIN[2], {turban: 1})];
  // ---------- flashback 1: parents asleep, he holds the bowl until dawn ----------
  { const g = G.f1, wall = TT({map: rep(P.mud('#c08a58'), 3, 2)}), pl = TT({map: rep(P.plaster('#e0b884'), 2, 1)});
    const fl = mesh(new T.BoxGeometry(14, .3, 12), TT({map: rep(P.wood('#7a5032'), 4, 4)}), false); fl.position.y = -.15; g.add(fl);
    const back = mesh(new T.BoxGeometry(14, 7, .4), wall); back.position.set(0, 3.5, -6); g.add(back);
    const left = mesh(new T.BoxGeometry(.4, 7, 12), pl); left.position.set(-7, 3.5, 0); g.add(left);
    const right = mesh(new T.BoxGeometry(.4, 7, 12), pl); right.position.set(7, 3.5, 0); g.add(right);
    const win = new T.Mesh(new T.PlaneGeometry(1.6, 2.2), new T.MeshBasicMaterial({color: 0x22305a})); win.position.set(2.8, 3.9, -5.78); g.add(win); F1.win = win;
    const arch = mesh(new T.TorusGeometry(.8, .12, 6, 16, Math.PI), TT(0x6a4a30)); arch.position.set(2.8, 5, -5.75); g.add(arch);
    for (const [x, z, c] of [[-3.6, -3.2, '#8a3b2e'], [-1.0, -3.4, '#2f5d6a']]) { const bed = mesh(new T.BoxGeometry(1.5, .35, 3.3), TT({map: P.wood('#6d4f37')})); bed.position.set(x, .18, z + .2); g.add(bed);
      const bl = mesh(jitter(new T.BoxGeometry(1.3, .5, 2.6, 4, 2, 6), .07, x * 10), TT({map: rep(P.fabric(c, '#e8d2a0'), 1, 2)})); bl.position.set(x, .58, z + .5); g.add(bl); const hump = mesh(jitter(new T.SphereGeometry(.45, 10, 8), .05, x), TT({map: P.fabric(c, '#e8d2a0')})); hump.scale.set(1.3, .55, 2.2); hump.position.set(x, .8, z + .6); g.add(hump);
      const pil = mesh(new T.SphereGeometry(.42, 12, 8), TT(0xf1e6cc)); pil.scale.set(1.2, .6, .9); pil.position.set(x, .72, z - 1.25); g.add(pil) }
    const rug = mesh(new T.BoxGeometry(5, .05, 3), TT({map: P.rug()}), false); rug.position.set(1.5, .03, 0); g.add(rug);
    const son = W3.person(0x2f5d8a, 0xf2ede0, W3.SKIN[0]); son.position.set(1.2, 0, -.4); son.rotation.y = -.35; g.add(son); F1.son = son;
    const bowl = mesh(new T.SphereGeometry(.27, 14, 8, 0, Math.PI * 2, Math.PI / 2, Math.PI / 2), TT(0x9a6a3a)); const milk = new T.Mesh(new T.CircleGeometry(.25, 16).rotateX(-Math.PI / 2), new T.MeshBasicMaterial({color: 0xfffbf0}));
    milk.position.y = -.02; bowl.add(milk); bowl.rotation.x = Math.PI; bowl.position.set(0, 1.22, .72); son.add(bowl); const bg = W3.glow(0xfff0d0, .9); bg.position.set(0, 1.3, .75); son.add(bg);
    F1.lamp = new T.PointLight(0xffa24a, 2.2, 14, 1.5); F1.lamp.position.set(-.2, 1.6, 1.4); F1.lamp.castShadow = true; g.add(F1.lamp);
    const lg = W3.glow(0xffb04a, 1.2); lg.position.set(-5.4, 1.4, -4.6); g.add(lg); F1.lg = lg; const lm = mesh(new T.CylinderGeometry(.14, .2, .2, 8), TT(0x8a5a2a)); lm.position.set(-5.4, 1.0, -4.6); g.add(lm);
    const shelf = mesh(new T.BoxGeometry(1.4, .12, .5), TT({map: P.wood('#6d4f37')})); shelf.position.set(-5.4, .9, -4.6); g.add(shelf);
    F1.moon = new T.SpotLight(0x8aa0ff, 0, 30, .5, .6, 1); F1.moon.position.set(2.8, 4, -8); F1.moon.target.position.set(1, 0, 0); g.add(F1.moon); g.add(F1.moon.target);
    for (let i = 0; i < 3; i++) { const j = mesh(new T.CylinderGeometry(.25, .32, .7, 10), TT({map: P.plaster('#b0704a')})); j.position.set(5.6 - i * .7, .35, -5.2); g.add(j) }
    g.position.set(300, 0, 0) }
  // ---------- flashback 2: the gold stays, he walks out ----------
  { const g = G.f2, wall = TT({map: rep(P.plaster('#c89a6a'), 2, 1)});
    const fl = mesh(new T.BoxGeometry(14, .3, 12), TT({map: rep(P.tile(), 4, 4)}), false); fl.position.y = -.15; g.add(fl);
    const back = mesh(new T.BoxGeometry(14, 7, .4), wall); back.position.set(0, 3.5, -6); g.add(back);
    const left = mesh(new T.BoxGeometry(.4, 7, 12), wall); left.position.set(-7, 3.5, 0); g.add(left);
    const curtain = mesh(jitter(new T.BoxGeometry(3, 4.6, .12, 10, 4, 1), .08, 2000), TT({map: rep(P.fabric('#5b2b4a', '#d8b46a'), 2, 1)})); curtain.position.set(-3.5, 2.3, -5.7); g.add(curtain);
    const out = new T.Mesh(new T.PlaneGeometry(2, 3.6), new T.MeshBasicMaterial({color: 0x24305e})); out.position.set(3.8, 1.8, -5.78); g.add(out);
    for (const [fx, fy, fw, fh] of [[2.65, 1.9, .3, 3.8], [4.95, 1.9, .3, 3.8], [3.8, 3.75, 2.6, .3]]) { const fr = mesh(new T.BoxGeometry(fw, fh, .3), TT(0x4a2e1a)); fr.position.set(fx, fy, -5.65); g.add(fr) }
    const dh = new T.Group(); dh.position.set(2.8, 0, -5.42); const door = mesh(new T.BoxGeometry(2, 3.6, .14), TT({map: P.wood('#6a4026')})); door.position.set(1, 1.8, 0); dh.add(door); g.add(dh); F2.door = dh;
    const tbl = mesh(new T.CylinderGeometry(1.1, 1.1, .14, 16), TT({map: P.wood('#7a4a2a')})); tbl.position.set(-.6, 1, -1.5); g.add(tbl);
    const leg = mesh(new T.CylinderGeometry(.12, .18, 1, 8), TT(0x5a3a22)); leg.position.set(-.6, .5, -1.5); g.add(leg);
    const gm = new T.MeshLambertMaterial({color: 0xf2c14e, emissive: 0x6a4a10}); const gold = new T.Group();
    for (let i = 0; i < 30; i++) { const c = mesh(new T.CylinderGeometry(.12, .12, .035, 12), gm); const a = H(i + 5) * 6.28, r = H(i + 6) * .5; c.position.set(Math.cos(a) * r, 1.09 + (i % 6) * .012, Math.sin(a) * r); c.rotation.x = (H(i) - .5) * .3; gold.add(c) }
    const pouch = mesh(new T.SphereGeometry(.32, 12, 10), TT({map: P.fabric('#8a5a2a', '#c89a5a')})); pouch.scale.y = .8; pouch.position.set(.38, 1.32, .1); gold.add(pouch);
    const gg = W3.glow(0xffd26a, 1.6); gg.position.set(0, 1.25, 0); gold.add(gg); gold.position.set(-.6, 0, -1.5); g.add(gold); F2.gold = gold;
    F2.lamp = new T.PointLight(0xffa24a, 2.2, 16, 1.5); F2.lamp.position.set(-2, 3, 2); F2.lamp.castShadow = true; g.add(F2.lamp);
    const gl2 = new T.PointLight(0xffcf6a, 1.2, 6, 1.5); gl2.position.set(-.6, 1.8, -1.2); g.add(gl2);
    F2.man = W3.person(0x9a3b2e, 0xe9d9b8, W3.SKIN[1], {tail: 1}); g.add(F2.man); g.position.set(-300, 0, 0) }
  // ---------- flashback 3: a valley of wealth (gold, grain, tents; no animals) ----------
  { const g = G.f3; const gr = mesh(jitter(new T.PlaneGeometry(300, 300, 60, 60).rotateX(-Math.PI / 2), .5, 3000), TT({map: rep(P.sand('#e8b070'), 30, 30)}), false); g.add(gr);
    const goldM = new T.MeshLambertMaterial({color: 0xf2c14e, emissive: 0x7a5410, flatShading: true}), sackM = TT({map: P.fabric('#c8a06a', '#a87a4a')});
    const tents = [['#9a3a2e', '#e8d2a0'], ['#2f5d8a', '#f0e0c0'], ['#4f7a3a', '#e8d2a0']];
    for (let i = 0; i < 64; i++) { const a = H(i + 70) * 6.28, r = 2.5 + H(i + 71) * 30; const x = Math.cos(a) * r, z = Math.sin(a) * r - 8; let o; const k = H(i + 72);
      if (k < .42) { o = mesh(jitter(new T.ConeGeometry(.9 + H(i) * 1.3, 1.1 + H(i + 1) * 1.4, 9, 2), .14, i), goldM); o.position.y = .5 }
      else if (k < .8) { o = new T.Group(); for (let j = 0; j < 4; j++) { const s = mesh(jitter(new T.SphereGeometry(.55, 10, 8), .1, i * 3 + j), sackM); s.scale.y = 1.25; s.position.set((j % 2 - .5) * .9, .6 + (j > 1 ? .9 : 0), (H(i + j) - .5) * .5); o.add(s) } }
      else { const tc = tents[i % 3]; o = mesh(new T.ConeGeometry(2.2, 2.8, 6, 1, true), TT({map: rep(P.fabric(tc[0], tc[1]), 3, 1), side: T.DoubleSide})); o.position.y = 1.4 }
      const w = new T.Group(); w.add(o); w.position.set(x, 0, z); w.userData.r = r; g.add(w); F3.piles.push(w) }
    F3.coin = mesh(new T.CylinderGeometry(.28, .28, .05, 18), goldM); F3.coin.position.set(0, .8, 2); F3.coin.rotation.x = Math.PI / 2; g.add(F3.coin);
    const cg = W3.glow(0xffd26a, 1.4); F3.coin.add(cg);
    F3.owner = W3.person(0x4f7a3a, 0xf6f1e4, W3.SKIN[2], {turban: 1}); F3.owner.position.set(-1.6, 0, 4); F3.owner.rotation.y = .7; g.add(F3.owner);
    F3.worker = W3.person(0x8a7a5a, 0xd8cdb2, W3.SKIN[3]); g.add(F3.worker);
    F3.crew = []; for (let i = 0; i < 4; i++) { const p = W3.person([0x6a7a8a, 0x9a6a4a, 0x7a8a5a, 0x8a5a6a][i], 0xe8dcc0, W3.SKIN[i % 4]); g.add(p); const pouch = mesh(new T.SphereGeometry(.16, 8, 6), TT({map: P.fabric('#8a5a2a', '#c89a5a')})); pouch.position.set(.42, .75, .1); p.add(pouch); p.userData.pouch = pouch; F3.crew.push(p) }
    for (let i = 0; i < 14; i++) { const x = (H(i + 90) - .5) * 90, z = -34 - H(i + 91) * 30; palm(0, 0, 1.1, i * 5 + 500, g).position.set(x, 0, z) }
    for (let i = 0; i < 10; i++) { const a = (i / 10) * Math.PI - Math.PI, r = 140; const m = mesh(jitter(new T.CylinderGeometry(30, 50, 40, 7, 2), 6, i + 40), TT({map: rep(P.stone('#c0806a'), 3, 2)}), false); m.position.set(Math.cos(a) * r, 12, Math.sin(a) * r - 20); g.add(m) }
    g.position.set(0, 0, -700) }
  DUST = W3.points(200, 1.0, 0xd0a878, false); MOTES = W3.points(160, .14, 0xffd27a); FLIES = W3.points(120, .2, 0xfff0a0);
};
// ---------- helpers ----------
const ROLL_FROM = () => W3.V3(9, 15, MZ + 2), ROLL_TO = () => W3.V3(0, 3.1, S.MOUTH.z + 1.4);
function boulderAt(k) { const p = ROLL_FROM().lerp(ROLL_TO(), k); p.y += Math.sin(k * Math.PI * 3) * (1 - k) * 1.2; BOULDER.position.copy(p); BOULDER.rotation.set(k * 9, 0, -k * 14) }
function show(...ks) { for (const k in G) G[k].visible = ks.includes(k) }
function setDust(o, t0, t, spread) { const p = DUST.geometry.attributes.position, dt = t - t0; DUST.visible = dt > 0 && dt < 4; const H = W3.H;
  for (let i = 0; i < p.count; i++) { const a = H(i) * 6.28, v = 2 + H(i + 1) * spread; p.setXYZ(i, o.x + Math.cos(a) * v * Math.min(dt, 1.5) * .9, o.y - 1.8 + H(i + 2) * 1.5 + dt * (.6 + H(i + 3)), o.z + Math.sin(a) * v * Math.min(dt, 1.5) * .6 + 1.5) }
  p.needsUpdate = true; DUST.material.opacity = W3.clamp(1 - dt / 4, 0, 1) * .45 }
function setMotes(c, t, amt, rad, h, up) { const p = MOTES.geometry.attributes.position, H = W3.H; MOTES.visible = amt > 0;
  for (let i = 0; i < p.count; i++) { const a = H(i) * 6.28 + t * .2, r = H(i + 1) * rad, y = ((H(i + 2) * h + t * (up ? .5 : -.4)) % h + h) % h; p.setXYZ(i, c.x + Math.cos(a) * r, c.y + y, c.z + Math.sin(a) * r) } p.needsUpdate = true; MOTES.material.opacity = amt }
function setFlies(c, t, amt) { const p = FLIES.geometry.attributes.position, H = W3.H; FLIES.visible = amt > 0;
  for (let i = 0; i < p.count; i++) p.setXYZ(i, c.x + (H(i) - .5) * 34 + Math.sin(t * .7 + i) * .6, c.y + .3 + H(i + 1) * 3 + Math.sin(t * 1.3 + i * 2) * .3, c.z + (H(i + 2) - .5) * 22); p.needsUpdate = true; FLIES.material.opacity = amt }
function walkMen(t, t0, from, to, dur) { const k = W3.clamp((t - t0) / dur, 0, 1); MEN.forEach((m, i) => { if (m.parent !== G.ext) G.ext.add(m);
  const p = from.clone().lerp(to, k), off = W3.V3((i - 1) * 1.45, 0, 0); m.position.set(p.x + off.x, 0, p.z + off.z);
  m.rotation.set(0, Math.atan2(to.x - from.x, to.z - from.z), 0); W3.pose(m, {walk: k < 1 ? 1 : 0, ph: t * 5.2 + i * 1.3, y: heightAt(p.x + off.x, p.z + off.z)}) }) }
function seatMen(dua) { MEN.forEach((m, i) => { if (m.parent !== G.cave) G.cave.add(m); m.position.set((i - 1) * 1.15, 0, 1.6 - Math.abs(i - 1) * .35); m.rotation.set(0, (i - 1) * -.18, 0); W3.pose(m, {dua: dua[i] || 0, y: -.55}) }) }
// ---------- per frame ----------
S.frame = function (W, t, id, ts, TL) { const {V3, sm, lerp, camAt, POST, clamp} = W; const L = TL.caps, sc = {}; TL.bg.forEach((b, i) => sc[b.scene] = [b.start, (TL.bg[i + 1] || {start: TL.duration}).start]);
  DUST.visible = MOTES.visible = FLIES.visible = false; S.lamp.intensity = 0; S.fill.intensity = 0; const M = S.MOUTH;
  if (id === 10) { show('ext'); boulderAt(1); MEN.forEach(m => m.visible = false); const k = sm(ts / 6);
    camAt(V3(lerp(7, 3, k), lerp(4.5, 3.4, k), lerp(M.z + 22, M.z + 12, k)), V3(0, 3, M.z)); W.light('dusk', 'dusk', 0, 25); setDust(BOULDER.position, -1.2, ts, 2); POST.focus = 0; POST.cInf = 6 }
  else if (id === 11) { show('ext'); boulderAt(0); MEN.forEach(m => m.visible = true); const dur = sc[11][1] - sc[11][0]; walkMen(t, sc[11][0] - .4, V3(0, 0, 26), V3(0, 0, M.z + 3), dur + .4);
    const k = sm(ts / dur), c = MEN[0].position.clone().add(MEN[1].position).add(MEN[2].position).multiplyScalar(1 / 3); camAt(V3(c.x + lerp(-11, -9, k), c.y + lerp(3.0, 2.6, k), c.z + lerp(8, 6.5, k)), V3(c.x + .3, c.y + 1.1, c.z - 1.2)); W.light('golden', 'golden', 0, 20); POST.focus = 6; POST.cInf = 13 }
  else if (id === 12) { show('ext'); MEN.forEach(m => m.visible = false); const rk = clamp((ts - .4) / 2.6, 0, 1); boulderAt(rk * rk); const hit = sc[12][0] + 3.0; const k = sm(ts / 3.5);
    camAt(V3(lerp(8, 5, k), lerp(6, 4.5, k), M.z + 22).add(W.shake(t, ts > 3 && ts < 3.6 ? .25 * (3.6 - ts) : 0)), V3(1, lerp(7, 3.5, k), M.z)); W.light('golden', 'dusk', sm(ts / 4) * .6, 30);
    setDust(ROLL_TO(), hit, t, 3); POST.focus = 22; POST.cInf = 5 }
  else if (id === 13 || id === 15 || id === 17) { show('cave'); MEN.forEach(m => m.visible = true); W.interior(1);
    const s1 = L[8] ? L[8].start + (L[8].end - L[8].start) * .5 : 1e9, s2 = L[12] ? L[12].start + (L[12].end - L[12].start) * .45 : 1e9, sh = sm((t - s1) / 1.2) * .33 + sm((t - s2) / 1.2) * .33;
    BIN.position.set(sh * 5, 2.6, 10.5); BIN.rotation.set(0, 0, -sh * 2);
    SLITS.forEach((s, i) => { const a = Math.PI * (i / 8); s.position.set(Math.cos(a) * 3.35 + sh * 4.4, .3 + Math.sin(a) * 3.3, 9.6); s.material.opacity = .35 + sh * 1.2; s.scale.setScalar(1.2 + sh * 2.5) });
    const fl = .85 + .15 * Math.sin(t * 13) * Math.sin(t * 7.3); S.lamp.position.set(-2.4, .9, 1.4); S.lamp.intensity = 2.6 * fl; LAMPG.position.set(-2.4, .5, 1.4); LAMPG.scale.setScalar(1.2 + .3 * fl);
    S.fill.position.set(-1 + sh * 5, 2.6, 8.4); S.fill.intensity = sh * 2.5;
    let dua = [0, 0, 0]; if (id === 13) dua = [0, 1, 2].map(i => sm((ts - 1.2 - i * .3) / .8)); if (id === 15) dua = [sm(ts / .6), .25, .25]; if (id === 17) dua = [.2, sm(ts / .6), .2];
    seatMen(dua); setMotes(V3(0, .6, 2), t, id === 13 ? .35 : .8, 3, 6, true);
    const k = sm(ts / 5), sh2 = (id !== 13 && ts < 1.4) ? W.shake(t, .05 * (1.4 - ts)) : V3(0, 0, 0);
    if (id === 13) camAt(V3(lerp(-1.0, -.5, k), lerp(3.6, 3.3, k), lerp(-10.5, -9.6, k)), V3(0, .5, 6)); else camAt(V3(lerp(.4, .2, k), lerp(3.5, 3.2, k), lerp(-10.2, -9.4, k)).add(sh2), V3(0, .7, 7));
    POST.focus = id === 13 ? 8.5 : 6; POST.cInf = 7; POST.expo = 1.15 }
  else if (id === 14) { show('f1'); W.interior(.6); const t0 = L[7] ? L[7].start : sc[14][0], dk = sm((t - t0 - 1.5) / (L[7] ? (L[7].end - L[7].start - 1.5) : 3));
    F1.win.material.color.set(new T.Color(0x22305a).lerp(new T.Color(0xffc890), dk)); F1.moon.color.set(new T.Color(0x6a80ff).lerp(new T.Color(0xffc08a), dk)); F1.moon.intensity = .8 + dk * 3;
    F1.lamp.intensity = 2.2 * (1 - dk * .6) * (.9 + .1 * Math.sin(t * 11)); W.hemi.intensity = .15 + dk * .3; W.pose(F1.son, {hold: 1});
    const k = sm(ts / 7), o = G.f1.position; camAt(V3(o.x + lerp(4.6, 3.8, k), lerp(4.2, 3.6, k), lerp(9.5, 8.2, k)), V3(o.x - .4, 1.0, -2.0)); POST.focus = 0; POST.cInf = 7; POST.expo = 1.1 }
  else if (id === 16) { show('f2'); W.interior(.5); const o = G.f2.position, tw = L[11] ? L[11].start + 2.2 : 1e9, w = sm((t - tw) / 4), ts0 = ts; ts = t - tw + 2.2;
    const tg = L[10] ? L[10].start + 2.5 : 0; F2.gold.visible = t > tg; F2.gold.scale.setScalar(Math.max(.01, sm((t - tg) / .6)));
    F2.man.position.set(lerp(-2, 3.8, w), 0, lerp(.4, -5.4, w)); F2.man.rotation.y = lerp(-2.6, Math.atan2(5.8, -5.8), sm((ts - 1.6) / .8)); W.pose(F2.man, {walk: w > 0 && w < 1 ? 1 : 0, ph: t * 5}); F2.man.visible = w < .99;
    F2.door.rotation.y = -sm((ts - 3.4) / .8) * 1.4; const k = sm(ts0 / 14);
    camAt(V3(o.x + lerp(-4.6, -3.8, k), lerp(3.4, 3.0, k), lerp(9.5, 8.4, k)), V3(o.x + lerp(-.4, 2.4, sm((ts - 2) / 4)), 1.3, -2)); POST.focus = 8; POST.cInf = 8; POST.expo = 1.1 }
  else if (id === 18) { show('f3'); const o = G.f3.position; const l13 = L[13] || {start: 0, end: 1}, l14 = L[14] || l13, l15 = L[15] || l14, l16 = L[16] || l15;
    // line 13: the workers are paid and leave (one leaves without his pouch); line 14: the wage grows into a fortune;
    // line 15: he returns; line 16: he takes everything and goes
    F3.crew.forEach((p, i) => { const pay = l13.start + 1 + i * .5, go = sm((t - pay - .4) / 3), unpaid = i === 3; p.visible = t < l14.start + .5;
      p.userData.pouch.visible = !unpaid && t > pay; p.position.set(-.4 + i * 1.2 + go * (unpaid ? 12 : -12), 0, 3.6); p.rotation.y = go > 0 ? (unpaid ? Math.PI / 2 : -Math.PI / 2) : Math.PI * .85;
      W.pose(p, {walk: go > 0 && go < 1 ? 1 : 0, ph: t * 5 + i}) });
    const gk = sm((t - l14.start - .6) / (l14.end - l14.start - .6)); F3.coin.position.y = .8 + Math.sin(t * 2) * .08; F3.coin.rotation.z = t * 2; F3.coin.visible = t > l14.start - .2 && gk < .25;
    const gone = sm((t - l16.start - 3.8) / 3); F3.piles.forEach(p => { const s = sm((gk * 34 - p.userData.r) / 3) * (1 - gone); p.scale.setScalar(Math.max(.001, s)); p.visible = s > .01 });
    const back = sm((t - l15.start + .3) / 2.4), leave = sm((t - l16.start - 3.6) / 3); F3.worker.visible = t > l15.start - .5;
    F3.worker.position.set(lerp(12, 1.6, back) + leave * 14, 0, 4.2); F3.worker.rotation.y = leave > 0 ? Math.PI / 2 : -Math.PI / 2; W.pose(F3.worker, {walk: (back > 0 && back < 1) || (leave > 0 && leave < 1) ? 1 : 0, ph: t * 5});
    W.pose(F3.owner, {dua: sm((t - l15.start - 2.5) / .6) * .6 * (1 - leave)});
    const up = t < l14.start ? 0 : sm((t - l14.start) / 4) * (1 - sm((t - l15.start) / 1.5) * .7);
    camAt(V3(o.x + lerp(2.2, 6, up), lerp(3.6, 10, up), o.z + lerp(23, 24, up)), V3(o.x + 2.2, 1.2, o.z + lerp(3.5, -6, up))); W.light('day', 'day', 0, 60); POST.focus = 0; POST.cInf = lerp(9, 4, up) }
  else if (id === 19) { show('ext'); const rk = sm(ts / 2); BOULDER.position.copy(ROLL_TO().add(V3(rk * 7, 0, rk * 1.5))); BOULDER.rotation.set(0, 0, -rk * 3);
    MEN.forEach(m => m.visible = true); walkMen(t, sc[19][0] + 1.2, V3(0, 0, M.z - 1), V3(0, 0, M.z + 9), 5);
    camAt(V3(-5, 3.0, M.z + 20), V3(.8, 2.0, M.z + 3)); W.light('dusk', 'dawn', sm(ts / 3), 160); setMotes(V3(0, 0, M.z + 2), t, .6, 6, 6, true); POST.focus = 13; POST.cInf = 6 }
  else { show('ext'); BOULDER.position.copy(ROLL_TO().add(V3(7, 0, 1.5))); MEN.forEach(m => m.visible = true); walkMen(t, sc[19][0] + 1.2, V3(0, 0, M.z - 1), V3(0, 0, M.z + 9), 5);
    const k = sm(ts / 12); camAt(V3(lerp(9, 13, k), lerp(3.2, 4.6, k), M.z + lerp(26, 33, k)), V3(0, 3.2, M.z + 4)); W.light('dawn', 'dawn', 0, 150); setFlies(V3(0, 0, M.z + 18), t, .8); POST.focus = 26; POST.cInf = 3 } };
const _frame = S.frame;
S.frame = function (W, t, id, ts, TL) { _frame(W, t, id, ts, TL);
  if ([11, 13, 15, 17, 19, 20, 21].includes(id)) return MEN; if (id === 14) return [F1.son]; if (id === 16) return [F2.man]; if (id === 18) return [...F3.crew, F3.worker]; return [] };
return S })();
