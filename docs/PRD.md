# PoolUp: Product Requirements Document

**Version 1.0 · 19 Dec 2026 · YUGMORA '26 Mobility Tech track (MT-05 core, plus MT-01 to MT-04)**

## 1. Problem
Daily commuters in Hyderabad drive alone. About 82% of Cyberabad IT commuters use their own car or bike, and public transport carries barely 2% (Deccan Chronicle, Nov 2026). Pooling apps get people to try a ride once, but those people don't come back. Four things get in the way:
1. **Finding a partner is manual.** It happens in Instagram DMs and WhatsApp groups.
2. **Money is awkward.** Nobody knows the fair share, and settling up gets forgotten.
3. **People don't show up.** One no-show and a commuter goes back to driving alone.
4. **Nothing rewards a regular rider.** Day 30 feels exactly like day 1.

## 2. Vision
**Make pooling a daily habit, the way Duolingo made language practice a habit.** A rider joins a **Commute Crew** that shares one streak. Every completed ride earns visible progress: points, ₹ saved, CO₂ saved, badges and rank. The crew is a social commitment, and that is what stops no-shows.

PoolUp is a habit and retention layer that fits straight into a pooling network like linQ.

## 3. Users
| Persona | Need |
|---|---|
| **Office commuter** (Gachibowli / HITEC City) | A reliable daily partner at the same time, lower fuel cost |
| **College student** | A cheap bike pool to campus, friends from the same college |
| **Driver / bike owner** | Recover fuel cost fairly, a trusted co-rider |
| **Campus ambassador** | Grow riders in their college and climb the leaderboard |

## 4. Goals and success metrics
- **North star:** weekly active pooled rides per rider
- Day-7 and day-30 retention (we show this with demo data and explain the logic)
- Average crew streak length
- No-show rate (target under 5%)
- Settlement rate (target over 90% of splits paid within 24 hours)
- Referral conversions per verified org

## 5. Core loop
**Plan route → Match → Join Crew → Daily ride (PIN check-in) → Complete → Split & UPI pay → Points + streak + impact → Leaderboard / rewards → Reminder for tomorrow → repeat**

## 6. Features
Priority: **P0** = ready by Checkpoint 1 (5:30 PM), **P1** = overnight, **P2** = stretch

### 6.1 Onboarding and profile
- P0: phone number with a demo OTP (`1234`), name, gender (optional), role preference (driver / rider / both), vehicle (none / bike / car) with mileage in km/l
- P0: org (college or office) picked from a list
- P1: **verified org badge** when the rider enters an email on the org's domain (for example `@cmrtc.ac.in`). Demo verification only, no real email is sent.
- P1: home and work location (map pick or preset Hyderabad areas)
- P1: women-only pooling preference

### 6.2 Commute plans (MT-01)
- P0: create a plan with pickup, drop (lat/lng and a label), departure time, flex window (±15, 30 or 45 min), days (Mon to Sun), and type: **daily recurring** or **one-time**
- P0: role on the plan: **offering** (driver, with seats) or **seeking** (rider)
- P1: return trip toggle (auto-creates the evening plan)

### 6.3 Matching engine (MT-01)
- P0: `findMatches(planId)` returns ranked matches, each with a **match score from 0 to 100** and a breakdown:
  - Pickup closeness (haversine distance between the two pickups), 35%
  - Drop closeness, 25%
  - Time overlap inside both flex windows, 20%
  - Days overlap, 10%
  - Same org bonus 5%, reliability bonus 5%
- Partial route overlap: a rider whose pickup and drop sit within 2 km of the driver's route corridor still matches.
- Vehicle rules: bike = 1 rider, car = up to 4.
- P1: **auto-match** for recurring plans. Nightly, each seeker gets the best offering suggested.

### 6.4 Commute Crews
- P0: a driver's offering plan with accepted riders becomes a **Crew** with a name, the route, a time and members.
- P0: send a join request; the driver accepts or rejects it.
- P1: crew chat-lite: quick status messages ("Running 5 min late", "At pickup").
- P1: **group fallback.** When a driver cancels, the crew is offered the next best driver on the same route.

### 6.5 Daily rides and check-in (MT-03)
- P0: each active day creates a **Ride** for the crew.
- P0: **ride PIN.** The driver's screen shows a 4-digit PIN, and each rider enters it to check in. This proves the ride happened and stops fake rides from earning points.
- P0: the driver taps **Complete ride**, which triggers the split, points, streak and impact.
- P1: per-member status: confirmed / checked-in / no-show / cancelled.
- P1: "I'm in for tomorrow" confirmation the night before (in the app or by voice).

### 6.6 Cost split and payments (MT-02)
- P0: **transparent split formula:**
  - fuel = distance km ÷ mileage km/l × petrol price (₹115.69 by default, editable)
  - total = fuel + tolls + detour cost (extra km for the pickup × fuel per km)
  - each person's share = total ÷ (riders + driver). The driver absorbs their own share and riders pay theirs to the driver.
  - The screen shows the full breakdown, so nothing is hidden.
