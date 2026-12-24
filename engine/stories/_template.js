// TEMPLATE: copy to engine/stories/<slug>.js, then design it from THIS topic's meaning (never re-post the template's scenes as they are).
// Contract: build(W, TL) once; frame(W, t, id, ts, TL) every frame -> t = reel seconds, id = the line's "bg", ts = seconds in this scene;
// return the subjects that must be on screen (checked on every frame). Order inside a scene: camAt FIRST, then light()/interior().
// Framing: the hook text covers y 450-1010 of 1920 on scene 1, a verse card covers 300-1180, captions sit at 1210-1510. Keep the subject's
// head out of those zones: aim the camera ABOVE the person (lookAt y ~2.3) so he stands in the lower-middle, and give card lines a wide shot.
W3.story = (function () {
let T, M = {}, MAN, FRIEND, MOTES;
const SETS = {10: 'room', 11: 'garden', 12: 'shore', 13: 'street', 14: 'mosque', 15: 'hall'};
return {
  build(W, TL) { T = W.T; const {sets: S} = W; for (const k in SETS) { const g = M[SETS[k]] = new T.Group(); g.visible = false; g.position.x = (k - 10) * 600; W.scene.add(g) }   // each set far from the others
    const put = (set, o, x = 0, y = 0, z = 0) => { o.position.set(x, y, z); M[set].add(o); return o };
    M.room.userData.s = put('room', S.room({bed: true})); put('room', S.book(), 0, 0, -1.1);
    put('garden', S.ground(W.P.sand('#a8b060'))); put('garden', S.hills(24, 500, -120, '#9ab070')); for (let k = 0; k < 9; k++) put('garden', S.tree(k), (k - 4) * 4.2, 0, -7 - W.H(k) * 7); put('garden', S.basket(), 1.5, 0, .3); put('garden', S.jar(), -1.6, 0, .4);
    put('shore', S.ground(), 0, 0, 200); M.shore.userData.w = put('shore', S.water(260, 160), 0, -.02, -79); put('shore', S.palm(3), -4.5, 0, 1); put('shore', S.hills(24, 500, -190, '#8a7ab0'));
    put('street', S.ground(W.P.stone('#a89478'))); put('street', S.street(46, {lit: true, seed: 3}), 0, 0, -3); put('mosque', S.ground(W.P.tile(), 400, 400, 4)); put('mosque', S.mosque(), 0, 0, -8); put('mosque', S.palm(1), -8, 0, -4);
    M.hall.userData.s = put('hall', S.hall());
    MAN = W.grounded(W.person(0xf6f1e4, 0xffffff, W.SKIN[0])); FRIEND = W.grounded(W.person(0xb9cdbf, 0xf2ead8, W.SKIN[1], {turban: true})); W.scene.add(MAN, FRIEND); MOTES = W.points(120, .1, 0xffe2a0) },
  frame(W, t, id, ts, TL) { const {V3, sm, lerp, camAt, POST, H} = W, key = SETS[id] || 'mosque', X = M[key].position.x, k = sm(ts / 6); for (const n in M) M[n].visible = n === key;
    const cam = (a, b, look, fov = 40) => camAt(V3(X + lerp(a[0], b[0], k), lerp(a[1], b[1], k), lerp(a[2], b[2], k)), V3(X + look[0], look[1], look[2]), fov);   // slow push/drift; never a static camera
    const at = (p, x, z, ry, o = {}) => { p.visible = true; p.position.set(X + x, 0, z); p.rotation.y = ry; W.pose(p, o) }; FRIEND.visible = false; let must = [MAN]; POST.focus = 0; POST.cInf = 7;
    if (key === 'room') { cam([1.2, 2.5, 7.4], [.6, 2.3, 6.6], [0, 1.9, -1]); W.interior(1); M.room.userData.s.userData.lamp.intensity = 2.2; at(MAN, 0, .2, Math.PI, {sit: 1, hold: .5}) }
    else if (key === 'garden') { cam([1, 2.6, 11], [0, 2.4, 9.8], [0, 2.3, -1]); W.light('day', 'golden', .15, 110); at(MAN, -.6, 0, .9, {hold: .7}); at(FRIEND, .8, 0, -.9, {}); must = [MAN, FRIEND] }
    else if (key === 'shore') { cam([1.5, 2.6, 11.5], [.4, 2.8, 11], [0, 2.6, -2]); W.light('dawn', 'golden', .3, 20); M.shore.userData.w.userData.tick(t); at(MAN, 0, 2, Math.PI, {dua: sm(ts / 2)}) }
    else if (key === 'street') { cam([1.4, 2.6, 10], [.2, 2.6, 10], [0, 2.4, -1]); W.light('night', 'night', 0, 120); const x = -1.2 + ts * .5; at(MAN, x, 0, Math.PI / 2, {walk: 1, ph: t * 5}) }
    else if (key === 'hall') { cam([2.6, 2.8, 8.4], [1.8, 2.6, 7.6], [0, 2.1, -1]); W.interior(1); M.hall.userData.s.userData.lamp.intensity = 2.4; at(MAN, -.8, .6, Math.PI, {sit: 1}); at(FRIEND, .9, .6, Math.PI, {sit: 1, dua: .5}); must = [MAN, FRIEND] }
    else { cam([2, 3.6, 19], [1, 4, 20], [0, 4.4, -2]); W.light('golden', 'day', .5, 120); at(MAN, 0, 3 - Math.min(ts * .8, 5), Math.PI, {walk: 1, ph: t * 5}) }
    const p = MOTES.geometry.attributes.position; MOTES.visible = true; for (let i = 0; i < p.count; i++) p.setXYZ(i, X + (H(i) - .5) * 9 + Math.sin(t * .4 + i) * .3, .3 + ((H(i + 3) * 5 + t * .12) % 5), (H(i + 7) - .5) * 8); p.needsUpdate = true; MOTES.material.opacity = .5;
    return must } } })();
