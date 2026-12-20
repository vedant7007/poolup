# poolup_flutter

The PoolUp app: Flutter for web (PWA) and Android.

- **State and routing:** Riverpod, go_router (hash URLs on web)
- **Maps:** flutter_map with Esri satellite and OpenStreetMap tiles
- **Voice:** speech_to_text and flutter_tts in English, Hindi and Telugu
- **Safety:** geolocator speed monitor, SOS, live trip share
- **Languages:** `lib/l10n/` (en, te, hi)

## Run
```bash
flutter run -d chrome --dart-define=SERVER_URL=https://poolup.api.serverpod.space/
```
Demo logins: Ravi `9000000001`, Sai Teja `9000000002`, OTP `1234`.

## Test
```bash
flutter test
```
