// PoolUp immersive website.
// Source file. Build with:  npx esbuild src/experience.js --bundle --minify --format=esm --outfile=assets/experience.min.js
// (run inside poolup_server/web/site with three, gsap and lenis installed from npm).

import * as THREE from "three";
import { EffectComposer } from "three/examples/jsm/postprocessing/EffectComposer.js";
import { RenderPass } from "three/examples/jsm/postprocessing/RenderPass.js";
import { UnrealBloomPass } from "three/examples/jsm/postprocessing/UnrealBloomPass.js";
import { OutputPass } from "three/examples/jsm/postprocessing/OutputPass.js";
import { gsap } from "gsap";
import { ScrollTrigger } from "gsap/ScrollTrigger";
import Lenis from "lenis";

gsap.registerPlugin(ScrollTrigger);

const API = "https://poolup.api.serverpod.space/";
const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;
const isMobile = window.matchMedia("(max-width: 760px), (pointer: coarse)").matches;
const $ = (s, r = document) => r.querySelector(s);
const $$ = (s, r = document) => Array.from(r.querySelectorAll(s));

const COLORS = {
  bg: new THREE.Color("#04100b"),
  fog: new THREE.Color("#06150e"),
  fogClean: new THREE.Color("#0a2a1f"),
  solo: new THREE.Color("#ff6a2b"),
  pooled: new THREE.Color("#3dff8a"),
  road: new THREE.Color("#1f6b45"),
  building: new THREE.Color("#12332a"),
  window: new THREE.Color("#ffb46b"),
  smog: new THREE.Color("#8a6a55"),
};

// ---------------------------------------------------------------------------
// Shared scroll state. `progress` is 0..1 over the whole story.
// ---------------------------------------------------------------------------
const state = {
  progress: 0,
  smooth: 0,
  pointer: new THREE.Vector2(0, 0),
  pointerSmooth: new THREE.Vector2(0, 0),
};

// Story keyframes: progress -> scene values.
// pool: 0 = everyone drives alone, 1 = everyone pooled.
// smog: haze and CO2 particles. route: how lit the matched route is.
const KEYS = [
  { at: 0.0, pool: 0.0, smog: 0.55, route: 0.0, cam: [70, 62, 92], look: [0, 0, 0] },
  { at: 0.14, pool: 0.0, smog: 1.0, route: 0.0, cam: [34, 20, 46], look: [0, 2, 0] },
  { at: 0.3, pool: 0.05, smog: 0.9, route: 1.0, cam: [-6, 46, 38], look: [-4, 0, -2] },
  { at: 0.46, pool: 0.85, smog: 0.55, route: 1.0, cam: [-58, 26, 14], look: [-30, 0, -24] },
  { at: 0.62, pool: 1.0, smog: 0.3, route: 0.6, cam: [46, 40, 40], look: [0, 0, -4] },
  { at: 0.8, pool: 1.0, smog: 0.06, route: 0.3, cam: [0, 120, 46], look: [0, 0, 0] },
  { at: 1.0, pool: 1.0, smog: 0.0, route: 0.2, cam: [96, 54, -86], look: [0, 0, 0] },
];

function sampleKeys(p) {
  let a = KEYS[0];
  let b = KEYS[KEYS.length - 1];
  for (let i = 0; i < KEYS.length - 1; i++) {
    if (p >= KEYS[i].at && p <= KEYS[i + 1].at) {
      a = KEYS[i];
      b = KEYS[i + 1];
      break;
    }
  }
  const span = b.at - a.at || 1;
  let t = THREE.MathUtils.clamp((p - a.at) / span, 0, 1);
  t = t * t * (3 - 2 * t); // smoothstep
  const lerp = (x, y) => x + (y - x) * t;
  return {
    pool: lerp(a.pool, b.pool),
    smog: lerp(a.smog, b.smog),
    route: lerp(a.route, b.route),
    cam: a.cam.map((v, i) => lerp(v, b.cam[i])),
    look: a.look.map((v, i) => lerp(v, b.look[i])),
  };
}

// ---------------------------------------------------------------------------
// WebGL scene
// ---------------------------------------------------------------------------
function supportsWebGL() {
  try {
    const c = document.createElement("canvas");
    return !!(window.WebGLRenderingContext && (c.getContext("webgl2") || c.getContext("webgl")));
  } catch (e) {
    return false;
  }
}

function seeded(seed) {
  let s = seed >>> 0;
  return () => {
    s = (s * 1664525 + 1013904223) >>> 0;
    return s / 4294967296;
  };
}

