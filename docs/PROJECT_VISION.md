# NDT Engineering Suite

## Purpose

Provide a cross-platform workspace for NDT flaw evaluation workflows, inspection-planning calculators, and validation-block design. The application is intended to support:

- PCN Level II Inspectors
- PCN Level III Inspectors
- QA/QC Engineers
- Welding Engineers

## Product attribution

- Product Owned By: Jigar Mehta
- Authored By: Nebulus Softwares

The current app version is `1.0.0+1` in `pubspec.yaml`; the Home screen displays `v1.0.0`.

## Current modules

1. Flaw Acceptance Engine
2. UT Calculator Suite
3. PAUT Calculator Suite
4. TOFD Calculator Suite
5. Validation Block Designer

The modules provide editable interfaces and prototype-derived outputs. Their engineering basis has not been independently approved; see [Domain Knowledge](./DOMAIN_KNOWLEDGE.md) and the [Formula Catalog](./FORMULA_CATALOG.md).

## Platforms

- Web: current target
- Android: current target; CI produces a testing APK
- iOS: future target; building requires macOS and Xcode

Phone layouts use bottom navigation and focused workflow sections. Larger screens retain the workbench layout.