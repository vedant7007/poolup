# PoolUp

**Don't just find a ride. Find your crew.**

PoolUp makes car and bike pooling a daily habit for Hyderabad commuters. It matches you with people on the same route, puts you in a crew with one shared streak, splits fuel to the rupee over UPI, and when you miss your bus it finds a car already on your road.

Built at **YUGMORA '26** (CMR Technical Campus, Hyderabad) by team **Grand Theft Coders (YGMT003)** in the **Mobility Tech** theme (SDG 11). Main problem: MT-05 *User Engagement and Retention*. It also covers MT-01 to MT-04.

## Why
- About 82% of Cyberabad IT commuters use their own car or bike (Deccan Chronicle, Nov 2026).
- Hyderabad drivers lose about 123 hours a year in traffic (TomTom 2025).
- Petrol costs about ₹116 a litre (Dec 2026). Three people sharing a 15 km commute each save about ₹154 a day.
- People try pooling once and stop. PoolUp gives them a crew, a streak and a reason to come back.

## What it does
| Area | Features |
|---|---|
| Matching (MT-01) | Recurring weekday routes, flexible time window, partial route overlap within 3 km, match score out of 100 (route, time, detour, rating, reliability), car and bike |
| Live pooling | "Missed my bus": request lives 20 minutes, drivers within 3 km leaving in 30 minutes see it, first accept wins in one database transaction, driver sees the rider card and finishes the trip, Metro / TSRTC / MMTS fallback with fares |
| Scheduled trips | One-time future trips (airport, exam day) with same-date matching and seat requests |
| Cost split (MT-02) | Fuel + detour + toll split, UPI deep link, receipts, mark as paid, in-app disputes. Cost-sharing only, never a fare |
| Reliability (MT-03) | Reliability score, ride PIN check-in, no-show and late-cancel penalties, backup matches |
| Community (MT-04) | Verified college and office groups, invite codes (+100 points each), college and office leaderboards, women-only crews |
| Habit loop (MT-05) | Shared crew streak with freezes, PoolPoints, tiers, badges, weekly quests, rewards store, city impact counter |
| Safety | OTP sign-in, verified driver card (licence, vehicle, plate, rating, safety score), SOS (112, 100, 1091), live trip share, verified-only after 9 PM, speed monitor (over 80 km/h for 10 s lowers the driver's safety score) |
| Voice | Talk to PoolUp in English, Hindi and Telugu ("I missed my bus", "how much did I save"), night-before reminder that listens for yes or no, Gnani voice-call webhook |

## Architecture
```mermaid
flowchart LR
  A[Flutter app\nweb PWA + Android] -->|type-safe client| S
  W[Website\nHTML, MapLibre 3D] --> S
  G[Gnani voice calls] -->|webhook| S
  S[Serverpod 4.2 on Serverpod Cloud\n11 endpoints\npure Dart core, 74 tests] --> D[(PostgreSQL\nversioned migrations)]
  S --> U[UPI deep links]
  A --> M[Esri satellite + OSM tiles]
```
All business rules (matching, PIN, fuel split, streaks, first-accept lock, overspeed) run on the server. Nothing that decides money, points or safety is trusted from the phone.

## Stack
- **Frontend:** Flutter, Riverpod, go_router, flutter_map, speech_to_text, flutter_tts, geolocator. English, Telugu, Hindi.
- **Backend:** Serverpod 4.2 (Dart), PostgreSQL, Serverpod Cloud
- **Website:** HTML, CSS, JS, MapLibre GL, Lenis
- **Voice:** on-device speech to text and text to speech, Gnani.ai voice agent webhook

## Repo layout
```
poolup_server/    Serverpod backend (models, endpoints, migrations)
poolup_client/    generated client (never edit by hand)
poolup_flutter/   Flutter app
docs/             PRD, API contract, frontend requirements, team workflow
```

## Docs
- [PRD](docs/PRD.md): the product, every feature, priorities
- [API contract](docs/API_CONTRACT.md): models and endpoints. Frontend and backend both build to this.
- [Frontend requirements](docs/FRONTEND_REQUIREMENTS.md): every screen and its states
- [Team workflow](docs/TEAM_WORKFLOW.md): branches, commits, AI prompts, timeline

## Live (Serverpod Cloud)
- API: https://poolup.api.serverpod.space
- Web app: https://poolup.serverpod.space
- Website: https://poolup.serverpod.space/site
- Insights: https://poolup.insights.serverpod.space

Load the demo data: `curl -X POST https://poolup.api.serverpod.space/admin/seed -H "Content-Type: application/json" -d "{}"`
Demo login: Ravi Kumar, phone `9000000001`, OTP `1234`. Driver: Sai Teja, `9000000002`.

Run the Flutter app against the live backend:
`flutter run -d chrome --dart-define=SERVER_URL=https://poolup.api.serverpod.space/`

Redeploy the backend (from `poolup_server/`): `serverpod cloud deploy poolup`

Gnani voice webhook: `POST https://poolup.serverpod.space/voice/confirm` with JSON `{"phone":"9000000001","answer":"avunu"}`. Who to call tonight: `GET https://poolup.serverpod.space/voice/reminders`

## Run locally
Open the project in **Serverpod App Studio** and press Run. It starts Postgres, the server and the Flutter app.

To deploy: `serverpod cloud deploy` from `poolup_server/`.

## Team
Vedant (backend), Abhinav (frontend), Jashwanth, Siri

## Credits
Libraries and APIs used: Serverpod, Flutter, Gnani.ai. Every third-party package is listed in `pubspec.yaml`.
