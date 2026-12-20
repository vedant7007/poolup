<p align="center">
  <img src="poolup_flutter/assets/logo.png" width="96" alt="PoolUp logo">
</p>

<h1 align="center">PoolUp</h1>

<p align="center"><b>Don't just find a ride. Find your crew.</b><br>
Car and bike pooling that becomes a daily habit for Hyderabad commuters.</p>

<p align="center">
  <a href="https://poolup.serverpod.space/">Live app</a> ·
  <a href="https://poolup.serverpod.space/site/">Website</a> ·
  <a href="https://poolup.api.serverpod.space/">API</a> ·
  <a href="#architecture">Architecture</a>
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-web%20%2B%20Android-02569B?logo=flutter&logoColor=white">
  <img alt="Serverpod" src="https://img.shields.io/badge/Serverpod-4.2-0B1030">
  <img alt="PostgreSQL" src="https://img.shields.io/badge/PostgreSQL-Serverpod%20Cloud-336791?logo=postgresql&logoColor=white">
  <img alt="Languages" src="https://img.shields.io/badge/EN%20%C2%B7%20HI%20%C2%B7%20TE-voice-C6FF3D">
  <img alt="SDG 11" src="https://img.shields.io/badge/SDG-11-F99D26">
</p>

<p align="center"><img src="docs/img/hero.gif" width="720" alt="Twelve single-person cars merge into three lime PoolUp cars carrying four people each, then the loop repeats"></p>
<p align="center"><sub>12 people in 12 cars become 3 PoolUp crews. 9 cars off the road, every day.</sub></p>

PoolUp matches you with people on the same route, puts you in a crew with one shared streak, splits fuel to the rupee over UPI, and when you miss your bus it finds a car already on your road.

Built at **YUGMORA '26** (CMR Technical Campus, Hyderabad) by team **Grand Theft Coders (YGMT003)** in the **Mobility Tech** theme. Main problem: MT-05 *User Engagement and Retention*. It also covers MT-01 to MT-04.

### Try it in 30 seconds
| | |
|---|---|
| App | https://poolup.serverpod.space/ |
| Rider demo | Ravi, `9000000001`, OTP `1234` (or tap "Rider demo" on the sign-in screen) |
| Driver demo | Sai Teja, `9000000002`, OTP `1234` |
| Live pooling | As Ravi tap **Ride now → Find a ride now**. As Sai Teja turn on **I am driving now**, tap **Accept**, see the pickup screen and the speed monitor |

### By the numbers
| | |
|---|---|
| **11** | Serverpod endpoints (auth, plan, crew, ride, payment, game, live, safety, schedule, voice, admin) |
| **46** | Code-first data models, 4 versioned PostgreSQL migrations |
| **105** | Automated tests (95 server rule tests, 10 app tests) |
| **3** | Languages across the app and voice: English, Hindi, Telugu (730 translated strings each) |
| **~29k** | Lines of Dart across app and server |
| **5 of 5** | Mobility Tech problem statements covered (MT-01 to MT-05) |
| **20 min / 3 km / 30 min** | Live pooling: request life, search radius, driver departure window |
| **₹154** | Saved per person per day on a 15 km commute shared by 3 |

### Voice and AI
- Talk to PoolUp in English, Hindi or Telugu: *"I missed my bus"*, *"how much did I save"*, *"when is my ride"*, *"help"* (opens SOS).
- On-device speech to text (`en-IN`, `hi-IN`, `te-IN`) and text to speech, so every voice turn costs nothing.
- A rule-based intent parser understands all three languages (51 tests), plus a Gnani.ai voice-call webhook for the night-before reminder that listens for *avunu*, *haan* or *yes*.
- Smart match score out of 100 ranks drivers by route overlap, time, detour, rating and reliability.

### Screens
| | | | | |
|:-:|:-:|:-:|:-:|:-:|
| <img src="docs/screens/welcome.jpg" width="150"> | <img src="docs/screens/home.jpg" width="150"> | <img src="docs/screens/search.jpg" width="150"> | <img src="docs/screens/driverhome.jpg" width="150"> | <img src="docs/screens/accepted.jpg" width="150"> |
| Welcome | Crew streak | Ride now | Driver sees riders | Verified driver |
| <img src="docs/screens/voice.jpg" width="150"> | <img src="docs/screens/hindi.jpg" width="150"> | <img src="docs/screens/sos.jpg" width="150"> | <img src="docs/screens/schedule.jpg" width="150"> | <img src="docs/screens/invite.jpg" width="150"> |
| Voice assistant | Hindi | SOS | Scheduled trips | Invite friends |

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

<a id="architecture"></a>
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
Full details: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

All business rules (matching, PIN, fuel split, streaks, first-accept lock, overspeed) run on the server. Nothing that decides money, points or safety is trusted from the phone.

## Stack
- **Frontend:** Flutter, Riverpod, go_router, flutter_map, speech_to_text, flutter_tts, geolocator. English, Telugu, Hindi.
- **Backend:** Serverpod 4.2 (Dart), PostgreSQL, Serverpod Cloud
- **Website:** HTML, CSS, JS, MapLibre GL, Lenis
- **Voice:** on-device speech to text and text to speech, Gnani.ai voice agent webhook

## Repo layout
```
poolup_server/          Serverpod backend
  lib/src/endpoints/    11 API endpoints
  lib/src/core/         business rules in pure Dart (matching, split, streaks, live pool, safety, voice)
  lib/src/models/       code-first data models (.spy.yaml)
  migrations/           versioned PostgreSQL migrations
  web/site/             marketing website served at /site
  test/                 unit and integration tests
poolup_client/          generated type-safe client (never edit by hand)
poolup_flutter/         Flutter app (web PWA + Android)
  lib/screens/          main screens
  lib/features/         live pooling, voice, safety, schedule, rewards, tour
  lib/l10n/             English, Telugu, Hindi strings
poolup-web/             early React + MapLibre prototype of the website
docs/                   architecture, PRD, API contract, frontend requirements, team workflow
```

## Docs
- [Architecture](docs/ARCHITECTURE.md): system diagram, live pooling flow, data model, server rules
- [PRD](docs/PRD.md): the product, every feature, priorities
- [API contract](docs/API_CONTRACT.md): models and endpoints. Frontend and backend both build to this.
- [Frontend requirements](docs/FRONTEND_REQUIREMENTS.md): every screen and its states
- [Team workflow](docs/TEAM_WORKFLOW.md): who owns what, branches, commits, timeline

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
```bash
# 1. Database (Docker)
cd poolup_server && docker compose up -d
# 2. Server, applying migrations
dart run bin/main.dart --apply-migrations
# 3. App (new terminal)
cd ../poolup_flutter && flutter run -d chrome
# Tests
cd ../poolup_server && dart test test/unit
cd ../poolup_flutter && flutter test
```
Or open the project in **Serverpod App Studio** and press Run.

## Deploy
```bash
cd poolup_flutter && flutter build web --base-href /
# copy build/web into poolup_server/web/app, then
cd ../poolup_server && serverpod cloud deploy poolup
```

## Team
Vedant (backend), Abhinav (frontend), Jashwanth, Siri

## Credits
Libraries and APIs used: Serverpod, Flutter, Gnani.ai. Every third-party package is listed in `pubspec.yaml`.
