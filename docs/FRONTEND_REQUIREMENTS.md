# PoolUp frontend requirements (for Abhinav)

You own the whole Flutter app in `poolup_flutter/`. Build to [API_CONTRACT.md](API_CONTRACT.md) and the screens below. Never calculate points, streaks or splits in the app: **the server decides, the app shows.**

## 0. Rules that save hours
1. **Don't wait for the backend.** Create `lib/data/repo.dart`, an abstract class with one method per endpoint you need, and two implementations:
   - `MockRepo`: hard-coded Hyderabad data, so you can build every screen right now
   - `ApiRepo`: calls `client.xxx.yyy()` from the generated `poolup_client`

   Switch between them with one flag: `const useMock = true;`. Flip it as each endpoint goes live.
2. State: **Riverpod** (or Provider if your AI prefers it). Navigation: **go_router**.
3. Store the logged-in `riderId` with `shared_preferences`.
4. **Web first.** Test at 390×844 (phone) in Chrome, and centre the app at max 480 px width on desktop.
5. Every screen has 4 states: loading (shimmer), empty, error (with retry) and data.
6. Commit after every screen works (see [TEAM_WORKFLOW.md](TEAM_WORKFLOW.md)).

## 1. Look and feel
- Material 3, `ColorScheme.fromSeed(seedColor: Color(0xFF16A34A))` (green = savings + eco). Streak accent: orange `#F97316`.
- Font: Google Fonts **Poppins** for headings and **Inter** for body text.
- Rounded cards (radius 20), soft shadows, a lot of white space, emoji icons for badges.
- Motion is what sells gamification. Use the `confetti` package on the ride-complete screen, an animated number counter for points and ₹, and a pulsing flame on the streak.
- Bottom navigation with 5 tabs: **Home · Rides · Leaderboard · Rewards · Profile**

## 2. Screens

| # | Screen | Route | Priority |
|---|---|---|---|
| 1 | Splash + intro (3 slides) | `/intro` | P0 |
| 2 | Login: phone + OTP | `/login` | P0 |
| 3 | Sign-up details | `/signup` | P0 |
| 4 | Home dashboard | `/home` | P0 |
| 5 | Plan commute | `/plan/new` | P0 |
| 6 | Matches list | `/plan/:id/matches` | P0 |
| 7 | Crew details | `/crew/:id` | P0 |
| 8 | Today's ride (driver and rider views) | `/ride/:id` | P0 |
| 9 | Ride complete (celebration) | `/ride/:id/done` | P0 |
| 10 | Split + UPI pay | `/split/:id` | P0 |
| 11 | Payments + disputes | `/payments` | P1 |
| 12 | Leaderboard | `/leaderboard` | P1 |
| 13 | Rewards store | `/rewards` | P1 |
| 14 | Profile + badges + impact | `/profile` | P1 |
| 15 | Join requests (driver) | `/requests` | P1 |
| 16 | Backup matches (after a cancel) | `/ride/:id/backup` | P1 |
| 17 | Org page | `/org/:id` | P2 |
| 18 | Admin metrics | `/admin` | P2 |

### 1. Intro
Three slides: "Pool daily. Save ₹3,000/month." · "Keep the streak with your crew 🔥" · "Earn rewards for every ride". Buttons: **Get started** and **I have an account**.

### 2. Login
- Phone field (+91, 10 digits, validated). **Send OTP** calls `auth.requestOtp`.
- OTP field with 4 boxes and the hint "Demo OTP: 1234". It calls `auth.verifyOtp`, which goes to `/home` if the rider exists and `/signup` otherwise.

### 3. Sign-up
- Name, gender (optional), **org** dropdown (`auth.listOrgs`), vehicle chips (None / Bike / Car)
- If the rider has a vehicle: mileage (default bike 45, car 15) and UPI ID
- Referral code (optional), then **Create account**, which calls `auth.register`.
- Optional step "Verify with your college or office email", which calls `auth.verifyOrgEmail` and shows a ✅ Verified chip.

### 4. Home dashboard (the most important screen) → `ride.dashboard(riderId)`
From top to bottom:
1. Greeting, plus tier chip (Bronze / Silver / Gold / Green Hero) and points 🪙
2. **Streak card:** big 🔥 number, "personal streak", "crew streak" and a 7-day dot row (Mon to Sun, filled = rode). Freeze count ❄️.
3. **Today's ride card:** crew name, time, pickup, and a status chip. The button depends on the state:
   - rider and not confirmed: **I'm in for tomorrow**
   - ride day: **Open ride**
   - no crew yet: **Find your crew** → `/plan/new`
4. **Nudges carousel** (from `dashboard.nudges`), for example "1 ride to a 7-day streak!"
5. **Impact row:** ₹ saved · kg CO₂ · km pooled (animated counters)
6. **Weekly quests:** 3 progress bars with point rewards

### 5. Plan commute
- Toggle **I'm driving (offering)** / **I need a ride (seeking)**
- Pickup and drop pickers. Start with a searchable list of **preset Hyderabad places** (lat/lng below); a map is P2.
- Time picker, flex chips ±15 / ±30 / ±45, day chips (Mon–Sun, with Mon–Fri preselected), "Daily" vs "One time"
- Seats stepper if offering (bike locked to 1)
- **Find matches**: `plan.savePlan`, then go to `/plan/:id/matches`

