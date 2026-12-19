# Likely jury questions, with crisp answers

Rule: answer in two or three sentences, then stop. If you don't know, say "Good question, we haven't measured that yet. Here's how we would." Never make up a number.

## Problem and idea

**Q: Pooling apps already exist (Quick Ride, sRide, BlaBlaCar). What's new?**
They solve finding a ride. We solve coming back. PoolUp is a habit layer: crews share one streak, so one no-show breaks it for everyone, and every ride gives visible progress in points, ₹ and CO₂.

**Q: Why will people keep using it after the novelty wears off?**
Social commitment, not points alone. Your crew sees whether you showed up. Streak freezes and weekend-off rules make the streak forgiving, so missing one day doesn't make people quit. Duolingo found users who reach a 7-day streak are 3.6x more likely to finish a course.

**Q: Who is your user?**
Daily commuters in Hyderabad's IT corridor and college students. Same route, same time, every working day. That's exactly who recurring pooling fits.

**Q: How does this help linQ?**
linQ brings riders their first pool. PoolUp brings them back daily. It's a layer that can plug into their network: matching, crews, streaks, split and rewards through our API. We're a retention engine for them, not a competitor.

## Money and law

**Q: Is carpooling legal in India?**
Private car carpooling is a grey area. Carrying passengers for profit isn't allowed, but non-commercial cost-sharing isn't expressly banned. PoolUp only splits real fuel and toll cost, capped at actual cost, so drivers never profit. For bikes, the 2025 aggregator guidelines let states allow private bikes with approval.

**Q: How do you make money?**
Options, in order: (1) license the retention layer to pooling networks like linQ, (2) employer and campus plans with ESG impact reports, (3) partner rewards (fuel, cafés, metro) paying for placement in the rewards store. We never take a cut of the ride cost.

**Q: Do you handle payments?**
No. We generate a UPI intent link with the exact amount. Money goes phone to phone, so we need no payment licence and hold no money. The app tracks paid / confirmed / disputed.

**Q: What if the driver and rider disagree on the amount?**
The rider raises a dispute with a reason. If the driver accepts, the server recalculates: "didn't ride" makes it ₹0, "toll not taken" removes the toll share, "wrong distance" cuts it by 20%. If rejected, it goes to admin review.

## Technical

**Q: Walk us through the architecture.**
Flutter app → Serverpod server in Dart → PostgreSQL, all on Serverpod Cloud. Serverpod generates a type-safe client from our models. Gnani calls a webhook on the server for voice confirmations. All business rules are on the server.

**Q: Why Serverpod?**
One language end to end, generated type-safe client, built-in ORM and migrations, one-command deploy to a managed Postgres. See `03-why-serverpod.md`.

**Q: How does matching work?**
We compare every opposite-role plan. Hard filters: pickup and drop within 3 km, overlapping time windows, shared days, free seats, women-only. Then a 100-point score: pickup 35, drop 25, time 20, days 10, same org 5, reliability 5.

**Q: Why not use ML for matching?**
No data on day one. A weighted score is explainable, and the user sees why a match ranks high. Once we have real accept and reject data, we can tune the weights or train a model.

**Q: How does matching scale? You compare every plan.**
Today it's a linear scan of active opposite-role plans, which is fine for thousands. Next step: pre-filter in Postgres by a bounding box around the pickup (or PostGIS) and by time window, so we only score nearby candidates.

**Q: How do you stop people faking rides for points?**
Points need a PIN check-in. The PIN is random, shown only on the driver's screen, and the rider must enter it. Only the driver can complete the ride. All points are calculated on the server and logged in a points ledger.

**Q: What happens if two people complete the same ride at once?**
Completion runs in one database transaction and refuses a ride that's already completed, so points and splits can't be counted twice.

**Q: How is distance calculated? Do you use Google Maps?**
Haversine straight-line distance × 1.3 road factor. It's free, fast and accurate enough for a fuel split. A maps API for real road distance is on the roadmap.

**Q: How is authentication done?**
For the hackathon, a demo OTP (1234) and a rider id. We said so openly. Real SMS OTP and Serverpod's auth module are the first roadmap item.

**Q: How do you protect privacy?**
Phone numbers are masked for other users (only the last 4 digits). Org verification is by email domain. Women can choose women-only matching.

**Q: Did you write tests?**
Yes, about 50: unit tests for matching, streak rules and voice parsing, and integration tests for every endpoint against a real Postgres.

**Q: Where does voice fit? Is it real?**
Gnani handles speech: it asks "Coming tomorrow at 8:30?" in Telugu, Hindi or English and sends the answer to our webhook. Our server understands words like yes, haan, avunu, nahi and ledu, and confirms or cancels tomorrow's ride. The app button and voice use the same server code.

**Q: How did you use AI?**
We built with AI coding agents inside Serverpod App Studio, working from our own PRD and API contract. We designed the product, the rules and the architecture; the agents helped write and test code fast. All code was written during the hackathon, and the git history shows it.

## Impact

**Q: What's the impact?**
A 30 km daily car commute shared by three people saves each rider about ₹150 a day, about ₹3,000 a month. Each car taken off that commute saves about 3.5 kg of CO₂ a day, about 0.8 tonnes a year. These are our calculations from the Hyderabad petrol price and the ICCT emission factor.

**Q: Which SDG and how?**
SDG 11.2: safe, affordable, accessible and sustainable transport. We fill empty seats that are already on the road, which cuts cost per person, vehicles and CO₂ with no new infrastructure.

**Q: How would you measure success?**
North star: weekly pooled rides per rider. Also day-7 and day-30 retention, average crew streak, no-show rate under 5%, and settlement rate over 90%. The admin metrics endpoint already computes no-show and settlement rates.

## Hard questions

**Q: What if a driver cancels last minute?**
They lose 5 reliability points, and every rider in the crew instantly sees the next 3 best matches for that slot.

**Q: What if there aren't enough users in an area at launch?**
Start campus by campus and office by office. Verified org groups, leaderboards between colleges and referral points (+100 each) are built for that. Plugging into linQ's existing riders solves it fastest.

**Q: Why would a driver use it?**
They recover fuel costs fairly without an awkward money conversation, earn +3 points per rider, and get a reliable crew instead of strangers each day.

**Q: What would you build next?**
Real OTP and auth, a pilot with one college and one office, partner rewards, nightly auto-match, and real road distance.

## Numbers to remember
| Number | What | Source |
|---|---|---|
| 82% | Cyberabad IT commuters using own car or bike | Deccan Chronicle, Nov 2026 |
| 2% | carried by public transport | Deccan Chronicle, Nov 2026 |
| 123 hrs | lost per year in Hyderabad traffic | TomTom 2025 |
| ₹115.69 | petrol per litre, Hyderabad | The Hans India, Dec 16 2026 |
| 3.6x | Duolingo 7-day streak effect | Duolingo blog |
| 116 g/km | new-car CO₂ average, India | ICCT, Dec 2026 |
| ≈₹150/day | saved per rider, 3 sharing 30 km (our calc) | — |

Full sourced list: `/mnt/project-files/research/poolup-pitch-numbers.md` (ask Nikhil). Don't quote the $56B market forecast: it's a very aggressive paid estimate.