function buildScene(canvas) {
  const renderer = new THREE.WebGLRenderer({
    canvas,
    antialias: !isMobile,
    powerPreference: "high-performance",
    alpha: false,
  });
  const maxDpr = isMobile ? 1.25 : 1.6;
  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, maxDpr));
  renderer.setSize(window.innerWidth, window.innerHeight, false);
  renderer.setClearColor(COLORS.bg, 1);
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  renderer.toneMappingExposure = 1.05;

  const scene = new THREE.Scene();
  scene.fog = new THREE.FogExp2(COLORS.fog.clone(), 0.0105);

  const camera = new THREE.PerspectiveCamera(42, window.innerWidth / window.innerHeight, 0.5, 1200);
  camera.position.set(70, 62, 92);

  // Lights
  scene.add(new THREE.HemisphereLight(0x4fffb0, 0x050a08, 0.55));
  const sun = new THREE.DirectionalLight(0xffd2a1, 1.1);
  sun.position.set(-60, 90, 40);
  scene.add(sun);

  const rand = seeded(7);
  const CITY = 120; // half size

  // Ground
  const ground = new THREE.Mesh(
    new THREE.PlaneGeometry(1600, 1600),
    new THREE.MeshLambertMaterial({ color: 0x051510 })
  );
  ground.rotation.x = -Math.PI / 2;
  scene.add(ground);
  // Sky dome: shaded by the same fog, so the horizon blends into the city
  const sky = new THREE.Mesh(
    new THREE.SphereGeometry(500, 24, 16),
    new THREE.MeshBasicMaterial({ color: 0x000000, side: THREE.BackSide })
  );
  scene.add(sky);

  // Grid glow on the ground
  const grid = new THREE.GridHelper(CITY * 2, 40, 0x0f3b28, 0x0a2a1d);
  grid.position.y = 0.02;
  grid.material.transparent = true;
  grid.material.opacity = 0.55;
  scene.add(grid);

  // Commute routes across "Hyderabad": Kondapur, HITEC City, Gachibowli, Madhapur, Kukatpally
  const places = {
    Kondapur: new THREE.Vector3(-70, 0, -40),
    "HITEC City": new THREE.Vector3(10, 0, -8),
    Gachibowli: new THREE.Vector3(-30, 0, 62),
    Madhapur: new THREE.Vector3(56, 0, -58),
    Kukatpally: new THREE.Vector3(-20, 0, -96),
    "Financial District": new THREE.Vector3(70, 0, 70),
  };
  const routeDefs = [
    ["Kondapur", [-40, -34], [-14, -14], "HITEC City"],
    ["Gachibowli", [-22, 34], [-4, 12], "HITEC City"],
    ["Kukatpally", [-30, -60], [-2, -30], "HITEC City"],
    ["Madhapur", [40, -40], [24, -20], "HITEC City"],
    ["Financial District", [50, 40], [26, 14], "HITEC City"],
    ["Gachibowli", [10, 60], [46, 66], "Financial District"],
    ["Kondapur", [-56, 0], [-44, 36], "Gachibowli"],
  ];
  const routes = routeDefs.map(([from, m1, m2, to]) => {
    const pts = [
      places[from].clone().setY(0.4),
      new THREE.Vector3(m1[0], 0.4, m1[1]),
      new THREE.Vector3(m2[0], 0.4, m2[1]),
      places[to].clone().setY(0.4),
    ];
    return new THREE.CatmullRomCurve3(pts, false, "centripetal");
  });

  // Road ribbons (additive glow tubes)
  const roadMats = [];
  routes.forEach((curve, i) => {
    const mat = new THREE.MeshBasicMaterial({
      color: i === 0 ? COLORS.pooled : COLORS.road,
      transparent: true,
      opacity: i === 0 ? 0.25 : 0.55,
      blending: THREE.AdditiveBlending,
      depthWrite: false,
    });
    roadMats.push(mat);
    const tube = new THREE.Mesh(new THREE.TubeGeometry(curve, 120, i === 0 ? 0.9 : 0.6, 6, false), mat);
    scene.add(tube);
  });

  // Buildings: instanced boxes, avoiding the roads
  const roadSamples = [];
  routes.forEach((c) => c.getSpacedPoints(160).forEach((p) => roadSamples.push(p)));
  const nearRoad = (x, z, r) => {
    for (let i = 0; i < roadSamples.length; i += 2) {
      const p = roadSamples[i];
      if ((p.x - x) ** 2 + (p.z - z) ** 2 < r * r) return true;
    }
    return false;
  };
  const placeNear = Object.values(places);
  const B = isMobile ? 380 : 760;
  const boxGeo = new THREE.BoxGeometry(1, 1, 1);
  boxGeo.translate(0, 0.5, 0);
  const bMat = new THREE.MeshStandardMaterial({
    color: COLORS.building,
    roughness: 0.85,
    metalness: 0.1,
    emissive: new THREE.Color("#0d4a31"),
    emissiveIntensity: 0.55,
  });
  const buildings = new THREE.InstancedMesh(boxGeo, bMat, B);
  const m4 = new THREE.Matrix4();
  const q = new THREE.Quaternion();
  const v = new THREE.Vector3();
  const sc = new THREE.Vector3();
  const tmpColor = new THREE.Color();
  let placed = 0;
  let guard = 0;
  while (placed < B && guard < B * 12) {
    guard++;
    const x = (rand() * 2 - 1) * CITY;
    const z = (rand() * 2 - 1) * CITY;
    if (nearRoad(x, z, 5.5)) continue;
    // taller near hubs (tech parks)
    let hub = 0;
    placeNear.forEach((p) => {
      const d = Math.hypot(p.x - x, p.z - z);
      hub = Math.max(hub, Math.max(0, 1 - d / 38));
    });
    const h = 2 + rand() * 6 + hub * hub * (18 + rand() * 26);
    const w = 2.2 + rand() * 3.2;
    const d = 2.2 + rand() * 3.2;
    v.set(Math.round(x / 3) * 3, 0, Math.round(z / 3) * 3);
    sc.set(w, h, d);
    q.setFromAxisAngle(new THREE.Vector3(0, 1, 0), 0);
    m4.compose(v, q, sc);
    buildings.setMatrixAt(placed, m4);
    tmpColor.copy(COLORS.building).offsetHSL(0, 0, rand() * 0.04 + hub * 0.05);
    buildings.setColorAt(placed, tmpColor);
    placed++;
  }
  buildings.count = placed;
  scene.add(buildings);

  // Window lights: points on tall buildings
  const winCount = isMobile ? 900 : 2200;
  const winPos = new Float32Array(winCount * 3);
  for (let i = 0; i < winCount; i++) {
    const idx = Math.floor(rand() * placed);
    buildings.getMatrixAt(idx, m4);
    m4.decompose(v, q, sc);
    const side = Math.floor(rand() * 4);
    const ox = side < 2 ? (side === 0 ? 0.51 : -0.51) * sc.x : (rand() - 0.5) * sc.x * 0.9;
    const oz = side >= 2 ? (side === 2 ? 0.51 : -0.51) * sc.z : (rand() - 0.5) * sc.z * 0.9;
    winPos[i * 3] = v.x + ox;
    winPos[i * 3 + 1] = 1 + rand() * (sc.y - 1.5);
    winPos[i * 3 + 2] = v.z + oz;
  }
  const winGeo = new THREE.BufferGeometry();
  winGeo.setAttribute("position", new THREE.BufferAttribute(winPos, 3));
  const winMat = new THREE.PointsMaterial({
    color: COLORS.window,
    size: 0.45,
    transparent: true,
    opacity: 0.85,
    blending: THREE.AdditiveBlending,
    depthWrite: false,
  });
  scene.add(new THREE.Points(winGeo, winMat));

  // Vehicles: groups of 3 on a route. Followers merge into the leader as pooling rises.
  const carGeo = new THREE.BoxGeometry(1.5, 0.9, 2.8);
  carGeo.translate(0, 0.65, 0);
  const vMat = new THREE.MeshBasicMaterial({ color: 0xffffff });
  const VEH_POOLED = new THREE.Color("#1fd16a");
  const GROUPS = isMobile ? 26 : 46;
  const vehicles = [];
  for (let g = 0; g < GROUPS; g++) {
    const route = g % routes.length;
    const t0 = rand();
    const speed = (0.012 + rand() * 0.012) * (rand() > 0.5 ? 1 : -1);
    const bike = rand() < 0.35;
    for (let k = 0; k < 3; k++) {
      vehicles.push({
        route,
        group: g,
        lead: k === 0,
        gap: k * 0.012 + rand() * 0.004,
        lane: (rand() - 0.5) * 1.1,
        t0,
        speed,
        bike,
      });
    }
  }
  const vMesh = new THREE.InstancedMesh(carGeo, vMat, vehicles.length);
  vMesh.instanceMatrix.setUsage(THREE.DynamicDrawUsage);
  scene.add(vMesh);

  // Headlight / trail sprites for pooled leaders
  const trailCount = vehicles.length;
  const trailPos = new Float32Array(trailCount * 3);
  const trailGeo = new THREE.BufferGeometry();
  trailGeo.setAttribute("position", new THREE.BufferAttribute(trailPos, 3));
  const trailMat = new THREE.PointsMaterial({
    color: COLORS.pooled,
    size: 3.2,
    transparent: true,
    opacity: 0.0,
    blending: THREE.AdditiveBlending,
    depthWrite: false,
    map: glowTexture(),
  });
  scene.add(new THREE.Points(trailGeo, trailMat));

  // Smog / CO2 particles
  const SMOG = isMobile ? 900 : 2200;
  const smogPos = new Float32Array(SMOG * 3);
  const smogSeed = new Float32Array(SMOG);
  for (let i = 0; i < SMOG; i++) {
    const p = roadSamples[Math.floor(rand() * roadSamples.length)];
    smogPos[i * 3] = p.x + (rand() - 0.5) * 18;
    smogPos[i * 3 + 1] = rand() * 22;
    smogPos[i * 3 + 2] = p.z + (rand() - 0.5) * 18;
    smogSeed[i] = rand();
  }
  const smogGeo = new THREE.BufferGeometry();
  smogGeo.setAttribute("position", new THREE.BufferAttribute(smogPos, 3));
  const smogMat = new THREE.PointsMaterial({
    color: COLORS.smog,
    size: 2.6,
    transparent: true,
    opacity: 0.4,
    depthWrite: false,
    map: glowTexture(),
  });
  const smog = new THREE.Points(smogGeo, smogMat);
  scene.add(smog);

  // Clean-air sparkles that appear as the city pools
  const SP = isMobile ? 300 : 700;
  const spPos = new Float32Array(SP * 3);
  for (let i = 0; i < SP; i++) {
    spPos[i * 3] = (rand() * 2 - 1) * CITY;
    spPos[i * 3 + 1] = 6 + rand() * 50;
    spPos[i * 3 + 2] = (rand() * 2 - 1) * CITY;
  }
  const spGeo = new THREE.BufferGeometry();
  spGeo.setAttribute("position", new THREE.BufferAttribute(spPos, 3));
  const spMat = new THREE.PointsMaterial({
    color: 0x9dffc8,
    size: 0.7,
    transparent: true,
    opacity: 0,
    blending: THREE.AdditiveBlending,
    depthWrite: false,
  });
  const sparkles = new THREE.Points(spGeo, spMat);
  scene.add(sparkles);

  // Pickup pins on the matched route (route 0)
  const pinGeo = new THREE.CylinderGeometry(0.0, 1.2, 3, 16);
  pinGeo.rotateX(Math.PI);
  pinGeo.translate(0, 3, 0);
  const pinMat = new THREE.MeshBasicMaterial({ color: COLORS.pooled, transparent: true, opacity: 0 });
  const pins = [0.0, 0.28, 0.52, 1.0].map((t) => {
    const m = new THREE.Mesh(pinGeo, pinMat);
    m.position.copy(routes[0].getPointAt(t));
    scene.add(m);
    return m;
  });
  const ringGeo = new THREE.RingGeometry(1.6, 2.1, 40);
  ringGeo.rotateX(-Math.PI / 2);
  const rings = pins.map((p) => {
    const r = new THREE.Mesh(
      ringGeo,
      new THREE.MeshBasicMaterial({
        color: COLORS.pooled,
        transparent: true,
        opacity: 0,
        blending: THREE.AdditiveBlending,
        depthWrite: false,
      })
    );
    r.position.copy(p.position).setY(0.15);
    scene.add(r);
    return r;
  });

  // Place labels (HTML, projected each frame)
  const labelLayer = $("#labels");
  const labels = Object.entries(places).map(([name, pos]) => {
    const el = document.createElement("div");
    el.className = "place";
    el.textContent = name;
    labelLayer && labelLayer.appendChild(el);
    return { el, pos: pos.clone().setY(8) };
  });

  // Post-processing (desktop only)
  let composer = null;
  let bloom = null;
  if (!isMobile) {
    composer = new EffectComposer(renderer);
    composer.addPass(new RenderPass(scene, camera));
    bloom = new UnrealBloomPass(new THREE.Vector2(window.innerWidth / 2, window.innerHeight / 2), 0.7, 0.55, 0.32);
    composer.addPass(bloom);
    composer.addPass(new OutputPass());
  }

  function resize() {
    const w = window.innerWidth;
    const h = window.innerHeight;
    camera.aspect = w / h;
    camera.fov = w < 700 ? 58 : 42;
    camera.updateProjectionMatrix();
    renderer.setSize(w, h, false);
    if (composer) composer.setSize(w, h);
  }
  window.addEventListener("resize", resize);
  resize();

  const look = new THREE.Vector3();
  const camPos = new THREE.Vector3(70, 62, 92);
  const lookSmooth = new THREE.Vector3();
  const colorTmp = new THREE.Color();
  let last = performance.now();
  const clock = { getDelta() { const n = performance.now(); const d = (n - last) / 1000; last = n; return d; } };
  let time = 0;
  let running = true;

  document.addEventListener("visibilitychange", () => {
    running = !document.hidden;
    if (running) clock.getDelta();
  });

  function frame() {
    requestAnimationFrame(frame);
    if (!running) return;
    const dt = Math.min(clock.getDelta(), 0.05);
    time += reduceMotion ? 0 : dt;

    state.smooth += (state.progress - state.smooth) * Math.min(1, dt * 4);
    state.pointerSmooth.lerp(state.pointer, Math.min(1, dt * 3));
    const k = sampleKeys(state.smooth);

    // Camera with pointer parallax
    camPos.set(k.cam[0], k.cam[1], k.cam[2]);
    camPos.x += state.pointerSmooth.x * 6;
    camPos.y += state.pointerSmooth.y * 3;
    camera.position.lerp(camPos, Math.min(1, dt * 2.5));
    look.set(k.look[0], k.look[1], k.look[2]);
    lookSmooth.lerp(look, Math.min(1, dt * 2.5));
    camera.lookAt(lookSmooth);

    // Atmosphere
    scene.fog.color.copy(COLORS.fog).lerp(COLORS.fogClean, 1 - k.smog);
    scene.fog.density = 0.006 + k.smog * 0.008;
    renderer.setClearColor(scene.fog.color);
    smogMat.opacity = 0.42 * k.smog;
    spMat.opacity = 0.9 * (1 - k.smog) * k.pool;
    roadMats[0].opacity = 0.2 + k.route * 0.8;
    pinMat.opacity = k.route;
    trailMat.opacity = 0.75 * k.pool;
    if (bloom) bloom.strength = 0.5 + k.pool * 0.3;

    // Smog drifts up
    const sp = smogGeo.attributes.position.array;
    for (let i = 0; i < SMOG; i++) {
      sp[i * 3 + 1] += dt * (0.6 + smogSeed[i] * 1.2);
      if (sp[i * 3 + 1] > 24) sp[i * 3 + 1] = 0;
    }
    smogGeo.attributes.position.needsUpdate = true;
    sparkles.rotation.y = time * 0.01;

    // Pins pulse
    rings.forEach((r, i) => {
      const s = 1 + ((time * 0.8 + i * 0.25) % 1) * 1.6;
      r.scale.set(s, 1, s);
      r.material.opacity = k.route * (1 - ((time * 0.8 + i * 0.25) % 1));
    });

    // Vehicles
    const tp = trailGeo.attributes.position.array;
    for (let i = 0; i < vehicles.length; i++) {
      const veh = vehicles[i];
      const curve = routes[veh.route];
      const base = veh.t0 + time * veh.speed;
      const merge = veh.lead ? 0 : k.pool;
      let t = base - veh.gap * (1 - merge) * Math.sign(veh.speed);
      t = ((t % 1) + 1) % 1;
      const p = curve.getPointAt(t);
      const tan = curve.getTangentAt(t);
      if (veh.speed < 0) tan.negate();
      const side = new THREE.Vector3(-tan.z, 0, tan.x).multiplyScalar(veh.lane * (1 - merge) + (veh.speed < 0 ? -0.9 : 0.9));
      p.add(side);
      // followers shrink into the leader
      let s = veh.lead ? 1 + k.pool * 0.35 : Math.max(0.0001, 1 - merge * 1.05);
      const bikeScale = veh.bike ? 0.55 : 1;
      q.setFromUnitVectors(new THREE.Vector3(0, 0, 1), tan.setY(0).normalize());
      sc.set(s * bikeScale, s * (veh.bike ? 0.9 : 1), s * bikeScale * (veh.bike ? 0.9 : 1));
      m4.compose(p, q, sc);
      vMesh.setMatrixAt(i, m4);
      colorTmp.copy(COLORS.solo).lerp(VEH_POOLED, veh.lead ? k.pool : merge * 0.6);
      vMesh.setColorAt(i, colorTmp);
      if (veh.lead) {
        tp[i * 3] = p.x;
        tp[i * 3 + 1] = p.y + 1.2;
        tp[i * 3 + 2] = p.z;
      } else {
        tp[i * 3 + 1] = -100;
      }
    }
    vMesh.instanceMatrix.needsUpdate = true;
    if (vMesh.instanceColor) vMesh.instanceColor.needsUpdate = true;
    trailGeo.attributes.position.needsUpdate = true;

    // Labels
    const w = window.innerWidth;
    const h = window.innerHeight;
    const show = state.smooth < 0.72;
    labels.forEach((l) => {
      v.copy(l.pos).project(camera);
      const visible = show && v.z < 1 && v.x > -1.1 && v.x < 1.1 && v.y > -1.1 && v.y < 1.1;
      l.el.style.opacity = visible ? "1" : "0";
      if (visible) {
        l.el.style.transform = `translate(-50%, -100%) translate(${((v.x + 1) / 2) * w}px, ${((1 - v.y) / 2) * h}px)`;
      }
    });

    if (composer) composer.render();
    else renderer.render(scene, camera);
  }
  frame();

  return { renderer };
}

