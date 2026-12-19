/*
 * PoolUp website engine. One requestAnimationFrame loop reads each act's rect once a frame, eases
 * the act's progress (0 to 1 while its sticky stage is pinned) toward the scroll position, and
 * writes transforms only for acts on screen. It stops when everything has settled and restarts on
 * scroll or resize. Lenis smooths the wheel. Under reduced motion (data-mode="poster") every scene
 * shows its final state.
 */
(function () {
  "use strict";

  var doc = document.documentElement;
  var root = document.getElementById("root");
  var film = doc.dataset.mode !== "poster";
  var SVGNS = "http://www.w3.org/2000/svg";

  var clamp = function (v, a, b) {
    if (a === undefined) a = 0;
    if (b === undefined) b = 1;
    return Math.min(b, Math.max(a, v));
  };
  var lerp = function (a, b, t) { return a + (b - a) * t; };
  var easeOut = function (t) { return 1 - Math.pow(1 - t, 3); };
  var easeInOut = function (t) { return t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2; };
  var DP_LERP = 0.22;
  var AMBIENT = { story: 1 };

  var one = function (k) { return root.querySelector('[data-t="' + k + '"]'); };
  var kids = function (k) { var el = one(k); return el ? Array.prototype.slice.call(el.children) : []; };
  var tf = function (el, v) { if (el) el.style.transform = v; };
  var op = function (el, v) { if (el) el.style.opacity = String(v); };

  // A top-down car, nose up, with four seats that fill with people.
  var CAR_TOP =
    '<svg viewBox="0 0 30 58" aria-hidden="true">' +
    '<rect x="1.5" y="1.5" width="27" height="55" rx="9" fill="#c6ff3d" stroke="#0a0b0d" stroke-width="2"/>' +
    '<path d="M6 13 Q15 8 24 13 L23 19 Q15 16.5 7 19 Z" fill="#23303d"/>' +
    '<path d="M7 45 Q15 47.5 23 45 L24 50 Q15 53 6 50 Z" fill="#23303d"/>' +
    '<rect x="6" y="20" width="18" height="24" rx="4" fill="rgba(0,0,0,.14)"/>' +
    '<circle class="mHead" cx="10.5" cy="25" r="3.4"/><circle class="mHead" cx="19.5" cy="25" r="3.4"/>' +
    '<circle class="mHead" cx="10.5" cy="37" r="3.4"/><circle class="mHead" cx="19.5" cy="37" r="3.4"/>' +
    '<rect x="5" y="2.5" width="6" height="2.6" rx="1.3" fill="#fff6c2"/><rect x="19" y="2.5" width="6" height="2.6" rx="1.3" fill="#fff6c2"/>' +
    "</svg>";
  function setHeads(el, n) {
    var heads = el.querySelectorAll(".mHead");
    for (var i = 0; i < heads.length; i++) {
      heads[i].setAttribute("fill", i < n ? "#2b1d14" : "transparent");
      heads[i].setAttribute("stroke", i < n ? "#f3c99d" : "transparent");
    }
    var c = el.querySelector(".mapCarCount");
    if (c && c.textContent !== String(n)) c.textContent = String(n);
  }

  /* ----- theme toggle ----- */
  var themeBtn = one("theme");
  var meta = document.querySelector('meta[name="theme-color"]');
  function syncTheme() {
    var t = doc.dataset.theme;
    themeBtn.setAttribute("aria-label", t === "dark" ? "Switch to light mode" : "Switch to dark mode");
    if (meta) meta.setAttribute("content", t === "dark" ? "#050607" : "#fafbf7");
  }
  themeBtn.addEventListener("click", function () {
    var next = doc.dataset.theme === "dark" ? "light" : "dark";
    root.classList.add("themeFade");
    doc.dataset.theme = next;
    try { localStorage.setItem("poolup-theme", next); } catch (e) {}
    syncTheme();
    restyleMap();
    setTimeout(function () { root.classList.remove("themeFade"); }, 500);
  });
  matchMedia("(prefers-color-scheme: light)").addEventListener("change", function (e) {
    var saved = null;
    try { saved = localStorage.getItem("poolup-theme"); } catch (err) {}
    if (saved) return;
    doc.dataset.theme = e.matches ? "light" : "dark";
    syncTheme();
    restyleMap();
  });
  syncTheme();

  /* ----- acts and rail ----- */
  var acts = Array.prototype.slice.call(root.querySelectorAll("section[data-act]")).map(function (el) {
    return { id: el.dataset.act, el: el, sc: el.querySelector(".scroll") || el, p: 0, dp: 0, on: false };
  });
  var label = function (i) {
    var a = acts[i] || acts[0];
    return a.el.dataset.cue ? "Cue " + a.el.dataset.cue + ": " + a.el.dataset.label : a.el.dataset.label;
  };

  var railList = one("rail");
  acts.forEach(function (a, i) {
    var li = document.createElement("li");
    var b = document.createElement("button");
    b.type = "button";
    b.setAttribute("data-rail", "");
    var s = document.createElement("span");
    s.className = "railLabel";
    s.textContent = label(i);
    b.appendChild(s);
    b.addEventListener("click", function () { goTo(a.el); });
    li.appendChild(b);
    railList.appendChild(li);
  });
  var rail = Array.prototype.slice.call(railList.querySelectorAll("button"));

  var lenis = null;
  function goTo(el) {
    if (lenis) lenis.scrollTo(el, { duration: 1.4 });
    else el.scrollIntoView();
  }
  root.querySelectorAll('a[href^="#"]').forEach(function (a) {
    a.addEventListener("click", function (e) {
      var id = a.getAttribute("href").slice(1);
      var el = id && document.getElementById(id);
      if (!el) return;
      e.preventDefault();
      goTo(el);
    });
  });

  var $ = {
    nav: one("nav"),
    progress: one("progress"),
    beats: Array.prototype.slice.call(root.querySelectorAll("[data-beat]")),
    vehicles: one("vehicles"),
    storyStats: one("storyStats"),
    sVeh: one("sVeh"),
    sSeats: one("sSeats"),
    sCost: one("sCost"),
    hint: one("hint"),
    map: one("map"),
    stops: kids("stops"),
    kmNow: one("kmNow"),
    kmBar: one("kmBar"),
    plates: kids("plates"),
    rule: one("rule"),
    tiles: kids("tiles"),
    bow: kids("bow"),
    finalMsg: one("finalMsg"),
    team: one("team"),
    cta: one("cta"),
  };

  /* ----- the opening story: twenty people alone, then six shared vehicles ----- */
  // Lanes run left to right toward HITEC City. Each vehicle belongs to a pool group; the first of a
  // group stays and fills with people, the others drive into it and fade.
  var LANES = [96, 210, 324];
  var V = [];
  (function buildTraffic() {
    if (!$.vehicles) return;
    var solo = ["#6b7280", "#9ca3af", "#4b5563", "#a8a29e", "#78716c", "#94a3b8", "#64748b", "#d6d3d1"];
    // 16 cars in 4 crews of 4, 4 bikes in 2 pairs.
    var groupsCar = [[0, 1, 2, 3], [4, 5, 6, 7], [8, 9, 10, 11], [12, 13, 14, 15]];
    var poolSlots = [
      { lane: 0, x: 120 }, { lane: 1, x: 520 }, { lane: 2, x: 260 }, { lane: 0, x: 980 },
      { lane: 2, x: 1180 }, { lane: 1, x: 1340 },
    ];
    var i, k = 0;
    for (i = 0; i < 20; i++) {
      var bike = i >= 16;
      var lane = i % 3, col = Math.floor(i / 3);
      var v = {
        bike: bike,
        jx: 30 + col * 222 + lane * 54 + (bike ? 60 : 0),
        jy: LANES[lane] + (bike ? 34 : 0),
        group: bike ? 4 + Math.floor((i - 16) / 2) : Math.floor(i / 4),
        lead: bike ? (i - 16) % 2 === 0 : i % 4 === 0,
        size: bike ? 2 : 4,
        phase: Math.random() * 6,
      };
      var g = document.createElementNS(SVGNS, "g");
      g.setAttribute("class", "veh");
      var color = solo[k++ % solo.length];
      if (!bike) {
        g.innerHTML =
          '<rect class="vBody" x="-62" y="-27" width="124" height="54" rx="15" fill="' + color + '"/>' +
          '<path class="vGlass" d="M26 -21 Q36 0 26 21 L16 19 Q22 0 16 -19 Z"/>' +
          '<path class="vGlass" d="M-44 -19 Q-50 0 -44 19 L-38 18 Q-42 0 -38 -18 Z"/>' +
          '<rect class="vRoof" x="-34" y="-20" width="48" height="40" rx="8"/>' +
          '<circle class="vHead" cx="2" cy="-9" r="7.5"/><circle class="vHead off" cx="2" cy="9" r="7.5"/>' +
          '<circle class="vHead off" cx="-22" cy="-9" r="7.5"/><circle class="vHead off" cx="-22" cy="9" r="7.5"/>' +
          '<rect class="vLight" x="56" y="-22" width="5" height="10" rx="2"/><rect class="vLight" x="56" y="12" width="5" height="10" rx="2"/>' +
          '<rect class="vBrake" x="-62" y="-22" width="4" height="11" rx="2"/><rect class="vBrake" x="-62" y="11" width="4" height="11" rx="2"/>';
      } else {
        g.innerHTML =
          '<rect class="vBody" x="-30" y="-7" width="60" height="14" rx="7" fill="' + color + '"/>' +
          '<rect x="-36" y="-4" width="12" height="8" rx="4" fill="#111"/><rect x="24" y="-4" width="12" height="8" rx="4" fill="#111"/>' +
          '<circle class="vHead" cx="4" cy="0" r="7.5"/><circle class="vHead off" cx="-14" cy="0" r="7.5"/>' +
          '<rect class="vBrake" x="-37" y="-3" width="3" height="6" rx="1.5"/>';
      }
      $.vehicles.appendChild(g);
      v.el = g;
      v.heads = g.querySelectorAll(".vHead");
      v.brakes = g.querySelectorAll(".vBrake");
      v.body = g.querySelector(".vBody");
      V.push(v);
    }
    V.forEach(function (v) {
      var slot = poolSlots[v.group];
      v.px = slot.x;
      v.py = LANES[slot.lane] + (v.bike ? 34 : 0);
    });
  })();

  var storyFlow = 0; // how far the pooled traffic has driven, advanced by time once it moves
  var storyLast = 0;
  var lastHeads = -1;
  function story(dp, t) {
    // Beats: alone (0 to .28), the turn (.3 to .52), the promise (.58 on).
    var b0 = 1 - easeOut(clamp((dp - 0.2) / 0.1));
    var b1 = easeOut(clamp((dp - 0.3) / 0.1)) * (1 - easeOut(clamp((dp - 0.5) / 0.1)));
    var b2 = easeOut(clamp((dp - 0.6) / 0.12));
    [b0, b1, b2].forEach(function (o, i) {
      var el = $.beats[i];
      if (!el) return;
      op(el, o.toFixed(3));
      tf(el, "translate3d(0," + ((1 - o) * (i === 0 ? -20 : 20)).toFixed(1) + "px,0)");
      el.style.pointerEvents = o > 0.6 ? "auto" : "none";
    });
    op($.hint, clamp(1 - dp / 0.06).toFixed(3));

    // The merge: from .3 to .62 of the act.
    var m = easeInOut(clamp((dp - 0.3) / 0.32));
    var dt = storyLast ? Math.min(0.05, t - storyLast) : 0;
    storyLast = t;
    storyFlow += dt * 150 * m * m;
    var W = 1760;
    V.forEach(function (v) {
      var crawl = Math.sin(t * 0.9 + v.phase) * 3 + ((t * 6 + v.phase * 10) % 18) * (1 - m);
      var jx = v.jx + crawl;
      var px = ((v.px + storyFlow) % W) - 120;
      var x = lerp(jx, px, m), y = lerp(v.jy, v.py, m);
      v.el.setAttribute("transform", "translate(" + x.toFixed(1) + " " + y.toFixed(1) + ")");
      v.el.style.opacity = v.lead ? 1 : (1 - clamp((m - 0.72) / 0.22)).toFixed(3);
      for (var j = 0; j < v.brakes.length; j++) v.brakes[j].style.opacity = (1 - m).toFixed(3);
      if (v.lead) v.el.classList.toggle("pooled", m > 0.55);
    });
    var heads = Math.round(m * 3);
    if (heads !== lastHeads) {
      lastHeads = heads;
      V.forEach(function (v) {
        if (!v.lead) return;
        var n = v.bike ? 1 + Math.min(1, heads) : 1 + heads;
        for (var j = 0; j < v.heads.length; j++) v.heads[j].classList.toggle("off", j >= n);
      });
    }
    var veh = Math.round(lerp(20, 6, m));
    $.sVeh.textContent = veh;
    $.sSeats.textContent = Math.round(lerp(52, 0, m));
    $.sCost.textContent = "₹" + Math.round(lerp(231, 58, m));
    $.storyStats.toggleAttribute("data-good", m > 0.5);
    op($.storyStats, (1 - b2 * 0.999).toFixed(3));
  }

  /* ----- demos: a sticky phone that walks through six screens ----- */
  var demos = {};
  acts.forEach(function (a) {
    if (!a.el.classList.contains("demo")) return;
    demos[a.id] = {
      steps: Array.prototype.slice.call(a.el.querySelectorAll("[data-steps] > li")),
      screens: Array.prototype.slice.call(a.el.querySelectorAll("[data-screens] > .scr")),
      phone: a.el.querySelector("[data-phone]"),
      pin: Array.prototype.slice.call(a.el.querySelectorAll(".pin span")),
      pinOk: a.el.querySelector(".sOk"),
      flip: a.el.classList.contains("flip"),
      cur: -1,
      pinShown: -1,
    };
  });
  function demo(d, dp) {
    var n = d.screens.length;
    var i = Math.min(n - 1, Math.floor(clamp(dp * 1.04) * n));
    if (i !== d.cur) {
      d.cur = i;
      d.steps.forEach(function (el, k) { el.toggleAttribute("data-on", k === i); });
      d.screens.forEach(function (el, k) { el.toggleAttribute("data-on", k === i); });
    }
    var local = clamp(dp * n - i);
    var narrow = window.innerWidth <= 860;
    var ry = narrow ? 0 : (d.flip ? 8 : -8) * (1 - Math.abs(local - 0.5));
    tf(d.phone, "rotateY(" + ry.toFixed(2) + "deg)");
    if (d.pin.length) {
      var shown = i === 3 ? Math.floor(clamp((local - 0.1) / 0.6) * 4.999) : i > 3 ? 4 : -1;
      if (shown !== d.pinShown) {
        d.pinShown = shown;
        d.pin.forEach(function (el, k) { el.toggleAttribute("data-on", k < shown); });
        if (d.pinOk) d.pinOk.toggleAttribute("data-on", shown >= 4);
      }
    }
  }

  var update = {
    story: story,
    route: function (dp) {
      var p = easeInOut(clamp((dp - 0.06) / 0.86));
      $.stops.forEach(function (li, i) {
        var on = p >= +li.dataset.at - 0.001;
        li.toggleAttribute("data-on", on);
        if (route.pins[i]) route.pins[i].toggleAttribute("data-on", on);
      });
      $.kmNow.textContent = (p * ROUTE_KM).toFixed(1) + " km";
      tf($.kmBar, "scaleX(" + p.toFixed(4) + ")");
      moveRoute(dp, p);
    },
    rider: function (dp) { demo(demos.rider, dp); },
    driver: function (dp) { demo(demos.driver, dp); },
    how: function (dp) {
      $.plates.forEach(function (el, i) {
        var a = easeOut(clamp((dp + 0.15 - i * 0.12) / 0.35));
        tf(el, "translate3d(0," + ((1 - a) * 36).toFixed(2) + "px,0)");
        op(el, a.toFixed(3));
      });
      $.rule.toggleAttribute("data-on", dp > 0.6);
    },
    features: function (dp) {
      $.tiles.forEach(function (el, i) {
        var a = easeOut(clamp((dp + 0.08 - i * 0.06) / 0.3));
        tf(el, "translate3d(0," + ((1 - a) * 36).toFixed(2) + "px,0)");
        op(el, a.toFixed(3));
      });
    },
    final: function (dp) {
      $.bow.forEach(function (li, i) { li.toggleAttribute("data-on", dp > 0.08 + i * 0.06); });
      var m = easeOut(clamp((dp - 0.3) / 0.25));
      op($.finalMsg, m);
      tf($.finalMsg, "translate3d(0," + ((1 - m) * 24).toFixed(1) + "px,0)");
      var b = clamp((dp - 0.42) / 0.2);
      op($.cta, b);
      $.cta.style.pointerEvents = b > 0.5 ? "auto" : "none";
      op($.team, clamp((dp - 0.5) / 0.2));
    },
  };

  /* ----- the route on a real map (MapLibre, loaded only when the scene comes near) ----- */
  var ROUTE_KM = 8.7;
  var route = { map: null, ready: false, loading: false, coords: null, cum: null, car: null, carCount: null, pins: [], style: null, overview: null, lastIdx: -1 };

  function loadAsset(tag, attrs) {
    return new Promise(function (res, rej) {
      var el = document.createElement(tag);
      Object.keys(attrs).forEach(function (k) { el[k] = attrs[k]; });
      el.onload = res;
      el.onerror = rej;
      document.head.appendChild(el);
    });
  }

  // The street style, made calmer for a product page: no POIs, shields or arrows. Dark recolours it.
  var DROP = /^(poi_|road_one_way|highway-shield|road_shield|airport|natural_earth|waterway_line_label|water_name)/;
  function themedStyle(theme) {
    var st = JSON.parse(JSON.stringify(route.style));
    st.layers = st.layers.filter(function (l) { return !DROP.test(l.id); });
    if (theme !== "dark") return st;
    st.layers.forEach(function (l) {
      var id = l.id, p = (l.paint = l.paint || {});
      if (l.type === "background") p["background-color"] = "#0b0d12";
      else if (l.type === "fill") {
        p["fill-color"] = /water/.test(id) ? "#0a1520" : /park|wood|grass/.test(id) ? "#0e1812" : /building/.test(id) ? "#15181f" : "#0e1016";
        delete p["fill-pattern"];
        p["fill-outline-color"] = "rgba(0,0,0,0)";
      } else if (l.type === "fill-extrusion") {
        p["fill-extrusion-color"] = "#1b1f29";
        p["fill-extrusion-opacity"] = 0.92;
      } else if (l.type === "line") {
        p["line-color"] = /water/.test(id) ? "#0a1520" : /casing/.test(id) ? "#07080b" : /boundary/.test(id) ? "#3a3f4c" :
          /motorway|trunk|primary/.test(id) ? "#2e3340" : /secondary|tertiary/.test(id) ? "#252935" : /rail/.test(id) ? "#20232c" : "#1b1e26";
        delete p["line-pattern"];
      } else if (l.type === "symbol") {
        p["text-color"] = "#8a91a3";
        p["text-halo-color"] = "#07080b";
        p["icon-opacity"] = 0.5;
      }
    });
    return st;
  }

  function addRouteLayers() {
    var m = route.map;
    var line = { type: "Feature", geometry: { type: "LineString", coordinates: route.coords } };
    m.addSource("pool-route", { type: "geojson", data: line });
    m.addSource("pool-done", { type: "geojson", data: { type: "Feature", geometry: { type: "LineString", coordinates: route.coords.slice(0, 2) } } });
    var dark = doc.dataset.theme === "dark";
    m.addLayer({ id: "pool-casing", type: "line", source: "pool-route", layout: { "line-cap": "round", "line-join": "round" },
      paint: { "line-color": dark ? "#000000" : "#15221a", "line-width": ["interpolate", ["linear"], ["zoom"], 11, 7, 16, 16], "line-opacity": 0.9 } });
    m.addLayer({ id: "pool-ahead", type: "line", source: "pool-route", layout: { "line-cap": "round", "line-join": "round" },
      paint: { "line-color": "#ffffff", "line-width": ["interpolate", ["linear"], ["zoom"], 11, 2.5, 16, 7], "line-dasharray": [1.2, 1.6], "line-opacity": 0.85 } });
    m.addLayer({ id: "pool-done", type: "line", source: "pool-done", layout: { "line-cap": "round", "line-join": "round" },
      paint: { "line-color": "#c6ff3d", "line-width": ["interpolate", ["linear"], ["zoom"], 11, 4, 16, 10] } });
    route.lastIdx = -1;
  }

  function pointAt(p) {
    var c = route.coords, cum = route.cum, d = p * cum[cum.length - 1], i = 1;
    while (i < c.length - 1 && cum[i] < d) i++;
    var a = c[i - 1], b = c[i], f = (d - cum[i - 1]) / ((cum[i] - cum[i - 1]) || 1);
    return { pt: [a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f], i: i, bearing: Math.atan2((b[0] - a[0]) * 0.955, b[1] - a[1]) * 180 / Math.PI };
  }

  function overview() {
    var m = route.map, b = new window.maplibregl.LngLatBounds();
    route.coords.forEach(function (c) { b.extend(c); });
    var narrow = window.innerWidth <= 860;
    var pad = narrow ? { top: window.innerHeight * 0.36, bottom: 30, left: 30, right: 30 } : { top: 90, bottom: 90, left: Math.min(window.innerWidth * 0.42, 560), right: 120 };
    var cam = null;
    try { cam = m.cameraForBounds(b, { padding: pad }); } catch (e) {}
    var c = cam && cam.center ? (cam.center.toArray ? cam.center.toArray() : [cam.center.lng, cam.center.lat]) : null;
    route.overview = c && isFinite(c[0]) && isFinite(cam.zoom) ? { center: c, zoom: cam.zoom } : { center: [78.485, 17.572], zoom: narrow ? 11.6 : 12.6 };
    route.followOffset = narrow ? [0, window.innerHeight * 0.18] : [window.innerWidth * 0.16, 0];
  }

  function moveRoute(dp, p) {
    if (!route.ready) return;
    var m = route.map, at = pointAt(p);
    route.car.setLngLat(at.pt);
    // Heading from a little behind to a little ahead, eased, so the car turns smoothly through bends.
    var a0 = pointAt(Math.max(0, p - 0.008)).pt, a1 = pointAt(Math.min(1, p + 0.008)).pt;
    var want = Math.atan2((a1[0] - a0[0]) * 0.955, a1[1] - a0[1]) * 180 / Math.PI;
    if (route.heading === undefined) route.heading = want;
    var diff = ((want - route.heading + 540) % 360) - 180;
    route.heading += diff * 0.35;
    route.car.setRotation(route.heading);
    var riders = 1 + $.stops.filter(function (li, i) { return i > 0 && i < 3 && li.hasAttribute("data-on"); }).length;
    setHeads(route.carEl || (route.carEl = route.car.getElement()), riders);
    if (route.carCount.textContent !== String(riders)) route.carCount.textContent = String(riders);
    if (at.i !== route.lastIdx) {
      route.lastIdx = at.i;
      var done = route.coords.slice(0, at.i);
      done.push(at.pt);
      m.getSource("pool-done").setData({ type: "Feature", geometry: { type: "LineString", coordinates: done } });
    }
    // Overview first, then the camera rides along, then pulls back to show the whole trip.
    var f = film ? easeInOut(clamp((dp - 0.04) / 0.14)) * (1 - easeInOut(clamp((dp - 0.86) / 0.12))) : 0;
    var o = route.overview, oc = o.center;
    m.jumpTo({
      center: [lerp(oc[0], at.pt[0], f), lerp(oc[1], at.pt[1], f)],
      zoom: lerp(o.zoom, 15.1, f),
      pitch: lerp(film ? 38 : 0, 58, f),
      bearing: lerp(0, -18, f),
      padding: { left: route.followOffset[0] * 2 * f, top: route.followOffset[1] * 2 * f, right: 0, bottom: 0 },
    });
  }

  function initMap() {
    if (route.loading) return;
    route.loading = true;
    var css = document.createElement("link");
    css.rel = "stylesheet";
    css.href = "assets/map/maplibre-gl.css";
    document.head.appendChild(css);
    Promise.all([
      loadAsset("script", { src: "assets/map/maplibre-gl.js" }),
      fetch("assets/map/streets.json").then(function (r) { return r.json(); }),
      fetch("assets/map/route.json").then(function (r) { return r.json(); }),
    ]).then(function (res) {
      route.style = res[1];
      route.coords = res[2].coordinates;
      ROUTE_KM = Math.round(res[2].distance / 100) / 10;
      route.cum = [0];
      for (var i = 1; i < route.coords.length; i++) {
        var a = route.coords[i - 1], b = route.coords[i];
        route.cum.push(route.cum[i - 1] + Math.hypot((b[0] - a[0]) * 0.955, b[1] - a[1]));
      }
      var gl = window.maplibregl;
      var m = (route.map = new gl.Map({
        container: $.map,
        style: themedStyle(doc.dataset.theme),
        center: route.coords[0],
        zoom: 12,
        interactive: false,
        attributionControl: { compact: true },
        fadeDuration: 0,
        maxPitch: 70,
        pixelRatio: Math.min(2, window.devicePixelRatio || 1),
      }));
      var carEl = document.createElement("div");
      carEl.className = "mapCar";
      carEl.innerHTML = CAR_TOP + '<span class="mapCarCount">1</span>';
      route.carCount = carEl.querySelector(".mapCarCount");
      route.car = new gl.Marker({ element: carEl, rotationAlignment: "map", pitchAlignment: "map" }).setLngLat(route.coords[0]);
      ["A", "+1", "+1", "B"].forEach(function (t, i) {
        var el = document.createElement("div");
        el.className = "stopPin";
        el.textContent = t;
        route.pins.push(el);
        new gl.Marker({ element: el }).setLngLat(pointAt(+$.stops[i].dataset.at).pt).addTo(m);
      });
      m.on("style.load", function () {
        addRouteLayers();
        if (!route.ready) {
          route.ready = true;
          route.car.addTo(m);
          overview();
        }
        kick();
      });
      m.on("error", function (e) { if (window.console) console.warn("map:", e && e.error && e.error.message); });
      window.addEventListener("resize", function () { if (route.ready) { overview(); kick(); } }, { passive: true });
    }).catch(function () {
      $.map.classList.add("mapOff");
    });
  }

  function restyleMap() {
    if (route.ready) route.map.setStyle(themedStyle(doc.dataset.theme), { diff: false });
  }


  var routeAct = acts.filter(function (a) { return a.id === "route"; })[0];

  var stages = Array.prototype.slice.call(root.querySelectorAll(".stage"));
  var navH = 76;
  function measure() {
    navH = $.nav.offsetHeight;
    root.style.setProperty("--nav-h", navH + "px");
  }
  measure();

  var raf = 0;
  var last = 0;
  var current = -1;
  var lastY = window.scrollY;
  var navHidden = false;
  var navTone = "";

  function frame(now) {
    raf = 0;
    var dt = last ? Math.min(0.1, (now - last) / 1000) : 1 / 60;
    last = now;
    var k = 1 - Math.pow(1 - DP_LERP, dt * 60);
    var t = now / 1000;
    var vh = window.innerHeight;
    var busy = false;
    var cur = 0;
    var under = null;

    acts.forEach(function (a, i) {
      var r = a.sc.getBoundingClientRect();
      a.p = clamp(-r.top / Math.max(1, r.height - vh));
      if (r.top <= vh * 0.5) cur = i;
      var er = a.el === a.sc ? r : a.el.getBoundingClientRect();
      if (er.top <= 40 && er.bottom > 40) under = a;
      var on = er.bottom > 0 && er.top < vh;
      if (on !== a.on) {
        a.on = on;
        a.el.toggleAttribute("data-on", on);
      }
      if (!film || !on) {
        a.dp = a.p;
        return;
      }
      a.dp += (a.p - a.dp) * k;
      if (Math.abs(a.p - a.dp) < 0.0003) a.dp = a.p;
      else busy = true;
      if (AMBIENT[a.id]) busy = true;
    });

    if (routeAct && !route.loading) {
      var rr = routeAct.el.getBoundingClientRect();
      if (rr.top < vh * 2.5 && rr.bottom > -vh) initMap();
    }

    var tone = "";
    var bare = stages.some(function (el) {
      var r = el.getBoundingClientRect();
      return r.top >= -1 && r.top <= navH && r.bottom > navH;
    });
    if (!bare && under) tone = under.el.classList.contains("day") ? "day" : "night";

    acts.forEach(function (a) {
      if (!a.on || !update[a.id]) return;
      update[a.id](film ? a.dp : 1, t);
    });

    if (cur !== current) {
      current = cur;
      rail.forEach(function (b, i) {
        if (i === cur) b.setAttribute("aria-current", "step");
        else b.removeAttribute("aria-current");
      });
    }
    var y = window.scrollY;
    var max = document.documentElement.scrollHeight - vh;
    tf($.progress, "scaleX(" + clamp(y / Math.max(1, max)).toFixed(4) + ")");

    var dy = y - lastY;
    lastY = y;
    var hide = navHidden;
    if (y < vh || cur === acts.length - 1) hide = false;
    else if (dy > 2) hide = true;
    else if (dy < -2) hide = false;
    if (tone !== navTone) {
      navTone = tone;
      if (tone) root.setAttribute("data-navbar", tone);
      else root.removeAttribute("data-navbar");
    }
    if (hide !== navHidden) {
      navHidden = hide;
      root.toggleAttribute("data-navhide", hide);
    }

    if (busy) raf = requestAnimationFrame(frame);
    else last = 0;
  }

  function kick() { if (!raf) raf = requestAnimationFrame(frame); }

  var io = new IntersectionObserver(function (entries) {
    entries.forEach(function (e) {
      if (!e.isIntersecting) return;
      e.target.setAttribute("data-in", "");
      io.unobserve(e.target);
      if (e.target.dataset.t === "impact") countUp();
    });
  }, { threshold: 0.18 });
  root.querySelectorAll("[data-reveal]").forEach(function (el) { io.observe(el); });

  window.addEventListener("scroll", kick, { passive: true });
  window.addEventListener("resize", function () { measure(); kick(); }, { passive: true });

  if (film && window.Lenis) {
    lenis = new window.Lenis({ autoRaf: true, lerp: 0.085, wheelMultiplier: 0.9, smoothWheel: true, syncTouch: false });
  }
  kick();

  /* ----- the film: the loop plays only while on screen; the full film opens in a dialog ----- */
  var loop = one("loop");
  if (loop) {
    new IntersectionObserver(function (entries) {
      entries.forEach(function (e) {
        if (e.isIntersecting && film) loop.play().catch(function () {});
        else loop.pause();
      });
    }, { threshold: 0.25 }).observe(loop);
  }
  var dlg = one("dlg"), full = one("full");
  one("play").addEventListener("click", function () {
    if (dlg.showModal) dlg.showModal();
    else dlg.setAttribute("open", "");
    full.play().catch(function () {});
  });
  function closeDlg() { full.pause(); if (dlg.close) dlg.close(); else dlg.removeAttribute("open"); }
  one("close").addEventListener("click", closeDlg);
  dlg.addEventListener("click", function (e) { if (e.target === dlg) closeDlg(); });
  dlg.addEventListener("close", function () { full.pause(); });

  /* ----- live city numbers ----- */
  var API = "https://poolup.api.serverpod.space/game/cityImpact";
  var FALLBACK = { rides: 1284, moneySaved: 61620, co2SavedKg: 2210, carTripsAvoided: 2568 };
  var impact = null;
  var counted = false;
  var impactEls = Array.prototype.slice.call(root.querySelectorAll("[data-t='impact'] [data-k]"));
  var fmt = function (n) { return Math.round(n).toLocaleString("en-IN"); };

  function paint(v) {
    impactEls.forEach(function (el) {
      var val = v[el.dataset.k] || 0;
      el.textContent = (el.dataset.pre || "") + fmt(val) + (el.dataset.suf || "");
    });
  }
  function countUp() {
    if (counted || !impact) return;
    counted = true;
    if (!film) { paint(impact); return; }
    var start = performance.now();
    (function step(now) {
      var p = easeOut(clamp((now - start) / 1600));
      var v = {};
      Object.keys(impact).forEach(function (k) { v[k] = impact[k] * p; });
      paint(v);
      if (p < 1) requestAnimationFrame(step);
    })(start);
  }

  var ctrl = "AbortController" in window ? new AbortController() : null;
  var timer = setTimeout(function () { if (ctrl) ctrl.abort(); }, 6000);
  fetch(API, { method: "POST", headers: { "Content-Type": "application/json" }, body: "{}", signal: ctrl && ctrl.signal })
    .then(function (r) { if (!r.ok) throw new Error(r.status); return r.json(); })
    .then(function (d) {
      impact = {
        rides: +d.rides || 0,
        moneySaved: +d.moneySaved || 0,
        co2SavedKg: +d.co2SavedKg || 0,
        carTripsAvoided: +d.carTripsAvoided || 0,
      };
    })
    .catch(function () {
      impact = FALLBACK;
      var note = one("impactNote");
      if (note) note.textContent = "Demo numbers. The live server could not be reached just now.";
    })
    .then(function () {
      clearTimeout(timer);
      var el = one("impact");
      if (el && el.hasAttribute("data-in")) countUp();
    });

  /* ----- savings calculator ----- */
  var PETROL = 115.69;
  var CO2_PER_KM = 0.116;
  var km = one("km"), ppl = one("ppl"), mile = one("mile");
  function calc() {
    var d = +km.value * 2;
    var p = +ppl.value;
    var m = +mile.value;
    var daily = (d / m) * PETROL;
    var saved = daily - daily / p;
    one("kmOut").textContent = km.value + " km";
    one("pplOut").textContent = p;
    one("mileOut").textContent = m + " km/l";
    one("perMonth").textContent = "₹" + fmt(saved * 20);
    one("perYear").textContent = "₹" + fmt(saved * 240);
    one("co2Year").textContent = fmt(d * CO2_PER_KM * 240) + " kg";
  }
  [km, ppl, mile].forEach(function (el) { el.addEventListener("input", calc); });
  calc();
})();
