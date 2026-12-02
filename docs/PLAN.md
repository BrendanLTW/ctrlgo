# ctrlGo — Build Plan

Companion to [`docs/PRD.md`](PRD.md) and [`docs/DESIGN.md`](DESIGN.md). Code conventions live in `CLAUDE.md`.

## How to use this plan

- Work top to bottom. `/next` picks the first unchecked task, implements it, runs the checks, and ticks it off.
- Each task is one small PR or commit: code, tests, and a passing `flutter analyze` and `flutter test`.
- "Done when" is the acceptance test. If it can't be met, stop and write the blocker under the task rather than skipping ahead.
- FR and US IDs refer to the PRD; screen names refer to artboards on the [design canvas](https://claude.ai/artifact/RE5X66qRKwFtDys5JetR2q).
- Gates are hard stops: don't start the next phase until the gate passes.

**Checks run for every task**

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test
tool/check_secrets.sh
npm --prefix functions run emulators:test   # from Phase 3: rules and functions tests in the emulator
```

## Project structure

```
lib/
  app/                 # app widget, router, theme, env
  core/                # shared widgets, tokens, extensions, clock, result types
  features/
    map/               # map view, puck, markers, camera
    search/            # autocomplete, recents
    routes/            # route options, preferences, tolls, transit
    navigation/        # guidance engine, banner, voice, reroute
    saved/             # saved places, collections
    auth/              # sign-in, profile, username
    friends/           # requests, friendships, blocking
    sharing/           # shares, live positions, privacy
    reports/           # road reports
    groups/            # Go Together
    places/            # nearby, place detail
    safety/            # emergency, driving lock
    offline/           # offline areas, connectivity
    settings/
  l10n/
  each feature/: data/ (repositories, DTOs, sources) · domain/ (entities, pure logic) · presentation/ (screens, widgets, providers)
functions/             # Cloud Functions (TypeScript) + rules tests
firestore.rules
test/ · integration_test/ · test_fixtures/ (recorded API responses)
```

---

## Phase 0 — Setup (week 1)

- [x] **0.1 Create the Flutter project** with Android, iOS and web; package `app.ctrlgo`; strict `analysis_options.yaml` copied from ctrlSpend.
  Done when: `flutter analyze` is clean and the app runs on Android and web.
  Note: running on a device was skipped by choice (no Chrome or Android device on the dev machine); `flutter build apk --debug` and `flutter build web` succeed instead.
- [x] **0.2 Add core dependencies**: riverpod (+ generator), go_router, freezed, json_serializable, drift, shared_preferences, intl, google_maps_flutter, geolocator, flutter_tts, firebase_core, mocktail.
  Done when: `build_runner` succeeds and the lockfile is committed.
- [x] **0.3 Theme tokens** in `core/theme/`: `CtColors` (family core), `GoColors` extension (go, goSoft, altRoute, map colours), `CtTones` (8 tones × tile, fg, chart), `CtRadius`, `CtSpacing`, Poppins with tabular figures. Light and dark `ThemeData`. Values from DESIGN.md §2.
  Done when: a golden test renders a token swatch page in both themes.
- [x] **0.4 App shell**: go_router `StatefulShellRoute` with Explore, Friends, Saved and Profile; `CtNavBar` floating pill plus contextual `CtFab`.
  Done when: a widget test switches tabs, each tab keeps its scroll position, and the FAB changes per tab.
- [x] **0.5 Map styles**: `assets/map/light.json` and `dark.json` matching DESIGN.md §2.3; map switches style with the theme.
  Done when: toggling the theme on the demo screen changes the map style.
- [x] **0.6 Environment and keys**: `--dart-define` for API keys; keys restricted by package, SHA-1 and web referrer; budget alerts on the Maps project.
  Done when: no key is in git (CI grep check), and the README documents the setup.
  Note: `tool/check_secrets.sh` is the grep check; 0.8 adds it to CI. Creating the keys, restrictions and budget in Google Cloud is a manual step (README › Setup).
- [x] **0.7 Abstractions for testability**: `Clock`, `PositionSource` (real, simulated, recorded), `Connectivity`. Tests use `SimulatedPositionSource` replaying a GPX file of the Bangsar South → KLCC drive (`test_fixtures/`).
  Done when: a unit test drives a fake position stream through 10 points.
- [x] **0.8 CI**: GitHub Actions running format, analyze and test on push.
  Done when: the badge is green.
  Note: web build and web demo dropped (2026-11-26); goldens run locally only.

## Phase 1 — Map, search, saved, routes (weeks 2–3)

- [x] **1.1 Location permission flow** (FR-10): explainer → system prompt → states for Always, While using and Denied; the `LocDenied` screen.
  Done when: widget tests cover all three states and "Open Settings" deep-links on Android.
- [x] **1.2 Explore map** (FR-01): full-screen map, `LocationPuck` with heading cone, recentre button, layers button, floating search, quick-destination chips.
  Done when: the puck follows the simulated position and recentre animates back to it.
- [x] **1.3 Places autocomplete** (FR-02): repository using session tokens and location bias; 250 ms debounce; highlighted matches.
  Done when: unit tests cover debounce and session-token reuse; the `Search` screen widget test shows highlighted results from fixtures.
- [x] **1.4 Recents and search empty state**: Drift table capped at 50; Clear; the `SearchEmpty` screen with suggestions and "Drop a pin".
  Done when: a repository test proves the cap and the order.
- [x] **1.5 Saved places** (FR-05): Drift tables; Home and Work cards with live travel time; favourites list; Edit mode with delete and Undo; `PlaceEdit` with name, kind, colour and map preview.
  Done when: tests cover the single-Home rule, delete with Undo restoring the same id, and travel time refreshing on resume.
- [x] **1.6 Routes repository** (FR-03): Routes API for car and walk, up to 3 alternatives, polyline decode, traffic intervals, 60 s cache.
  Done when: unit tests parse fixtures into `RouteOption` entities with traffic segments.
- [x] **1.7 Route selection screen**: header with from/to and swap; ETA bubbles; selected route on top; `RouteOptionCard` list; mode selector; Start and Share ETA.
  Done when: tapping a bubble or card selects the route (widget test), and the `RoutesLoading` and `NoRoute` states render from a fake repository.
- [x] **1.8 Integration test**: search "klcc" → pick Suria KLCC → routes shown → select the second route.
  Done when: it passes on an Android emulator with fixtures.

## Phase 2 — Navigation (weeks 4–5)

- [x] **2.1 Guidance engine (pure Dart)**: snap the position to the route, distance to the next manoeuvre, remaining distance and ETA, arrival detection.
  Done when: unit tests replay the recorded drive and assert the banner states at 10 checkpoints.
- [x] **2.2 Navigation screen** (FR-04): `TurnBanner`, "Then" strip, `NavPanel` with ETA, End, speed and limit.
  Done when: golden tests for light and dark; End returns to Explore.
- [x] **2.3 Voice guidance** (FR-15): TTS at 500 m, 200 m and at the turn; mute toggle that persists.
  Done when: a unit test with a fake TTS asserts the phrases and timing.
- [x] **2.4 Speed** (FR-15): limit sign from the Roads API (sampled along the route, fetched once); speeding state when the limit is exceeded by more than 5 km/h for 3 s. Lanes dropped: no source in the Routes API.
  Done when: unit tests cover hysteresis (no flicker around the limit).
- [x] **2.5 Rerouting** (FR-16): off-route after 50 m for 5 s → fetch → "New route · +n min" card; the `NavReroute` screen.
  Done when: a replay with a missed turn triggers exactly one reroute.
- [x] **2.6 Arrival** (`Arrived` screen): summary stats, parking nearby, Save place, Done.
  Done when: arrival is detected within 30 m of the destination in the replay.
- [ ] **Gate — MVP:** a passenger-run drive test (Bangsar South → KLCC) completes with no crash, at most one wrong instruction, and an ETA error under 3 minutes. Record the result in `docs/TESTING.md`.
  Skipped for now (2026-12-01, owner's call): no keys or test drive yet. Run it before v1.0 using `docs/TESTING.md`; Phase 3 went ahead without it.

## Phase 3 — Accounts, friends, sharing (weeks 6–7)

- [x] **3.1 Firebase setup**: Auth (Google, Apple), Firestore, Functions (TypeScript), FCM, App Check; emulator config; the rules test harness in `functions/test`.
  Done when: `emulators:exec` runs an empty rules suite in CI.
  Note: backend side done against the offline `demo-ctrlgo` project (emulators, deny-all rules, functions workspace, rules CI job). Connecting the app (`firebase_options.dart`, `google-services.json`, Auth providers, FCM, App Check) needs a real Firebase project only the owner can create; it's picked up in 3.2.
- [x] **3.2 Sign-in and username** (FR-06): unique lowercase username reserved in a transaction.
  Done when: rules tests show a username can't be taken twice and a profile can't be edited by another user.
  Note: Google and Apple sign-in (phone dropped, PRD open question closed). Built and tested against the emulators (`FIREBASE_EMULATOR_HOST`, debug-only test sign-in). **Blocker for real sign-in:** a Firebase project (owner to create), then `flutterfire configure`, enable Google and Apple providers, add the SHA-1 for Google on Android and the Sign in with Apple capability on iOS. Until then release builds show "Accounts aren't set up".
- [x] **3.3 Friend requests** (FR-07): send by username, QR code or invite link; accept or decline; remove; block.
  Done when: rules tests cover each allow and deny case, including blocked users being unable to send requests; widget tests cover `Friends`, `AddFriend` and `FriendsEmpty`.
  Note: packages added with the owner's OK: `qr_flutter`, `mobile_scanner`, `share_plus` (`app_links` not needed: Flutter's own deep linking hands `/u/<username>` to go_router). Contacts dropped from `AddFriend` (PRD US-9). `FriendManage` built as far as Remove and Block; its sharing, arrival and emergency rows come with their tasks. **Blocker for invite links opening the app directly:** `ctrlgo.app` must serve `/.well-known/assetlinks.json` (Android) and `apple-app-site-association` plus the Associated Domains entitlement (iOS); until then Android asks which app to use and iOS opens the browser.
- [x] **3.4 Shares** (FR-08): `ShareSheet` with duration, mode and audience; writes a `Share`; Cloud Function deletes expired shares every minute and on arrival.
  Done when: a unit test of expiry with a fake clock, and a function test proves an expired share is deleted and readers lose access.
  Note: one share per owner (`shares/{uid}`; sharing again replaces it). "Always" is 24 hours, renewable with "Keep sharing" (owner's call, 2026-12-01), so every share expires on the server; the rules cap `expiresAt` at 24 h and hide a share from its audience the moment it ends. Auto-stop on arrival is 3.9's. The audience isn't checked against friendships in the rules (no loops); it only ever gains access to the owner's own location, by the owner's choice. **Blocker for running in production:** scheduled functions need a real Firebase project on the Blaze plan.
- [x] **3.5 Live positions**: publisher throttled by battery mode (Balanced default) with an Android foreground service; reader streams friends' positions.
  Done when: rules tests prove a non-audience user can't read a position; a widget test shows a stale friend faded with its age.
  Note: Balanced only (every 30 s while moving, paused when still, 5-minute heartbeat; stale after 10 min); the other modes are 6.5. Positions are readable only while the owner's share runs in Live mode, so ETA-only audiences never get one; stopping deletes the position with the share, and so does the expiry function. The foreground service is geolocator's own (no new package), with `FOREGROUND_SERVICE_LOCATION` and a notification; iOS gets the `location` background mode. Blocking someone also removes them from your share. `battery` is left out of `LivePosition` for now: it needs a battery package, decided with 3.6, which shows it. Not yet tried on a device.
- [x] **3.6 Live map** (FR-09, `LiveMap` screen): friend pins, selection sheet with distance, ETA, battery and update age, Notify me.
  Done when: selecting a pin updates the sheet (widget test).
  Note: `battery_plus` added with the owner's OK; positions carry an optional `battery` (0–100). The canvas's place line shows "Moving · 34 km/h" or "Still" from the shared speed instead of a reverse-geocoded place. ETA is the drive time from the routes repository, keyed on a ~110 m grid. **Blocker:** "Notify me" saves the choice on the device, but the arrival alert needs shares with a destination (3.9) and push notifications (FCM, a real Firebase project).
- [x] **3.7 Sharing feedback**: green banner on Friends, the live map and navigation; Stop with Undo; "Sharing stopped" toast.
  Done when: an integration test shares, sees the banner, stops, undoes, and stops again.
  Note: the banner follows the canvas `.shr` (go-blue tint with a green pulse, since it's your sharing state). Friends gets the full banner (or "Not sharing" with Share); navigation a one-line one with a 56 px Stop; the live map keeps its canvas strip, whose Manage opens the sheet's Stop. Every Stop goes through one Undo; the toast sits in the app's builder so it shows over whichever screen you stopped from. Undo restores the same people, mode and end time, unless that time has passed.
- [x] **3.8 Privacy screen** (FR-10, `Privacy`): per-person switches, Stop all, permission radio with explanation, history off, delete recents.
  Done when: Stop all removes every active share in the emulator.
  Note: reached from Profile. One share per person means Stop all deletes your share and position in one write (emulator test: both go and every audience member loses access), with the same Undo as everywhere. Switching someone off edits the audience; the last one off stops the share; switching someone on while not sharing opens the ShareSheet so a duration is always chosen. The app can't set the OS permission, so picking another level asks (first time) or opens Settings. History is a disabled "off" switch: ctrlGo stores none.
- [x] **3.9 Share ETA from navigation** (FR-17): auto-stop on arrival; the arrival screen says so.
  Done when: the drive replay ends the share at arrival.
  Note: Routes' Share ETA opens the ShareSheet for the trip ("Until you arrive", ETA only by default). The share carries the destination and ETA, which is pushed while navigating when it moves by a minute or more; friends see "ETA Suria KLCC 9:52". It stops on arrival without an Undo, and Arrived says so. The server still ends it an hour after the ETA (within 24 h) in case the phone never sees the arrival.
- [x] **Gate — Security:** every collection has rules tests for owner, audience, stranger and blocked user. No rule uses `allow read, write: if true`.
  Audit (2026-12-02, confirmed by the owner): `functions/test/security_gate.test.ts` checks reads on all seven collections (users, usernames, friendRequests, friendships, blocks, shares, positions) for the owner, the audience, a stranger, someone signed out and a blocked user; the other test files cover writes. No rule uses `if true`. The audit found that a blocked user still in the blocker's share audience could list that share (rules can't check blocks inside a query); the `onBlock` function now removes them, ends their friendship and clears requests on the server. The rules tests run against the Firestore emulator only, so that trigger can't change data mid-test; its logic is tested directly.

## Phase 4 — Transit, modes, places (weeks 8–9)

- [x] **4.1 Motorcycle mode and preferences** (FR-12, `RoutePrefs`): two-wheeler routes (or the fallback decided in the PRD open questions), avoid tolls, highways and ferries, toll estimate.
  Done when: fixtures show avoidTolls changing the toll total to RM 0.00.
  Note: the Done-when can't hold in Malaysia: Google gives no toll prices and flags every car route as tolled, even with avoidTolls (owner's call, 2026-12-02: best-effort avoid, honest note). Done instead when recorded fixtures show the avoid flags reaching the request and changing the routes, with the toll tag taken from Google's warning. Motorcycle uses `TWO_WHEELER`. Preferences and the default vehicle are kept on the device and also apply when rerouting. Three fixtures were recorded live for this.
- [ ] **4.2 Transit routes** (FR-13, `RoutesTransit`): options with legs, fare and departure–arrival times.
  Done when: fixtures for LRT-only, bus + LRT and KTM + LRT parse into leg chips.
- [ ] **4.3 Transit steps** (`TransitDetail`): timeline with platforms, interchange walking time, step-free note, exits, live next departures.
  Done when: a widget test renders all five step types.
- [ ] **4.4 Disruptions** (FR-14): banner per affected line, with last-updated time; hidden when the source is unavailable.
  Done when: a stale feed shows "updated 45 min ago" rather than pretending to be live.
- [ ] **4.5 Search along route** (FR-19, `AlongRoute`): categories, detour minutes, national fuel prices from data.gov.my, parking.
  Done when: results are sorted by detour; prices show the week they apply to.
- [ ] **4.6 Multi-stop** (FR-20, `MultiStop`): up to 5 stops, reorder, remove, totals.
  Done when: a unit test of total time and arrival with stop durations.
- [ ] **4.7 Nearby and place detail** (FR-21, `Nearby`, `Place`): categories, filters, rating, hours (expandable), contact, photos with attribution.
  Done when: closing-soon logic is unit-tested across midnight.

## Phase 5 — Reports, safety, polish (week 10)

- [ ] **5.1 Report sheet** (FR-18, `ReportSheet`): 8 types, one tap, Undo 5 s; rate limit of 1 report per 30 s per user.
  Done when: function tests cover the rate limit.
- [ ] **5.2 Reports on the route and alerts** (`HazardAlert`): markers, alert at 800 m, Still there / Not there, expiry bar.
  Done when: unit tests cover expiry extension and removal after 3 net dismissals; Firestore TTL is configured.
- [ ] **5.3 Emergency** (FR-22, `Emergency`): 999 with a 3-second cancel, share with emergency contacts, SMS fallback.
  Done when: a widget test proves cancel stops the call intent.
- [ ] **5.4 Driving lock** (FR-23, `DriveLock`): text fields disabled above 10 km/h; voice search; "I'm a passenger" for the trip.
  Done when: a unit test with a speed stream covers hysteresis (lock at 10, unlock below 5 for 10 s).
- [ ] **5.5 Accessibility pass**: semantics on map markers and icon buttons, 200% text scale, contrast check in both themes.
  Done when: `meetsGuideline` checks pass in widget tests for every screen.
- [ ] **5.6 README and APK**: GIF of a recorded drive, architecture diagram, decision notes (Google vs Mapbox, Firestore rules, guidance engine).
  Done when: a reviewer can install the APK from the latest GitHub release.
- [ ] **Gate — v1.0:** every P0 and P1 FR is ticked, CI is green, the APK is published.

## Phase 6 — Stretch (pick at least two)

- [ ] **6.1 Go Together** (FR-24, `Groups`, `GroupCreate`, `GroupMap`): groups, private invite links with approval, shared map, member status, arrival notifications, leave or end.
- [ ] **6.2 Offline areas** (FR-25, `OfflineMaps`): spike Mapbox or MapLibre first; download, update, delete, storage bar.
- [ ] **6.3 GPS and connection loss** (FR-26, `GpsLost`): dead reckoning, grey estimated puck, stale labels, recovery toast.
- [ ] **6.4 Collections** (FR-27): create, add from place detail, filter Saved by collection.
- [ ] **6.5 Battery modes** (FR-28): Real time, Balanced, Saver, with measured battery cost in `docs/TESTING.md`.
- [ ] **6.6 Bahasa Melayu** (FR-29): full ARB translation, reviewed by a native speaker.
