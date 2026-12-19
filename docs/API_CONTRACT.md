# PoolUp API contract

**This file is the single source of truth.** Backend (Vedant) builds exactly this, and frontend (Abhinav) codes against exactly this. If something has to change, change this file first in a small PR and tell the other person.

- Serverpod generates the Dart client from these, so the frontend calls them like `client.plan.findMatches(planId)`.
- Every endpoint takes a `riderId` (demo auth) unless noted. We use no Serverpod auth module, to save time; we say so openly in the Q&A.
- Times are `DateTime` in UTC, shown in IST on screen. Money is `double` in ₹, rounded to 2 decimals.

## 1. Models (`poolup_server/lib/src/models/*.spy.yaml`)

```yaml
# enums
enum: VehicleType
values: [none, bike, car]
---
enum: PlanRole
values: [offering, seeking]
---
enum: PlanType
values: [daily, oneTime]
---
enum: RideStatus
values: [scheduled, inProgress, completed, cancelled]
---
enum: MemberStatus
values: [pending, confirmed, checkedIn, noShow, cancelled]
---
enum: SplitStatus
values: [unpaid, paidClaimed, settled, disputed]
---
enum: DisputeStatus
values: [open, accepted, rejected, escalated]
```

```yaml
class: Org
table: org
fields:
  name: String            # "CMR Technical Campus"
  type: String            # "college" | "office"
  emailDomain: String     # "cmrtc.ac.in"
  area: String            # "Kandlakoya"
```

```yaml
class: Rider
table: rider
fields:
  name: String
  phone: String
  gender: String?
  orgId: int?
  orgVerified: bool
  vehicle: VehicleType
  mileageKmpl: double?     # bike ~45, car ~15
  upiVpa: String?          # driver's UPI id, e.g. ravi@okaxis
  homeLabel: String?
  homeLat: double?
  homeLng: double?
  workLabel: String?
  workLat: double?
  workLng: double?
  womenOnly: bool
  verifiedOnly: bool      # only match people with a verified org email
  points: int              # PoolPoints balance
  lifetimePoints: int      # drives tier
  reliability: int         # 0..100, start 80
  currentStreak: int
  bestStreak: int
  lastRideDate: DateTime?
  streakFreezes: int
  moneySaved: double
  co2SavedKg: double
  kmPooled: double
  ridesCompleted: int
  referralCode: String     # e.g. "RAVI42"
  referredById: int?
  isAmbassador: bool
  createdAt: DateTime
indexes:
  rider_phone_idx:
    fields: phone
    unique: true
```

```yaml
class: CommutePlan
table: commute_plan
fields:
  riderId: int
  role: PlanRole
  type: PlanType
  vehicle: VehicleType
  seats: int               # offering only (bike 1, car 1-4)
  pickupLabel: String
  pickupLat: double
  pickupLng: double
  dropLabel: String
  dropLat: double
  dropLng: double
  departMinutes: int       # minutes after midnight IST, 510 = 8:30 AM
  flexMinutes: int         # 15 | 30 | 45
  days: List<int>          # 1=Mon .. 7=Sun
  oneTimeDate: DateTime?
  distanceKm: double       # computed on save
  active: bool
```

```yaml
class: MatchResult        # not a table
fields:
  plan: CommutePlan
  rider: Rider            # phone masked by server
  crewId: int?
  score: int              # 0..100
  pickupKm: double
  dropKm: double
  timeDiffMin: int
  sharedDays: List<int>
  sameOrg: bool
  estShare: double        # ₹ per ride
```

```yaml
class: Crew
table: crew
fields:
  name: String             # "Kondapur → HITEC 8:30"
  driverId: int
  planId: int
  memberIds: List<int>     # riders (not driver)
  streak: int
  bestStreak: int
  lastCompletedDate: DateTime?
  active: bool
```

```yaml
class: JoinRequest
table: join_request
fields:
  crewId: int
  riderId: int
  planId: int
  status: String           # pending | accepted | rejected
  createdAt: DateTime
```