function glowTexture() {
  const c = document.createElement("canvas");
  c.width = c.height = 64;
  const g = c.getContext("2d");
  const grd = g.createRadialGradient(32, 32, 0, 32, 32, 32);
  grd.addColorStop(0, "rgba(255,255,255,1)");
  grd.addColorStop(0.35, "rgba(255,255,255,0.45)");
  grd.addColorStop(1, "rgba(255,255,255,0)");
  g.fillStyle = grd;
  g.fillRect(0, 0, 64, 64);
  const tex = new THREE.CanvasTexture(c);
  return tex;
}

// ---------------------------------------------------------------------------
// DOM: smooth scroll, reveals, counters, cursor, magnetic buttons
// ---------------------------------------------------------------------------
function fmt(n, d = 0) {
  return Number(n).toLocaleString("en-IN", { minimumFractionDigits: d, maximumFractionDigits: d });
}

function countTo(el, to, opts = {}) {
  const d = opts.decimals ?? 0;
  const pre = opts.prefix ?? el.dataset.prefix ?? "";
  const suf = opts.suffix ?? el.dataset.suffix ?? "";
  if (reduceMotion) {
    el.textContent = pre + fmt(to, d) + suf;
    return;
  }
  const o = { v: 0 };
  gsap.to(o, {
    v: to,
    duration: 1.8,
    ease: "power3.out",
    onUpdate: () => (el.textContent = pre + fmt(o.v, d) + suf),
  });
}

