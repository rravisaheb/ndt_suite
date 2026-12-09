# NDT Engineering Suite

[![Android build](https://github.com/rravisaheb/ndt_suite/actions/workflows/android.yml/badge.svg)](https://github.com/rravisaheb/ndt_suite/actions/workflows/android.yml)

Cross-platform Flutter application for NDT flaw acceptance, UT/PAUT/TOFD calculations, and validation block design.

## Android APK

- Download the latest tagged APK from [GitHub Releases](https://github.com/rravisaheb/ndt_suite/releases/latest).
- Download APKs from individual builds in [GitHub Actions](https://github.com/rravisaheb/ndt_suite/actions): open a successful run and download the `ndt-suite-apk` artifact. Build artifacts are retained for 30 days.
- To publish a release, push a version tag such as `v0.1.0`. The workflow runs analysis and tests, builds the APK, and attaches it to the GitHub Release.

CI release APKs use the default debug signing configuration and are for testing only. Configure a protected release keystore before distributing production builds.

## Local setup

Requirements:

- Flutter SDK
- Dart SDK included with Flutter
- Android Studio or Android SDK
- Chrome or Edge for web development

The current Windows environment has Flutter, Android SDK, Chrome, Edge, and Java available.

## Run

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
flutter run -d windows
flutter run -d emulator
```

For iOS development, use a macOS machine with Xcode.

## Engineering sources

Before changing formulas or acceptance behavior, consult:

- `docs/FORMULA_CATALOG.md`
- `docs/DOMAIN_KNOWLEDGE.md`
- `docs/reference/ndt_flaw_acceptance_suite.html`