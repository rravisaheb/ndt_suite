# NDT Engineering Suite

[![Android build](https://github.com/rravisaheb/ndt_suite/actions/workflows/android.yml/badge.svg)](https://github.com/rravisaheb/ndt_suite/actions/workflows/android.yml)

Cross-platform Flutter application for NDT flaw acceptance, UT/PAUT/TOFD calculations, and validation block design. The Home screen displays version `v1.0.0`, matching the current `pubspec.yaml` version.

**Product Owned By:** Jigar Mehta | **Authored By:** Nebulus Softwares

## Current app status

The app contains five working modules:

- **Flaw Acceptance:** editable flaw measurements, input validation, and evaluation output on one screen.
- **UT:** editable refraction, beam-characteristics, skip/V-path and curved-pipe depth, gain, and attenuation calculators.
- **PAUT:** editable aperture/dead-element, focusing, grating-lobe pitch, and scan-planning calculators.
- **TOFD:** editable PCS/focus, transit-time sizing, and dead-zone calculators with a ray-path schematic.
- **Validation Block Designer:** editable plate/pipe, groove, and reflector parameters with a live four-view CAD-style drawing.

Phone layouts use bottom navigation and focused module sections. TOFD and Validation Block Designer are available under **More** on phones. Tablet and desktop layouts retain the broader workbench. Dense individual sections may still scroll within their panel.

The calculations and drawing behaviors are based on the HTML reference and have not been independently approved. They are not verified acceptance criteria, inspection procedures, or fabrication instructions. Open **Engineering status** from the app-bar info icon for this disclosure. The Flutter app currently displays the Validation Block drawing but does not export it as SVG, PNG, or PDF. Consult the [Formula Catalog](docs/FORMULA_CATALOG.md) and [Domain Knowledge](docs/DOMAIN_KNOWLEDGE.md) before changing engineering behavior.

## Platform status

- **Web:** supported for development and browser use.
- **Android:** supported; CI builds a testing APK.
- **iOS:** planned for future use and requires macOS with Xcode to build.

## Review on GitHub Pages

The Pages workflow builds and deploys the Flutter web app from `main`; pull requests run the web build checks without deploying. The app is built with the repository-path base URL required for a project Pages site.

To enable deployment, push this workflow to GitHub, then in the repository open **Settings → Pages** and set **Build and deployment → Source** to **GitHub Actions**. The first deployment runs on pushes to `main` or can be started from **Actions → Deploy Flutter Web to GitHub Pages → Run workflow**. After it succeeds, GitHub shows the site URL in **Settings → Pages** and in the deployment job summary. For this repository, the expected URL is `https://rravisaheb.github.io/ndt_suite/`.

The Pages site is public if the repository is public. It is intended for behavior review; it does not change the engineering verification status described above.

## Collaboration documents

Use the [stakeholder collaboration pack](docs/collaboration/README.md) and its editable workshop guide and review workbook to capture user workflows, inputs and outputs, diagram feedback, formula evidence, and decisions.

## Android APK

- Download the latest tagged APK from [GitHub Releases](https://github.com/rravisaheb/ndt_suite/releases/latest).
- Download APKs from individual builds in [GitHub Actions](https://github.com/rravisaheb/ndt_suite/actions): open a successful run and download the `ndt-suite-apk` artifact. Build artifacts are retained for 30 days.
- To publish a release, push a version tag matching the app version, such as `v1.0.0`. The workflow runs analysis and tests, builds the APK, and attaches it to the GitHub Release.

CI release APKs use the default debug signing configuration and are for testing only. Configure a protected release keystore before distributing production builds.

## Local setup

Requirements:

- Flutter SDK compatible with the Dart constraint in `pubspec.yaml`
- Android Studio or Android SDK for Android builds
- Chrome or Edge for browser development
- macOS and Xcode for iOS builds

## Run

```powershell
flutter pub get
flutter analyze
flutter test
flutter run -d chrome
flutter devices
flutter run -d <device-id>
```

Replace `<device-id>` with an Android emulator or connected device listed by `flutter devices`.

## Engineering sources

Before changing formulas or acceptance behavior, consult:

- [Formula Catalog](docs/FORMULA_CATALOG.md)
- [Domain Knowledge](docs/DOMAIN_KNOWLEDGE.md)
- [HTML reference prototype](docs/reference/ndt_flaw_acceptance_suite.html)
- [System Architecture](docs/SYSTEM_ARCHITECTURE.md)