function splitWords(el) {
  const words = el.innerHTML.split(/(<br\s*\/?>|\s+)/);
  el.innerHTML = words
    .map((w) => {
      if (/^<br/.test(w)) return w;
      if (/^\s+$/.test(w)) return " ";
      if (!w) return "";
      return `<span class="w"><span class="wi">${w}</span></span>`;
    })
    .join("");
}

function setupDom() {
  // Smooth scroll
  let lenis = null;
  if (!reduceMotion) {
    lenis = new Lenis({ lerp: 0.09, smoothWheel: true });
    lenis.on("scroll", ScrollTrigger.update);
    gsap.ticker.add((t) => lenis.raf(t * 1000));
    gsap.ticker.lagSmoothing(0);
  }

  // Anchor links through Lenis
  $$('a[href^="#"]').forEach((a) => {
    a.addEventListener("click", (e) => {
      const id = a.getAttribute("href");
      const target = id.length > 1 && $(id);
      if (!target) return;
      e.preventDefault();
      if (lenis) lenis.scrollTo(target, { offset: -10, duration: 1.6 });
      else target.scrollIntoView();
      $(".menu")?.classList.remove("open");
    });
  });

  // Story progress drives the 3D scene
  ScrollTrigger.create({
    trigger: "#story",
    start: "top top",
    end: "bottom bottom",
    onUpdate: (self) => (state.progress = self.progress),
    onToggle: (self) => document.documentElement.classList.toggle("in-story", self.isActive),
  });

  // Progress bar + chapter index
  const bar = $(".progress i");
  const chapterEls = $$("[data-chapter]");
  const chapterLabel = $(".chapter-label");
  ScrollTrigger.create({
    start: 0,
    end: "max",
    onUpdate: (self) => {
      if (bar) bar.style.transform = `scaleX(${self.progress})`;
    },
  });
  chapterEls.forEach((el) => {
    ScrollTrigger.create({
      trigger: el,
      start: "top 55%",
      end: "bottom 45%",
      onToggle: (self) => {
        if (self.isActive && chapterLabel) chapterLabel.textContent = el.dataset.chapter;
      },
    });
  });

  // Header hides on scroll down
  const header = $(".hdr");
  let lastY = 0;
  ScrollTrigger.create({
    start: 0,
    end: "max",
    onUpdate: (self) => {
      const y = self.scroll();
      header.classList.toggle("solid", y > 40);
      header.classList.toggle("hide", y > lastY && y > 400);
      lastY = y;
    },
  });

  // Headline word reveals
  $$("[data-split]").forEach((el) => {
    splitWords(el);
    if (reduceMotion) return;
    gsap.from(el.querySelectorAll(".wi"), {
      yPercent: 110,
      rotate: 4,
      duration: 1.1,
      ease: "expo.out",
      stagger: 0.04,
      scrollTrigger: { trigger: el, start: "top 85%" },
    });
  });

  // Fade-up blocks
  if (!reduceMotion) {
    $$("[data-reveal]").forEach((el) => {
      gsap.from(el, {
        y: 50,
        opacity: 0,
        duration: 1.1,
        ease: "power3.out",
        scrollTrigger: { trigger: el, start: "top 88%" },
      });
    });
  }

  // Counters
  $$("[data-count]").forEach((el) => {
    ScrollTrigger.create({
      trigger: el,
      start: "top 90%",
      once: true,
      onEnter: () =>
        countTo(el, parseFloat(el.dataset.count), { decimals: parseInt(el.dataset.decimals || "0", 10) }),
    });
  });

  // Solo vs pooled car counter in the merge chapter
  const carsEl = $("#cars-live");
  if (carsEl) {
    ScrollTrigger.create({
      trigger: "#ch-crew",
      start: "top bottom",
      end: "bottom top",
      onUpdate: (self) => {
        const n = Math.round(3 - 2 * THREE.MathUtils.clamp(self.progress * 1.6 - 0.2, 0, 1));
        carsEl.textContent = n;
      },
    });
  }

  // Match score ring
  const ring = $("#match-ring");
  if (ring) {
    const len = 2 * Math.PI * 52;
    ring.style.strokeDasharray = len;
    ring.style.strokeDashoffset = len;
    ScrollTrigger.create({
      trigger: "#ch-match",
      start: "top 60%",
      once: true,
      onEnter: () => {
        gsap.to(ring, { strokeDashoffset: len * (1 - 0.92), duration: 2, ease: "power3.out" });
        const n = $("#match-num");
        if (n) countTo(n, 92);
        $$(".bar-fill").forEach((b, i) =>
          gsap.to(b, { scaleX: parseFloat(b.dataset.v), duration: 1.4, delay: 0.2 + i * 0.1, ease: "power3.out" })
        );
      },
    });
  }

  // Streak flame days
  const days = $$(".streak-days i");
  if (days.length) {
    ScrollTrigger.create({
      trigger: "#ch-habit",
      start: "top 60%",
      once: true,
      onEnter: () => {
        days.forEach((d, i) => gsap.delayedCall(i * 0.18, () => d.classList.add("on")));
        const s = $("#streak-num");
        if (s) gsap.to({ v: 0 }, { v: 7, duration: 1.4, delay: 0.1, ease: "none", onUpdate() { s.textContent = Math.round(this.targets()[0].v); } });
      },
    });
  }

  // Horizontal feature rail (desktop): pinned sideways scroll
  const rail = $(".rail-track");
  if (rail && !isMobile && !reduceMotion) {
    gsap.to(rail, {
      x: () => -(rail.scrollWidth - window.innerWidth + 80),
      ease: "none",
      scrollTrigger: {
        trigger: ".rail",
        start: "top top",
        end: () => "+=" + (rail.scrollWidth - window.innerWidth + 80),
        pin: true,
        scrub: 0.6,
        invalidateOnRefresh: true,
      },
    });
  }

  // Custom cursor
  const cursor = $(".cursor");
  if (cursor && !isMobile && !reduceMotion) {
    const xTo = gsap.quickTo(cursor, "x", { duration: 0.35, ease: "power3" });
    const yTo = gsap.quickTo(cursor, "y", { duration: 0.35, ease: "power3" });
    window.addEventListener("pointermove", (e) => {
      xTo(e.clientX);
      yTo(e.clientY);
    });
    $$("a, button, input").forEach((el) => {
      el.addEventListener("pointerenter", () => cursor.classList.add("big"));
      el.addEventListener("pointerleave", () => cursor.classList.remove("big"));
    });
  } else if (cursor) {
    cursor.remove();
  }

  // Pointer for 3D parallax
  window.addEventListener("pointermove", (e) => {
    state.pointer.set((e.clientX / window.innerWidth) * 2 - 1, -((e.clientY / window.innerHeight) * 2 - 1));
  });

  // Magnetic buttons
  if (!isMobile && !reduceMotion) {
    $$(".mag").forEach((b) => {
      b.addEventListener("pointermove", (e) => {
        const r = b.getBoundingClientRect();
        gsap.to(b, {
          x: (e.clientX - r.left - r.width / 2) * 0.25,
          y: (e.clientY - r.top - r.height / 2) * 0.35,
          duration: 0.4,
          ease: "power3.out",
        });
      });
      b.addEventListener("pointerleave", () => gsap.to(b, { x: 0, y: 0, duration: 0.6, ease: "elastic.out(1, 0.4)" }));
    });
  }

  // Mobile menu
  const menuBtn = $(".menu-toggle");
  menuBtn?.addEventListener("click", () => {
    const open = $(".menu").classList.toggle("open");
    menuBtn.setAttribute("aria-expanded", open ? "true" : "false");
  });

  setupCalculator();
  loadCityImpact();
  return lenis;
}

