// PoolUp website interactions. No dependencies.
(function () {
  document.documentElement.classList.remove("no-js");

  // Sticky header shadow
  var header = document.querySelector(".site-header");
  function onScroll() {
    if (header) header.classList.toggle("scrolled", window.scrollY > 8);
  }
  window.addEventListener("scroll", onScroll, { passive: true });
  onScroll();

  // Mobile menu
  var btn = document.querySelector(".menu-btn");
  var links = document.querySelector(".nav-links");
  if (btn && links) {
    btn.addEventListener("click", function () {
      var open = links.classList.toggle("open");
      btn.setAttribute("aria-expanded", open ? "true" : "false");
    });
  }

  // Reveal on scroll + animated counters
  var reduce = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

  function format(n, decimals) {
    return n.toLocaleString("en-IN", {
      minimumFractionDigits: decimals,
      maximumFractionDigits: decimals,
    });
  }

  function countUp(el) {
    var target = parseFloat(el.getAttribute("data-count"));
    var decimals = parseInt(el.getAttribute("data-decimals") || "0", 10);
    var prefix = el.getAttribute("data-prefix") || "";
    var suffix = el.getAttribute("data-suffix") || "";
    if (reduce) {
      el.textContent = prefix + format(target, decimals) + suffix;
      return;
    }
    var start = null;
    var dur = 1400;
    function step(ts) {
      if (!start) start = ts;
      var p = Math.min((ts - start) / dur, 1);
      var eased = 1 - Math.pow(1 - p, 3);
      el.textContent = prefix + format(target * eased, decimals) + suffix;
      if (p < 1) requestAnimationFrame(step);
    }
    requestAnimationFrame(step);
  }

  var revealEls = document.querySelectorAll(".reveal");
  var countEls = document.querySelectorAll("[data-count]");

  if ("IntersectionObserver" in window) {
    var io = new IntersectionObserver(
      function (entries) {
        entries.forEach(function (e) {
          if (!e.isIntersecting) return;
          e.target.classList.add("in");
          if (e.target.hasAttribute("data-count")) countUp(e.target);
          io.unobserve(e.target);
        });
      },
      { threshold: 0.15 }
    );
    revealEls.forEach(function (el) {
      io.observe(el);
    });
    countEls.forEach(function (el) {
      io.observe(el);
    });
  } else {
    revealEls.forEach(function (el) {
      el.classList.add("in");
    });
    countEls.forEach(countUp);
  }

  // Savings calculator (impact page)
  var calc = document.getElementById("calc");
  if (calc) {
    var PETROL = 115.69; // ₹/litre, Hyderabad, 16 Dec 2026
    var CO2_PER_KM = 0.116; // kg/km, ICCT new-car average FY2025-26
    var DAYS = 20; // working days a month

    var km = calc.querySelector("#c-km");
    var mileage = calc.querySelector("#c-mileage");
    var people = calc.querySelector("#c-people");
    var vehicleBtns = calc.querySelectorAll("[data-vehicle]");

    function get(id) {
      return calc.querySelector(id);
    }

    function update() {
      var dailyKm = parseFloat(km.value) * 2;
      var kmpl = parseFloat(mileage.value);
      var n = parseInt(people.value, 10);
      var solo = (dailyKm / kmpl) * PETROL;
      var share = solo / n;
      var saved = solo - share;
      // CO2: n solo trips become 1 shared trip, so n-1 vehicles' worth saved.
      // Scaled by mileage relative to the 15 km/l reference car.
      var co2Day = dailyKm * CO2_PER_KM * (15 / kmpl) * (n - 1);

      get("#o-km").textContent = km.value + " km";
      get("#o-mileage").textContent = kmpl + " km/l";
      get("#o-people").textContent = n === 1 ? "just you" : n + " people";
      get("#r-day").textContent = "₹" + format(Math.round(saved), 0);
      get("#r-month").textContent = "₹" + format(Math.round(saved * DAYS), 0);
      get("#r-share").textContent = "₹" + format(Math.round(share), 0);
      get("#r-solo").textContent = "₹" + format(Math.round(solo), 0);
      get("#r-co2").textContent = format((co2Day * DAYS * 12) / 1000, 2) + " t";
      get("#r-cars").textContent = format(n - 1, 0);
    }

    vehicleBtns.forEach(function (b) {
      b.addEventListener("click", function () {
        vehicleBtns.forEach(function (o) {
          o.setAttribute("aria-pressed", "false");
        });
        b.setAttribute("aria-pressed", "true");
        var isBike = b.getAttribute("data-vehicle") === "bike";
        mileage.min = isBike ? 30 : 8;
        mileage.max = isBike ? 70 : 25;
        mileage.value = isBike ? 45 : 15;
        people.max = isBike ? 2 : 5;
        if (parseInt(people.value, 10) > parseInt(people.max, 10)) {
          people.value = people.max;
        }
        update();
      });
    });

    [km, mileage, people].forEach(function (el) {
      el.addEventListener("input", update);
    });
    update();
  }

  // Year in footer
  var y = document.getElementById("year");
  if (y) y.textContent = new Date().getFullYear();
})();
