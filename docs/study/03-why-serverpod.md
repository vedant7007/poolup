# Why Serverpod

## The short answer (say this)
"Serverpod lets us write the whole stack in one language, Dart. We define our data models once, and Serverpod generates the database tables, the migrations and a type-safe client for our Flutter app. Then one command deploys it to Serverpod Cloud with a managed Postgres. That is how a small team built a full backend in a few hours."

## The details

**One language end to end.** Flutter app and server are both Dart. The same team can work on both, and the same types are shared.

**Models → everything.** We write a model like `Rider` or `Ride` in a `.spy.yaml` file. Serverpod generates:
- the Dart class on the server,
- the Postgres table and the migration,
- the same class in the client package for Flutter.

**Type-safe endpoints.** A server method like `PlanEndpoint.findMatches(int planId)` becomes `client.plan.findMatches(planId)` in Flutter. If the backend changes a type, the frontend fails to compile instead of failing at demo time. No hand-written JSON, no REST paths to get wrong.

**Built-in ORM.** Queries like `CommutePlan.db.find(where: (t) => t.role.equals(...) & t.active.equals(true))` are typed. Transactions are one line: `session.db.transaction(...)`. Completing a ride (split, points, streaks, badges) runs in one transaction, so it can't half-finish.

**Plain HTTP routes too.** Gnani needs a simple webhook, so `/voice/confirm` and `/voice/reminders` are normal HTTP routes on the same server.

**Serverpod Cloud.** `serverpod cloud deploy poolup` builds and deploys. Postgres is managed, migrations run on deploy, and we get logs and insights (`poolup.insights.serverpod.space`).

**Testing.** Serverpod's test tools start an embedded Postgres, so our integration tests hit a real database.

**App Studio.** We used Serverpod App Studio with an AI coding agent. It runs Postgres, the server and the Flutter app together with hot reload.

## How our backend is laid out

```
poolup_server/
  lib/src/models/      data models (.spy.yaml)
  lib/src/endpoints/   8 thin endpoints: auth, plan, crew, ride, payment, game, voice, admin
  lib/src/core/        all business rules (rules.dart, matching.dart, ride_engine.dart, ...)
  migrations/          generated database migrations
  test/                unit + integration tests
poolup_client/         generated client (never edited by hand)
poolup_flutter/        Flutter app
```

Rule we follow: **endpoints are thin, rules live in `core/`**. That keeps the logic testable without HTTP.

## What we chose not to do (and why)
- **No Serverpod auth module yet.** Each call passes a `riderId`, with a demo OTP `1234`. This saved time during the hackathon. Real OTP + Serverpod auth is first on the roadmap.
- **No maps API.** Distance is haversine × 1.3. Good enough for matching within 3 km.
- **No real payments.** We generate UPI intent links. The money goes phone to phone.
