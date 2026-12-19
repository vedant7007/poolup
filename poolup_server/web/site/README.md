# PoolUp website

Static product website (HTML, CSS and JS, no build step), served by our Serverpod server.

- Live: https://poolup.serverpod.space/site
- Route: `lib/src/web/routes/site_route.dart`, registered in `lib/server.dart` at `/site`
- `index.html`: one scroll-driven page: opening story (solo cars jam, then pooled cars and bikes), the film, the route on a real map, rider demo, driver demo, how it works, features, impact, trust, sign up
- `assets/video/`: 15 s hero loop (no audio), poster, and the full explainer (opens in a dialog)
- `assets/map/`: MapLibre GL 5.24.2 (loaded only when the map scene comes near), the street style and the Kompally → CMR Technical Campus road route (from Abhinav's `poolup-web`)
- `assets/site.css`: styles, dark and light themes (toggle in the nav, follows the device setting until changed)
- `assets/site.js`: one requestAnimationFrame loop that eases each scene's scroll progress, live numbers from `game.cityImpact`, savings calculator
- `assets/lenis.min.js`: smooth scrolling (Lenis 1.3.32, MIT)
- Reduced motion: every scene is shown as still content
- Third-party licenses: `assets/THIRD_PARTY_LICENSES.txt`

To preview locally, run `python -m http.server` in this folder and open http://localhost:8000. To publish, redeploy the server: `serverpod cloud deploy poolup` from `poolup_server/`.
