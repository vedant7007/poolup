# PoolUp website

Static product website (HTML, CSS and JS), served by our Serverpod server. Only the 3D home page has a build step (below).

- Live: https://poolup.serverpod.space/site
- Route: `lib/src/web/routes/site_route.dart`, registered in `lib/server.dart` at `/site`
- `index.html`: immersive 3D home page (three.js city, GSAP scroll story, Lenis smooth scroll, live numbers from `game.cityImpact`)
  - Source: `src/experience.js`, styles: `assets/experience.css`
  - Built bundle: `assets/experience.min.js`. Rebuild after editing the source:
    `npm i three@0.187.0 gsap@3.15.1 lenis@1.3.32 esbuild && npx esbuild src/experience.js --bundle --minify --format=esm --target=es2020 --legal-comments=none --outfile=assets/experience.min.js`
  - Falls back to a static gradient without WebGL, and turns off motion for reduced-motion users
- Other pages: `features.html`, `impact.html`, `about.html` (shared `assets/styles.css`, `assets/main.js`)
- Third-party licenses: `assets/THIRD_PARTY_LICENSES.txt`
- Numbers come from the pitch fact sheet; every figure links to its source on the Impact page.

To preview locally, run `python -m http.server` in this folder and open http://localhost:8000 (the 3D page is an ES module, so it will not load from file://). To publish, redeploy the server: `serverpod cloud deploy poolup` from `poolup_server/`.
