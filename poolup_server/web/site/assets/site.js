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
    mapHaze: one("mapHaze"),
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
    var solo = ["#b8bcc1", "#e6e7e9", "#5f646b", "#1f2a44", "#5a1f27", "#8d9298", "#2f3237", "#d9d6cf"];
    // 16 cars in 4 crews of 4, 4 bikes in 2 pairs.
    var groupsCar = [[0, 1, 2, 3], [4, 5, 6, 7], [8, 9, 10, 11], [12, 13, 14, 15]];
    var poolSlots = [
      { lane: 0, x: 120 }, { lane: 1, x: 520 }, { lane: 2, x: 260 }, { lane: 0, x: 980 },
      { lane: 2, x: 1180 }, { lane: 1, x: 1340 },
    ];
    // A person seen from above: shoulders and the top of a head. Index 0 is the driver (right-hand drive).
    var person = function (x, y, s, off) {
      return '<g class="vHead' + (off ? " off" : "") + '" transform="translate(' + x + " " + y + ')"><ellipse class="vShirt" cx="-2" cy="0" rx="' + 5 * s + '" ry="' + 9 * s + '"/>' +
        '<circle class="vHair" cx="1.5" cy="0" r="' + 5.4 * s + '"/></g>';
    };
    // Top-down car, nose toward +x. Types: 0 hatchback, 1 sedan, 2 SUV.
    var carSvg = function (type, color) {
      var L = [108, 126, 130][type] / 2, w = type === 2 ? 28 : 26, rx = [15, 16, 9][type];
      var ws = type === 0 ? 14 : 20; // windshield front edge
      var rear = type === 0 ? -40 : type === 1 ? -44 : -50; // rear glass end
      return '<path class="vBeam" d="M' + (L - 4) + " -20 L" + (L + 210) + " -64 L" + (L + 210) + " 64 L" + (L - 4) + ' 20 Z" fill="url(#vBeamG)"/>' +
        '<ellipse class="vBrake vGlow" cx="' + (-L - 8) + '" cy="0" rx="34" ry="34" fill="url(#vTailG)"/>' +
        '<rect x="' + (-L - 8) + '" y="' + (-w - 9) + '" width="' + (2 * L + 16) + '" height="' + (2 * w + 18) + '" rx="' + (rx + 8) + '" fill="url(#vShadowG)"/>' +
        '<rect x="' + (ws + 2) + '" y="' + (-w - 5) + '" width="6" height="6" rx="2" fill="' + color + '" class="vBody"/>' +
        '<rect x="' + (ws + 2) + '" y="' + (w - 1) + '" width="6" height="6" rx="2" fill="' + color + '" class="vBody"/>' +
        '<rect class="vBody" x="' + -L + '" y="' + -w + '" width="' + 2 * L + '" height="' + 2 * w + '" rx="' + rx + '" fill="' + color + '"/>' +
        '<rect x="' + -L + '" y="' + -w + '" width="' + 2 * L + '" height="' + 2 * w + '" rx="' + rx + '" fill="url(#vShade)"/>' +
        '<path d="M' + (L - 6) + " " + (-w + 7) + " Q" + (ws + 16) + " " + (-w + 10) + " " + (ws + 10) + " -6 M" + (L - 6) + " " + (w - 7) + " Q" + (ws + 16) + " " + (w - 10) + " " + (ws + 10) + ' 6" fill="none" stroke="#000" stroke-opacity=".14" stroke-width="1.5"/>' +
        '<path d="M' + (ws + 12) + " " + (-w + 5) + " Q" + (ws + 17) + " 0 " + (ws + 12) + " " + (w - 5) + " L" + (ws - 1) + " " + (w - 3) + " L" + (ws - 1) + " " + (-w + 3) + ' Z" fill="url(#vGlass)"/>' +
        '<path d="M' + (rear + 8) + " " + (-w + 4) + " L" + (rear + 8) + " " + (w - 4) + " L" + rear + " " + (w - 6) + " Q" + (rear - 4) + " 0 " + rear + " " + (-w + 6) + ' Z" fill="url(#vGlass)"/>' +
        '<rect x="' + (rear + 9) + '" y="' + (-w + 3.5) + '" width="' + (ws - rear - 10) + '" height="' + (2 * w - 7) + '" rx="6" fill="#3b4755"/>' +
        person(2, 10, 1) + person(2, -10, 1, 1) + person(-22, -10, 1, 1) + person(-22, 10, 1, 1) +
        '<rect x="' + (rear + 9) + '" y="' + (-w + 3.5) + '" width="' + (ws - rear - 10) + '" height="' + (2 * w - 7) + '" rx="6" fill="url(#vRoofG)" stroke="#000" stroke-opacity=".35"/>' +
        (type === 2 ? '<path d="M' + (rear + 6) + " " + (-w + 2) + " H" + (ws - 2) + " M" + (rear + 6) + " " + (w - 2) + " H" + (ws - 2) + '" stroke="#1a1c1f" stroke-width="2" stroke-linecap="round"/>' : "") +
        '<rect class="vLight" x="' + (L - 7) + '" y="' + (-w + 3) + '" width="5" height="11" rx="2.5" fill="#f6f2e4"/>' +
        '<rect class="vLight" x="' + (L - 7) + '" y="' + (w - 14) + '" width="5" height="11" rx="2.5" fill="#f6f2e4"/>' +
        '<rect x="' + (-L + 1) + '" y="' + (-w + 3) + '" width="4" height="12" rx="2" fill="#5e1513"/>' +
        '<rect x="' + (-L + 1) + '" y="' + (w - 15) + '" width="4" height="12" rx="2" fill="#5e1513"/>' +
        '<rect class="vBrake" x="' + (-L + 1) + '" y="' + (-w + 3) + '" width="4" height="12" rx="2" fill="#ff4034"/>' +
        '<rect class="vBrake" x="' + (-L + 1) + '" y="' + (w - 15) + '" width="4" height="12" rx="2" fill="#ff4034"/>';
    };
    // Top-down motorbike with rider and a pillion seat.
    var bikeSvg = function (color) {
      return '<path class="vBeam" d="M30 -5 L150 -34 L150 34 L30 5 Z" fill="url(#vBeamG)"/>' +
        '<ellipse class="vBrake vGlow" cx="-36" cy="0" rx="18" ry="18" fill="url(#vTailG)"/>' +
        '<ellipse cx="0" cy="0" rx="40" ry="17" fill="url(#vShadowG)"/>' +
        '<rect x="-34" y="-3.5" width="16" height="7" rx="3.5" fill="#101114"/><rect x="18" y="-3.5" width="16" height="7" rx="3.5" fill="#101114"/>' +
        '<rect class="vBody" x="-22" y="-6" width="44" height="12" rx="6" fill="' + color + '"/>' +
        '<rect x="-22" y="-6" width="44" height="12" rx="6" fill="url(#vShade)"/>' +
        '<path d="M18 -14 L20 14" stroke="#1a1b1e" stroke-width="2.5" stroke-linecap="round"/>' +
        '<rect class="vLight" x="25" y="-3" width="4" height="6" rx="2" fill="#f6f2e4"/>' +
        person(4, 0, 1) + person(-14, 0, 0.95, 1) +
        '<rect class="vBrake" x="-34" y="-2.5" width="3" height="5" rx="1.5" fill="#ff4034"/>';
    };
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
      g.innerHTML = bike ? bikeSvg(color) : carSvg((i * 7) % 3, color);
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
    var ry = narrow ? 0 : (d.flip ? 5 : -5) * (1 - Math.abs(local - 0.5));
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
    route: function (dp, t) {
      var p = routeP(dp);
      $.stops.forEach(function (li, i) {
        var on = p >= +li.dataset.at - 0.001;
        li.toggleAttribute("data-on", on);
        if (route.pins[i]) route.pins[i].toggleAttribute("data-on", on);
      });
      $.kmNow.textContent = (p * ROUTE_KM).toFixed(1) + " km";
      tf($.kmBar, "scaleX(" + p.toFixed(4) + ")");
      moveRoute(dp, p, t);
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
  var LIME = "#c6ff3d";
  var STOP_AT = $.stops.map(function (li) { return +li.dataset.at; });
  var route = { map: null, ready: false, loading: false, off: false, busy: false, force: true, narrow: false, coords: null, cum: null, pins: [], style: null, cam: null, flat: null };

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
  // The building layer becomes real extrusions that rise as the camera comes down to street level.
  var DROP = /^(poi_|road_one_way|highway-shield|road_shield|airport|natural_earth|waterway_line_label|water_name)|asphalt/;
  // Satellite mode: Esri World Imagery under semi-transparent major roads, labels and concrete buildings.
  var SAT_URL = "https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}";
  route.sat = true;
  try { route.sat = localStorage.getItem("poolup-mapmode") !== "map"; } catch (e) {}
  var MAJOR = /^(road|bridge|tunnel)_(trunk_primary|motorway|secondary_tertiary)(_link)?$/;
  function satStyle(st, dark) {
    st.sources.esri = { type: "raster", tiles: [SAT_URL], tileSize: 256, maxzoom: 19,
      attribution: "Imagery: Esri, Maxar, Earthstar Geographics" };
    st.layers = st.layers.filter(function (l) {
      if (l.id === "building-3d" || l.type === "symbol" || l.type === "background") return true;
      return l.type === "line" && MAJOR.test(l.id);
    });
    st.layers.forEach(function (l) {
      var p = (l.paint = l.paint || {});
      if (l.type === "background") p["background-color"] = dark ? "#0c0f15" : "#7d8073";
      else if (l.type === "line") {
        p["line-color"] = dark ? "#e8ecf4" : "#fffbe8";
        p["line-opacity"] = dark ? 0.16 : 0.24;
        delete p["line-pattern"];
      } else if (l.type === "symbol") {
        p["text-color"] = "#ffffff";
        p["text-halo-color"] = "rgba(0,0,0,0.85)";
        p["text-halo-width"] = 1.4;
        p["icon-opacity"] = 0;
      }
    });
    st.layers.splice(1, 0, { id: "sat", type: "raster", source: "esri", paint: {
      "raster-brightness-max": dark ? 0.62 : 1, "raster-saturation": dark ? -0.25 : 0.05,
      "raster-contrast": dark ? 0.08 : 0.06, "raster-fade-duration": 0, "raster-resampling": "linear" } });
    return st;
  }

  function themedStyle(theme) {
    var st = JSON.parse(JSON.stringify(route.style));
    var dark = theme === "dark";
    st.layers = st.layers.filter(function (l) { return !DROP.test(l.id); });
    if (route.sat) st = satStyle(st, dark);
    st.layers.forEach(function (l) {
      var id = l.id, p = (l.paint = l.paint || {});
      if (route.sat) return;
      if (!dark) {
        if (l.type === "background") p["background-color"] = "#e9ebe4";
        else if (l.type === "line" && /^(road|bridge|tunnel)_(trunk_primary|motorway)(_link)?$/.test(id)) p["line-color"] = "#fbf3d2";
        else if (l.type === "fill" && id === "building") p["fill-color"] = "#dcd9cf";
        return;
      }
      if (l.type === "background") p["background-color"] = "#0c0f15";
      else if (l.type === "fill") {
        p["fill-color"] = /water/.test(id) ? "#0b1826" : /park|wood|grass/.test(id) ? "#101c15" : /building/.test(id) ? "#171b25" : "#0f1218";
        delete p["fill-pattern"];
        p["fill-outline-color"] = "rgba(0,0,0,0)";
      } else if (l.type === "line") {
        p["line-color"] = /water/.test(id) ? "#0b1826" : /casing/.test(id) ? "#07080b" : /boundary/.test(id) ? "#3a3f4c" :
          /motorway|trunk|primary/.test(id) ? "#434c61" : /secondary|tertiary/.test(id) ? "#343c4d" : /rail/.test(id) ? "#262b37" : "#272d3a";
        delete p["line-pattern"];
      } else if (l.type === "symbol") {
        p["text-color"] = "#8f97aa";
        p["text-halo-color"] = "#07080b";
        p["icon-opacity"] = 0.5;
      }
    });
    // Street names go under the route and the buildings, so nothing is printed across the lime line.
    var names = st.layers.filter(function (l) { return /^highway-name/.test(l.id); });
    st.layers = st.layers.filter(function (l) { return names.indexOf(l) < 0; });
    var flat = st.layers.map(function (l) { return l.id; }).indexOf("building");
    if (flat >= 0) Array.prototype.splice.apply(st.layers, [flat, 0].concat(names));
    else st.layers = st.layers.concat(names);
    var tall = ["*", 1.7, ["max", 4, ["coalesce", ["get", "render_height"], 7]]];
    var z0 = route.narrow ? 14.6 : 14;
    st.layers.forEach(function (l, i) {
      if (l.id !== "building-3d") return;
      route.aboveBuildings = st.layers[i + 1] ? st.layers[i + 1].id : undefined;
      l.minzoom = z0;
      l.layout = { visibility: "visible" };
      l.paint = route.sat ? {
        "fill-extrusion-color": dark
          ? ["interpolate", ["linear"], tall, 6, "#6d6f72", 30, "#85878a", 90, "#a3a5a8"]
          : ["interpolate", ["linear"], tall, 6, "#b9b6ae", 30, "#cfcdc6", 90, "#e6e5e0"],
        "fill-extrusion-height": ["interpolate", ["linear"], ["zoom"], z0, 0, z0 + 1.5, tall],
        "fill-extrusion-base": ["interpolate", ["linear"], ["zoom"], z0, 0, z0 + 1.5, ["*", 1.7, ["coalesce", ["get", "render_min_height"], 0]]],
        "fill-extrusion-opacity": ["interpolate", ["linear"], ["zoom"], z0, 0, z0 + 1, 0.85],
        "fill-extrusion-vertical-gradient": true,
      } : {
        "fill-extrusion-color": dark
          ? ["interpolate", ["linear"], tall, 6, "#232a37", 30, "#2e3747", 90, "#3d485c"]
          : ["interpolate", ["linear"], tall, 6, "#e4e0d6", 30, "#efede6", 90, "#fbfaf6"],
        "fill-extrusion-height": ["interpolate", ["linear"], ["zoom"], z0, 0, z0 + 1.5, tall],
        "fill-extrusion-base": ["interpolate", ["linear"], ["zoom"], z0, 0, z0 + 1.5, ["*", 1.7, ["coalesce", ["get", "render_min_height"], 0]]],
        "fill-extrusion-opacity": ["interpolate", ["linear"], ["zoom"], z0, 0, z0 + 1, 1],
        "fill-extrusion-vertical-gradient": true,
      };
    });
    st.light = { anchor: "map", position: [1.4, 215, 42], color: "#ffffff", intensity: dark ? 0.32 : 0.45 };
    st.sky = dark
      ? { "sky-color": "#0a0c11", "horizon-color": "#1b2231", "fog-color": "#0c0f15", "sky-horizon-blend": 0.8, "horizon-fog-blend": 0.8, "fog-ground-blend": 0.6, "atmosphere-blend": 0 }
      : { "sky-color": "#cfe1f2", "horizon-color": "#f1f2ec", "fog-color": "#eef0ea", "sky-horizon-blend": 0.8, "horizon-fog-blend": 0.8, "fog-ground-blend": 0.6, "atmosphere-blend": 0 };
    return st;
  }

  // The car is a real object in the scene: a handful of extruded boxes (wheels, body, glass, roof,
  // lamps) in metres, nose along +y, turned to the road heading and scaled to stay readable.
  var chamfer = function (hw, y0, y1, c) {
    return [[-hw + c, y0], [hw - c, y0], [hw, y0 + c], [hw, y1 - c], [hw - c, y1], [-hw + c, y1], [-hw, y1 - c], [-hw, y0 + c]];
  };
  var slab = function (x0, y0, x1, y1) { return [[x0, y0], [x1, y0], [x1, y1], [x0, y1]]; };
  var CAR_PARTS = [
    { k: "s", c: "#000000", b: 0, h: 0, o: chamfer(1.3, -2.7, 2.6, 0.8) },
    { k: "x", c: "#14181c", b: 0, h: 0.74, o: slab(-1.0, 1.02, -0.66, 1.82) },
    { k: "x", c: "#14181c", b: 0, h: 0.74, o: slab(0.66, 1.02, 1.0, 1.82) },
    { k: "x", c: "#14181c", b: 0, h: 0.74, o: slab(-1.0, -1.82, -0.66, -1.02) },
    { k: "x", c: "#14181c", b: 0, h: 0.74, o: slab(0.66, -1.82, 1.0, -1.02) },
    { k: "x", c: LIME, b: 0.3, h: 1.02, o: chamfer(0.94, -2.25, 2.25, 0.32) },
    { k: "x", c: "#1b2733", b: 1.02, h: 1.52, o: chamfer(0.83, -1.62, 0.72, 0.24) },
    { k: "x", c: LIME, b: 1.52, h: 1.63, o: chamfer(0.77, -1.44, 0.5, 0.22) },
    { k: "x", c: "#fff4b8", b: 0.6, h: 0.88, o: slab(-0.86, 2.2, -0.4, 2.3) },
    { k: "x", c: "#fff4b8", b: 0.6, h: 0.88, o: slab(0.4, 2.2, 0.86, 2.3) },
    { k: "x", c: "#ff5a3c", b: 0.64, h: 0.9, o: slab(-0.86, -2.3, -0.42, -2.2) },
    { k: "x", c: "#ff5a3c", b: 0.64, h: 0.9, o: slab(0.42, -2.3, 0.86, -2.2) },
  ];
  var M_LAT = 111320, M_LNG = 111320 * 0.9533;
  function carData(pt, heading, scale) {
    var r = heading * Math.PI / 180, cs = Math.cos(r), sn = Math.sin(r);
    return {
      type: "FeatureCollection",
      features: CAR_PARTS.map(function (part) {
        var ring = part.o.map(function (q) {
          var x = q[0] * scale, y = q[1] * scale;
          return [pt[0] + (x * cs + y * sn) / M_LNG, pt[1] + (y * cs - x * sn) / M_LAT];
        });
        ring.push(ring[0]);
        return { type: "Feature", properties: { k: part.k, c: part.c, b: part.b * scale, h: part.h * scale }, geometry: { type: "Polygon", coordinates: [ring] } };
      }),
    };
  }
  var mpp = function (zoom) { return 78271.517 * 0.9533 / Math.pow(2, zoom); };
  var carPx = function (fly, narrow) { return lerp(6, narrow ? 15 : 19, fly); };

  function addRouteLayers() {
    var m = route.map, dark = doc.dataset.theme === "dark";
    var under = m.getLayer("building-3d") ? "building-3d" : undefined;
    var ends = { "line-cap": "round", "line-join": "round" };
    var wide = function (a, b, c) { return ["interpolate", ["exponential", 1.5], ["zoom"], 11, a, 14, b, 17, c]; };
    var glow = ["coalesce", ["feature-state", "g"], 0];
    var reached = ["boolean", ["feature-state", "on"], false];
    var pose = route.pose || { pt: route.coords[0], h: headingAt(route.hCar, 0), s: carPx(0) * mpp(12.5) };
    m.addSource("pool-route", { type: "geojson", lineMetrics: true, data: { type: "Feature", properties: {}, geometry: { type: "LineString", coordinates: route.coords } } });
    m.addSource("pool-stops", { type: "geojson", data: { type: "FeatureCollection", features: STOP_AT.map(function (s, i) {
      return { type: "Feature", id: i + 1, properties: {}, geometry: { type: "Point", coordinates: kerbAt(s) } };
    }) } });
    m.addSource("pool-car", { type: "geojson", tolerance: 0, maxzoom: 15, data: carData(pose.pt, pose.h, pose.s) });
    m.addLayer({ id: "pool-casing", type: "line", source: "pool-route", layout: ends,
      paint: { "line-color": dark ? "#000000" : "#15221a", "line-width": wide(7, 12, 34), "line-opacity": 0.9 } }, under);
    m.addLayer({ id: "pool-ahead", type: "line", source: "pool-route", layout: ends,
      paint: { "line-color": "#ffffff", "line-width": wide(2.5, 4, 6), "line-dasharray": [1.2, 1.6], "line-opacity": 0.85 } }, under);
    m.addLayer({ id: "pool-done", type: "line", source: "pool-route", layout: ends,
      paint: { "line-color": LIME, "line-width": wide(4, 7.5, 24), "line-gradient": doneRamp(route.pose ? route.pose.p : 0) } }, under);
    m.addLayer({ id: "pool-stops", type: "circle", source: "pool-stops",
      paint: {
        "circle-pitch-alignment": "map",
        "circle-radius": ["interpolate", ["exponential", 1.5], ["zoom"], 11, ["+", 4, ["*", 4, glow]], 17, ["+", 15, ["*", 20, glow]]],
        "circle-color": ["case", reached, LIME, "#ffffff"],
        "circle-opacity": 0.1,
        "circle-stroke-color": ["case", reached, LIME, dark ? "#ffffff" : "#15221a"],
        "circle-stroke-width": 2,
        "circle-stroke-opacity": ["-", 0.9, ["*", 0.55, glow]],
      } }, under);
    m.addLayer({ id: "pool-car-shadow", type: "fill", source: "pool-car", filter: ["==", ["get", "k"], "s"],
      paint: { "fill-color": "#000000", "fill-opacity": dark ? 0.45 : 0.22, "fill-antialias": false } }, under);
    m.addLayer({ id: "pool-car", type: "fill-extrusion", source: "pool-car", filter: ["==", ["get", "k"], "x"],
      paint: { "fill-extrusion-color": ["get", "c"], "fill-extrusion-base": ["get", "b"], "fill-extrusion-height": ["get", "h"], "fill-extrusion-vertical-gradient": true } }, route.aboveBuildings);
    route.force = true;
    route.stopState = [];
  }

  // The driven part of the line: lime up to the car, nothing after it. A paint change, so it is
  // exact every frame without sending the line back through the worker.
  function doneRamp(p) {
    return ["step", ["line-progress"], LIME, clamp(p, 0, 1), "rgba(198,255,61,0)"];
  }

  function pointAt(p) {
    var c = route.coords, cum = route.cum, d = p * cum[cum.length - 1], i = 1;
    while (i < c.length - 1 && cum[i] < d) i++;
    var a = c[i - 1], b = c[i], f = (d - cum[i - 1]) / ((cum[i] - cum[i - 1]) || 1);
    return { pt: [a[0] + (b[0] - a[0]) * f, a[1] + (b[1] - a[1]) * f], i: i, bearing: Math.atan2((b[0] - a[0]) * 0.955, b[1] - a[1]) * 180 / Math.PI };
  }

  // Pickups wait at the side of the road, 16 m to the right of the driving line.
  function kerbAt(p) {
    var pt = pointAt(p).pt, r = headingAt(route.hCar, p) * Math.PI / 180;
    return [pt[0] + 16 * Math.cos(r) / M_LNG, pt[1] - 16 * Math.sin(r) / M_LAT];
  }

  // Road headings sampled every 12 m and unwrapped, then low-passed twice: lightly for the car,
  // heavily for the camera, so neither can jitter or spin at a sharp corner.
  var turn = function (from, to) { return ((to - from) % 360 + 540) % 360 - 180; };
  function soften(src, r) {
    return src.map(function (_, i) {
      var sum = 0, wsum = 0;
      for (var j = -r; j <= r; j++) {
        var w = r + 1 - Math.abs(j);
        sum += src[clamp(i + j, 0, src.length - 1)] * w;
        wsum += w;
      }
      return sum / wsum;
    });
  }
  function buildHeadings() {
    var n = 720, raw = [];
    for (var i = 0; i <= n; i++) {
      var a = pointAt(Math.max(0, (i - 0.5) / n)).pt, b = pointAt(Math.min(1, (i + 0.5) / n)).pt;
      var h = Math.atan2((b[0] - a[0]) * 0.955, b[1] - a[1]) * 180 / Math.PI;
      raw.push(i ? raw[i - 1] + turn(raw[i - 1], h) : h);
    }
    route.hCar = soften(raw, 3);
    route.hCam = soften(raw, 28);
  }
  function headingAt(table, p) {
    var x = clamp(p) * (table.length - 1), i = Math.min(table.length - 2, Math.floor(x));
    return lerp(table[i], table[i + 1], x - i);
  }

  // Fit the whole route into a screen rectangle for a given pitch and bearing. cameraForBounds
  // ignores pitch, so project the line and correct the centre and zoom a few times.
  function fitCam(pitch, bearing, box) {
    var m = route.map, el = m.getContainer(), W = el.clientWidth, H = el.clientHeight;
    var cam = { center: [78.4853, 17.572], zoom: 12.4, pitch: pitch, bearing: bearing };
    try {
      for (var n = 0; n < 7; n++) {
        m.jumpTo({ center: cam.center, zoom: cam.zoom, pitch: pitch, bearing: bearing, padding: { top: 0, right: 0, bottom: 0, left: 0 } });
        var x0 = Infinity, x1 = -Infinity, y0 = Infinity, y1 = -Infinity;
        for (var i = 0; i < route.coords.length; i += 2) {
          var s = m.project(route.coords[i]);
          x0 = Math.min(x0, s.x); x1 = Math.max(x1, s.x); y0 = Math.min(y0, s.y); y1 = Math.max(y1, s.y);
        }
        var k = Math.min((box.r - box.l) / Math.max(1, x1 - x0), (box.b - box.t) / Math.max(1, y1 - y0));
        var ll = m.unproject([W / 2 + (x0 + x1) / 2 - (box.l + box.r) / 2, H / 2 + (y0 + y1) / 2 - (box.t + box.b) / 2]);
        if (!isFinite(k) || !isFinite(ll.lng) || !isFinite(ll.lat)) break;
        cam.center = [ll.lng, ll.lat];
        cam.zoom = clamp(cam.zoom + Math.log(k) / Math.LN2 * 0.9, 9, 15);
      }
    } catch (e) {}
    return cam;
  }

  function overview() {
    var W = window.innerWidth, H = window.innerHeight;
    var narrow = (route.narrow = W <= 860);
    var box = narrow ? { l: 44, r: W - 44, t: H * 0.44, b: H - 96 } : { l: clamp(W * 0.4, 540, 760), r: W - 150, t: 130, b: H - 110 };
    // Wide screens turn the map so the north-bound trip reads left to right beside the card.
    route.ovA = fitCam(film ? (narrow ? 20 : 32) : 0, film && !narrow ? -64 : 0, box);
    route.ovB = film ? fitCam(narrow ? 30 : 46, narrow ? 0 : -42, box) : route.ovA;
    route.pad = narrow ? { left: 0, top: H * 0.46 } : { left: W * 0.3, top: H * 0.3 };
    route.force = true;
  }

  // Scroll progress to distance along the route. Three legs, each easing in and out a little, so
  // the car slows for every pickup without ever stopping the scroll.
  function routeP(dp) {
    var u = clamp((dp - 0.06) / 0.87), i = 0;
    while (i < STOP_AT.length - 2 && u >= STOP_AT[i + 1]) i++;
    var a = STOP_AT[i], b = STOP_AT[i + 1], x = (u - a) / ((b - a) || 1);
    return a + (b - a) * lerp(x, x * x * (3 - 2 * x), 0.55);
  }
  var nearStop = function (p, s, w) { var d = (p - s) / w; return Math.exp(-d * d); };

  function moveRoute(dp, p, t) {
    var riders = 1 + (p >= STOP_AT[1] - 0.001 ? 1 : 0) + (p >= STOP_AT[2] - 0.001 ? 1 : 0);
    if (route.off) { flatRoute(p, riders); return; }
    if (!route.ready || !route.styled) return;
    var m = route.map, narrow = route.narrow, at = pointAt(p);
    var dt = clamp(t - (route.t || t), 0.001, 0.05);
    route.t = t;

    // Where the camera belongs for this scroll position: overview, down into a chase view that
    // looks a little ahead of the car, then back out over the finished trip.
    var fly = film ? easeInOut(clamp((dp - 0.04) / 0.16)) * (1 - easeInOut(clamp((dp - 0.87) / 0.11))) : 0;
    var ov = dp < 0.5 ? route.ovA : route.ovB;
    var pick = Math.max(nearStop(p, STOP_AT[1], 0.035), nearStop(p, STOP_AT[2], 0.035));
    var cz = (narrow ? 16.4 : 17) - 0.3 * pick, cp = (narrow ? 50 : 66) - 4 * pick;
    var cb = headingAt(route.hCam, p) - (narrow ? 0 : 8);
    var look = pointAt(Math.min(1, p + 0.006)).pt;
    var zoom = lerp(ov.zoom, cz, fly);
    var far = Math.pow(2, -ov.zoom), w = fly <= 0 ? 0 : fly >= 1 ? 1 : (far - Math.pow(2, -zoom)) / ((far - Math.pow(2, -cz)) || 1);
    var want = {
      lng: lerp(ov.center[0], look[0], w), lat: lerp(ov.center[1], look[1], w), zoom: zoom,
      pitch: lerp(ov.pitch, cp, fly), bearing: ov.bearing + turn(ov.bearing, cb) * fly, pad: fly,
    };

    // Damped follow. The centre may trail by at most 70 px, so a fast scroll never loses the car.
    var c = route.cam, snap = !c || route.force || !film, moved = snap;
    if (snap) c = route.cam = want;
    else {
      var kc = 1 - Math.exp(-dt * 12), kb = 1 - Math.exp(-dt * 4.5);
      var dx = (want.lng - c.lng) * M_LNG, dy = (want.lat - c.lat) * M_LAT, gap = Math.hypot(dx, dy), px = mpp(c.zoom);
      var keep = Math.min(1 - kc, gap > 0 ? 70 * px / gap : 1);
      var db = turn(c.bearing, want.bearing), dz = want.zoom - c.zoom, dpi = want.pitch - c.pitch, dpad = want.pad - c.pad;
      if (gap < 0.25 * px && Math.abs(db) < 0.03 && Math.abs(dz) < 0.002 && Math.abs(dpi) < 0.02 && Math.abs(dpad) < 0.002) {
        moved = gap > 0 || db !== 0 || dz !== 0 || dpi !== 0 || dpad !== 0;
        c = route.cam = want;
      } else {
        c.lng = want.lng - dx * keep / M_LNG;
        c.lat = want.lat - dy * keep / M_LAT;
        c.zoom += dz * kc;
        c.pitch += dpi * kc;
        c.pad += dpad * kc;
        c.bearing += db * kb;
        moved = true;
        route.busy = true;
      }
    }
    if (moved) {
      m.jumpTo({ center: [c.lng, c.lat], zoom: c.zoom, pitch: c.pitch, bearing: c.bearing,
        padding: { left: route.pad.left * c.pad, top: route.pad.top * c.pad, right: 0, bottom: 0 } });
    }

    // The car: heading eased along the shortest arc, size tied to the zoom so it reads at any height.
    var pose = route.pose, hw = headingAt(route.hCar, p), size = carPx(c.pad, narrow), scale = size * mpp(c.zoom);
    var h = pose && !snap ? pose.h + turn(pose.h, hw) * (1 - Math.exp(-dt * 14)) : hw;
    if (Math.abs(turn(h, hw)) < 0.05) h = hw;
    else route.busy = true;
    if (snap || !pose || pose.p !== p || Math.abs(pose.h - h) > 0.02 || Math.abs(pose.s - scale) > pose.s * 0.003) {
      if (snap || !pose || pose.p !== p) m.setPaintProperty("pool-done", "line-gradient", doneRamp(p), { validate: false });
      route.pose = { p: p, pt: at.pt, h: h, s: scale };
      m.getSource("pool-car").setData(carData(at.pt, h, scale));
      route.badge.setLngLat(at.pt);
    }
    var tilt = c.pitch * Math.PI / 180, lift = Math.round(10 + size * (1.7 * Math.sin(tilt) + 1.2 * Math.cos(tilt)));
    if (lift !== route.lift) route.badge.setOffset([0, -(route.lift = lift)]);
    if (riders !== route.riders) {
      var first = route.riders === undefined;
      route.riders = riders;
      route.badgeN.textContent = String(riders);
      if (!first && film && route.badgeEl.animate) route.badgeEl.animate([{ transform: "scale(1.28)" }, { transform: "scale(1)" }], { duration: 520, easing: "cubic-bezier(0.2, 0.8, 0.2, 1)" });
    }

    // Stops: a ring on the road that swells as the car arrives and turns lime once it is reached.
    STOP_AT.forEach(function (s, i) {
      var on = p >= s - 0.001, g = Math.round(nearStop(p, s, 0.022) * 25) / 25, key = (on ? 1 : 0) + g;
      if (route.stopState[i] === key) return;
      route.stopState[i] = key;
      m.setFeatureState({ source: "pool-stops", id: i + 1 }, { on: on, g: g });
    });
    op($.mapHaze, c.pad.toFixed(3));
    route.force = false;
  }

  // No WebGL, or the map files did not arrive: draw the same trip flat, still driven by the scroll.
  function mapFallback() {
    route.off = true;
    $.map.classList.add("mapOff");
    if (route.map) { try { route.map.remove(); } catch (e) {} route.map = null; }
    route.ready = false;
    if (!route.coords || route.flat) return;
    var xs = route.coords.map(function (c) { return c[0] * 0.955; }), ys = route.coords.map(function (c) { return -c[1]; });
    var x0 = Math.min.apply(null, xs), y0 = Math.min.apply(null, ys), k = 1000 / ((Math.max.apply(null, ys) - y0) || 1);
    var w = (Math.max.apply(null, xs) - x0) * k;
    var xy = function (c) { return [(c[0] * 0.955 - x0) * k, (-c[1] - y0) * k]; };
    var pts = route.coords.map(function (c) { var q = xy(c); return q[0].toFixed(1) + "," + q[1].toFixed(1); }).join(" ");
    var svg = '<svg class="mapFlat" viewBox="' + [-60, -60, w + 120, 1120].join(" ") + '" aria-hidden="true">' +
      '<polyline class="mfCasing" points="' + pts + '"/><polyline class="mfAhead" points="' + pts + '"/>' +
      '<polyline class="mfDone" pathLength="1" points="' + pts + '"/>' +
      STOP_AT.map(function (s) { var q = xy(pointAt(s).pt); return '<circle class="mfStop" cx="' + q[0].toFixed(1) + '" cy="' + q[1].toFixed(1) + '" r="13"/>'; }).join("") +
      '<g class="mfCar">' + CAR_TOP.replace("<svg ", '<svg x="-15" y="-29" width="30" height="58" ') + "</g></svg>";
    $.map.innerHTML = svg;
    route.flat = { xy: xy, done: $.map.querySelector(".mfDone"), car: $.map.querySelector(".mfCar"), stops: Array.prototype.slice.call($.map.querySelectorAll(".mfStop")) };
    kick();
  }
  function flatRoute(p, riders) {
    var fl = route.flat;
    if (!fl) return;
    var q = fl.xy(pointAt(p).pt);
    fl.done.style.strokeDashoffset = String(1 - p);
    fl.car.setAttribute("transform", "translate(" + q[0].toFixed(1) + " " + q[1].toFixed(1) + ") rotate(" + headingAt(route.hCar, p).toFixed(1) + ") scale(1.8)");
    setHeads(fl.car, riders);
    fl.stops.forEach(function (el, i) { el.toggleAttribute("data-on", p >= STOP_AT[i] - 0.001); });
  }

  // Warm the browser cache with the street tiles along the route, so the drive does not outrun them.
  function warmTiles() {
    var src = route.map && route.map.getSource("openmaptiles"), url = src && src.tiles && src.tiles[0];
    if (!url || route.warmed) return;
    route.warmed = true;
    var n = Math.pow(2, 14), seen = {}, list = [];
    route.coords.forEach(function (c) {
      var x = Math.floor((c[0] + 180) / 360 * n), s = Math.sin(c[1] * Math.PI / 180);
      var y = Math.floor((0.5 - Math.log((1 + s) / (1 - s)) / (4 * Math.PI)) * n);
      [x - 1, x, x + 1].forEach(function (tx) {
        if (seen[tx + "/" + y]) return;
        seen[tx + "/" + y] = 1;
        list.push(url.replace("{z}", 14).replace("{x}", tx).replace("{y}", y));
      });
    });
    (function next() {
      var u = list.shift();
      if (u) fetch(u).then(next, next);
    })();
  }

  function initMap() {
    if (route.loading) return;
    route.loading = true;
    var css = document.createElement("link");
    css.rel = "stylesheet";
    css.href = "assets/map/maplibre-gl.css";
    document.head.appendChild(css);
    Promise.all([
      fetch("assets/map/route.json").then(function (r) { return r.json(); }).then(function (data) {
        route.coords = data.coordinates;
        ROUTE_KM = Math.round(data.distance / 100) / 10;
        route.cum = [0];
        for (var i = 1; i < route.coords.length; i++) {
          var a = route.coords[i - 1], b = route.coords[i];
          route.cum.push(route.cum[i - 1] + Math.hypot((b[0] - a[0]) * 0.955, b[1] - a[1]));
        }
        buildHeadings();
      }),
      loadAsset("script", { src: "assets/map/maplibre-gl.js" }),
      fetch("assets/map/streets.json").then(function (r) { return r.json(); }),
    ]).then(function (res) {
      route.style = res[2];
      route.narrow = window.innerWidth <= 860;
      var gl = window.maplibregl;
      var m = (route.map = new gl.Map({
        container: $.map,
        style: themedStyle(doc.dataset.theme),
        center: route.coords[0],
        zoom: 12,
        interactive: false,
        attributionControl: { compact: true },
        fadeDuration: 0,
        maxPitch: 72,
        pixelRatio: Math.min(1.5, window.devicePixelRatio || 1),
        canvasContextAttributes: { antialias: !route.narrow },
      }));
      var badge = (route.badgeEl = document.createElement("div"));
      badge.className = "carBadge";
      badge.innerHTML = '<svg viewBox="0 0 12 12" aria-hidden="true"><circle cx="6" cy="3.4" r="2.4"/><path d="M1.4 11.2c0-2.6 2-4.2 4.6-4.2s4.6 1.6 4.6 4.2z"/></svg><b>1</b>';
      route.badgeN = badge.querySelector("b");
      var holder = document.createElement("div");
      holder.className = "carBadgeAt";
      holder.appendChild(badge);
      route.badge = new gl.Marker({ element: holder, anchor: "bottom" }).setLngLat(route.coords[0]);
      ["A", "+1", "+1", "B"].forEach(function (t, i) {
        var el = document.createElement("div");
        el.className = "stopPin";
        el.textContent = t;
        route.pins.push(el);
        new gl.Marker({ element: el, anchor: "bottom", offset: [0, -16] }).setLngLat(kerbAt(STOP_AT[i])).addTo(m);
      });
      m.on("style.load", function () {
        addRouteLayers();
        route.styled = true;
        if (!route.ready) {
          route.ready = true;
          route.badge.addTo(m);
          overview();
        }
        kick();
      });
      m.once("load", function () {
        var credit = $.map.querySelector(".maplibregl-ctrl-attrib");
        if (credit) { credit.classList.remove("maplibregl-compact-show"); credit.removeAttribute("open"); }
        setTimeout(warmTiles, 400);
      });
      m.on("error", function (e) { if (window.console) console.warn("map:", e && e.error && e.error.message); });
      window.addEventListener("resize", function () { if (route.ready) { overview(); kick(); } }, { passive: true });
    }).catch(function () {
      mapFallback();
    });
  }

  function restyleMap() {
    if (!route.ready) return;
    route.styled = false;
    route.map.setStyle(themedStyle(doc.dataset.theme), { diff: false });
  }

  // Satellite / Map switch on the map card, remembered between visits.
  var modeBtns = Array.prototype.slice.call(root.querySelectorAll(".mapMode button"));
  function paintModeBtns() {
    modeBtns.forEach(function (b) { b.setAttribute("aria-pressed", String((b.dataset.mode === "sat") === route.sat)); });
  }
  modeBtns.forEach(function (b) {
    b.addEventListener("click", function () {
      var sat = b.dataset.mode === "sat";
      if (sat === route.sat) return;
      route.sat = sat;
      try { localStorage.setItem("poolup-mapmode", sat ? "sat" : "map"); } catch (e) {}
      paintModeBtns();
      restyleMap();
    });
  });
  paintModeBtns();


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

    route.busy = false;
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

    if (busy || route.busy) raf = requestAnimationFrame(frame);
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

/* ===== rewards: savings calculator (cost-sharing only) ===== */
(function () {
  var sec = document.getElementById("rewards");
  if (!sec) return;
  var q = function (k) { return sec.querySelector('[data-t="' + k + '"]'); };
  var PETROL = 115.69;
  var CO2_PER_KM = 0.116;
  var CO2_PER_TREE = 21;
  var km = q("rwKm"), ppl = q("rwPpl"), days = q("rwDays");
  var vehBtns = Array.prototype.slice.call(sec.querySelectorAll("[data-veh]"));
  var mileage = 15;
  var rupee = function (n) { return "₹" + Math.round(n).toLocaleString("en-IN"); };
  var reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  // Each output eases from its shown value to the new one (260 ms, ease-out cubic).
  var outs = {
    rwDay: { el: q("rwDay"), v: 0, f: rupee },
    rwMonth: { el: q("rwMonth"), v: 0, f: rupee },
    rwYear: { el: q("rwYear"), v: 0, f: rupee },
    rwCo2: { el: q("rwCo2"), v: 0, f: function (n) { return Math.round(n).toLocaleString("en-IN") + " kg"; } },
    rwTrees: { el: q("rwTrees"), v: 0, f: function (n) { return (Math.round(n * 10) / 10).toLocaleString("en-IN"); } }
  };
  function tween(o, to) {
    var from = o.v, t0 = 0;
    o.v = to;
    if (o.raf) cancelAnimationFrame(o.raf);
    if (reduce) { o.el.textContent = o.f(to); return; }
    o.raf = requestAnimationFrame(function step(t) {
      if (!t0) t0 = t;
      var k = Math.min(1, (t - t0) / 260);
      var e = 1 - Math.pow(1 - k, 3);
      o.el.textContent = o.f(from + (to - from) * e);
      if (k < 1) o.raf = requestAnimationFrame(step);
    });
  }

  function calc() {
    var d = +km.value, p = +ppl.value, n = +days.value;
    var alone = (d * 2 / mileage) * PETROL;
    var share = alone / p;
    var saved = alone - share;
    var co2Month = d * 2 * n * CO2_PER_KM;
    q("rwKmOut").textContent = d + " km";
    q("rwPplOut").textContent = p;
    q("rwDaysOut").textContent = n;
    q("rwLine").textContent = d + " km × 2 / " + mileage + " km/l × ₹" + PETROL + " = " + rupee(alone) +
      " alone; split " + p + " ways = " + rupee(share) + "; you save " + rupee(saved) + " a day";
    tween(outs.rwDay, saved);
    tween(outs.rwMonth, saved * n);
    tween(outs.rwYear, saved * n * 12);
    tween(outs.rwCo2, co2Month);
    tween(outs.rwTrees, co2Month * 12 / CO2_PER_TREE);
  }

  vehBtns.forEach(function (b) {
    b.addEventListener("click", function () {
      vehBtns.forEach(function (x) { x.setAttribute("aria-checked", x === b ? "true" : "false"); });
      mileage = +b.dataset.mile;
      // A bike carries two people at most.
      ppl.max = b.dataset.veh === "bike" ? "2" : "4";
      if (+ppl.value > +ppl.max) ppl.value = ppl.max;
      ppl.disabled = b.dataset.veh === "bike";
      calc();
    });
  });
  [km, ppl, days].forEach(function (el) { el.addEventListener("input", calc); });
  calc();
})();
/* ===== /rewards ===== */