- P0: **UPI pay link:** `upi://pay?pa=<driverVpa>&pn=<name>&am=<amount>&cu=INR&tn=PoolUp ride <date>`, plus a QR code on web
- P0: mark as paid (the rider says paid, the driver confirms)
- P1: **dispute:** raise it with a reason (wrong distance / toll not taken / didn't ride), the other party responds, and if it is accepted the split is recalculated. Otherwise it goes to admin review.
- P1: weekly settle-up: net balances across a crew in one payment.
- **Legal angle:** cost-sharing only, never a profit fare. The app caps a share at the actual cost.

### 6.7 Reliability (MT-03)
- P0: **reliability score** from 0 to 100, starting at 80
  - +2 for completed ride, −10 for no-show, −5 for cancelling less than 2 hours before, −1 for cancelling more than 2 hours before
- P1: **backup matches.** On a cancellation, riders immediately see the next 3 matches for that slot.
- P1: **streak freeze.** One per week, earned by a 5-day streak, protects the streak on a missed day.
- P1: low-reliability riders rank lower in matching and see a warning.

### 6.8 Gamification and retention (MT-05 core)
- P0: **PoolPoints:** +10 per completed ride, +5 for an on-time check-in, +3 to the driver per rider carried, +100 for a referral (to both people)
- P0: **streaks:**
  - personal streak: consecutive active days with a completed ride (weekends off allowed)
  - **crew streak:** consecutive days the whole crew rode. One no-show breaks it for everyone, which creates social commitment.
- P0: **impact counters:** ₹ saved (solo cost minus your share), CO₂ saved (0.116 kg/km × km × riders shared), km pooled
- P1: **tiers:** Bronze (0), Silver (500), Gold (1,500), Green Hero (4,000 points)
- P1: **badges:** First Pool, 7-Day Streak, 30-Day Streak, Zero No-Show Week, Crew Captain, Campus Champion, 100 kg CO₂ Saved, Early Bird (5 rides before 8 AM)
- P1: **weekly quests:** "Pool 4 days this week" (+50), "Bring a new rider" (+100), "Settle every split on time" (+30)
- P1: **streak milestones:** bonuses at 5, 10, 22 and 50 days
- P1: **rewards store:** redeem points for fuel vouchers, café coupons, metro card top-up, priority matching (mocked partner rewards)
- P2: daily spin reward after a ride (variable reward)

### 6.9 Community and growth (MT-04)
- P0: **referral code** per rider, applied at sign-up
- P1: **leaderboards:** org leaderboard (which college or office pools most), riders within your org, and crews by streak. Weekly reset plus an all-time view.
- P1: **verified groups:** an org page with member count, total rides, CO₂ saved and top crews
- P2: **campus ambassadors:** an ambassador badge and dashboard (referrals, active riders) with bonus points per active referral

### 6.10 Personalised recommendations
- P1: "Best crews for you" on the home screen from your plan
- P1: smart nudges: "You're 1 ride from a 7-day streak", "Your crew rides at 8:30 tomorrow, confirm now", "You saved ₹1,240 this month"
- P2: suggested departure time: "Leave at 8:15 and get 3 more matches"

### 6.11 Voice (Gnani.ai)
- P1: the night before (8 PM), Gnani's voice agent calls or plays a voice prompt: "Hi Ravi, your PoolUp crew leaves at 8:30 tomorrow from Kondapur. Are you coming?"
- The yes/no reply goes to a Serverpod webhook `POST /voice/confirm` and updates the member's status. A "no" triggers the backup flow.
- Languages: Telugu, Hindi, English
- P2: voice booking: "Find me a ride to HITEC City at 9."

### 6.12 Admin and demo
- P0: `seed` endpoint that loads Hyderabad demo data: 3 orgs, 20 riders, 5 crews and 2 weeks of ride history, so streaks and leaderboards look alive
- P1: a simple admin view of disputes and metrics (rides, retention, no-show rate)

## 7. Non-functional
- Backend: Serverpod on Serverpod Cloud with a managed Postgres. Migrations run on deploy.
- All business logic lives on the server: points, streaks and splits are never calculated on the client.
- Web demo link always up. Fast first load, and works on mobile screen sizes.
- Privacy: phone numbers are never shown to other users. Only the first name and a masked number appear.

## 8. Out of scope for the hackathon
- Real SMS OTP, real payments processing (we only generate UPI intent links), live GPS tracking, real partner rewards

## 9. Demo script (3 minutes)
1. **Problem** with numbers (30 seconds)
2. Ravi signs up with his college, plans Kondapur → HITEC City at 8:30, and sees a 92% match.
3. He joins the crew. The driver shows the PIN, Ravi enters it and the driver completes the ride.
4. The split screen shows the breakdown and Ravi pays ₹48 over UPI.
5. Points animation: the streak goes 🔥 6 → 7, the "7-Day Streak" badge unlocks and ₹ / CO₂ saved go up.
6. Leaderboard: his college is #2. A no-show demo shows the reliability drop and the backup matches.
7. Gnani voice call: "Coming tomorrow?" Ravi says "Yes" and the app updates live.
8. Close: architecture slide and impact.

## 10. Judging map
| Criterion | How PoolUp scores |
|---|---|
| Technical execution | Serverpod typed endpoints, Postgres models, matching algorithm, deployed on Serverpod Cloud |
| Innovation and SDG 11 | Crew streaks as a social commitment device, CO₂ and ₹ impact, SDG 11.2 |
| Originality and audit | Small, frequent commits, clear docs, everything built in the 24 hours |
| Demo and Q&A | Live web link, seeded data, a voice moment |
