# NDT Engineering Suite

Cross-platform Flutter application for NDT flaw acceptance, UT/PAUT/TOFD calculations, and validation block design.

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