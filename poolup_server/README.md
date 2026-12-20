# poolup_server

The PoolUp backend, built with [Serverpod](https://serverpod.dev) 4.2 and PostgreSQL, deployed on Serverpod Cloud at https://poolup.api.serverpod.space.

| Folder | Contents |
|---|---|
| `lib/src/endpoints/` | auth, plan, crew, ride, payment, game, live, safety, schedule, voice, admin |
| `lib/src/core/` | Business rules in pure Dart, no database access, so they are unit tested in isolation |
| `lib/src/models/` | Code-first models; `serverpod generate` turns them into tables and protocol classes |
| `migrations/` | Versioned database migrations |
| `web/site/` | Marketing website served at `/site` |
| `web/app/` | Flutter web build served at `/` |

## Run
```bash
docker compose up -d
dart run bin/main.dart --apply-migrations
```

## Test
```bash
dart test test/unit
```

## Deploy
```bash
serverpod cloud deploy poolup
```

See [../docs/ARCHITECTURE.md](../docs/ARCHITECTURE.md) for how the pieces fit together.
