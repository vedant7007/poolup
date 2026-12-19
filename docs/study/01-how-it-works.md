# How PoolUp works, end to end

## The big picture

```
Flutter app (web, Android, iOS)
      |  generated Dart client (type-safe calls like client.plan.findMatches)
      v
Serverpod server on Serverpod Cloud
      |  8 endpoints -> core rules engine (lib/src/core)
      v
PostgreSQL (managed by Serverpod Cloud)

Gnani voice  --->  POST /voice/confirm  (plain HTTP webhook on the server)
UPI apps     <---  upi://pay link built by the server, opened by the phone
```

- **Frontend:** Flutter. It only shows data and sends taps. It never calculates points, streaks or money.
- **Backend:** Serverpod (Dart). Endpoints are thin. All business rules live in `poolup_server/lib/src/core/`.
- **Database:** PostgreSQL. Tables are defined as Serverpod models (`.spy.yaml`), and migrations run on deploy.
- **Live:** API `https://poolup.api.serverpod.space`, web `https://poolup.serverpod.space`.

## The core loop

**Plan route → Match → Join crew → PIN check-in → Complete → Split and UPI pay → Points, streak, impact → Leaderboard and rewards → Reminder for tomorrow → repeat**

## One ride, step by step (Ravi's story)

### 1. Sign up (`auth` endpoint)
- Ravi enters his phone number. The OTP is a demo OTP, always `1234` (no real SMS during the hackathon).
- New users register with name, college or office (org), vehicle and an optional referral code.
- A referral code gives **+100 points to both people**.
- Entering an email on the org's domain (for example `@cmrtc.ac.in`) marks him **verified**.

### 2. Make a commute plan (`plan` endpoint)
- Pickup, drop, departure time, a flex window (±15, 30 or 45 minutes) and days of the week.
- Type: daily recurring or one-time. Role: **offering** (a driver with seats) or **seeking** (a rider).
- The server computes the distance: straight-line (haversine) distance × 1.3 road factor.

### 3. Find matches (`plan.findMatches`)
- The server compares the plan with every active plan of the opposite role and scores each one from 0 to 100. Details in [02-algorithms.md](02-algorithms.md).
- Results come back sorted, best first, at most 20, each with a breakdown and an estimated share in ₹.
- Phone numbers are masked (`******0001`).

### 4. Join a crew (`crew` endpoint)
- A driver's offering plan with riders becomes a **Crew**, named like "Kompally → CMRTC 8:30".
- Ravi sends a join request. The driver accepts or rejects it.

### 5. Daily ride and check-in (`ride` endpoint)
- Each active day creates a **Ride** for the crew with a random 4-digit **PIN**.
- The driver sees the PIN. Each rider types it in to check in. A wrong PIN is refused.
- This proves the ride happened, so nobody can earn points for fake rides.

### 6. Complete the ride (`ride.completeRide`)
The driver taps Complete (and can add tolls and detour km). In one database transaction the server:
1. Works out the split and saves the ride as completed.
2. Marks anyone who did not check in as a **no-show** (reliability −10) and resets the crew streak.
3. Adds +1 to the crew streak if every member checked in.
4. For each person: updates the personal streak, points, reliability (+2), ₹ saved, CO₂ saved and km pooled, and grants any new badges.
5. Creates a **Split** row for each rider (payer → driver) with a UPI link.
6. Returns a summary for each person, which the app animates.

### 7. Pay (`payment` endpoint)
- The rider opens the UPI link, pays, then taps **Mark paid**. The driver taps **Confirm received**, and the split becomes settled.
- If something is wrong the rider raises a **dispute**: wrong distance, toll not taken, didn't ride, or other. If the driver accepts it, the amount is recalculated (see 02-algorithms).

### 8. Game layer (`game` endpoint)
- Points history, badges, weekly quests, leaderboards (orgs, my org, crews, city), rewards store and impact stats.

### 9. Tomorrow (`voice` + `ride.confirmTomorrow`)
- `GET /voice/reminders` lists who should be reminded tonight (members of crews whose plan runs tomorrow).
- Gnani plays the question: "Coming tomorrow at 8:30?" The answer goes to `POST /voice/confirm` with the phone number and the answer text.
- The server understands English, Hindi and Telugu words: yes / haan / avunu / sare / vastanu, and no / nahi / ledu / kaadu / raanu.
- "Yes" marks him confirmed. "No" marks him cancelled (reliability −1, since it is early). If the driver says no, tomorrow's ride is cancelled.
- The same `confirmTomorrow` code runs for the app button and for voice, so both behave the same.

### 10. Cancel and backups
- Cancelling costs reliability: −5 if under 2 hours before departure, −1 if earlier.
- The server immediately returns the **next 3 best matches** for that slot, so the rider isn't stranded.

## Demo data
`POST /admin/seed` wipes the database and loads Hyderabad demo data: 5 orgs (CMR Technical Campus, Infosys Gachibowli, TCS Synergy Park, Deloitte HITEC City, Vasavi College), 20 riders, 5 crews and about 10 working days of ride history. It replays history through the same rules, so streaks, points and leaderboards are real results, not hard-coded numbers.

Demo login: Ravi Kumar `9000000001`, OTP `1234`. His driver: Sai Teja `9000000002`.

## Privacy and safety in the design
- Phone numbers are masked for other users.
- Women-only preference: matched only with women.
- Points need a PIN check-in.
- Shares are capped at real fuel and toll cost (cost-sharing, never profit).
