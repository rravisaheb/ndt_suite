# Architecture

## Current implementation

### Presentation

- Flutter and Dart with Material 3.
- Dashboard navigation and feature screens live under `lib/features/`.
- Shared mobile workflow presentation is under `lib/shared/`.
- Phone layouts use bottom navigation; module sections are focused to reduce page-level scrolling. Tablet and desktop layouts use the wider workbench experience.

### Engineering calculations

- Pure Dart calculation/evaluation services are under each feature's `domain/` folder.
- Widgets collect inputs, display validation and results, and render diagrams; engineering calculations belong in the domain services.
- Calculation services have focused unit tests under `test/features/`.
- Prototype-derived behavior and review status are documented in [Domain Knowledge](./DOMAIN_KNOWLEDGE.md) and the [Formula Catalog](./FORMULA_CATALOG.md).

### Persistence and backend

The current app has no authentication, remote persistence, or Supabase integration. Inputs and outputs are managed locally in the active app session. Do not describe the backend as implemented until a Supabase Flutter dependency, configuration, and feature integration have been added and tested.

## Future integration boundary

If user accounts, shared projects, or remote persistence are approved, integrate Supabase Flutter behind repositories and application services. Keep widgets independent of backend details and keep engineering calculations in pure Dart domain services. Define data ownership, offline behavior, access controls, and migration requirements before adding persistence.