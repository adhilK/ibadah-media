// toon3d: the "2D-cartoon-in-a-painted-3D-world" look from github.com/mromidev/claude-animated-shorts, ported to
// plain three.js r150 for our reel.html pipeline (Adhil 2026-12-20: use that repo's background style; keep our
// captions). What is ported (values from its lights.ts / shade.ts / ink.ts / lensblur.ts / grade.ts):
//   - two-tone world shading: albedo x mix(violet shade, warm lit, sun term) with real shadow-map visibility
//   - hand-painted canvas textures (plaster, mud brick, stone, sand, wood, fabric)
//   - ink pass: near-black lines on depth jumps (near side) and creases, width ~5 px near -> 3 px far at 1080x1920
//   - depth of field by depth (thin-lens CoC gather), fog = horizon colour, gradient sky with painted clouds
//   - display grade: gentle S curve, saturation, sRGB encode
// People are 3D capsules with plain heads: NO faces, ever. No animals. Prophets/companions are never figures.
(function () {
const T = THREE; T.ColorManagement.legacyMode = false;
const Q = +(window.W3Q || 1080), W = Q, HH = Math.round(Q * 16 / 9);                       // render size (CSS-scaled to 1080x1920); ink widths scale with HH
const canvas = document.getElementById('w3');
canvas.width = W; canvas.height = HH;
const R = new T.WebGLRenderer({canvas, antialias: false, preserveDrawingBuffer: true});
R.setPixelRatio(1); R.setSize(W, HH, false); R.shadowMap.enabled = true; R.shadowMap.type = T.PCFSoftShadowMap;
R.outputEncoding = T.LinearEncoding; R.toneMapping = T.NoToneMapping; R.autoClear = true;
const scene = new T.Scene(); const cam = new T.PerspectiveCamera(40, W / HH, .2, 1500);
scene.fog = new T.Fog(0xb8d0ec, 25, 300);
const NOINK = 3; cam.layers.enable(NOINK);
const clamp = (x, a, b) => Math.max(a, Math.min(b, x)), lerp = (a, b, k) => a + (b - a) * k;
const sm = x => { x = clamp(x, 0, 1); return x * x * x * (x * (x * 6 - 15) + 10) };
function H(n) { const s = Math.sin(n * 127.1 + 311.7) * 43758.5453; return s - Math.floor(s) }
function noise2(x, y) { const ix = Math.floor(x), iy = Math.floor(y), fx = x - ix, fy = y - iy, u = fx * fx * (3 - 2 * fx), v = fy * fy * (3 - 2 * fy);
  const a = H(ix + iy * 57), b = H(ix + 1 + iy * 57), c = H(ix + (iy + 1) * 57), d = H(ix + 1 + (iy + 1) * 57); return lerp(lerp(a, b, u), lerp(c, d, u), v) }
const fbm = (x, y) => { let v = 0, a = .5; for (let i = 0; i < 4; i++) { v += a * noise2(x, y); x *= 2.03; y *= 2.03; a *= .5 } return v };
const V3 = (x, y, z) => new T.Vector3(x, y, z);

// ---------------- two-tone shading (shade.ts) ----------------
const TONE = {uLitCol: {value: V3(1.5, 1.44, 1.32)}, uShadeCol: {value: V3(.6, .58, .86)}, uShadeLift: {value: V3(.05, .06, .11)},
  uLambert: {value: .35}, uSideK: {value: .84}, uTerm: {value: .2}, uSat: {value: 1.08}, uTT: {value: 1}, uRim: {value: .28}};
const LFB = T.ShaderChunk.lights_fragment_begin
  .replace("directLight.color *= ( directLight.visible && receiveShadow ) ? getShadow( directionalShadowMap[ i ]",
           "sunVis = ( directLight.visible && receiveShadow ) ? getShadow( directionalShadowMap[ i ]")
  .replace("vDirectionalShadowCoord[ i ] ) : 1.0;", "vDirectionalShadowCoord[ i ] ) : 1.0;\n\t\tdirectLight.color *= sunVis;");
if (!LFB.includes('directLight.color *= sunVis')) console.error('toon3d: lights chunk changed');
const TWO = `
#if NUM_DIR_LIGHTS > 0
{ vec3 sunV = directionalLights[ 0 ].direction; vec3 upV = normalize( ( viewMatrix * vec4( 0.0, 1.0, 0.0, 0.0 ) ).xyz );
  float ndl = max( dot( geometry.normal, sunV ), 0.0 ); float sunTerm = sunVis * smoothstep( 0.0, uTerm, ndl );
  float skyK = mix( uSideK, 1.0, 0.5 + 0.5 * dot( geometry.normal, upV ) ); vec3 lit = uLitCol * mix( 1.0, ndl, uLambert );
  vec3 alb = max( mix( vec3( dot( diffuseColor.rgb, vec3( 0.2126, 0.7152, 0.0722 ) ) ), diffuseColor.rgb, uSat ), 0.0 );
  vec3 tt = alb * mix( uShadeCol, lit, sunTerm ) * skyK + uShadeLift * ( 1.0 - sunTerm );
  float rimK = pow( 1.0 - max( dot( geometry.normal, geometry.viewDir ), 0.0 ), 3.0 ) * smoothstep( -0.2, 0.7, dot( geometry.normal, upV ) * 0.5 + dot( geometry.normal, sunV ) * 0.5 + 0.3 );
  #ifndef FLAT_SHADED
  tt += uLitCol * alb * rimK * uRim;
  #endif
  reflectedLight.directDiffuse = mix( reflectedLight.directDiffuse, tt, uTT );
  reflectedLight.indirectDiffuse = mix( reflectedLight.indirectDiffuse, vec3( 0.0 ), uTT ); }
#endif`;
function TT(o) { // o: color | {color, map, side, emissive}
  if (typeof o !== 'object') o = {color: o};
  const m = new T.MeshLambertMaterial({color: o.color ?? 0xffffff, map: o.map || null, side: o.side || T.FrontSide, flatShading: o.flat !== false,
    emissive: o.emissive || 0x000000, vertexColors: !!o.vc});
  m.onBeforeCompile = sh => { Object.assign(sh.uniforms, TONE);
    sh.fragmentShader = sh.fragmentShader.replace('#include <common>', '#include <common>\nuniform vec3 uLitCol; uniform vec3 uShadeCol; uniform vec3 uShadeLift; uniform float uLambert; uniform float uSideK; uniform float uTerm; uniform float uSat; uniform float uTT; uniform float uRim;')
      .replace('#include <lights_fragment_begin>', 'float sunVis = 1.0;\n' + LFB).replace('#include <lights_fragment_end>', '#include <lights_fragment_end>\n' + TWO) };
  m.customProgramCacheKey = () => 'tt3'; return m }

// ---------------- painted textures (paint.ts style) ----------------
function rng(seed) { let s = (seed * 9301 + 49297) % 233280 || 1; return () => { s = (s * 16807) % 2147483647; return (s - 1) / 2147483646 } }
const TEX = {};
function ctex(key, w, h, draw) { if (TEX[key]) return TEX[key]; const c = document.createElement('canvas'); c.width = w; c.height = h;
  draw(c.getContext('2d'), rng(key.length * 131 + key.charCodeAt(0))); const t = new T.CanvasTexture(c); t.encoding = T.sRGBEncoding;
  t.wrapS = t.wrapT = T.RepeatWrapping; t.anisotropy = 4; TEX[key] = t; return t }
const pick = (r, a) => a[Math.floor(r() * a.length) % a.length];
function blotch(g, r, cols, n, s) { for (let i = 0; i < n; i++) { g.fillStyle = pick(r, cols); g.beginPath(); g.ellipse(r() * 512, r() * 512, s * (.5 + r()), s * (.3 + r() * .6), r() * 3, 0, 7); g.fill() } }
const P = {
  plaster: (base = '#e8c99a', k = 'plaster') => ctex(k + base, 512, 512, (g, r) => { g.fillStyle = base; g.fillRect(0, 0, 512, 512);
    blotch(g, r, ['rgba(255,240,210,.25)', 'rgba(150,100,60,.12)', 'rgba(255,255,255,.12)'], 90, 60);
    for (let i = 0; i < 400; i++) { g.fillStyle = pick(r, ['rgba(120,80,50,.18)', 'rgba(255,245,220,.25)']); g.fillRect(r() * 512, r() * 512, 2 + r() * 4, 2) }
    g.strokeStyle = 'rgba(110,70,45,.25)'; g.lineWidth = 2; for (let i = 0; i < 6; i++) { let x = r() * 512, y = r() * 512; g.beginPath(); g.moveTo(x, y); for (let k = 0; k < 4; k++) { x += (r() - .5) * 40; y += 10 + r() * 20; g.lineTo(x, y) } g.stroke() } }),
  mud: (base = '#c08a58') => ctex('mud' + base, 512, 512, (g, r) => { g.fillStyle = '#8a5a36'; g.fillRect(0, 0, 512, 512);
    for (let row = 0; row < 12; row++) { let x = row % 2 ? -30 : 0; while (x < 512) { const w = 60 + r() * 30; const c = new T.Color(base); c.offsetHSL((r() - .5) * .02, (r() - .5) * .1, (r() - .5) * .08);
      g.fillStyle = '#' + c.getHexString(); g.fillRect(x + 2, row * 43 + 2, w - 4, 39); g.fillStyle = 'rgba(255,240,200,.12)'; g.fillRect(x + 2, row * 43 + 2, w - 4, 6); x += w } } }),
  stone: (base = '#b8916c') => ctex('stone' + base, 512, 512, (g, r) => { g.fillStyle = base; g.fillRect(0, 0, 512, 512);
    blotch(g, r, ['rgba(90,60,40,.22)', 'rgba(255,230,190,.18)', 'rgba(120,90,110,.12)'], 120, 50);
    g.strokeStyle = 'rgba(60,40,30,.35)'; g.lineWidth = 3; for (let i = 0; i < 14; i++) { let x = r() * 512, y = r() * 512; g.beginPath(); g.moveTo(x, y); for (let k = 0; k < 3; k++) { x += (r() - .5) * 70; y += (r() - .5) * 70; g.lineTo(x, y) } g.stroke() } }),
  sand: (base = '#e0a868') => ctex('sand' + base, 512, 512, (g, r) => { g.fillStyle = base; g.fillRect(0, 0, 512, 512);
    blotch(g, r, ['rgba(255,220,160,.25)', 'rgba(170,100,50,.15)'], 80, 70);
    g.lineCap = 'round'; for (let i = 0; i < 260; i++) { g.strokeStyle = pick(r, ['rgba(255,235,190,.35)', 'rgba(160,95,50,.2)']); g.lineWidth = 2; const x = r() * 512, y = r() * 512; g.beginPath(); g.moveTo(x, y); g.quadraticCurveTo(x + 15, y - 4, x + 30, y); g.stroke() }
    for (let i = 0; i < 90; i++) { g.fillStyle = pick(r, ['#9a6a44', '#c79a70', '#7a5a48']); g.beginPath(); g.arc(r() * 512, r() * 512, 1.5 + r() * 2.5, 0, 7); g.fill() } }),
  wood: (base = '#9a6438') => ctex('wood' + base, 256, 256, (g, r) => { for (let i = 0; i < 8; i++) { const c = new T.Color(base); c.offsetHSL(0, 0, (r() - .5) * .08); g.fillStyle = '#' + c.getHexString(); g.fillRect(0, i * 32, 256, 30);
    g.strokeStyle = 'rgba(60,35,20,.3)'; g.lineWidth = 1.5; for (let k = 0; k < 3; k++) { g.beginPath(); g.moveTo(0, i * 32 + 6 + k * 8); g.bezierCurveTo(80, i * 32 + r() * 30, 170, i * 32 + r() * 30, 256, i * 32 + 6 + k * 8); g.stroke() } g.fillStyle = 'rgba(40,20,10,.7)'; g.fillRect(0, i * 32 + 30, 256, 2) } }),
  fabric: (a = '#9a3a2e', b = '#e8d2a0') => ctex('fab' + a + b, 256, 256, (g, r) => { g.fillStyle = a; g.fillRect(0, 0, 256, 256); g.fillStyle = b; for (let i = 0; i < 4; i++) g.fillRect(0, 20 + i * 64, 256, 10);
    g.fillStyle = 'rgba(255,255,255,.1)'; for (let i = 0; i < 4; i++) g.fillRect(0, 36 + i * 64, 256, 4) }),
  tile: () => ctex('tile', 512, 512, (g, r) => { g.fillStyle = '#e9dcc0'; g.fillRect(0, 0, 512, 512); for (let y = 0; y < 8; y++) for (let x = 0; x < 8; x++) { g.fillStyle = pick(r, ['#ead9b8', '#e0cca6', '#f1e4c6']); g.fillRect(x * 64 + 2, y * 64 + 2, 60, 60) }
    g.strokeStyle = 'rgba(31,122,90,.55)'; g.lineWidth = 4; for (let y = 0; y < 8; y++) for (let x = 0; x < 8; x++) { g.beginPath(); g.arc(x * 64 + 32, y * 64 + 32, 14, 0, 7); g.stroke() } }),
  rug: () => ctex('rug', 512, 512, (g, r) => { g.fillStyle = '#8a2a26'; g.fillRect(0, 0, 512, 512); g.strokeStyle = '#d8b46a'; g.lineWidth = 8; g.strokeRect(20, 20, 472, 472);
    g.fillStyle = '#1f4a3c'; for (let i = 0; i < 5; i++) { g.beginPath(); g.moveTo(256, 60 + i * 90); g.lineTo(300, 100 + i * 90); g.lineTo(256, 140 + i * 90); g.lineTo(212, 100 + i * 90); g.fill() } }),
};
const rep = (t, x, y) => { const c = t.clone(); c.needsUpdate = true; c.repeat.set(x, y); return c };

// ---------------- geometry helpers ----------------
function jitter(g, amt, seed = 1) { const p = g.attributes.position, map = {};
  for (let i = 0; i < p.count; i++) { const k = p.getX(i).toFixed(3) + ',' + p.getY(i).toFixed(3) + ',' + p.getZ(i).toFixed(3);
    if (!map[k]) { const s = seed + i * .37; map[k] = [(H(s) - .5) * amt, (H(s + 1.7) - .5) * amt, (H(s + 3.1) - .5) * amt] }
    const d = map[k]; p.setXYZ(i, p.getX(i) + d[0], p.getY(i) + d[1], p.getZ(i) + d[2]) } g.computeVertexNormals(); return g }
function mesh(g, m, cast = true) { const o = new T.Mesh(g, m); o.castShadow = cast; o.receiveShadow = true; return o }
function rock(r, tex, seed, det = 1) { return mesh(jitter(new T.IcosahedronGeometry(r, det), r * .3, seed), TT({map: rep(tex, 1.5, 1.5)})) }
function box(w, h, d, m) { return mesh(new T.BoxGeometry(w, h, d), m) }

// ---------------- sky (painted gradient + sun + clouds + stars), fog ----------------
const SK = {c0: {value: new T.Color()}, c1: {value: new T.Color()}, c2: {value: new T.Color()}, c3: {value: new T.Color()}, c4: {value: new T.Color()},
  e: {value: [0, 4, 10, 20, 40]}, sunDir: {value: V3(0, .1, -1)}, sunDisc: {value: new T.Color(0)}, stars: {value: 0}, t: {value: 0}};
const sky = new T.Mesh(new T.SphereGeometry(1000, 40, 20), new T.ShaderMaterial({side: T.BackSide, depthWrite: false, fog: false, uniforms: SK,
  vertexShader: 'varying vec3 vP;void main(){vP=normalize(position);gl_Position=projectionMatrix*modelViewMatrix*vec4(position,1.);}',
  fragmentShader: `uniform vec3 c0,c1,c2,c3,c4,sunDisc,sunDir;uniform float e[5];uniform float stars,t;varying vec3 vP;
  float h(vec3 p){return fract(sin(dot(p,vec3(12.9898,78.233,37.719)))*43758.5453);}
  void main(){float el=degrees(asin(clamp(vP.y,-1.,1.)));vec3 c=c0;
   c=mix(c,c1,smoothstep(e[0],e[1],el));c=mix(c,c2,smoothstep(e[1],e[2],el));c=mix(c,c3,smoothstep(e[2],e[3],el));c=mix(c,c4,smoothstep(e[3],e[4],el));
   float s=max(dot(vP,normalize(sunDir)),0.);c+=sunDisc*(smoothstep(.9994,.9997,s)*4.+pow(s,40.)*.5+pow(s,6.)*.12);
   vec3 q=floor(vP*300.);c+=vec3(1.,.95,.85)*step(.9978,h(q))*smoothstep(2.,15.,el)*stars*(.6+.4*sin(t*2.+h(q)*40.));
   gl_FragColor=vec4(c,1.);}`}));
sky.layers.set(NOINK); scene.add(sky);
const cloudTex = (() => { const c = document.createElement('canvas'); c.width = 512; c.height = 256; const g = c.getContext('2d'); const r = rng(7);
  for (let i = 0; i < 16; i++) { const x = 90 + r() * 330, y = 150 - r() * 60, rr = 40 + r() * 55; const gr = g.createRadialGradient(x, y - rr * .3, rr * .2, x, y, rr);
    gr.addColorStop(0, 'rgba(255,255,255,1)'); gr.addColorStop(.75, 'rgba(240,236,250,.95)'); gr.addColorStop(1, 'rgba(220,220,245,0)'); g.fillStyle = gr; g.beginPath(); g.arc(x, y, rr, 0, 7); g.fill() }
  const t = new T.CanvasTexture(c); t.encoding = T.sRGBEncoding; return t })();
const CLOUDS = []; for (let i = 0; i < 9; i++) { const m = new T.Sprite(new T.SpriteMaterial({map: cloudTex, transparent: true, fog: false, depthWrite: false, color: 0xffffff}));
  const a = -Math.PI * .5 + (i / 9 - .5) * 2.4, d = 650; m.position.set(Math.sin(a) * d, 120 + H(i) * 140, -Math.cos(a) * d); m.scale.set(260 + H(i + 3) * 200, 130 + H(i + 4) * 90, 1);
  m.layers.set(NOINK); scene.add(m); CLOUDS.push(m) }
const moon = new T.Mesh(new T.SphereGeometry(14, 24, 16), new T.MeshBasicMaterial({color: 0xfff2cf, fog: false})); moon.position.set(-260, 330, -760); moon.layers.set(NOINK); scene.add(moon);

// ---------------- lights + presets (lights.ts) ----------------
const sun = new T.DirectionalLight(0xffffff, 2.8); sun.castShadow = true; sun.shadow.mapSize.set(2048, 2048);
Object.assign(sun.shadow.camera, {left: -30, right: 30, top: 30, bottom: -30, near: 1, far: 400}); sun.shadow.bias = -.0004; sun.shadow.normalBias = .03;
scene.add(sun); scene.add(sun.target);
const hemi = new T.HemisphereLight(0xdcecff, 0xb49a78, .55); scene.add(hemi);
const C = h => new T.Color(h);
const LIGHT = {
  day: {lit: [1.58, 1.5, 1.33], shade: [.3, .29, .36], lift: [.05, .06, .11], term: .2, sat: 1.08, sky: ['#b8d0ec', '#9cbfea', '#6a9fe0', '#4f8cdb', '#3373cc'], fog: '#b8d0ec', fogN: 25, fogF: 300, disc: '#000000', sunEl: 48, sunAz: 75, stars: 0, clouds: 1},
  golden: {lit: [1.5, .68, .24], shade: [.15, .15, .3], lift: [.04, .06, .17], term: .07, sat: 1.1, sky: ['#ffc47c', '#f7ae78', '#e8967c', '#c4848e', '#8a6f8a'], fog: '#efb489', fogN: 50, fogF: 380, disc: '#ffcf9e', sunEl: 7, sunAz: 6, stars: 0, clouds: .9},
  dusk: {lit: [1.2, .62, .38], shade: [.12, .12, .28], lift: [.03, .04, .14], term: .1, sat: 1.1, sky: ['#f0a070', '#c8788a', '#7a5a96', '#3c3c7c', '#1d2160'], fog: '#a8708a', fogN: 40, fogF: 330, disc: '#ff9a6a', sunEl: 4, sunAz: 20, stars: .3, clouds: .6},
  night: {lit: [.42, .5, .85], shade: [.06, .07, .16], lift: [.02, .03, .09], term: .2, sat: 1.0, sky: ['#2a3a70', '#1d2a58', '#121c44', '#0a1232', '#050a20'], fog: '#1d2a58', fogN: 30, fogF: 280, disc: '#000000', sunEl: 50, sunAz: 120, stars: 1, clouds: .12},
  dawn: {lit: [1.55, 1.05, .7], shade: [.2, .2, .36], lift: [.05, .06, .14], term: .12, sat: 1.1, sky: ['#ffcf9a', '#ffb487', '#d89aa0', '#8a8ac0', '#4a68b0'], fog: '#f0b896', fogN: 45, fogF: 360, disc: '#ffe0b0', sunEl: 10, sunAz: 150, stars: 0, clouds: .9},
};
const _c = new T.Color();
function light(a, b, k = 0, az = null) { const P = LIGHT[a], Q = LIGHT[b || a]; const L3 = (x, y) => V3(lerp(x[0], y[0], k), lerp(x[1], y[1], k), lerp(x[2], y[2], k));
  TONE.uLitCol.value.copy(L3(P.lit, Q.lit)); TONE.uShadeCol.value.copy(L3(P.shade, Q.shade)); TONE.uShadeLift.value.copy(L3(P.lift, Q.lift));
  TONE.uTerm.value = lerp(P.term, Q.term, k); TONE.uSat.value = lerp(P.sat, Q.sat, k); TONE.uTT.value = 1;
  ['c0', 'c1', 'c2', 'c3', 'c4'].forEach((n, i) => SK[n].value.copy(C(P.sky[i]).lerp(C(Q.sky[i]), k)));
  SK.sunDisc.value.copy(C(P.disc).lerp(C(Q.disc), k)); SK.stars.value = lerp(P.stars, Q.stars, k);
  scene.fog.color.copy(C(P.fog).lerp(C(Q.fog), k)); scene.fog.near = lerp(P.fogN, Q.fogN, k); scene.fog.far = lerp(P.fogF, Q.fogF, k);
  CLOUDS.forEach(c => { c.material.opacity = lerp(P.clouds, Q.clouds, k); c.material.color.copy(C(P.sky[1]).lerp(C(Q.sky[1]), k).lerp(C('#ffffff'), .6)) });
  moon.visible = SK.stars.value > .3;
  // sun direction: camera-relative azimuth (0 = straight ahead/backlit, 90 = screen right, 180 = behind camera)
  const el = lerp(P.sunEl, Q.sunEl, k) * Math.PI / 180, azd = (az ?? lerp(P.sunAz, Q.sunAz, k)) * Math.PI / 180;
  const f = new T.Vector3(); cam.getWorldDirection(f); f.y = 0; f.normalize(); const rt = V3(-f.z, 0, f.x);
  const dir = f.clone().multiplyScalar(Math.cos(azd)).add(rt.multiplyScalar(Math.sin(azd))).multiplyScalar(Math.cos(el)); dir.y = Math.sin(el); dir.normalize();
  SK.sunDir.value.copy(dir); sun.position.copy(sun.target.position).add(dir.clone().multiplyScalar(150));
  sun.color.set(0xffffff); sun.intensity = 1; hemi.intensity = .5 }
function interior(lit = .9) { // lamps/point lights do the work: ordinary Lambert, no two-tone
  TONE.uTT.value = 0; sun.intensity = 0; hemi.intensity = .35 * lit; hemi.color.set(0x7a6a9a); hemi.groundColor.set(0x3a2418);
  scene.fog.color.set(0x0a0605); scene.fog.near = 30; scene.fog.far = 120 }

// ---------------- faceless people ----------------
const SKIN = [0xc58a5e, 0x9a6440, 0xe0b08a, 0xb07850];
// Smooth-shaded (flat:false) with enough segments that neither the shading nor the ink pass shows facets.
const cloth = hex => ctex('cloth' + hex, 256, 256, (g, r) => { g.fillStyle = '#fff'; g.fillRect(0, 0, 256, 256);
  for (let i = 0; i < 46; i++) { g.strokeStyle = pick(r, ['rgba(120,100,120,.10)', 'rgba(255,255,255,.5)', 'rgba(90,80,110,.07)']); g.lineWidth = 2 + r() * 7; const x = r() * 256; g.beginPath(); g.moveTo(x, 256); g.quadraticCurveTo(x + (r() - .5) * 18, 130, x + (r() - .5) * 10, r() * 110); g.stroke() } });
function person(robe, wrap, skin, opt = {}) { const g = new T.Group(), top = new T.Group(), S = (c, m) => TT({color: c, map: m || null, flat: false});
  const rb = S(robe, cloth('a')), sk = S(skin), wr = S(wrap);
  // robe: narrow shoulders, straight body, flared hem with soft folds that die out towards the chest
  const prof = [[.40, 0], [.405, .03], [.375, .22], [.345, .45], [.325, .7], [.315, .92], [.31, 1.08], [.295, 1.2], [.24, 1.31], [.14, 1.385], [.085, 1.41]].map(q => new T.Vector2(q[0], q[1]));
  const lg = new T.LatheGeometry(new T.SplineCurve(prof).getPoints(26), 48); { const p = lg.attributes.position; for (let i = 0; i < p.count; i++) { const x = p.getX(i), y = p.getY(i), z = p.getZ(i), th = Math.atan2(z, x);
    const f = 1 + .05 * Math.sin(th * 9 + 1) * Math.pow(Math.max(0, 1 - y / 1.05), 1.3); p.setXYZ(i, x * f, y, z * f * .86) } lg.computeVertexNormals();
    // weld the seam normals of the lathe
    const n = lg.attributes.normal, row = 27, last = 48 * row; for (let j = 0; j < row; j++) { const v = V3(n.getX(j) + n.getX(last + j), n.getY(j) + n.getY(last + j), n.getZ(j) + n.getZ(last + j)).normalize(); n.setXYZ(j, v.x, v.y, v.z); n.setXYZ(last + j, v.x, v.y, v.z) } }
  const body = mesh(lg, rb); g.add(body); g.add(top);
  const neck = mesh(new T.CylinderGeometry(.085, .1, .16, 18), sk); neck.position.y = 1.42; top.add(neck);
  const head = mesh(new T.SphereGeometry(.235, 36, 26), sk); head.position.y = 1.67; head.scale.set(.92, 1.1, .96); top.add(head);   // plain head: NO face
  if (opt.turban) { for (const [r, y, w] of [[.2, 1.79, .085], [.17, 1.87, .08]]) { const tb = mesh(new T.TorusGeometry(r, w, 14, 36), wr); tb.rotation.x = Math.PI / 2 + .1; tb.position.y = y; top.add(tb) }
    const dm = mesh(new T.SphereGeometry(.17, 24, 12, 0, Math.PI * 2, 0, Math.PI / 2), wr); dm.position.y = 1.87; top.add(dm) }
  else { const kp = [[.232, 0], [.236, .02], [.228, .13], [.19, .19], [.1, .215], [0, .22]].map(q => new T.Vector2(q[0], q[1])); const cap = mesh(new T.LatheGeometry(kp, 36), wr); cap.position.y = 1.745; cap.rotation.x = -.06; cap.scale.z = 1.03; top.add(cap) }
  if (opt.tail) { const tl = mesh(new T.CapsuleGeometry(.075, .4, 6, 14), wr); tl.scale.z = .4; tl.position.set(0, 1.5, -.25); top.add(tl) }
  const arms = []; for (const s of [-1, 1]) { const p = new T.Group(); p.position.set(.235 * s, 1.235, 0);
    const sh = mesh(new T.SphereGeometry(.108, 24, 16), rb); sh.position.y = -.02; p.add(sh);
    const a = mesh(new T.LatheGeometry([[.105, 0], [.1, -.2], [.112, -.42], [.13, -.56], [.1, -.555]].map(q => new T.Vector2(q[0], q[1])).reverse(), 22), rb); p.add(a);
    const hd = mesh(new T.SphereGeometry(.075, 18, 14), sk); hd.scale.set(.8, 1.25, .95); hd.position.y = -.62; p.add(hd); p.rotation.z = .1 * s; top.add(p); arms.push(p) }
  const legs = []; for (const s of [-1, 1]) { const l = mesh(new T.CapsuleGeometry(.075, .16, 6, 14).rotateX(Math.PI / 2), S(0x4a3226)); l.position.set(.14 * s, .07, .06); g.add(l); legs.push(l) }
  g.userData = {arms, legs, top, body}; return g }
// o: walk 0..1 with phase ph, dua (hands raised), hold (hands forward), sit (kneeling/sitting on the floor), y
function pose(p, o = {}) { const u = p.userData, a = u.arms, L = u.legs; const dua = o.dua || 0, walk = o.walk || 0, ph = o.ph || 0, hold = o.hold || 0, sit = o.sit || 0;
  for (let k = 0; k < 2; k++) { const s = k ? 1 : -1;
    a[k].rotation.x = lerp(Math.sin(ph + k * Math.PI) * .55 * walk, -1.25, Math.max(dua, hold * .9)); a[k].rotation.z = .1 * s - .42 * s * dua;
    L[k].position.z = .06 + Math.sin(ph + k * Math.PI) * .16 * walk; L[k].position.y = .07 + Math.max(0, Math.cos(ph + k * Math.PI)) * .08 * walk; L[k].visible = sit < .5 }
  u.top.position.y = -.56 * sit; u.body.scale.set(1 + .32 * sit, 1 - .4 * sit, 1 + .5 * sit); u.top.rotation.z = Math.sin(ph) * .02 * walk;
  p.position.y = (o.y || 0) + Math.abs(Math.sin(ph)) * .05 * walk }

// ---------------- arched windows and doors (never a flat yellow rectangle) ----------------
function archShape(w, h, S = T.Shape) { const s = new S(), r = w / 2; s.moveTo(-r, 0); s.lineTo(r, 0); s.lineTo(r, h - r); s.absarc(0, h - r, r, 0, Math.PI, false); s.lineTo(-r, 0); return s }
function archUV(g, w, h) { const p = g.attributes.position, uv = g.attributes.uv; for (let i = 0; i < p.count; i++) uv.setXY(i, p.getX(i) / w + .5, p.getY(i) / h); return g }
const winTex = lit => ctex(lit ? 'winlit' : 'windark', 256, 384, (g, r) => { const gr = g.createRadialGradient(128, 250, 10, 128, 220, 260);
  if (lit) { gr.addColorStop(0, '#ffe9ae'); gr.addColorStop(.45, '#f6b960'); gr.addColorStop(1, '#a85a28') } else { gr.addColorStop(0, '#5d7884'); gr.addColorStop(1, '#22333f') } g.fillStyle = gr; g.fillRect(0, 0, 256, 384);
  g.fillStyle = lit ? 'rgba(150,60,30,.35)' : 'rgba(190,200,200,.14)'; g.beginPath(); g.moveTo(0, 0); g.quadraticCurveTo(90, 180, 30, 384); g.lineTo(0, 384); g.fill(); g.beginPath(); g.moveTo(256, 0); g.quadraticCurveTo(166, 180, 226, 384); g.lineTo(256, 384); g.fill();
  g.strokeStyle = '#4a2c18'; g.lineWidth = 12; g.beginPath(); g.moveTo(128, 0); g.lineTo(128, 384); g.moveTo(0, 150); g.lineTo(256, 150); g.stroke(); g.lineWidth = 5; // turned-wood lattice in the lower half
  for (let i = -8; i < 12; i++) { g.beginPath(); g.moveTo(i * 32, 384); g.lineTo(i * 32 + 234, 150); g.moveTo(i * 32 + 234, 384); g.lineTo(i * 32, 150); g.stroke() } });
const doorwayTex = () => ctex('doorway', 384, 640, (g, r) => { const gr = g.createLinearGradient(0, 0, 0, 640); gr.addColorStop(0, '#8a4a1e'); gr.addColorStop(.35, '#e2a04c'); gr.addColorStop(.72, '#ffdf9a'); gr.addColorStop(1, '#c98a48'); g.fillStyle = gr; g.fillRect(0, 0, 384, 640);
  for (const [w, h, c] of [[250, 440, 'rgba(120,64,26,.55)'], [224, 414, '#f7c877'], [120, 270, 'rgba(110,60,28,.6)'], [100, 250, '#2f7a5c']]) { g.fillStyle = c; const y = 520, q = w / 2; g.beginPath(); g.moveTo(192 - q, y); g.lineTo(192 - q, y - h + q); g.arc(192, y - h + q, q, Math.PI, 0); g.lineTo(192 + q, y); g.fill() }
  g.fillStyle = '#8f2f28'; g.beginPath(); g.moveTo(110, 520); g.lineTo(274, 520); g.lineTo(384, 640); g.lineTo(0, 640); g.fill(); g.strokeStyle = '#e0b866'; g.lineWidth = 5; for (let i = 0; i < 4; i++) { const y = 532 + i * i * 9; g.beginPath(); g.moveTo(100 - i * 26, y); g.lineTo(284 + i * 26, y); g.stroke() }
  for (const x of [128, 192, 256]) { const y = x === 192 ? 175 : 215; g.strokeStyle = '#4a2c18'; g.lineWidth = 3; g.beginPath(); g.moveTo(x, 0); g.lineTo(x, y); g.stroke(); const l = g.createRadialGradient(x, y + 10, 2, x, y + 10, 46); l.addColorStop(0, 'rgba(255,252,225,1)'); l.addColorStop(.3, 'rgba(255,232,160,.85)'); l.addColorStop(1, 'rgba(255,215,120,0)'); g.fillStyle = l; g.beginPath(); g.arc(x, y + 10, 46, 0, 7); g.fill() } });
const FRAME = {};
function arched(w, h, faceMat, frameMat, bw = .11, depth = .16) { const g = new T.Group(), k = [w, h, bw].join();
  const F = FRAME[k] = FRAME[k] || (() => { const face = archUV(new T.ShapeGeometry(archShape(w, h), 20), w, h), sh = archShape(w + bw * 2, h + bw); sh.holes.push(archShape(w, h, T.Path)); return {face, ring: new T.ExtrudeGeometry(sh, {depth, bevelEnabled: false, curveSegments: 20})} })();
  const f = new T.Mesh(F.face, faceMat); f.position.z = .01; g.add(f); g.add(mesh(F.ring, frameMat)); g.userData.face = f; return g }
function windowArch(w, h, lit, frame, sill = true) { const fm = TT(frame), g = arched(w, h, new T.MeshBasicMaterial({map: winTex(lit)}), fm); if (sill) { const s = mesh(new T.BoxGeometry(w + .42, .12, .32), fm); s.position.set(0, -.06, .13); g.add(s) }
  g.userData.lit = m => { g.userData.face.material.map = winTex(m) }; return g }
function doorArch(w, h, wood, frame) { const g = arched(w, h, TT({map: rep(P.wood(wood), 1, 1)}), TT({map: P.plaster(frame)}), .16, .14); const st = TT(0x3a2418), br = TT({color: 0xd8b46a, flat: false});
  const mid = mesh(new T.BoxGeometry(.05, h - .05, .05), st); mid.position.set(0, h / 2, .03); g.add(mid); for (const s of [-1, 1]) { const k = mesh(new T.SphereGeometry(.05, 14, 10), br); k.position.set(s * .12, h * .45, .06); g.add(k) } return g }
function gateArch(w, h, frame) { return arched(w, h, new T.MeshBasicMaterial({map: doorwayTex()}), TT(frame), .22, .4) }   // lit open doorway of a mosque
// soft round contact shadow so people never look pasted on the ground
function grounded(p, r = .62) { const m = new T.Mesh(new T.PlaneGeometry(r * 2, r * 2).rotateX(-Math.PI / 2), new T.MeshBasicMaterial({map: DOT, color: 0x120c1c, transparent: true, opacity: .42, depthWrite: false})); m.position.y = .015; m.layers.set(NOINK); p.add(m); return p }

// ---------------- particles (NOINK) ----------------
const DOT = (() => { const c = document.createElement('canvas'); c.width = c.height = 64; const g = c.getContext('2d'); const r = g.createRadialGradient(32, 32, 0, 32, 32, 32);
  r.addColorStop(0, 'rgba(255,255,255,1)'); r.addColorStop(.45, 'rgba(255,255,255,.7)'); r.addColorStop(1, 'rgba(255,255,255,0)'); g.fillStyle = r; g.fillRect(0, 0, 64, 64); return new T.CanvasTexture(c) })();
function points(n, size, color, additive = true) { const g = new T.BufferGeometry(); g.setAttribute('position', new T.Float32BufferAttribute(new Float32Array(n * 3), 3));
  const m = new T.PointsMaterial({size, color, map: DOT, transparent: true, depthWrite: false, blending: additive ? T.AdditiveBlending : T.NormalBlending, sizeAttenuation: true});
  const p = new T.Points(g, m); p.frustumCulled = false; p.layers.set(NOINK); scene.add(p); return p }
function glow(color, size) { const s = new T.Sprite(new T.SpriteMaterial({map: DOT, color, transparent: true, depthWrite: false, blending: T.AdditiveBlending}));
  s.scale.set(size, size, 1); s.layers.set(NOINK); return s }
function textSprite(txt, color = '#ffd25a', size = 1) { const c = document.createElement('canvas'); c.width = 256; c.height = 128; const g = c.getContext('2d');
  g.font = '800 84px Inter'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.lineWidth = 14; g.strokeStyle = '#1a1208'; g.strokeText(txt, 128, 66); g.fillStyle = color; g.fillText(txt, 128, 66);
  const t = new T.CanvasTexture(c); t.encoding = T.sRGBEncoding; const s = new T.Sprite(new T.SpriteMaterial({map: t, transparent: true, depthWrite: false, depthTest: false}));
  s.scale.set(size * 2, size, 1); s.layers.set(NOINK); s.renderOrder = 10; return s }

// ---------------- post: ink (ink.ts), depth of field (lensblur.ts), grade (grade.ts) ----------------
const RT = (o = {}) => new T.WebGLRenderTarget(W, HH, Object.assign({type: T.HalfFloatType, minFilter: T.LinearFilter, magFilter: T.LinearFilter, depthBuffer: false}, o));
const rtMain = RT({depthBuffer: true, depthTexture: new T.DepthTexture(W, HH, T.UnsignedIntType)});
const rtN = RT({minFilter: T.NearestFilter, magFilter: T.NearestFilter, depthBuffer: true, depthTexture: new T.DepthTexture(W, HH, T.UnsignedIntType)});
const rtMask = RT({type: T.UnsignedByteType, minFilter: T.NearestFilter, magFilter: T.NearestFilter});
const rtA = RT(), rtB = RT();
const normalMat = new T.ShaderMaterial({side: T.DoubleSide,
  vertexShader: 'varying vec3 vV;void main(){vec4 mv=modelViewMatrix*vec4(position,1.);vV=mv.xyz;gl_Position=projectionMatrix*mv;}',
  fragmentShader: 'varying vec3 vV;void main(){vec3 n=normalize(cross(dFdx(vV),dFdy(vV)));gl_FragColor=vec4(n,1.);}'});
const FSV = 'varying vec2 vUv;void main(){vUv=uv;gl_Position=vec4(position.xy,0.,1.);}';
const fs = (frag, uniforms) => new T.ShaderMaterial({vertexShader: FSV, fragmentShader: frag, uniforms, depthTest: false, depthWrite: false});
const texel = new T.Vector2(1 / W, 1 / HH);
const maskMat = fs(`#include <packing>
uniform sampler2D tN,tD,tMD;uniform vec2 texel;uniform float cN,cF,p00,p11,px;varying vec2 vUv;
const vec2 ST[4]=vec2[4](vec2(1.,0.),vec2(0.,1.),vec2(1.,1.),vec2(1.,-1.));const float SL[4]=float[4](1.,1.,1.41421,1.41421);
float dist(sampler2D t,vec2 uv){return -perspectiveDepthToViewZ(textureLod(t,uv,0.).x,cN,cF);}
vec3 vp(vec2 uv,float d){vec2 n=uv*2.-1.;return vec3(n.x*d/p00,n.y*d/p11,-d);}
float crease(vec3 n0,vec3 P0,float zc,vec2 uq,float zq){vec4 nq=textureLod(tN,uq,0.);if(nq.a<.5||abs(zq-zc)>zc*.01)return 0.;
 float k=1.-smoothstep(.57,.77,dot(n0,nq.xyz));if(dot(vp(uq,zq)-P0,n0)>0.)k*=.7;return k;}
void main(){vec4 nc=textureLod(tN,vUv,0.);if(nc.a<.5){gl_FragColor=vec4(0.);return;}
 float zc=dist(tD,vUv);float zm=dist(tMD,vUv);if(zm<zc*.985-.03){gl_FragColor=vec4(0.);return;}
 float t=clamp(log(zc/6.)/log(90./6.),0.,1.);float w=mix(5.1,3.3,t)*px;float hc=.5*w*.8;float Wc=1./zc;vec3 n0=nc.xyz;vec3 P0=vp(vUv,zc);float eD=0.,eN=0.;
 for(int a=0;a<4;a++){for(int r=1;r<=7;r++){vec2 o=ST[a]*texel*float(r);float d=(float(r)-.5)*SL[a];float cw=clamp(w+.5-d,0.,1.);float ch=clamp(hc+.5-d,0.,1.);
  if(cw<=0.&&ch<=0.)break;float z1=dist(tD,vUv-o),z2=dist(tD,vUv+o);float s=(1./z1+1./z2-2.*Wc)/Wc;eD=max(eD,smoothstep(.01,.03,-s)*cw);
  if(ch>0.)eN=max(eN,max(crease(n0,P0,zc,vUv-o,z1),crease(n0,P0,zc,vUv+o,z2))*ch);}}
 float ink=max(eD,eN)*mix(1.,.95,t)*(1.-smoothstep(150.,450.,zc));gl_FragColor=vec4(ink,clamp((zc-60.)/300.,0.,1.),0.,1.);}`,
  {tN: {value: rtN.texture}, tD: {value: rtN.depthTexture}, tMD: {value: rtMain.depthTexture}, texel: {value: texel}, cN: {value: .2}, cF: {value: 1500}, p00: {value: 1}, p11: {value: 1}, px: {value: HH / 1920}});
const compMat = fs(`#include <packing>
uniform sampler2D tC,tM,tD;uniform vec2 texel;uniform vec3 fogC;uniform float cN,cF,focus,cInf,inkK;varying vec2 vUv;
float m(float x,float y){return texture2D(tM,vUv+vec2(x,y)*texel).r;}
void main(){float a=(4.*m(0.,0.)+2.*(m(1.,0.)+m(-1.,0.)+m(0.,1.)+m(0.,-1.))+m(1.,1.)+m(-1.,1.)+m(1.,-1.)+m(-1.,-1.))/16.;
 vec3 c=texture2D(tC,vUv).rgb;vec3 inkC=mix(vec3(.012),fogC,texture2D(tM,vUv).g*.3);
 vec3 g=pow(max(c,0.),vec3(1./2.2));gl_FragColor=vec4(pow(mix(g,pow(inkC,vec3(1./2.2)),a*inkK),vec3(2.2)),1.);}`,
  {tC: {value: rtMain.texture}, tM: {value: rtMask.texture}, texel: {value: texel}, fogC: {value: new T.Color()}, inkK: {value: 1}});
const dofMat = fs(`#include <packing>
uniform sampler2D tC,tD;uniform vec2 texel;uniform float cN,cF,focus,cInf,px;varying vec2 vUv;
float dist(vec2 uv){return -perspectiveDepthToViewZ(texture2D(tD,uv).x,cN,cF);}
float coc(float d){float c=cInf*px*(1.-focus/max(d,1e-3));if(c<0.)c*=1.4;return clamp(abs(c),0.,22.*px);}
void main(){vec3 c0=texture2D(tC,vUv).rgb;if(cInf<.25){gl_FragColor=vec4(c0,1.);return;}float d0=dist(vUv);float R=coc(d0);
 vec3 acc=c0;float ws=1.;if(R>.6){for(int i=0;i<40;i++){float rr=sqrt((float(i)+.5)/40.)*R;float a=float(i)*2.39996;vec2 s=vUv+vec2(cos(a),sin(a))*rr*texel;
  float ds=dist(s);float rs=coc(ds);if(ds>d0)rs=min(rs,R);float w=clamp(rs-rr+.5,0.,1.);acc+=texture2D(tC,s).rgb*w;ws+=w;}}
 gl_FragColor=vec4(acc/ws,1.);}`,
  {tC: {value: rtA.texture}, tD: {value: rtMain.depthTexture}, texel: {value: texel}, cN: {value: .2}, cF: {value: 1500}, focus: {value: 10}, cInf: {value: 0}, px: {value: HH / 1920}});
const gradeMat = fs(`uniform sampler2D tC;uniform float sat,expo;uniform vec3 tintS;varying vec2 vUv;
vec3 enc(vec3 c){c=clamp(c,0.,1.);return mix(c*12.92,1.055*pow(c,vec3(1./2.4))-.055,step(vec3(.0031308),c));}
void main(){vec3 c=texture2D(tC,vUv).rgb*expo;float pk=max(c.r,max(c.g,c.b));if(pk>.78){float k=.78+.22*(1.-exp(-(pk-.78)/.22));c*=k/pk;}
 vec3 s=enc(c);s=mix(s,s*s*(3.-2.*s),.22);float y=dot(s,vec3(.2126,.7152,.0722));s=vec3(y)+sat*(s-vec3(y));s+=tintS*(1.-smoothstep(0.,.55,y));
 vec2 q=vUv-.5;s*=1.-.16*smoothstep(.34,.80,length(q*vec2(1.,.86)));s+=(fract(sin(dot(gl_FragCoord.xy,vec2(12.9898,78.233)))*43758.5453)-.5)/255.;
 gl_FragColor=vec4(clamp(s,0.,1.),1.);}`, {tC: {value: rtB.texture}, sat: {value: 1.06}, expo: {value: 1}, tintS: {value: V3(.006, .0, .02)}});
const fsScene = new T.Scene(), fsCam = new T.OrthographicCamera(-1, 1, 1, -1, 0, 1), quad = new T.Mesh(new T.PlaneGeometry(2, 2), maskMat); quad.frustumCulled = false; fsScene.add(quad);
const POST = {focus: 10, cInf: 0, ink: 1, expo: 1, sat: 1.06};
CLOUDS.forEach(c => c.userData.o = c.position.clone()); const MOON0 = moon.position.clone();
function frameRender() {
  sky.position.copy(cam.position); const cx = cam.position.x, cz = cam.position.z; CLOUDS.forEach(c => c.position.set(c.userData.o.x + cx, c.userData.o.y, c.userData.o.z + cz)); moon.position.set(MOON0.x + cx, MOON0.y, MOON0.z + cz);   // the sky travels with the camera
  const e = cam.projectionMatrix.elements;
  for (const m of [maskMat, dofMat]) { m.uniforms.cN.value = cam.near; m.uniforms.cF.value = cam.far }
  maskMat.uniforms.p00.value = e[0]; maskMat.uniforms.p11.value = e[5];
  R.setRenderTarget(rtMain); R.setClearColor(0x000000, 1); R.clear(); R.render(scene, cam);
  const mask = cam.layers.mask; cam.layers.disable(NOINK); scene.overrideMaterial = normalMat; const fog = scene.fog;
  R.shadowMap.autoUpdate = false; R.setClearColor(0x000000, 0); R.setRenderTarget(rtN); R.clear(); R.render(scene, cam);
  cam.layers.mask = mask; scene.overrideMaterial = null; R.shadowMap.autoUpdate = true; R.setClearColor(0x000000, 1);
  quad.material = maskMat; R.setRenderTarget(rtMask); R.render(fsScene, fsCam);
  compMat.uniforms.fogC.value.copy(fog.color); compMat.uniforms.inkK.value = POST.ink; quad.material = compMat; R.setRenderTarget(rtA); R.render(fsScene, fsCam);
  dofMat.uniforms.focus.value = POST.focus; dofMat.uniforms.cInf.value = POST.cInf; quad.material = dofMat; R.setRenderTarget(rtB); R.render(fsScene, fsCam);
  gradeMat.uniforms.expo.value = POST.expo; gradeMat.uniforms.sat.value = POST.sat; quad.material = gradeMat; R.setRenderTarget(null); R.render(fsScene, fsCam) }

let LOOK = new T.Vector3();
function camAt(p, l, fov) { cam.position.copy(p); cam.lookAt(l); LOOK.copy(l); if (fov) { cam.fov = fov; cam.updateProjectionMatrix() } sun.target.position.copy(l); sun.target.updateMatrixWorld() }
const shake = (t, a) => V3(Math.sin(t * 61) * a, Math.sin(t * 47 + 1) * a, 0);
const W3 = window.W3 = {T, scene, cam, sun, hemi, R, TT, P, rep, jitter, mesh, rock, box, windowArch, doorArch, gateArch, arched, grounded, person, pose, points, glow, textSprite, light, interior, camAt, shake,
  POST, H, fbm, clamp, lerp, sm, V3, SKIN, NOINK, moon,
  story: null,
  render(t, TL) { if (!this.story) return; if (!this._built) { this.story.build(this, TL); this._built = true }
    const bg = TL.bg; let i = 0; while (i + 1 < bg.length && t >= bg[i + 1].start) i++;
    POST.cInf = 0; POST.ink = 1; POST.expo = 1; POST.sat = 1.06;
    const must = this.story.frame(this, t, bg[i].scene, t - bg[i].start, TL) || [];
    // QA guard (Adhil 2026-12-20: characters kept falling out of frame): every subject the story names must be on screen
    cam.updateMatrixWorld(); for (const o of must) { if (!o.visible) continue; const v = new T.Vector3(); o.getWorldPosition(v); v.y += 1.2; v.project(cam);
      if (v.z > 1 || Math.abs(v.x) > .82 || v.y < -.75 || v.y > .55) (window.W3MISS = window.W3MISS || []).push(+t.toFixed(2)) }
    if (POST.focus <= 0) POST.focus = cam.position.distanceTo(LOOK); SK.t.value = t; frameRender() }};
})();
