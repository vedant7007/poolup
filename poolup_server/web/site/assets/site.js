/*
 * PoolUp website engine. One requestAnimationFrame loop reads each act's rect once a frame, eases
 * the act's progress (0 to 1 while its sticky stage is pinned) toward the scroll position, and
 * writes transforms only for acts on screen. It stops when everything has settled and restarts on
 * scroll or resize. Lenis smooths the wheel. Under reduced motion (data-mode="poster") it only
 * keeps the chrome in step.
 */
(function () {
  "use strict";

  var doc = document.documentElement;
  var root = document.getElementById("root");
  var film = doc.dataset.mode !== "poster";

  var clamp = function (v, a, b) {
    if (a === undefined) a = 0;
    if (b === undefined) b = 1;
    return Math.min(b, Math.max(a, v));
  };
  var lerp = function (a, b, t) { return a + (b - a) * t; };
  var easeOut = function (t) { return 1 - Math.pow(1 - t, 3); };
  var easeInOut = function (t) { return t < 0.5 ? 4 * t * t * t : 1 - Math.pow(-2 * t + 2, 3) / 2; };
  var TAU = Math.PI * 2;
  var DP_LERP = 0.3;
  var AMBIENT = { problem: 1, habit: 1 };

  var one = function (k) { return root.querySelector('[data-t="' + k + '"]'); };
  var kids = function (k) { var el = one(k); return el ? Array.prototype.slice.call(el.children) : []; };
  var tf = function (el, v) { if (el) el.style.transform = v; };
  var op = function (el, v) { if (el) el.style.opacity = String(v); };

  /* ----- theme toggle ----- */
  var themeBtn = one("theme");
  var meta = document.querySelector('meta[name="theme-color"]');
  function syncTheme() {
    var t = doc.dataset.theme;
    themeBtn.setAttribute("aria-label", t === "dark" ? "Switch to light mode" : "Switch to dark mode");
    if (meta) meta.setAttribute("content", t === "dark" ? "#050607" : "#f6f7fa");
  }
  themeBtn.addEventListener("click", function () {
    var next = doc.dataset.theme === "dark" ? "light" : "dark";
    root.classList.add("themeFade");
    doc.dataset.theme = next;
    try { localStorage.setItem("poolup-theme", next); } catch (e) {}
    syncTheme();
    if (typeof restyleMap === "function") restyleMap();
    setTimeout(function () { root.classList.remove("themeFade"); }, 500);
  });
  // Follow the device setting until the visitor picks one.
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
    if (lenis) lenis.scrollTo(el);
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
    cue: one("cue"),
    jamL: one("jamL"),
    jamR: one("jamR"),
    hero: one("hero"),
    hint: one("hint"),
    chaos: kids("chaos"),
    chaosOut: one("chaosOut"),
    steps: kids("steps"),
    map: one("map"),
    stops: kids("stops"),
    kmNow: one("kmNow"),
    kmBar: one("kmBar"),
    phone: one("phone"),
    screens: kids("screens"),
    pin: kids("pin"),
    pinOk: one("pinOk"),
    plates: kids("plates"),
    rule: one("rule"),
    ring: kids("ring"),
    tiles: kids("tiles"),
    bow: kids("bow"),
    finalMsg: one("finalMsg"),
    team: one("team"),
    cta: one("cta"),
  };

  // Chaos cards read their place and drift from data attributes.
  var CHAOS = $.chaos.map(function (el, i) {
    var d = el.dataset;
    el.style.setProperty("--x", d.x);
    el.style.setProperty("--y", d.y);
    el.style.setProperty("--mx", i % 2 ? 51 : 3);
    el.style.setProperty("--my", 13 + Math.floor(i / 2) * 18 + (i % 2) * 3);
    return { dx: +d.dx, dz: +d.dz, ry: +d.ry, rz: +d.rz };
  });

  var stages = Array.prototype.slice.call(root.querySelectorAll(".stage"));
  var D = 1;
  var RY = 210;
  var navH = 76;
  function measure() {
    navH = $.nav.offsetHeight;
    root.style.setProperty("--nav-h", navH + "px");
    var w = window.innerWidth;
    D = w <= 560 ? 0.45 : w <= 860 ? 0.6 : 1;
    RY = w <= 860 ? window.innerHeight * 0.27 : Math.min(200, window.innerHeight * 0.22);
  }
  measure();

  var curStep = -1;
  var pinShown = -1;
  function setStep(i) {
    if (i === curStep) return;
    curStep = i;
    $.steps.forEach(function (el, k) { el.toggleAttribute("data-on", k === i); });
    $.screens.forEach(function (el, k) { el.toggleAttribute("data-on", k === i); });
  }

  var update = {
    opening: function (dp) {
      var e = easeOut(clamp(dp / 0.35));
      tf($.jamL, "translateX(calc(" + (-100 * e) + "% - " + 2 * e + "vw)) rotateY(" + (-24 * e) + "deg)");
      tf($.jamR, "translateX(calc(" + 100 * e + "% + " + 2 * e + "vw)) rotateY(" + 24 * e + "deg)");
      var out = easeOut(clamp((dp - 0.62) / 0.38));
      op($.hero, 1 - 0.9 * out);
      tf($.hero, "translate3d(0," + (-40 * out) + "px," + (-160 * out) + "px)");
      op($.hint, clamp(1 - dp / 0.07));
    },
    problem: function (dp, t) {
      var drift = (0.5 - dp) * 2;
      $.chaos.forEach(function (el, i) {
        var c = CHAOS[i];
        var tx = drift * c.dx * D + Math.sin(t * 0.8 + i * 1.9) * 9 * D;
        var ty = Math.sin(t * 0.65 + i * 2.4) * 11 * D;
        var tz = c.dz * D * (0.45 + 0.55 * Math.sin(t * 0.5 + i * 1.3));
        var rz = c.rz + Math.sin(t * 0.7 + i) * 1.1;
        tf(el, "translate3d(" + tx.toFixed(2) + "px," + ty.toFixed(2) + "px," + tz.toFixed(2) + "px) rotateY(" +
          (c.ry * (0.5 + 0.5 * drift)).toFixed(2) + "deg) rotateZ(" + rz.toFixed(2) + "deg)");
      });
      $.chaosOut.toggleAttribute("data-on", dp > 0.55);
    },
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
    app: function (dp) {
      var n = $.screens.length;
      var i = Math.min(n - 1, Math.floor(clamp(dp * 1.04) * n));
      setStep(i);
      // The phone turns gently as the story moves, and settles flat at each step's middle.
      var local = clamp(dp * n - i);
      var ry = (D < 1 ? 0 : -14) + Math.sin(local * Math.PI - Math.PI / 2) * -4 * D;
      var rx = 4 * D * (0.5 - dp);
      tf($.phone, "rotateY(" + ry.toFixed(2) + "deg) rotateX(" + rx.toFixed(2) + "deg)");
      // The PIN fills one digit at a time while its screen is up.
      var shown = i === 3 ? Math.floor(clamp((local - 0.1) / 0.6) * 4.999) : i > 3 ? 4 : -1;
      if (shown !== pinShown) {
        pinShown = shown;
        $.pin.forEach(function (el, k) { el.toggleAttribute("data-on", k < shown); });
        $.pinOk.toggleAttribute("data-on", shown >= 4);
      }
    },
    how: function (dp) {
      $.plates.forEach(function (el, i) {
        var a = easeOut(clamp((dp + 0.15 - i * 0.12) / 0.35));
        var x = (i % 2 ? 1 : -1) * (1 - a) * 90 * D;
        tf(el, "translate3d(" + x.toFixed(2) + "px,0," + (-(1 - a) * 420 * D).toFixed(2) + "px)");
        op(el, a.toFixed(3));
      });
      $.rule.toggleAttribute("data-on", dp > 0.6);
    },
    habit: function (dp, t) {
      var n = $.ring.length;
      var rx = Math.min(520, window.innerWidth * 0.36);
      var rz = 260 * D;
      var turn = dp * TAU * ((n - 1) / n) + t * 0.02;
      $.ring.forEach(function (el, i) {
        var a = (i / n) * TAU - turn;
        var c = Math.cos(a);
        var bob = Math.sin(t * 0.6 + i * 1.3) * 6 * D;
        tf(el, "translate(-50%,-50%) translate3d(" + (Math.sin(a) * rx).toFixed(2) + "px," + (c * RY + bob).toFixed(2) + "px," + (c * rz).toFixed(2) + "px)");
        op(el, (D < 1 ? clamp((c - 0.95) / 0.04) : clamp(0.22 + 0.78 * ((c + 0.2) / 1.2), 0.12, 1)).toFixed(3));
        el.toggleAttribute("data-front", c > Math.cos(Math.PI / n));
      });
    },
    features: function (dp) {
      $.tiles.forEach(function (el, i) {
        var a = easeOut(clamp((dp + 0.08 - i * 0.07) / 0.3));
        var col = i % 3;
        var x = (col - 1) * (1 - a) * 60 * D;
        tf(el, "translate3d(" + x.toFixed(2) + "px," + ((1 - a) * 60).toFixed(2) + "px,0) scale(" + (0.94 + 0.06 * a).toFixed(4) + ")");
        op(el, a.toFixed(3));
      });
    },
    final: function (dp) {
      $.bow.forEach(function (li, i) { li.toggleAttribute("data-on", dp > 0.12 + i * 0.07); });
      var m = easeOut(clamp((dp - 0.42) / 0.26));
      op($.finalMsg, m);
      tf($.finalMsg, "scale(" + lerp(0.92, 1, m).toFixed(4) + ")");
      var b = clamp((dp - 0.58) / 0.24);
      op($.cta, b);
      $.cta.style.pointerEvents = b > 0.5 ? "auto" : "none";
      op($.team, clamp((dp - 0.66) / 0.24));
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
    route.carIcon.style.transform = "rotate(" + (at.bearing - m.getBearing()).toFixed(1) + "deg)";
    var riders = 1 + $.stops.filter(function (li, i) { return i > 0 && i < 3 && li.hasAttribute("data-on"); }).length;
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
      carEl.className = "carPin";
      carEl.innerHTML = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 2.5l6.5 17-6.5-3.6-6.5 3.6z"/></svg><em>1</em>';
      route.carIcon = carEl.querySelector("svg");
      route.carCount = carEl.querySelector("em");
      route.car = new gl.Marker({ element: carEl }).setLngLat(route.coords[0]);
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
    var under = "";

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
      if (Math.abs(a.p - a.dp) < 0.0004) a.dp = a.p;
      else busy = true;
      if (AMBIENT[a.id]) busy = true;
    });

    if (routeAct && !route.loading) {
      var rr = routeAct.el.getBoundingClientRect();
      if (rr.top < vh * 2.5 && rr.bottom > -vh) initMap();
    }

    // Over a pinned stage the nav floats bare; over flowing content it gets a solid bar.
    var tone = "";
    var bare = stages.some(function (el) {
      var r = el.getBoundingClientRect();
      return r.top >= -1 && r.top <= navH && r.bottom > navH;
    });
    if (!bare && under) tone = under.el.classList.contains("day") ? "day" : "night";

    if (film) acts.forEach(function (a) { if (a.on && update[a.id]) update[a.id](a.dp, t); });
    else if (routeAct && routeAct.on) update.route(1, t);

    if (cur !== current) {
      current = cur;
      $.cue.textContent = label(cur);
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
    else if (dy > 1) hide = true;
    else if (dy < -1) hide = false;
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
    lenis = new window.Lenis({ autoRaf: true, lerp: 0.1, smoothWheel: true, syncTouch: false });
  }
  if (!film) {
    setStep($.screens.length - 1);
    $.pin.forEach(function (el) { el.setAttribute("data-on", ""); });
  }
  kick();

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