// ---------------------------------------------------------------------------
// Savings calculator (same split formula as the app)
// ---------------------------------------------------------------------------
function setupCalculator() {
  const calc = $("#calc");
  if (!calc) return;
  const PETROL = 115.69;
  const CO2_PER_KM = 0.116;
  const km = $("#c-km"),
    mil = $("#c-mileage"),
    ppl = $("#c-people");
  const vbtns = $$("[data-vehicle]", calc);
  const out = (id, t) => ($(id).textContent = t);
  function update() {
    const daily = parseFloat(km.value) * 2;
    const kmpl = parseFloat(mil.value);
    const n = parseInt(ppl.value, 10);
    const solo = (daily / kmpl) * PETROL;
    const share = solo / n;
    const saved = solo - share;
    const co2Year = (daily * CO2_PER_KM * (15 / kmpl) * (n - 1) * 240) / 1000;
    out("#o-km", km.value + " km");
    out("#o-mileage", kmpl + " km/l");
    out("#o-people", n === 1 ? "just you" : n + " people");
    out("#r-day", "₹" + fmt(Math.round(saved)));
    out("#r-month", "₹" + fmt(Math.round(saved * 20)));
    out("#r-year", "₹" + fmt(Math.round(saved * 240)));
    out("#r-share", "₹" + fmt(Math.round(share)));
    out("#r-co2", fmt(co2Year, 2) + " t");
    out("#r-cars", fmt(n - 1));
    calc.style.setProperty("--fill-km", (km.value - km.min) / (km.max - km.min));
    calc.style.setProperty("--fill-mil", (mil.value - mil.min) / (mil.max - mil.min));
    calc.style.setProperty("--fill-ppl", (ppl.value - ppl.min) / (ppl.max - ppl.min));
  }
  vbtns.forEach((b) =>
    b.addEventListener("click", () => {
      vbtns.forEach((o) => o.setAttribute("aria-pressed", "false"));
      b.setAttribute("aria-pressed", "true");
      const bike = b.dataset.vehicle === "bike";
      mil.min = bike ? 30 : 8;
      mil.max = bike ? 70 : 25;
      mil.value = bike ? 45 : 15;
      ppl.max = bike ? 2 : 5;
      if (+ppl.value > +ppl.max) ppl.value = ppl.max;
      update();
    })
  );
  [km, mil, ppl].forEach((el) => el.addEventListener("input", update));
  update();
}

