# PoolUp website

Static product website (plain HTML, CSS and JS, no build step), served by our Serverpod server.

- Live: https://poolup.serverpod.space/site
- Route: `lib/src/web/routes/site_route.dart`, registered in `lib/server.dart` at `/site`
- Pages: `index.html`, `features.html`, `impact.html`, `about.html`
- Shared styles and scripts: `assets/styles.css`, `assets/main.js`
- Numbers come from the pitch fact sheet; every figure links to its source on the Impact page.

To preview locally, open `index.html` in a browser. To publish, redeploy the server: `serverpod cloud deploy poolup` from `poolup_server/`.
