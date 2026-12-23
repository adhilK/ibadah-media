// Story: every step to the mosque (Sahih al-Bukhari 647) for engine/toon3d.js.
// Scene ids: 10 hook (his door at dawn), 11 wudu at home (a wall tap), 12/13 the walk (+1 degree rises and one dark
// mark dissolves on every step; counters), 14 fast-forward (the counters race), 15 in the mosque waiting/after prayer
// (mercy as falling light, no angels drawn), 16 CTA: many faceless men walking to the mosque in the morning.
W3.story = (function () {
const S = {}; let T, G = {}, MAN, BUDS = [], SINS = [], CROWD = [], DROPS, MOTES, chipD, chipS, WM = null;
function walkModel(TL) { const bg = TL.bg, at = id => { const i = bg.findIndex(b => b.scene === id); return i < 0 ? null : [bg[i].start, (bg[i + 1] || {start: TL.duration}).start] };
  const a = at(12), b = at(13), c = at(14), p1 = .5, p2 = .13, v1 = 1.45, v2 = 11;
  const w0 = a ? a[0] + .6 : 1e9, w1 = b ? b[1] : (a ? a[1] : w0), f0 = c ? c[0] : w1, f1 = c ? c[1] - .6 : f0; const steps = [];
  for (let s = w0; s < w1; s += p1) steps.push({t: s, fast: 0}); for (let s = f0; s < f1; s += p2) steps.push({t: s, fast: 1});
  const pos = t => { if (t < w0) return 0; let x = (Math.min(t, w1) - w0) * v1; if (t > f0) x += (Math.min(t, f1) - f0) * v2; return x };
  return {w0, w1, f0, f1, p1, p2, steps, pos, arrive: pos(1e9)} }
const stepsUpTo = t => { let n = 0; for (const s of WM.steps) { if (s.t <= t) n++; else break } return n };
const HOUSES = [['#efd2a2', '#3f7a6a'], ['#e6b48a', '#8a3b2e'], ['#f2e2c4', '#2f5d8a'], ['#d9a27c', '#4f7a3a'], ['#e9c79a', '#7a4a8a'], ['#f0dcb4', '#9a6a2a']];
S.build = function (W, TL) { T = W.T; const {TT, P, rep, mesh, jitter, V3, H} = W; WM = walkModel(TL);
  for (const k of ['town', 'home', 'masjid']) { G[k] = new T.Group(); W.scene.add(G[k]) }
  const X1 = WM.arrive + 14; S.MX = X1;                                   // mosque door x
  // ground: cobbled road + pavement
  const road = mesh(new T.PlaneGeometry(X1 + 140, 14).rotateX(-Math.PI / 2), TT({map: rep(P.stone('#b39a78'), (X1 + 140) / 6, 2)}), false); road.position.set((X1 + 140) / 2 - 40, 0, 3); G.town.add(road);
  const pave = mesh(new T.BoxGeometry(X1 + 140, .18, 3.2), TT({map: rep(P.tile(), (X1 + 140) / 3, 1)}), false); pave.position.set((X1 + 140) / 2 - 40, .09, -2.3); G.town.add(pave);
  const far = mesh(new T.PlaneGeometry(1200, 600).rotateX(-Math.PI / 2), TT({map: rep(P.sand('#d8a868'), 80, 40)}), false); far.position.set(X1 / 2, -.05, -250); G.town.add(far);
  // street of painted houses along z = -4 (north side), with doors, arched windows, awnings, plants, lanterns
  let x = -40, i = 0; S.doorX = 0;
  while (x < X1 + 90) { const w = 5 + H(i) * 2.6, h = 5 + H(i + 5) * 4.5, [c, acc] = HOUSES[i % HOUSES.length];
    if (Math.abs(x + w / 2 - X1) < 13) { x = X1 + 13; i++; continue }
    const hs = new T.Group(); const body = mesh(new T.BoxGeometry(w, h, 5), TT({map: rep(P.plaster(c), w / 4, h / 4)})); body.position.set(0, h / 2, -2.5); hs.add(body);
    const par = mesh(new T.BoxGeometry(w + .3, .35, 5.3), TT({map: rep(P.plaster(c), 1, .2)})); par.position.set(0, h + .17, -2.5); hs.add(par);
    const door = mesh(new T.BoxGeometry(1.3, 2.3, .15), TT({map: P.wood(acc === '#2f5d8a' ? '#2f5d8a' : '#7a4a2a')})); door.position.set(-w / 4, 1.15, .02); hs.add(door);
    const da = mesh(new T.CylinderGeometry(.65, .65, .15, 16, 1, false, 0, Math.PI), door.material); da.rotation.set(Math.PI / 2, 0, Math.PI / 2); da.position.set(-w / 4, 2.3, .02); hs.add(da);
    const rows = Math.floor((h - 2.6) / 2.2); for (let r = 0; r < Math.max(1, rows); r++) for (const wx of [w / 4, -w / 4 + (r ? 0 : 99)]) { if (wx > 50) continue;
      const lit = H(i * 7 + r) > .45; const wm = new T.MeshBasicMaterial({color: lit ? 0xffd48a : 0x3a4a5a});
      const wn = new T.Mesh(new T.PlaneGeometry(.9, 1.3), wm); wn.position.set(wx, 3.2 + r * 2.2, .03); hs.add(wn); const wt = new T.Mesh(new T.CircleGeometry(.45, 12, 0, Math.PI), wm); wt.position.set(wx, 3.85 + r * 2.2, .03); hs.add(wt);
      const fr = mesh(new T.BoxGeometry(1.1, .12, .25), TT(acc)); fr.position.set(wx, 2.5 + r * 2.2, .1); hs.add(fr); wn.userData.lit = lit; (S.wins = S.wins || []).push(wn) }
    if (H(i + 9) > .45) { const aw = mesh(new T.BoxGeometry(2, .08, 1.2), TT({map: P.fabric(acc, '#f2e6cc')})); aw.position.set(w / 4, 2.55, .55); aw.rotation.x = .35; hs.add(aw) }
    if (H(i + 11) > .5) { const pot = mesh(new T.CylinderGeometry(.3, .22, .5, 8), TT({map: P.plaster('#b0603a')})); pot.position.set(w / 2 - .5, .45, .4); hs.add(pot);
      const pl = mesh(jitter(new T.IcosahedronGeometry(.5, 0), .2, i), TT(0x4f9a46)); pl.position.set(w / 2 - .5, 1.0, .4); hs.add(pl) }
    if (i % 3 === 1) { const ln = W3.glow(0xffc070, 1.2); ln.position.set(w / 2 - .1, 2.9, .5); hs.add(ln); (S.lamps = S.lamps || []).push(ln) }
    hs.position.set(x + w / 2, 0, -4); G.town.add(hs); if (i === 8) S.doorX = x + w / 2 - w / 4; x += w + .05; i++ }
  // palms/trees on the south edge (foreground, framing)
  for (let k = 0; k < 40; k++) { const px = -30 + k * ((X1 + 80) / 40) + H(k) * 3; if (Math.abs(px - X1) < 10) continue; const g = new T.Group(); let py = 0, ox = 0;
    for (let s = 0; s < 7; s++) { const seg = mesh(new T.CylinderGeometry(.18, .24, .9, 7), TT({map: P.wood('#8a5a36')})); seg.position.set(ox, py + .45, 0); g.add(seg); ox += .04 * s; py += .86 }
    for (let f = 0; f < 9; f++) { const fr = mesh(jitter(new T.ConeGeometry(.33, 3, 4, 3), .1, k + f), TT(f % 2 ? 0x4f9a46 : 0x3f7a3a)); fr.rotation.x = Math.PI / 2; fr.position.z = 1.3;
      const p = new T.Group(); p.add(fr); p.rotation.x = .5 + H(k + f) * .3; const q = new T.Group(); q.add(p); q.position.set(ox, py, 0); q.rotation.y = f / 9 * 6.28; g.add(q) }
    g.position.set(px, 0, 11 + H(k + 3) * 4); G.town.add(g) }
  // background hills
  for (let k = 0; k < 16; k++) { const m = mesh(jitter(new T.CylinderGeometry(30, 55, 30 + H(k) * 30, 7, 2), 5, k), TT({map: rep(P.stone('#c89070'), 3, 2)}), false); m.position.set(-60 + k * ((X1 + 160) / 16), 10, -140 - H(k + 1) * 60); G.town.add(m) }
  // the mosque
  { const g = new T.Group(), wall = TT({map: rep(P.plaster('#f1e2c2'), 4, 2)}), green = TT({map: rep(P.tile(), 2, 2), color: 0x9ad0b0});
    const body = mesh(new T.BoxGeometry(16, 8, 12), wall); body.position.set(0, 4, -8); g.add(body);
    const cor = mesh(new T.BoxGeometry(16.6, .6, 12.6), TT({map: P.plaster('#d8c49a')})); cor.position.set(0, 8.2, -8); g.add(cor);
    const drum = mesh(new T.CylinderGeometry(4.6, 4.8, 2, 20), wall); drum.position.set(0, 9.4, -8); g.add(drum);
    const dome = mesh(new T.SphereGeometry(4.6, 24, 14, 0, Math.PI * 2, 0, Math.PI / 2), TT(0x2f8a62)); dome.scale.y = 1.15; dome.position.set(0, 10.4, -8); g.add(dome);
    const fin = mesh(new T.CylinderGeometry(.08, .08, 1.6, 6), TT(0xd8b46a)); fin.position.set(0, 16.4, -8); g.add(fin);
    const cr = mesh(new T.TorusGeometry(.45, .1, 6, 16, Math.PI * 1.5), TT(0xd8b46a)); cr.position.set(0, 17.5, -8); cr.rotation.z = Math.PI * .75; g.add(cr);
    const mn = mesh(new T.CylinderGeometry(1, 1.2, 20, 12), wall); mn.position.set(10, 10, -10); g.add(mn);
    const bal = mesh(new T.CylinderGeometry(1.6, 1.6, .4, 12), TT({map: P.plaster('#d8c49a')})); bal.position.set(10, 15, -10); g.add(bal);
    const cap = mesh(new T.ConeGeometry(1.1, 3, 12), TT(0x2f8a62)); cap.position.set(10, 21.5, -10); g.add(cap);
    const door = new T.Mesh(new T.PlaneGeometry(3, 4.4), new T.MeshBasicMaterial({color: 0xffd98a})); door.position.set(0, 2.2, -1.95); g.add(door); S.mdoor = door;
    const da = new T.Mesh(new T.CircleGeometry(1.5, 16, 0, Math.PI), door.material); da.position.set(0, 4.4, -1.95); g.add(da);
    const arch = mesh(new T.TorusGeometry(1.75, .25, 8, 20, Math.PI), TT(0xd8b46a)); arch.position.set(0, 4.4, -1.9); g.add(arch);
    for (const s of [-1, 1]) for (let k = 0; k < 2; k++) { const wn = new T.Mesh(new T.PlaneGeometry(1.2, 2.2), new T.MeshBasicMaterial({color: 0xffd48a})); wn.position.set(s * (3.8 + k * 2.8), 3.2, -1.95); g.add(wn) }
    const dg = W3.glow(0xffd28a, 9); dg.position.set(0, 2.4, -1.5); g.add(dg); S.mglow = dg;
    const steps = mesh(new T.BoxGeometry(5, .3, 1.2), TT({map: P.stone('#d8c0a0')})); steps.position.set(0, .15, -1.4); g.add(steps);
    g.position.set(X1, 0, 0); G.town.add(g) }
  // home courtyard (wudu) near his door
  { const g = G.home; const wall = mesh(new T.BoxGeometry(10, 5, .5), TT({map: rep(P.mud('#c89a68'), 2, 1)})); wall.position.set(0, 2.5, -2); g.add(wall);
    const fl = mesh(new T.PlaneGeometry(12, 8).rotateX(-Math.PI / 2), TT({map: rep(P.tile(), 3, 2)}), false); fl.position.set(0, .02, 1.5); g.add(fl);
    const tap = mesh(new T.BoxGeometry(.6, .15, .5), TT(0x9aa7a4)); tap.position.set(1.4, 2.0, -1.6); g.add(tap); const sp = mesh(new T.CylinderGeometry(.06, .06, .4, 8), TT(0x9aa7a4)); sp.position.set(1.6, 1.82, -1.45); g.add(sp);
    const basin = mesh(new T.BoxGeometry(1.6, .5, .9), TT({map: P.stone('#d8c0a0')})); basin.position.set(1.5, .5, -1.4); g.add(basin);
    const pot = mesh(new T.CylinderGeometry(.35, .25, .6, 10), TT({map: P.plaster('#b0603a')})); pot.position.set(-2.5, .3, -1.3); g.add(pot); const pl = mesh(jitter(new T.IcosahedronGeometry(.6, 0), .2, 9), TT(0x4f9a46)); pl.position.set(-2.5, 1, -1.3); g.add(pl);
    const ln = W3.glow(0xffc070, 1.5); ln.position.set(-1, 3.2, -1.5); g.add(ln);
    g.position.set(0, 0, -60) }
  // the masjid interior
  { const g = G.masjid; const fl = mesh(new T.PlaneGeometry(30, 30).rotateX(-Math.PI / 2), TT({map: rep(P.rug(), 6, 6)}), false); g.add(fl);
    const back = mesh(new T.BoxGeometry(30, 12, .5), TT({map: rep(P.plaster('#efe0c0'), 4, 2)})); back.position.set(0, 6, -8); g.add(back);
    for (let k = -3; k <= 3; k++) { const col = mesh(new T.CylinderGeometry(.35, .4, 6, 10), TT({map: P.plaster('#f2e6cc')})); col.position.set(k * 3.6, 3, -3); g.add(col);
      if (k < 3) { const ar = mesh(new T.TorusGeometry(1.8, .3, 8, 20, Math.PI), TT({map: P.plaster('#f2e6cc')})); ar.position.set(k * 3.6 + 1.8, 6, -3); g.add(ar) } }
    const mih = new T.Mesh(new T.PlaneGeometry(2.4, 4), new T.MeshBasicMaterial({color: 0x1f6a4e})); mih.position.set(0, 2.5, -7.7); g.add(mih);
    const mar = mesh(new T.TorusGeometry(1.2, .2, 8, 16, Math.PI), TT(0xd8b46a)); mar.position.set(0, 4.5, -7.6); g.add(mar);
    for (let k = 0; k < 5; k++) { const l = W3.glow(0xffc070, 1.8); l.position.set(-7 + k * 3.5, 7, -2); g.add(l) }
    S.ml = new T.PointLight(0xffd8a0, 0, 40, 1.4); S.ml.position.set(0, 8, 2); S.ml.castShadow = true; g.add(S.ml);
    g.position.set(0, 0, -200) }
  MAN = W3.person(0xf6f1e4, 0xffffff, W3.SKIN[0]); G.town.add(MAN);
  for (let k = 0; k < 40; k++) { const b = W3.textSprite('+1', '#ffd25a', .55); b.visible = false; W.scene.add(b); BUDS.push(b) }
  const blot = (() => { const c = document.createElement('canvas'); c.width = c.height = 128; const g = c.getContext('2d'); g.fillStyle = '#1a1412'; g.beginPath(); for (let a = 0; a < 6.3; a += .5) { const r = 34 + Math.sin(a * 3) * 8; g.lineTo(64 + Math.cos(a) * r, 64 + Math.sin(a) * r) } g.fill();
    g.strokeStyle = '#ffd25a'; g.lineWidth = 12; g.lineCap = 'round'; g.beginPath(); g.moveTo(34, 34); g.lineTo(94, 94); g.moveTo(94, 34); g.lineTo(34, 94); g.stroke(); const t = new T.CanvasTexture(c); t.encoding = T.sRGBEncoding; return t })();
  for (let k = 0; k < 40; k++) { const s = new T.Sprite(new T.SpriteMaterial({map: blot, transparent: true, depthWrite: false, depthTest: false})); s.scale.set(.45, .45, 1); s.layers.set(W.NOINK); s.visible = false; W.scene.add(s); SINS.push(s) }
  const tones = W3.SKIN, robes = [0xf6f1e4, 0xcfd8d2, 0xe9dcc0, 0xd8e4ea, 0xf0e6d0]; for (let k = 0; k < 10; k++) { const p = W3.person(robes[k % 5], 0xffffff, tones[k % 4], {turban: k % 3 === 0}); G.town.add(p); CROWD.push(p) }
  DROPS = W3.points(60, .09, 0x9ad8ff, false); MOTES = W3.points(200, .16, 0xffe2a0);
  // counters (DOM chips under the captions)
  const css = 'position:absolute;top:1650px;height:64px;padding:0 30px;border-radius:32px;display:flex;align-items:center;font-family:Inter,ML;font-weight:700;font-size:32px;letter-spacing:2px;opacity:0;z-index:5';
  chipD = document.createElement('div'); chipD.style.cssText = css + ';left:110px;background:#f0c96a;color:#06221a'; document.getElementById('stage').appendChild(chipD);
  chipS = document.createElement('div'); chipS.style.cssText = css + ';right:110px;background:rgba(14,18,16,.82);color:#fbf5e6'; document.getElementById('stage').appendChild(chipS) };
function show(...ks) { for (const k in G) G[k].visible = ks.includes(k) }
S.frame = function (W, t, id, ts, TL) { const {V3, sm, lerp, camAt, POST, clamp, H} = W;
  BUDS.forEach(b => b.visible = false); SINS.forEach(b => b.visible = false); DROPS.visible = MOTES.visible = false; CROWD.forEach(p => p.visible = false); S.ml.intensity = 0;
  const walking = id >= 12 && id <= 14, x = S.doorX + WM.pos(t), ph = t < WM.w0 ? 0 : (t < WM.f0 ? (t - WM.w0) / WM.p1 * Math.PI : ((WM.w1 - WM.w0) / WM.p1 + (t - WM.f0) / WM.p2) * Math.PI);
  const day = clamp((t - 2) / 30, 0, 1);
  if (id <= 14) { show('town'); MAN.visible = true; if (MAN.parent !== G.town) G.town.add(MAN);
    MAN.position.set(x, 0, -.9); MAN.rotation.y = id === 10 ? Math.PI * .25 : Math.PI / 2; W.pose(MAN, {walk: walking && t >= WM.w0 && t < WM.f1 + .1 ? 1 : 0, ph, y: .18});
    if (S.wins) S.wins.forEach(w => w.material.color.set(w.userData.lit && day < .5 ? 0xffd48a : 0x55707a));
    if (id === 10) { const k = sm(ts / 6); camAt(V3(x + lerp(1.2, .8, k), lerp(2.6, 2.2, k), lerp(9, 7, k)), V3(x, 1.2, -1)); W.light('dawn', 'dawn', 0, 150); POST.focus = 0; POST.cInf = 10 }
    else if (id === 12 || id === 13) { const k = sm(ts / 4); camAt(V3(x + lerp(.6, .3, k), 2.2, lerp(8, 7.2, k)), V3(x + .3, 1.1, -1)); W.light('dawn', 'golden', day * .5, 140); POST.focus = 0; POST.cInf = 9 }
    else { const k = sm(ts / 2); camAt(V3(x + .3, lerp(2.2, 3.4, k), lerp(7.2, 11, k)), V3(x + .3, 1.1, -1)); W.light('golden', 'day', sm(ts / 4) * .7, 120); POST.focus = 0; POST.cInf = 3 }
    if (walking) { let n = 0; for (const st of WM.steps) { const dt = t - st.t; if (dt < 0 || dt > 1.1 || n >= 40) continue; if (st.fast && H(st.t * 7) > .4) continue; const k = dt / 1.1;
        const b = BUDS[n], s = SINS[n]; n++; b.visible = s.visible = true; const bx = S.doorX + WM.pos(st.t);
        b.position.set(bx + .2, 2.1 + k * 1.6, -.6); b.material.opacity = 1 - k; s.position.set(bx - .5, 1.6 + k * .3, -.4); s.material.opacity = (1 - k) * (k < .15 ? k / .15 : 1); s.scale.setScalar(.45 * (1 - k * .8)) } }
    S.mglow.material.opacity = .7 + .3 * Math.sin(t * 2) }
  else if (id === 11) { show('home'); MAN.visible = true; if (MAN.parent !== G.home) G.home.add(MAN); MAN.position.set(1.5, 0, -.5); MAN.rotation.y = Math.PI; W.pose(MAN, {hold: .8});
    const p = DROPS.geometry.attributes.position; DROPS.visible = true; for (let k = 0; k < p.count; k++) { const y = 1.6 - ((t * 2.2 + H(k)) % 1) * .9; p.setXYZ(k, 1.6 + (H(k + 1) - .5) * .06, y, -60 - 1.45 + (H(k + 2) - .5) * .06) } p.needsUpdate = true;
    const k = sm(ts / 4); camAt(V3(lerp(-2.2, -1.6, k), lerp(2.6, 2.3, k), -60 + lerp(6.2, 5.2, k)), V3(1.4, 1.2, -60.6)); W.light('dawn', 'dawn', 0, 120); POST.focus = 0; POST.cInf = 11;
    const mp = MOTES.geometry.attributes.position; MOTES.visible = true; for (let i = 0; i < 40; i++) { const a = t * 1.5 + i, r = .5 + .2 * Math.sin(t * 3 + i); mp.setXYZ(i, 1.5 + Math.cos(a) * r, 1.6 + Math.sin(a * 1.3) * .6, -60.5 + Math.sin(a) * r * .4) } for (let i = 40; i < 200; i++) mp.setXYZ(i, 0, -99, 0); mp.needsUpdate = true; MOTES.material.opacity = .8 }
  else if (id === 15) { show('masjid'); W.interior(1); MAN.visible = true; if (MAN.parent !== G.masjid) G.masjid.add(MAN); MAN.position.set(0, 0, 1); MAN.rotation.y = Math.PI; W.pose(MAN, {y: -.55, dua: .35});
    S.ml.intensity = 2.4; W.hemi.intensity = .5; W.hemi.color.set(0xffe8c0); const mp = MOTES.geometry.attributes.position; MOTES.visible = true;
    for (let i = 0; i < mp.count; i++) { const y = 9 - ((t * (.5 + H(i) * .5) + H(i + 1) * 9) % 9); mp.setXYZ(i, (H(i + 2) - .5) * 14, y, -200 + (H(i + 3) - .5) * 10) } mp.needsUpdate = true; MOTES.material.opacity = .9;
    const k = sm(ts / 6); camAt(V3(lerp(3.2, 2.6, k), lerp(3.0, 2.7, k), -200 + lerp(6.5, 5.5, k)), V3(0, .9, -199)); POST.focus = 0; POST.cInf = 9; POST.expo = 1.15 }
  else { show('town'); MAN.visible = false; const mx = S.MX; W.light('day', 'day', 0, 110);
    CROWD.forEach((p, i) => { p.visible = true; const lane = ((i % 4) - 1.5) * 1.1, z0 = 5 + (i >> 2) * 2.2 + (i % 2) * .8, z1 = -.6 - (i >> 2) * .3;
      const k = clamp((ts * .9) / (z0 - z1), 0, 1); p.position.set(mx + lane * (1 - .5 * k), 0, lerp(z0, z1, k)); p.rotation.y = Math.PI; W.pose(p, {walk: k < 1 ? 1 : 0, ph: t * 5.4 + i, y: .0}) });
    const k = sm(ts / 10); camAt(V3(mx + lerp(1.6, 1, k), lerp(3.4, 3.8, k), lerp(14, 16, k)), V3(mx, 2.0, 0)); POST.focus = 0; POST.cInf = 3 }
  const n = stepsUpTo(t), on = (walking || id === 15) ? clamp((t - WM.w0 + .3) / .5, 0, 1) : 0;
  const ml = TL.lang === 'ml'; chipD.textContent = ml ? `▲ ${n} പദവികൾ` : `▲ ${n} DEGREES`; chipS.textContent = ml ? `✕ ${n} പാപങ്ങൾ മായ്ച്ചു` : `✕ ${n} SINS ERASED`; chipD.style.opacity = chipS.style.opacity = on;
  return id >= 16 ? CROWD.slice(0, 4) : [MAN] };
return S })();
