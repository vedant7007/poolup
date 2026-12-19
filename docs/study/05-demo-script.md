# 2-minute demo script

**Before you start (5 minutes before):**
1. Reset the demo data: `curl -X POST https://poolup.api.serverpod.space/admin/seed -H "Content-Type: application/json" -d "{}"`
2. Open `https://poolup.serverpod.space` in two tabs: **Ravi** (`9000000001`) and **Sai Teja**, the driver (`9000000002`). OTP `1234` for both.
3. Have the deck open on the architecture slide in another window.
4. Phone hotspot ready in case the venue Wi-Fi fails.

| Time | Screen | Say |
|---|---|---|
| 0:00 | Ravi's home | "This is Ravi, a student at CMR Technical Campus. He rides from Kompally every morning at 8:30. His crew streak and his savings are right on his home screen." |
| 0:15 | Matches | "When he planned his route, PoolUp found drivers on the same route and scored each match out of 100: pickup distance, drop distance, time, days, same college and reliability. He joined Sai Teja's crew." |
| 0:35 | Sai's tab: today's ride | "It's morning. Sai, the driver, sees a 4-digit PIN." |
| 0:45 | Ravi's tab: check in | "Ravi types the PIN. That proves the ride really happened, so nobody can farm points." |
| 0:55 | Sai's tab: Complete ride | "Sai completes the ride." |
| 1:00 | Ravi's tab: summary | "Ravi instantly sees his share with the full formula: fuel divided by mileage times today's petrol price, split three ways. One tap opens UPI with the amount filled in. His points go up, his streak goes up, and he unlocks a badge." |
| 1:20 | Leaderboard | "His college competes with other colleges and offices. That's how pooling spreads through a campus." |
| 1:30 | Voice | "At night, a Gnani voice prompt asks: 'Coming tomorrow at 8:30?' He answers 'avunu' in Telugu, and his status updates on the server." |
| 1:45 | Architecture slide | "Everything is Flutter on Serverpod, with all rules on the server, live on Serverpod Cloud. PoolUp turns a one-time pool into a daily habit." |
| 2:00 | Stop | Go to Q&A. |

**If something breaks:**
- *Page won't load:* switch to the hotspot. Still down: present from the demo slide in the deck and show the code on GitHub.
- *Data looks wrong:* run the seed command again (takes a few seconds).
- *Voice fails:* show the webhook with curl: `curl -X POST https://poolup.serverpod.space/voice/confirm -H "Content-Type: application/json" -d '{"phone":"9000000001","answer":"avunu"}'`
- Never apologise at length. Say "Let me show you the backup" and move on.

**Who does what:** one person talks, one person drives the screens. Decide this before Checkpoint 1.
