# ctrlGo

[![CI](https://github.com/BrendanLTW/ctrlgo/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/BrendanLTW/ctrlgo/actions/workflows/ci.yml)

Navigation and temporary location sharing for the Klang Valley. A Flutter app for Android and iOS, and a portfolio project in the ctrlWorks family (ctrlSpend, ctrlTask).

Docs: [`docs/PRD.md`](docs/PRD.md) · [`docs/PLAN.md`](docs/PLAN.md) · [`docs/DESIGN.md`](docs/DESIGN.md)

## Setup

Requires Flutter 3.47 (Dart 3.13).

```bash
flutter pub get
cp env.example.json env.json      # then paste your keys in; env.json is git-ignored
flutter run --dart-define-from-file=env.json
```

Without keys the app still runs; the map just stays blank.

### Google Maps Platform keys

ctrlGo uses one key per platform so each can be locked to that platform. In the [Google Cloud console](https://console.cloud.google.com/), in one project:

1. **Enable APIs:** Maps SDK for Android, Maps SDK for iOS, Places API (New), Routes API, Roads API (speed limits).
2. **Create two API keys** (APIs & Services › Credentials) and restrict each:

   | `env.json` name | Application restriction | API restriction |
   |---|---|---|
   | `MAPS_API_KEY_ANDROID` | Android apps: package `app.ctrlgo` + the SHA-1 of your debug and release signing certificates | Maps SDK for Android, Places API (New), Routes API, Roads API |
   | `MAPS_API_KEY_IOS` | iOS apps: bundle ID `app.ctrlgo` | Maps SDK for iOS, Places API (New), Routes API, Roads API |

   Get the debug SHA-1 with `cd android && ./gradlew signingReport`.
   Put the same SHA-1 in `env.json` as `MAPS_ANDROID_CERT_SHA1`: Places and Routes are called over HTTPS, and an Android-restricted key only accepts those calls with the app's package and certificate in the headers.
3. **Cap spending:** Billing › Budgets & alerts: a monthly budget with alerts at 50%, 90% and 100%. In APIs & Services › each API › Quotas, lower the per-day request limits for Places and Routes to what testing needs.

### How keys reach each platform

Keys are never committed. `flutter run/build --dart-define-from-file=env.json` passes them in at build time:

- **Dart:** `Env.mapsApiKey` (`lib/app/env.dart`) picks the current platform's key.
- **Android:** `android/app/build.gradle.kts` decodes Flutter's dart-defines into the `com.google.android.geo.API_KEY` manifest entry.
- **iOS:** `Info.plist` carries Flutter's `DART_DEFINES`; `AppDelegate.swift` decodes the key and calls `GMSServices.provideAPIKey`.

Before pushing, `tool/check_secrets.sh` fails if any tracked file contains a Google API key. CI runs it too.

## CI

`.github/workflows/ci.yml` runs on every push and pull request (Linux): codegen up to date, format, analyze, tests, secrets check.

Golden (pixel) tests are tagged `golden` and run locally only, because they were recorded on macOS and Linux renders fonts slightly differently: `flutter test --tags golden`.

## Firebase emulators

The backend runs locally in the Firebase emulators under the offline project `demo-ctrlgo`; no Firebase account is needed for tests.

```bash
npm --prefix functions install
npm --prefix functions run emulators:test   # Firestore rules and functions tests
```

The emulators need Java 21 or later. Without a system Java, Android Studio's bundled one works:
`export JAVA_HOME="/Applications/Android Studio.app/Contents/jbr/Contents/Home"`.

## Checks

```bash
dart format --set-exit-if-changed .
flutter analyze
flutter test                  # includes goldens locally
tool/check_secrets.sh
npm --prefix functions run emulators:test
```
