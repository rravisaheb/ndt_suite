# Domain Knowledge

## Current application behavior

The Flutter app has editable Flaw Acceptance, UT, PAUT, TOFD, and Validation Block Designer screens, plus a read-only Code Reference Tables screen. Flaw Acceptance shows its inputs and evaluation together on one screen; it no longer displays the reference cross-section sketch. Calculation/evaluation behavior is implemented in pure Dart services and covered by unit tests. On phones, bottom navigation provides Home, Flaw, UT, PAUT, and More; TOFD, Validation Block Designer, and Code Reference Tables are under More. Other module workflows show focused sections, with short internal scrolling where content requires it.

The interface and calculations were ported from the HTML reference, not independently validated. A passing test confirms implementation behavior against its test cases; it does not establish that a formula, threshold, standard interpretation, or engineering result is correct for field use. The app currently renders the Validation Block drawing but does not provide SVG, PNG, or PDF export.

## Standards and current prototype

### Flaw acceptance

The final blueprint's Flaw Acceptance workflow provides separate prototype paths for:

- ASME B31.1 Appendix O
- ASME B31.3 Appendix R and its thin-wall workmanship branch
- ASME Section VIII, Division 2
- API 650 Annex U

The Flutter evaluator now mirrors blueprint 2, including optional dissimilar-side thickness, cladding datum shift, interpolation selection, and pairwise flaw grouping. The reference does not establish independent source verification or standard editions. The read-only Code Reference Tables screen exposes the prototype tables for review; it is not an authoritative standards source. Keep its calculations as prototype behavior, not approved acceptance criteria.

### Prototype inputs and outputs

Inputs include governing method, t₁, optional t₂, cladding thickness, flaw length, through-wall height, nearest-surface ligament, and optional pairwise separations. The current Flutter form uses nearest-surface ligament directly.

The prototype validates positive dimensions, requires bottom depth to be at least flaw height, checks flaw height and bottom depth against wall thickness, and applies method-specific thickness ranges. It calculates top, bottom, and minimum ligament; classifies surface proximity; and displays method-specific evaluation values, limits, reasons, and an accept/reject status.

### Engineering review requirements

- Confirm datums, units, valid input domains, and geometry behavior with users.
- Verify every standard edition, table, threshold, interpolation, bracket, and boundary against controlled source material.
- Have a qualified engineering authority approve independent examples before treating results as engineering decisions.
- Keep prototype behavior distinguishable from verified requirements and approved calculation implementations.

Engineering logic supersedes UI implementation, but the prototype is not an authoritative engineering source.

### UT calculator prototype

The reference UT tab has editable input groups and live results for:

- Snell's law and critical angles
- Wavelength, near field, and beam spread
- Plate / curved-pipe skip path, V-path, and depth
- Gain, %FSH, and distance attenuation

The Flutter UT module reproduces these four groups with editable inputs, live validation/results, responsive cards, and the three reference velocity presets. Calculations are implemented in a pure Dart service and unit tested. Units and preset values are prototype defaults; the project has not yet documented equipment applicability, material conditions, procedure requirements, or authoritative sources. Preserve prototype calculations for UI parity while marking their source and review status; do not extend their domains without engineering review.

### PAUT calculator prototype

The reference PAUT tab has four editable calculator groups: active aperture/dead-element check, effective near-field and focal width, grating-lobe pitch check, and encoder/scan planning. The Flutter module implements these groups with calculations in a pure Dart service and focused unit tests. Its dead-element pass/fail thresholds, focal-validity status, grating-lobe labels, scan-step rule, and constants are prototype behavior only; do not present them as verified ASME/ISO criteria or approved procedure requirements. Consult the PAUT entries in the Formula Catalog before changing these calculations.

### TOFD calculator prototype

The reference TOFD tab contains editable optimal PCS/focus planning, tip transit-time sizing, and OD/ID dead-zone estimates, plus a live pitch-catch ray-path sketch. These calculations are implemented in a pure Dart service with editable UI inputs and a presentational schematic. Its input ranges, default material velocity and wedge delay, zero-depth behavior, sizing outputs, and dead-zone geometry are prototype behavior only. The reference supplies no authoritative formula sources or acceptance criteria; require qualified TOFD review before use and consult the TOFD entries in the Formula Catalog before changing calculations.

### Validation Block CAD prototype

The reference Validation Block Sketch tab combines editable plate/pipe geometry, one- or two-side access, code selection, custom symmetric/asymmetric groove settings, scaled reflector dimensions and positions, fit checks, title-block metadata, and a four-view CAD-style sheet. The Flutter app implements editable block/groove/reflector controls and a live four-view drawing; it does not currently export SVG, PNG, or print/PDF files. Keep sizing and layout calculations in a pure Dart domain service, and keep drawing code presentational. The generated drawing, table-derived reflector dimensions, weld geometry, tolerance/fabrication notes, and fit warnings are unverified prototype content—not approved manufacturing instructions or acceptance criteria. Consult the `VB-CAD-PROT` entries in the Formula Catalog before changing its behavior; require engineering review before using a drawing for fabrication.

## Final blueprint implementation reference

The user-designated [`blueprint_final_2026-12-23.html`](./reference/blueprint_final_2026-12-23.html) is the source of truth for the app's intended prototype behavior, including the acceptance tables, ranges, interpolation, CAD behavior, and pairwise grouping. Port it into the existing pure-Dart services and feature modules; do not treat it as proof that its interpretations are independently validated standards criteria.

The application must preserve prototype status in its user-facing engineering context. A generated drawing is a draft and must not imply approval by a reviewer or for fabrication. Keep business logic out of widgets, make the workflow responsive on Web and mobile, and adapt browser-only interaction and persistence to Flutter rather than copying the HTML implementation literally.