// ---------------------------------------------------------------------------
// Live city impact from the Serverpod API (game.cityImpact)
// ---------------------------------------------------------------------------
async function loadCityImpact() {
  const box = $("#live");
  if (!box) return;
  const status = $("#live-status");
  try {
    const ctrl = new AbortController();
    const timer = setTimeout(() => ctrl.abort(), 7000);
    const res = await fetch(API + "game/cityImpact", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: "{}",
      signal: ctrl.signal,
    });
    clearTimeout(timer);
    if (!res.ok) throw new Error("HTTP " + res.status);
    const d = await res.json();
    const set = (key, val, opts) => {
      const el = box.querySelector(`[data-live="${key}"]`);
      if (!el || val == null || isNaN(val)) return;
      const run = () => countTo(el, val, opts);
      ScrollTrigger.create({ trigger: el, start: "top 95%", once: true, onEnter: run });
    };
    set("riders", d.riders);
    set("rides", d.rides);
    set("moneySaved", d.moneySaved, { prefix: "₹" });
    set("co2SavedKg", d.co2SavedKg, { suffix: " kg" });
    set("kmPooled", d.kmPooled, { suffix: " km" });
    set("carTripsAvoided", d.carTripsAvoided);
    set("treesEquivalent", d.treesEquivalent, { decimals: 1 });
    set("avgCrewStreak", d.avgCrewStreak, { decimals: 1, suffix: " days" });
    box.classList.add("is-live");
    if (status) status.textContent = "Live from the PoolUp API on Serverpod Cloud";
    ScrollTrigger.refresh();
  } catch (e) {
    box.classList.add("is-offline");
    if (status) status.textContent = "Live numbers are offline right now. Open the app to see them.";
  }
}

// ---------------------------------------------------------------------------
// Boot
// ---------------------------------------------------------------------------
function boot() {
  document.documentElement.classList.add("js");
  const canvas = $("#scene");
  let webgl = false;
  if (canvas && supportsWebGL()) {
    try {
      buildScene(canvas);
      webgl = true;
    } catch (e) {
      console.warn("WebGL scene failed", e);
    }
  }
  if (!webgl) document.documentElement.classList.add("no-webgl");

  setupDom();

  // Loader
  const loader = $(".loader");
  const pct = $(".loader-pct");
  const o = { v: 0 };
  const done = () => {
    document.documentElement.classList.add("ready");
    if (!reduceMotion) {
      gsap.from(".hero [data-hero]", { y: 80, opacity: 0, duration: 1.4, ease: "expo.out", stagger: 0.08, delay: 0.15 });
    }
    setTimeout(() => loader && loader.remove(), 1200);
    ScrollTrigger.refresh();
  };
  if (reduceMotion || !loader) return done();
  gsap.to(o, {
    v: 100,
    duration: 1.1,
    ease: "power2.inOut",
    onUpdate: () => pct && (pct.textContent = Math.round(o.v)),
    onComplete: done,
  });
}

if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", boot);
else boot();
