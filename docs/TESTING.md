# ctrlGo — Field tests

Results of tests that need a real phone on a real road. Automated tests live in `test/` and `integration_test/` and run in CI.

## MVP gate — drive test (PLAN Phase 2)

**Pass when:** the drive completes with **no crash**, **at most one wrong instruction**, and an **ETA error under 3 minutes**.

### Before you go

- [ ] Keys created and restricted per README › Setup, with Maps SDK, Places API (New), Routes API and Roads API enabled.
- [ ] `env.json` filled in, including `MAPS_ANDROID_CERT_SHA1` for Android.
- [ ] App installed on the phone: `flutter run --release --dart-define-from-file=env.json`.
- [ ] Phone mounted, volume up, voice guidance on; a passenger runs the app and takes notes (the driver doesn't touch the phone).
- [ ] Location permission: While using.

### On the drive (Bangsar South → KLCC)

1. Explore → search "Suria KLCC" → pick it → note the ETA on the recommended route → **Start**.
2. At every manoeuvre, the passenger notes: what the banner and voice said, and whether it matched the road.
3. Somewhere safe, take one wrong turn on purpose: note how long until "Rerouting…", and whether the new route made sense.
4. Note the actual arrival time and whether Arrived appeared on reaching Suria KLCC.

### Results

| | |
|---|---|
| Date and time | |
| Phone and OS | |
| App commit | |
| Weather and traffic | |
| ETA shown at Start | |
| Actual arrival | |
| **ETA error** (must be < 3 min) | |
| **Wrong instructions** (must be ≤ 1) | |
| **Crashes** (must be 0) | |
| Reroute: seconds to "Rerouting…", sensible new route? | |
| Speed limit sign shown? Correct? | |
| Arrived screen appeared? | |
| **Gate** | pass / fail |

### Instruction log

| # | Where | Banner said | Voice said | Correct? | Notes |
|---|---|---|---|---|---|
| 1 | | | | | |

### Notes and follow-ups

-
