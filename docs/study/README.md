# Study guide for the jury

Read these before Checkpoint 1 (5:30 PM) and again before the final demo (6:30 AM).

| File | What it covers | Time to read |
|---|---|---|
| [01-how-it-works.md](01-how-it-works.md) | The system end to end: one ride from sign-up to tomorrow's reminder | 10 min |
| [02-algorithms.md](02-algorithms.md) | Matching score, cost split, streaks, points, reliability, impact, with worked examples | 15 min |
| [03-why-serverpod.md](03-why-serverpod.md) | Why Serverpod, how our backend is laid out, how deploy works | 5 min |
| [04-jury-qa.md](04-jury-qa.md) | Likely jury questions with short answers | 15 min |
| [05-demo-script.md](05-demo-script.md) | The 2-minute demo, word by word, plus a backup plan | 5 min |

**The one-line pitch:** PoolUp makes car and bike pooling a daily habit. Commuters join a Commute Crew that shares one streak, split fuel costs fairly over UPI, and earn points for every ride.

**Three things every team member must be able to say:**
1. The problem is retention: people try pooling once and stop (problem MT-05).
2. Our answer is the crew streak: one no-show breaks it for everyone, so people show up.
3. Everything runs on Serverpod, live on Serverpod Cloud, with all rules on the server.

All numbers in these docs come from the code in `poolup_server/lib/src/core/` and from `docs/PRD.md`. If the code changes, these docs should change too.
