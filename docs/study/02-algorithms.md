# The algorithms, with worked examples

Every rule lives in `poolup_server/lib/src/core/`. The main file is `rules.dart`. If a juror asks "where is this in the code?", open that file.

## 1. Distance (`geo.dart`)
- **Haversine** gives the straight-line distance between two GPS points on a sphere (Earth radius 6,371 km).
- Road distance is estimated as **straight line × 1.3** (roads are never straight). We have no maps API, so this keeps it free and fast. Real road distance via a maps API is a roadmap item.

## 2. Match score (`matching.dart`)

For a plan, the server takes every **active plan with the opposite role** (riders see drivers, drivers see riders) and scores it.

**Hard filters (the candidate is dropped):**
- Pickups more than **3 km** apart, or drops more than 3 km apart
- Both are daily plans and share **no days**
- Departure times differ by more than **both flex windows added together**
- The driver's car is **full** (bike = 1 seat, car up to 4)
- Either person has **women-only** on and they are not both women

**Score (out of 100):**

| Part | Formula | Max |
|---|---|---|
| Pickup closeness | (1 − pickupKm ÷ 3) × 35 | 35 |
| Drop closeness | (1 − dropKm ÷ 3) × 25 | 25 |
| Time overlap | (1 − timeDiff ÷ (flexA + flexB)) × 20 | 20 |
| Shared days | sharedDays ÷ seeker's days × 10 | 10 |
| Same org | 5 if same college or office, else 0 | 5 |
| Reliability | their reliability ÷ 100 × 5 | 5 |

Pickup gets the most weight because walking to a far pickup is what kills a pool. Drop matters a little less because offices and campuses cluster.

**Worked example.** Ravi (seeker, 8:30, ±15, Mon–Fri) and a driver (8:40, ±15, Mon–Fri, same college, reliability 80). Pickups 0.6 km apart, drops 0.9 km apart.
- Pickup = (1 − 0.6/3) × 35 = 0.8 × 35 = **28**
- Drop = (1 − 0.9/3) × 25 = 0.7 × 25 = **17.5**
- Time = (1 − 10/30) × 20 = **13.3**
- Days = 5/5 × 10 = **10**
- Org = **5**
- Reliability = 80/100 × 5 = **4**
- Total = 77.8 → **78 / 100**

Each result also shows an **estimated share** in ₹ (the split formula with one rider).

**Why not machine learning?** On day one there is no ride data to train on. A weighted score is explainable to users and jurors, and we can tune the weights later from which matches people actually accept.

## 3. Cost split (`rules.dart` → `split`)

```
fuel    = (distanceKm + detourKm) ÷ mileage × petrolPrice
total   = fuel + toll
perHead = total ÷ (riders + 1)      // +1 is the driver, who pays their own share
```
- Petrol price default: **₹115.69 / litre** (Hyderabad, Dec 2026).
- Mileage: the driver's own value, else **15 km/l for a car**, **45 km/l for a bike**.
- Only riders who **checked in** pay. Each gets a Split row: payer → driver.

**Worked example.** 30 km car ride, 15 km/l, no toll, driver + 2 riders.
- fuel = 30 ÷ 15 × 115.69 = **₹231.38**
- perHead = 231.38 ÷ 3 = **₹77.13**
- Each rider pays the driver ₹77.13. The driver gets back ₹154.26 and pays ₹77.13 themselves.

**UPI link:** `upi://pay?pa=<driver VPA>&pn=<name>&am=77.13&cu=INR&tn=PoolUp 2026-12-19`. The phone opens any UPI app with the amount filled in. **We never touch the money**, so we need no payment licence.

**Disputes (`payments.dart`).** If the driver accepts a dispute:
- *Didn't ride* → share becomes ₹0
- *Toll not taken* → the rider's toll share (toll ÷ (riders + 1)) is removed
- *Wrong distance* → share cut by 20% (a quick fix for the demo; the driver can still edit the ride)
- If the driver rejects it, the dispute goes to admin review.

## 4. Personal streak (`rules.dart` → `nextStreak`)
Runs each time a person completes a ride.
- First ride ever → streak = 1.
- Already rode today → no change.
- Last ride was the **previous working day** (Saturday and Sunday are skipped) → streak + 1.
- Missed **exactly one** working day and has a **streak freeze** → streak + 1, one freeze used.
- Otherwise → back to 1.
- Every time the streak hits a multiple of 5, the rider earns a freeze (max 2 stored).
- Days are counted in **IST**, so a ride at 11 PM is not counted as tomorrow.

**Example.** Ravi rides Mon, Tue, Wed, Thu, Fri → streak 5 (and 1 freeze). Weekend off. Rides Mon → 6. Misses Tue. Rides Wed → freeze used, streak 7. 🔥

## 5. Crew streak (`ride_engine.dart` → `complete`)
- **+1** only if **every** crew member checked in that day.
- **Any no-show resets it to 0** for the whole crew.
- A member who cancelled in advance doesn't reset it, but the crew doesn't gain that day either.

This is the core idea: you show up because your friends' streak depends on you.

## 6. PoolPoints (`rules.dart`)
| Event | Points |
|---|---|
| Completed ride | +10 |
| Checked in with the PIN | +5 (riders) |
| Driver, per rider carried | +3 |
| Referral (both people) | +100 |
| Streak milestones | 5 days +25, 10 days +50, 22 days +100, 50 days +250 |
| Weekly quests | Pool 4 days, bring a new rider, settle every split |

Every change writes a row to the **points ledger** (`PointsEntry`), so the history is auditable. Spending points in the rewards store lowers the balance but not **lifetime points**, which set the tier:

**Tiers:** Bronze 0 · Silver 500 · Gold 1,500 · Green Hero 4,000

**Badges given automatically on ride completion:** First Pool, 7-Day Streak, 30-Day Streak, 100 kg CO₂ Saved, Early Bird (5 rides leaving before 8 AM). Crew Captain is given when a driver's crew is created. Zero No-Show Week and Campus Champion exist in the demo data; their live rules are roadmap.

## 7. Reliability score (`rules.dart`)
- Starts at **80**, always between 0 and 100.
- Completed ride **+2** · No-show **−10** · Cancel under 2 hours before **−5** · Cancel earlier **−1**
- It feeds the match score (up to 5 points), so reliable riders rank higher.

## 8. Impact (per person, per ride)
- **Solo cost** = distance ÷ 15 km/l × petrol price (what driving alone in a car would cost)
- **₹ saved** = solo cost − your share (never below 0)
- **CO₂ saved** = distance × **0.116 kg/km** (ICCT average for new Indian cars)
- **km pooled** = distance

**Example.** 30 km, share ₹77.13: solo cost ₹231.38, so ₹154.25 saved. CO₂ saved = 30 × 0.116 = 3.48 kg.

## 9. Admin metrics (`metrics.dart`)
Rides, active riders, **no-show rate** (no-shows ÷ all ride members) and **settlement rate** (settled splits ÷ all splits). Targets from the PRD: no-show under 5%, settlement over 90%.

## Tests
About 50 tests in `poolup_server/test/`: unit tests for matching, ride rules and voice parsing, and integration tests for every endpoint against a real Postgres.