Preset places (use them in the mock too):
| Place | Lat | Lng |
|---|---|---|
| CMR Technical Campus, Kandlakoya | 17.5946 | 78.4875 |
| HITEC City | 17.4435 | 78.3772 |
| Gachibowli | 17.4401 | 78.3489 |
| Kondapur | 17.4647 | 78.3639 |
| Madhapur | 17.4483 | 78.3915 |
| Ameerpet | 17.4375 | 78.4483 |
| Secunderabad | 17.4399 | 78.4983 |
| Kukatpally | 17.4849 | 78.4138 |
| Miyapur | 17.4969 | 78.3578 |
| Kompally | 17.5406 | 78.4867 |
| Medchal | 17.6297 | 78.4814 |
| Financial District | 17.4156 | 78.3426 |

### 6. Matches → `plan.findMatches`
- Cards sorted by score. Each shows a big **score ring (0–100)**, name, ✅ verified chip, org, ⭐ reliability, vehicle icon, "Pickup 0.8 km away · Drop 1.2 km · ±10 min · Mon–Fri", and **≈ ₹48/ride**.
- Expand to see the score breakdown bars (pickup / drop / time / days / org / reliability). Judges love this; it shows the algorithm.
- Button: **Request to join** (`crew.requestJoin`) for a seeker, or **Invite** for a driver.
- Empty state: "No matches yet. Widen your time window?" with a button that sets flex to 45.

### 7. Crew
Crew name, route line (pickup → drop), time and days, member avatars with reliability, **crew streak** 🔥, best streak, and a "Leave crew" option. The driver also sees pending requests with Accept / Reject buttons.

### 8. Today's ride
- **Driver view:** big **4-digit PIN**, member list with live status (pending / checked in ✅ / no-show ❌), a **Start ride** button, and then **Complete ride**, which opens a bottom sheet for the toll (₹) and detour (km) before calling `ride.completeRide`.
- **Rider view:** a 4-box PIN entry and **Check in** (`ride.checkIn`). Show a shake animation on a wrong PIN, plus a **Can't make it** button that calls `ride.cancel` and goes to the backup screen.
- Poll `ride.members` every 5 seconds so the driver sees check-ins appear. That makes a good live demo moment.

### 9. Ride complete (the "wow" screen) → `RideSummary`
Confetti, then "+15 PoolPoints" counting up, then the streak flame going **6 → 7** with a bounce, then **any new badge unlock** as a modal with a big emoji. Then "You saved ₹102 today · 3.5 kg CO₂", and finally **Pay your share ₹48**, which goes to the split screen.

### 10. Split + UPI
- Breakdown table: distance, mileage, petrol ₹115.69/l, fuel cost, toll, detour, total, ÷ people, **your share**. Put the note "Cost-sharing only. PoolUp never adds a profit fare." underneath.
- **Pay with UPI** opens `split.upiLink` with `url_launcher` (this works on phones; on web, show a **QR code** of the same link using `qr_flutter`).
- **I've paid** calls `payment.markPaid`. The driver sees **Confirm received**.
- **Raise dispute** opens a sheet with a reason, a note and Submit.

### 11. Payments
Tabs: **To pay / To receive / Disputes**, as a list of splits with status chips. Open disputes have Accept / Reject for the other party.

### 12. Leaderboard → `game.leaderboard(scope)`
Segmented tabs: **Colleges & Offices · My org · Crews · City**. A podium for the top 3, then a list. Highlight "You" (isMe) and keep the rider's own row sticky at the bottom if it is off screen. Weekly / All-time toggle.

### 13. Rewards
Points balance at the top, then a grid of rewards (icon, title, partner, cost). **Redeem** shows a confirm dialog, then a voucher code card (`game.redeem`). Grey out rewards the rider can't afford and show "Need 120 more".

### 14. Profile
Avatar, name, org with ✅, tier and a progress bar to the next tier, reliability meter, **badge grid** (locked ones greyed), impact stats, **referral code card** with Copy / Share ("Join me on PoolUp, code RAVI42, +100 points each"), points history list, settings (UPI ID, vehicle, women-only toggle) and Log out.

### 16. Backup matches
After **Can't make it**, show "Your reliability −5" in red with an explanation, then the 3 backup matches for the crew, each with **Notify crew**.

## 3. Mock data (MockRepo)
- Me: **Ravi Kumar**, CMR Technical Campus, bike rider, 6-day streak, 420 points (Bronze → Silver at 500), reliability 86, ₹1,240 saved
- Crew: "Kompally → CMRTC 8:30", driver **Sai Teja** (bike), crew streak 6
- 6 matches with scores 92, 85, 78, 71, 64, 52
- Leaderboard orgs: CMRTC, Infosys Gachibowli, TCS Synergy Park, Deloitte HITEC, Vasavi College
- Rewards: ₹100 fuel voucher (300), Chai on us (80), Metro card ₹50 (150), Priority matching for a week (200), PoolUp T-shirt (600)

## 4. Done checklist per screen
- [ ] Matches the contract field names exactly
- [ ] Loading, empty and error states
- [ ] Works at 390 px wide and centred on desktop
- [ ] No overflow (yellow-black stripes)
- [ ] Committed with a clear message
