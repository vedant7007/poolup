# PoolUp 🚗🏍️🔥

**Pool daily. Keep the streak.**

PoolUp makes car and bike pooling a **daily habit**, not something you try once. It matches you with people on the same daily route, puts you in a Commute Crew with a shared streak, splits fuel costs fairly over UPI, and rewards every completed ride with points, badges and real savings.

Built at **YUGMORA '26** (CMR Technical Campus, Hyderabad) for the **Mobility Tech** track (SDG 11), problem MT-05 *User Engagement & Retention*. It also covers MT-01 to MT-04.

## Why
- About 82% of Cyberabad IT commuters use their own car or bike (Deccan Chronicle, Nov 2026).
- Hyderabad drivers lose about 123 hours a year in traffic (TomTom 2025).
- Petrol costs ₹115.69 a litre (Dec 2026). Three people sharing a 30 km daily commute each save **about ₹150 a day**.
- People try pooling and then stop. **Streaks work:** Duolingo users who reach a 7-day streak are 3.6x more likely to finish their course.

## What it does
| Area | Feature |
|---|---|
| Matching (MT-01) | Recurring daily routes, flexible time window, partial route overlap, match score |
| Cost split (MT-02) | Fuel + toll + detour split, UPI pay link, mark as paid, raise a dispute |
| Reliability (MT-03) | Reliability score, ride PIN check-in, late-cancel penalty, backup matches, crew fallback |
| Community (MT-04) | Verified college and office groups, referral codes, campus ambassadors, leaderboards |
| Habit loop (MT-05) | Personal and crew streaks, PoolPoints, tiers, badges, weekly quests, rewards store, impact (₹ / CO₂ / km), personalised nudges |
| Voice | Gnani voice reminder the night before: "Coming tomorrow at 8:30?" in Telugu, Hindi or English |

PoolUp **splits costs**. It never charges a profit fare: the driver only recovers their share of fuel and tolls.

## Stack
- **Frontend:** Flutter (web build for the demo, also runs on Android and iOS)
- **Backend:** Serverpod (Dart) with PostgreSQL, deployed on **Serverpod Cloud**
- **Voice:** Gnani.ai voice agent that calls our Serverpod webhook
- **Tooling:** Serverpod App Studio with an AI coding agent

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
- [Study guide](docs/study/README.md): how it works, algorithms, why Serverpod, jury Q&A, demo script

## Live (Serverpod Cloud)
- API: https://poolup.api.serverpod.space
- Web app: https://poolup.serverpod.space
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