```yaml
class: Ride
table: ride
fields:
  crewId: int
  date: DateTime
  status: RideStatus
  pin: String              # 4 digits, driver sees it
  distanceKm: double
  tollCost: double
  detourKm: double
  petrolPrice: double      # default 115.69
  totalCost: double
  perHead: double
  completedAt: DateTime?
```

```yaml
class: RideMember
table: ride_member
fields:
  rideId: int
  riderId: int
  status: MemberStatus
  checkedInAt: DateTime?
  confirmedVia: String?    # app | voice
```

```yaml
class: Split
table: split
fields:
  rideId: int
  payerId: int
  payeeId: int             # driver
  amount: double
  status: SplitStatus
  upiLink: String
  paidAt: DateTime?
```

```yaml
class: Dispute
table: dispute
fields:
  splitId: int
  raisedById: int
  reason: String           # wrongDistance | tollNotTaken | didNotRide | other
  note: String?
  status: DisputeStatus
  resolution: String?
  createdAt: DateTime
```

```yaml
class: PointsEntry
table: points_entry
fields:
  riderId: int
  delta: int
  reason: String           # ride | checkin | referral | quest | streakBonus | redeem | driverBonus
  createdAt: DateTime
```

```yaml
class: Badge
table: badge
fields:
  code: String             # FIRST_POOL, STREAK_7, STREAK_30, ZERO_NOSHOW_WEEK, CREW_CAPTAIN, CAMPUS_CHAMP, CO2_100, EARLY_BIRD
  title: String
  description: String
  icon: String             # emoji
---
class: RiderBadge
table: rider_badge
fields:
  riderId: int
  badgeCode: String
  earnedAt: DateTime
```

```yaml
class: Quest
table: quest
fields:
  code: String             # POOL_4_DAYS, BRING_RIDER, SETTLE_ALL
  title: String
  target: int
  rewardPoints: int
---
class: QuestProgress       # not a table, computed
fields:
  quest: Quest
  progress: int
  completed: bool
```

```yaml
class: Reward
table: reward
fields:
  title: String            # "₹100 fuel voucher"
  partner: String
  cost: int
  icon: String
  stock: int
---
class: Redemption
table: redemption
fields:
  riderId: int
  rewardId: int
  code: String             # generated voucher code
  createdAt: DateTime
```

```yaml
class: Nudge               # not a table
fields:
  type: String             # streak | confirm | savings | match | quest
  title: String
  body: String
  action: String?          # route to open, e.g. "/ride/12"
---
class: Dashboard           # not a table, home screen in one call
fields:
  rider: Rider
  tier: String
  nextTierAt: int
  crew: Crew?
  todayRide: Ride?
  myMemberStatus: MemberStatus?
  nudges: List<Nudge>
  weekQuests: List<QuestProgress>
---
class: RideSummary         # returned after completion
fields:
  ride: Ride
  myShare: double
  pointsEarned: int
  newStreak: int
  crewStreak: int
  moneySaved: double
  co2SavedKg: double
  newBadges: List<Badge>
  split: Split?
---
class: LeaderboardEntry
fields:
  rank: int
  id: int
  name: String
  subtitle: String
  value: int
  isMe: bool
---
class: ImpactStats
fields:
  rides: int
  moneySaved: double
  co2SavedKg: double
  kmPooled: double
```

```yaml
exception: PoolUpException   # every endpoint error; show e.message to the user
fields:
  code: String               # invalid_input | not_allowed | not_found
  message: String
---
class: CityImpact            # not a table
fields:
  riders: int
  activeCrews: int
  orgs: int
  rides: int
  seatsShared: int
  moneySaved: double
  co2SavedKg: double
  kmPooled: double
  carTripsAvoided: int       # checked-in rider trips = solo car trips not made
  carsOffRoadDaily: double   # carTripsAvoided / ride days
  treesEquivalent: double    # co2SavedKg / 21 kg per tree per year
  avgCrewStreak: double
  noShowRate: double
---
class: VoicePrompt           # not a table
fields:
  language: String           # en | hi | te
  text: String               # speak it with the device's TTS
  crewName: String?
  departTime: String?        # "8:30 AM"
  rideDate: DateTime?
  hasRide: bool
```

