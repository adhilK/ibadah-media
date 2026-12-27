// SINCE 2026-12-27: the standard is one shot per spoken line, close camera (orb), furnished sets. Read PLAYBOOK §0 and start from lamp.js; this file only explains the contract.
// TEMPLATE for engine "world" (the daily look). Copy to engine/stories/<slug>.js; worked examples: lamp.js (current standard), thirsty.js (older, wider shots).
//   build(W, TL)                       once: make every set far apart (x = 0, 2000, 4000...) and every character
//   frame(W, t, id, ts, TL, dur)       every frame: t reel seconds, id = the line's "bg", ts/dur = seconds into / length of this scene.
//                                      Everything must be a pure function of t/ts (frames can be re-rendered in any order).
//                                      Return the figures that must be on screen (checked: OFF-FRAME / QA).
//   trans = {11: 'whip'}               scene 11 is entered with a fast blurred pan; without an entry it is a clean cut
// Rhythm: a new picture every 2-3 s. Split a scene into sub-shots with `if (ts < dur * .4) {...} else {...}`.
// Framing (1080x1920): logo at the top, captions at 60-70 % of the height, the hook text covers 23-53 % on scene 1, a verse card 15-62 %.
//   So aim the camera BELOW the person's chest (lookAt y about .5-.9): the figure then sits in the upper middle, above the captions.
//   Half the visible width at distance d is about .19 * d metres (fov 38): two people 2.5 m apart need d of about 9.
// Rules: the Prophet ﷺ and all prophets are never shown, in any form of figure; people listening to him are seen from behind.
//   Companions: person({kind: 'glow'}) (face = light). Everyone else has a blank face. Animals have no eyes or mouth and appear only when the story needs them.
W3.story = (function () {
let W, T, A, MAN, FRIEND;
return {
  trans: {11: 'whip'},
  build(w) { W = w; T = W.T; const {S, H} = W, put = (g, o, x = 0, y = 0, z = 0, ry = 0) => { o.position.set(x, y, z); o.rotation.y = ry; g.add(o); return o };
    A = new T.Group(); W.scene.add(A); const road = [[0, 40], [2, 0], [-6, -60]], hf = (x, z) => W.sm((Math.hypot(x, z) - 10) / 20) * (1 - W.path(x, z, road, 7)) * (W.fbm(x * .03, z * .03) - .36) * 6;
    put(A, S.ground({w: 420, d: 420, seg: 200, height: hf, shade: (x, z) => W.lerp(.88, 1.2, W.path(x, z, road, 3))})); put(A, S.mountains({seed: 5}), 0, 0, -330);
    put(A, S.house({w: 5, tex: 'mud', win: [1.3]}), -4.5, 0, -5); put(A, S.tent(), 5, 0, -6, -.3); put(A, S.jar(), -1.6, 0, -4); A.add(S.palms(Array.from({length: 14}, (_, i) => ({x: (i - 7) * 4.5, z: -14 - H(i) * 12, s: 1 + H(i) * .6, ry: i})))); A.add(S.grass(S.patch(120, 0, -11, 24, 4, 1, .6, hf)));
    MAN = W.person({kind: 'turban', robe: 0xe6d7b8, cloak: 0x7b4a2c}); FRIEND = W.person({kind: 'glow', robe: 0xf0e8d8, cloak: 0x9c7a50}); A.add(MAN, FRIEND) },
  frame(W, t, id, ts, TL, dur) { const at = (p, x, z, ry, o) => { W.pose(p, o); p.position.x = x; p.position.z = z; p.rotation.y = ry };   // ry: 0 = faces +z (the camera side)
    at(MAN, -.9, 0, .9, {R: 'point', k: W.sm(ts)}); at(FRIEND, 1, .1, -.9, {both: 'chest', k: W.sm(ts - .5)});
    W.fly(ts, [[0, -3, 3.4, 12, 0, .9, 0, 38], [dur * .5, -1, 2.2, 10, 0, .7, 0, 37], [dur, 1, 1.8, 9, 0, .6, 0, 36]]);   // keyframes: time, camera xyz, look-at xyz, fov
    W.light('day', 50, {ext: 13}); return [MAN, FRIEND] } } })();
