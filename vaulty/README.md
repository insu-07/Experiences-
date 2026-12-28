# Vaulty — Personal Finance & Life Manager

Vaulty is an offline-first Flutter Android finance tracker. Its Flutter source lives in `vaulty/`; the existing web app at the repository root is preserved.

## Build an Android release APK from GitHub

1. Open the repository's **Actions** tab.
2. Select **Build Vaulty Android APK**.
3. Tap **Run workflow** (or wait for it to start automatically after a change under `vaulty/`).
4. Open the latest successful run.
5. In **Artifacts**, download **Vaulty-Android-Release-APK**.
6. Extract the downloaded ZIP to get `app-release.apk`.

The workflow uses Java 17 and Flutter stable. It generates the Android platform scaffold on the GitHub runner, installs dependencies, formats the Dart sources, builds the release APK, and uploads it for 30 days.

## Project structure

- `vaulty/lib/main.dart` — app entry and theme selection
- `vaulty/lib/models/` — transaction and savings-goal models
- `vaulty/lib/providers/` — local persistence and finance state
- `vaulty/lib/screens/` — five-tab application shell and screens
- `vaulty/lib/widgets/` — quick-add bottom sheet
- `vaulty/lib/utils/` — currency/date formatters and themes
- `.github/workflows/build_apk.yml` — automated Android release build

All user records are stored locally on the device using SharedPreferences. Export a JSON backup regularly before changing devices or clearing app data.