**Errors:** catch `PoolUpException` in the app and show `e.message` (it is written for users, e.g. "Wrong PIN").

## 2. Endpoints (`poolup_server/lib/src/endpoints/*.dart`)

### `AuthEndpoint` → `client.auth`
| Method | Returns | Notes |
|---|---|---|
| `requestOtp(String phone)` | `bool` | always true (demo) |
| `verifyOtp(String phone, String otp)` | `Rider?` | otp `1234`. Returns the existing rider, or null if they are new |
| `register(String phone, String name, int? orgId, VehicleType vehicle, double? mileageKmpl, String? upiVpa, String? referralCode)` | `Rider` | creates the rider, applies the referral (+100 each) |
| `listOrgs()` | `List<Org>` | |
| `verifyOrgEmail(int riderId, String email)` | `Rider` | sets orgVerified if the email domain matches |
| `updateProfile(Rider rider)` | `Rider` | |

### `PlanEndpoint` → `client.plan`
| Method | Returns |
|---|---|
| `savePlan(CommutePlan plan)` | `CommutePlan` (server computes distanceKm) |
| `myPlans(int riderId)` | `List<CommutePlan>` |
| `deletePlan(int planId)` | `bool` |
| `findMatches(int planId)` | `List<MatchResult>` sorted by score desc, max 20 |

### `CrewEndpoint` → `client.crew`
| Method | Returns |
|---|---|
| `createCrew(int driverId, int planId, String? name)` | `Crew` |
| `requestJoin(int crewId, int riderId, int planId)` | `JoinRequest` |
| `pendingRequests(int driverId)` | `List<JoinRequest>` |
| `respond(int requestId, bool accept)` | `JoinRequest` |
| `myCrew(int riderId)` | `Crew?` |
| `crewMembers(int crewId)` | `List<Rider>` (masked) |
| `leaveCrew(int crewId, int riderId)` | `bool` |

### `RideEndpoint` → `client.ride`
| Method | Returns | Notes |
|---|---|---|
| `dashboard(int riderId)` | `Dashboard` | home screen in one call |
| `todayRide(int crewId)` | `Ride` | creates the ride if missing, with a new PIN |
| `confirmTomorrow(int riderId, bool coming, String via)` | `RideMember` | via = app / voice |
| `startRide(int rideId, int driverId)` | `Ride` | status inProgress |
| `checkIn(int rideId, int riderId, String pin)` | `RideMember` | wrong PIN throws an error |
| `completeRide(int rideId, int driverId, double tollCost, double detourKm)` | `List<RideSummary>` | one per participant. Triggers the split, points, streaks, badges and reliability |
| `cancel(int rideId, int riderId)` | `List<MatchResult>` | applies the reliability penalty, returns backup matches |
| `markNoShow(int rideId, int riderId, int driverId)` | `RideMember` | |
| `history(int riderId)` | `List<Ride>` | |
| `members(int rideId)` | `List<RideMember>` | |

### `PaymentEndpoint` → `client.payment`
| Method | Returns |
|---|---|
| `mySplits(int riderId)` | `List<Split>` (as payer and as payee) |
| `markPaid(int splitId, int riderId)` | `Split` (paidClaimed) |
| `confirmReceived(int splitId, int driverId)` | `Split` (settled) |
| `raiseDispute(int splitId, int riderId, String reason, String? note)` | `Dispute` |
| `respondDispute(int disputeId, bool accept, String? resolution)` | `Dispute` (accept recalculates the split) |
| `myDisputes(int riderId)` | `List<Dispute>` |

### `GameEndpoint` → `client.game`
| Method | Returns |
|---|---|
| `points(int riderId)` | `List<PointsEntry>` |
| `badges(int riderId)` | `List<RiderBadge>` |
| `allBadges()` | `List<Badge>` |
| `quests(int riderId)` | `List<QuestProgress>` |
| `leaderboard(String scope, int riderId)` | `List<LeaderboardEntry>`. scope: `orgs`, `myOrg`, `crews`, `city` |
| `rewards()` | `List<Reward>` |
| `redeem(int riderId, int rewardId)` | `Redemption` |
| `impact(int riderId)` | `ImpactStats` |
| `orgImpact(int orgId)` | `ImpactStats` |
| `referralStats(int riderId)` | `int` (count of riders referred) |
| `cityImpact()` | `CityImpact` (public, for the impact screen, website and deck) |

### `VoiceEndpoint` → Gnani webhook
| Method | Returns | Notes |
|---|---|---|
| `remindersForTomorrow()` | `List<Rider>` | who gets a reminder tonight (phones masked; the Gnani agent uses `GET /voice/reminders` instead) |
| `reminderScript(int riderId, String language)` | `VoicePrompt` | in-app voice reminder text in en / hi / te for the next crew ride day. Speak it with browser/phone TTS, so no Gnani credits are used |
| `confirm(String phone, String answer)` | `bool` | answer yes / no. Maps to `confirmTomorrow(via: voice)` |

### `AdminEndpoint` → `client.admin`
| Method | Returns |
|---|---|
| `seed()` | `bool`: loads 5 orgs, 20 riders, 5 crews, 14 days of history, badges, quests, rewards |
| `metrics()` | `Map<String, double>`: rides, active riders, no-show rate, settlement rate |

## 3. Business rules (server only)

**Distance:** haversine(pickup, drop) × 1.3 road factor.

**Match score:**
```
pickupScore = max(0, 1 - pickupKm/3)     * 35
dropScore   = max(0, 1 - dropKm/3)       * 25
timeScore   = max(0, 1 - diff/(flexA+flexB)) * 20
dayScore    = shared/len(seekerDays)     * 10
orgBonus    = sameOrg ? 5 : 0
relBonus    = reliability/100 * 5
```
Drop a candidate if pickupKm > 3, dropKm > 3, there are no shared days, or the vehicle is full. Women-only riders only match women. Verified-only riders only match (and are only shown to) riders with a verified org email.

**Split:**
```
fuel  = (distanceKm + detourKm) / mileage * petrolPrice
total = fuel + tollCost
perHead = round(total / (riders + 1), 2)   # driver pays own share
```
Every rider who checked in gets a Split row (payee = driver). UPI link: `upi://pay?pa={vpa}&pn={name}&am={perHead}&cu=INR&tn=PoolUp%20{date}`

**Points:** ride +10, on-time check-in +5, driver +3 per rider, referral +100 to both people, streak milestones (5 → +25, 10 → +50, 22 → +100, 50 → +250), quest reward on completion.

**Streak:** if lastRideDate = previous working day (skip Sat/Sun), add 1. If it is the same day, keep it. Otherwise use a freeze if one is available, or reset to 1. Every 5-day streak earns 1 freeze (max 2).

**Crew streak:** +1 only if **every** member checked in. Any no-show resets it to 0.

**Reliability:** completed +2 (cap 100), no-show −10, cancel under 2 hours before −5, cancel earlier −1.

**Impact per rider per ride:** soloCost = distance / mileage(15) × petrolPrice. moneySaved += soloCost − perHead. co2 += distance × 0.116. km += distance.

**Tiers:** Bronze 0, Silver 500, Gold 1,500, Green Hero 4,000 (lifetimePoints).

## 4. Plain HTTP routes (web server, for Gnani)
- `POST https://poolup.serverpod.space/voice/confirm` with JSON `{"phone":"9000000001","answer":"avunu"}` (also accepts `caller`/`to`/`mobile` and `user_response`/`transcript`/`response`/`intent`). Returns `{"ok":true,"understood":true}`.
- `GET https://poolup.serverpod.space/voice/reminders` returns `[{name, phone, crew, departTime}]` for tomorrow.
- If the `gnaniWebhookSecret` password is set on Serverpod Cloud, both need the header `x-poolup-secret`.
