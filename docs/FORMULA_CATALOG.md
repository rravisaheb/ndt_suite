# Formula Catalog

## Implementation and verification status

The Flutter app implements the prototype-derived Flaw Acceptance, UT, PAUT, TOFD, and Validation Block behaviors in pure Dart services, with calculation tests under `test/features/`. The catalog below records the behavior and candidate equations transcribed from the HTML reference; it does not establish independent engineering verification. Test results establish software behavior for the tested cases only. They do not validate standards interpretations, source values, acceptance criteria, inspection procedures, or fabrication requirements.

Consult [Domain Knowledge](./DOMAIN_KNOWLEDGE.md) for user-facing scope and review requirements. Preserve explicit prototype status until qualified reviewers approve traceable source evidence and independent cases.

## Final blueprint implementation reference — 2026-12-23

[`blueprint_final_2026-12-23.html`](./reference/blueprint_final_2026-12-23.html) is the user-designated source of truth for reproducing the product's prototype behavior. Where it differs from earlier prototype files or workbook examples, follow the final blueprint for app parity. This decision establishes the product reference only; it does not independently verify standard interpretations or make the outputs approved engineering criteria.

Implementation details to preserve:

- Keep B31.1 and B31.3 as distinct evaluator modes, including B31.3 workmanship behavior below 25.4 mm and the blueprint's separate interpolation tables.
- Preserve the blueprint's Division 2 Table 7.11 values at 400 mm, its 300–400 mm interpolation, and its 6–450 mm CAD input range as separate evaluator/CAD behaviors.
- Use the blueprint's API 650 Table U.1a 40–<44 mm subsurface values `150, 38, 10, 9, 8`. This supersedes the earlier workbook/current-app row `125, 30, 10, 8, 8` for prototype parity.
- Preserve the blueprint's two-flaw grouping behavior, including the pair classifier's `S ≤ 0.01 mm` test and the single-flaw proximity reclassification at `S ≤ 0.5h`. These differ in the reference; do not silently normalize them during the port.
- Preserve the blueprint's interpolation mode, optional second thickness, cladding datum shift, and explicit out-of-scope results.

The app also includes a read-only Code Reference Tables screen populated from the blueprint for review. These displayed values are prototype data and are not independently verified or approved acceptance criteria; keep any future synchronization with evaluator data deliberate and tested.

The UT/TOFD workbook examples that agree with current outputs may be added as regression cases. Example agreement verifies parity for those cases only; it does not establish equation provenance, applicability, or engineering approval. Keep the product's prototype status visible and do not describe the blueprint or workbook as controlled standards evidence.

## Flaw Acceptance

Formula ID:
FA-001

Inputs:

- Length
- Height
- Thickness

Formula:

A = (Length × Height) / Thickness

Output:

AcceptanceFactor

References:

ASME B31.3 Appendix R

> **Scope note:** FA-001 is the existing preliminary catalog entry. It does not describe the acceptance algorithms in the HTML prototype and must not be used as a substitute for them.

## Flaw Acceptance HTML Prototype Behavior (legacy transcription)

The following tables document the earlier HTML prototype and are retained as history. They are superseded for Flutter implementation by the final blueprint behavior below. None of these prototype sources is independent verification of code criteria.

### FA-PROT-001 — Flaw geometry and proximity classification

Inputs: wall thickness `t`, flaw length `l`, through-wall height `h`, and bottom depth `d_bottom` (prototype measures depth from the top/OD surface).

```text
S_top = d_bottom - h
S_bottom = t - d_bottom
S = min(S_top, S_bottom)
surface flaw if S <= 0.5 * h
```

For Division 2 and API 650 branches, the prototype uses:

```text
a = h + S    when classified as surface
a = h / 2    when classified as subsurface
```

### FA-PROT-002 — B31.1 / B31.3 prototype branch

The HTML prototype uses a 300 mm maximum thickness. For `t < 25 mm`, it applies a `6.4 mm` length limit and a maximum `h/t` of `0.100` for surface flaws or `0.286` for subsurface flaws.

For `25 <= t <= 300 mm`, it uses the tables below, linearly interpolates table values against `h/l`, then interpolates between the two thickness columns at 65 mm and 100 mm. Ratios are clamped to each table's maximum `h/l`. Maximum height is `max(h/t) * t`; maximum length is the lesser of `4t` and `maxHeight / (h/l)`.

Surface table (`h/l`, `h/t` at 65 mm, `h/t` at 100 mm):

| h/l | 65 mm | 100 mm |
|---:|---:|---:|
| 0.00 | 0.031 | 0.019 |
| 0.05 | 0.033 | 0.020 |
| 0.10 | 0.036 | 0.022 |
| 0.15 | 0.041 | 0.025 |
| 0.20 | 0.047 | 0.028 |
| 0.25 | 0.055 | 0.033 |
| 0.30 | 0.064 | 0.038 |
| 0.35 | 0.074 | 0.044 |
| 0.40 | 0.083 | 0.050 |
| 0.45 | 0.085 | 0.051 |
| 0.50 | 0.087 | 0.052 |

Subsurface table:

| h/l | 65 mm | 100 mm |
|---:|---:|---:|
| 0.00 | 0.068 | 0.040 |
| 0.10 | 0.076 | 0.044 |
| 0.20 | 0.086 | 0.050 |
| 0.30 | 0.108 | 0.058 |
| 0.40 | 0.132 | 0.066 |
| 0.60 | 0.180 | 0.094 |
| 0.80 | 0.232 | 0.122 |
| 0.90 | 0.258 | 0.138 |
| 1.00 | 0.286 | 0.152 |

### FA-PROT-003 — ASME Section VIII Division 2 prototype branch

The HTML prototype accepts `6 <= t <= 300 mm`.

- For `6 <= t < 13 mm`, Table 7.8 values are linearly interpolated by thickness. The surface and subsurface columns are separate; the prototype uses a `6.4 mm` maximum length.
- For `13 <= t < 25 mm`, the prototype uses maximum `a/t` values of `0.087` (surface) and `0.143` (subsurface), with a `6.4 mm` maximum length.
- For `25 <= t <= 300 mm`, the prototype uses Table 7.10 below, interpolating first by `a/l` and then by thickness between 64 mm and 100 mm. Ratios are clamped to each table's maximum `a/l`. Maximum allowable length is calculated as the lesser of `4t` and `maxHeight / (a/l)`.

Prototype Table 7.8 (`t`, surface `a` limit, subsurface `a` limit; mm):

| t | Surface | Subsurface |
|---:|---:|---:|
| 6 | 0.95 | 0.48 |
| 7 | 0.97 | 0.49 |
| 8 | 1.00 | 0.50 |
| 9 | 1.02 | 0.51 |
| 10 | 1.04 | 0.52 |
| 11 | 1.07 | 0.54 |
| 12 | 1.10 | 0.55 |
| 13 | 1.13 | 0.57 |

Prototype Table 7.10 surface values (`a/l`, `a/t` at 64 mm, `a/t` at 100 mm):

| a/l | 64 mm | 100 mm |
|---:|---:|---:|
| 0.00 | 0.031 | 0.019 |
| 0.05 | 0.033 | 0.020 |
| 0.10 | 0.036 | 0.022 |
| 0.15 | 0.041 | 0.025 |
| 0.20 | 0.047 | 0.028 |
| 0.25 | 0.055 | 0.033 |
| 0.30 | 0.064 | 0.038 |
| 0.35 | 0.074 | 0.044 |
| 0.40 | 0.083 | 0.050 |
| 0.50 | 0.087 | 0.052 |

Prototype Table 7.10 subsurface values:

| a/l | 64 mm | 100 mm |
|---:|---:|---:|
| 0.00 | 0.034 | 0.020 |
| 0.05 | 0.038 | 0.022 |
| 0.10 | 0.043 | 0.025 |
| 0.15 | 0.054 | 0.029 |
| 0.20 | 0.066 | 0.034 |
| 0.25 | 0.078 | 0.040 |
| 0.30 | 0.090 | 0.047 |
| 0.40 | 0.116 | 0.061 |
| 0.45 | 0.129 | 0.069 |
| 0.50 | 0.143 | 0.076 |

### FA-PROT-004 — API 650 Annex U prototype branch

The HTML prototype uses `6 <= t < 44 mm`, selects the greatest table thickness row not exceeding `t`, and uses effective height `a`. Surface flaws use `a` bands up to 2.0, 2.5, and 3.0 mm; subsurface flaws use bands up to 2, 3, 4, 5, and 6 mm. Values above the prototype caps are rejected. The prototype displays a record alert when `l >= 0.75 * maxLength`.

Prototype Table U-1 values (`t`, followed by surface max lengths for `a <= 2, 2.5, 3 mm`, then subsurface max lengths for `a <= 2, 3, 4, 5, 6 mm`; lengths in mm):

| t | Surf <=2 | Surf <=2.5 | Surf <=3 | Sub <=2 | Sub <=3 | Sub <=4 | Sub <=5 | Sub <=6 |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 6 | 8 | 4 | 3 | 5 | 3 | 0 | 0 | 0 |
| 10 | 8 | 8 | 4 | 5 | 3 | 0 | 0 | 0 |
| 13 | 8 | 8 | 4 | 14 | 5 | 4 | 0 | 0 |
| 19 | 8 | 8 | 4 | 38 | 8 | 5 | 4 | 3 |
| 25 | 9 | 8 | 4 | 75 | 13 | 8 | 6 | 5 |
| 32 | 9 | 8 | 4 | 100 | 20 | 9 | 8 | 6 |
| 40 | 9 | 8 | 4 | 125 | 30 | 10 | 8 | 8 |

### Legacy source and status

These entries were transcribed from [`ndt_flaw_acceptance_suite.html`](./reference/ndt_flaw_acceptance_suite.html). The final blueprint is now the product implementation reference.

## Final blueprint Flaw Acceptance behavior

The Flutter evaluator ports the decision branches in [`blueprint_final_2026-12-23.html`](./reference/blueprint_final_2026-12-23.html). Inputs include governing method, t₁, optional t₂ (governing thickness is the minimum), cladding datum shift, flaw height H, length ℓ, nearest-surface ligament S, B31 interpolation mode, and optional pairwise gaps. The single-flaw path classifies an exact surface flaw at `S ≤ 0.001 mm`; otherwise it reclassifies as surface when `S ≤ 0.5H`, using `H_eff = H + S`.

| Mode | Blueprint behavior |
|---|---|
| B31.1 | Appendix O prototype branch; Table O-9-1 for `t < 25 mm` (`H_eff/t` limits 0.100 surface / 0.286 subsurface and ℓ ≤ 6.4 mm); separate surface/subsurface Tables O-9-2/O-9-3 through 300 mm, with selectable linear or step-down aspect-ratio lookup and ℓ ≤ 4t. |
| B31.3 | Workmanship branch for `0 < t < 25.4 mm` (ℓ ≤ 6 mm for `t ≤ 19 mm`, otherwise `t/3`); Appendix R Tables R308-1/R308-2 for `25.4–300 mm`, with selectable linear or step-down lookup. |
| Division 2 | Table 7.8 for `6 ≤ t < 13 mm`, Table 7.9 for `13 ≤ t < 25 mm`, Table 7.10 for `25–300 mm`, interpolation from 300–400 mm, and Table 7.11 at `t ≥ 400 mm`. |
| API 650 | Table U.1a for `6 ≤ t < 44 mm`, step-bracketed thickness and height lookup, surface characterization note, and the 75% record alert. The 40–<44 mm subsurface length limits are `150, 38, 10, 9, 8` for height bands `≤2, ≤3, ≤4, ≤5, ≤6 mm`. |

The pair evaluator supports the blueprint's separate/combined decisions and Division 2 aligned-planar check. It intentionally retains the reference's pair surface cutoff `S ≤ 0.01 mm`, distinct from the single-flaw proximity reclassification; tests preserve this source behavior.

Validation Block prototype reflector sizing uses `surfaceH = max(2, round(T × 0.06, 1))` and `subsurfaceH = max(2.5, round(T × 0.09, 1))`; API 650 overrides those heights to 2.5 and 4 mm. Lengths are `max(12, round(4 × surfaceH))` and `max(15, round(4 × subsurfaceH))`, then scaled by the UI percentage.

These are blueprint implementation rules, not independently verified code criteria or approved fabrication requirements. Keep the prototype status visible in product disclosures.

## UT Formula HTML Prototype Behavior

The following formulas reproduce the UT tab in the HTML reference. They are implementation candidates, not independently validated inspection procedures. Confirm units, material properties, probe conventions, valid domains, and output interpretation with an NDT Level III or designated technical authority.

### UT-PROT-001 — Snell's law and critical angles

```text
sin(theta2) = (V2S / V1) * sin(theta1)
theta_c1 = asin(V1 / V2L)     when V2L > V1
theta_c2 = asin(V1 / V2S)     when V2S > V1
```

Angles are converted between degrees and radians. The HTML reference displays total internal reflection when `sin(theta2) >= 1`; otherwise it evaluates the inverse sine after clamping its argument to at least -1. Critical angles display `N/A` when the corresponding material velocity is not greater than the wedge velocity.

### UT-PROT-002 — Wavelength, near field, and beam spread

For frequency in MHz, velocity in m/s, and diameter/depth in mm:

```text
lambda = V / (f * 1000)
N = D^2 / (4 * lambda)
gamma_6 = asin(min(1, 0.51 * lambda / D))
gamma_20 = asin(min(1, 1.22 * lambda / D))
beamDiameterAtZ = 2 * Z * tan(gamma_6)
```

### UT-PROT-003 — Skip distance, V-path, and depth

For plate or the prototype's flat fallback branch:

```text
halfSkip = t * tan(theta)
fullSkip = 2 * halfSkip
legPath = t / cos(theta)
vPath = 2 * legPath
legNumber = floor(SP / legPath) + 1
flatDepth = SP * cos(theta)
cycle = floor(flatDepth / t)
remainder = flatDepth % t
depth = remainder, if cycle is even; otherwise t - remainder
surfaceDistance = SP * sin(theta)
```

For `OD > 2t`, the HTML reference uses `R = OD / 2`, `rID = R - t`, and a circular-wall correction. Its ray-step distance is `R*cos(theta) - sqrt((R*cos(theta))^2 - (R^2-rID^2))` when the radicand is non-negative, and `legPath` otherwise. It computes the leg index and remaining sound path, then applies the even/odd-leg radius equations in the prototype implementation. Preserve the reference implementation for parity; verify the geometric model and edge cases before engineering reliance.

### UT-PROT-004 — Gain, %FSH, and attenuation

```text
amplitudeRatio = 10^(deltaDB / 20)
newFSH = initialFSH * amplitudeRatio
distanceAttenuationDB = 20 * log10(d2 / d1) + alpha * (d2 - d1)
```

The reference displays `(SAT)` when `newFSH > 100`; distance attenuation is calculated only when both distances are positive.

### Acoustic velocity presets

The reference UI contains editable presets:

| Preset | Wedge (m/s) | Material longitudinal (m/s) | Material shear / active (m/s) |
|---|---:|---:|---:|
| Rexolite to carbon steel | 2337 | 5920 | 3240 |
| Acrylic to carbon steel | 2730 | 5920 | 3240 |
| Rexolite to stainless steel / Inconel | 2337 | 5790 | 3100 |

These are prototype defaults only. Confirm material, temperature, mode, and equipment applicability before use.

### Source and status

Transcribed from the UT section and `calcUT()` in [`ndt_flaw_acceptance_suite.html`](./reference/ndt_flaw_acceptance_suite.html). The reference does not identify editions or technical references for these UT formulas and presets.

## PAUT Formula HTML Prototype Behavior

These equations reproduce the PAUT tab in the HTML reference. They are implementation candidates only, not verified code criteria, equipment limits, or approved inspection procedures. Confirm applicability, units, assumptions, and source editions with a qualified PAUT authority before engineering use.

### PAUT-PROT-001 — Active aperture and dead elements

```text
aperture = (activeElements - 1) * pitch + elementWidth
deadPercent = deadElements / totalElements * 100
prototypePass = deadPercent <= 25
                 and maxConsecutiveDead <= 1
                 and deadElements <= totalElements
```

The reference displays an adjacent-element status of `OK (No Adj.)` when the entered consecutive-dead count is at most 1; otherwise it displays `FAIL`. This prototype interpretation requires independent review and must not be presented as an approved standard acceptance rule.

### PAUT-PROT-002 — Effective near field and focal width

For frequency in MHz and velocities in m/s:

```text
lambda = componentVelocity / (frequency * 1000)
nearField = aperture^2 / (4 * lambda)
wedgeEquivalent = wedgePath * wedgeVelocity / componentVelocity
effectiveNearField = max(0, nearField - wedgeEquivalent)
minus6dBWidth = 1.02 * targetFocalPath * lambda / aperture
focusRatio = targetFocalPath / effectiveNearField, when effectiveNearField > 0
focusRatio = 99, otherwise
prototypeFocusValid = targetFocalPath < effectiveNearField
```

### PAUT-PROT-003 — Grating-lobe pitch check

```text
lambda = componentVelocity / (frequency * 1000)
criticalPitch = lambda / (1 + sin(maxSteeredAngle))
pitchRatio = pitch / lambda
sinGratingLobe = sin(maxSteeredAngle) - lambda / pitch
```

When `abs(sinGratingLobe) < 1`, the reference reports `asin(sinGratingLobe)` and labels the state `Exceeds p_max` if `pitch > criticalPitch`, otherwise `Grating Lobe`. Otherwise it reports `Suppressed` and `Lobe-Free`. Preserve this conditional and labeling for prototype parity; neither the formula nor status is independently verified.

### PAUT-PROT-004 — Encoder step and scan planning

Angles are converted from degrees:

```text
maxEncoderStep = 1 mm, when wallThickness <= 75 mm; otherwise 2 mm
maxScanSpeed = PRF * maxEncoderStep / signalAveraging
weldHalfCap = 2 mm + wallThickness * tan(bevelAngle)
firstLegAngle = atan((indexOffset + 2 mm) / wallThickness)
secondLegAngle = atan((indexOffset + weldHalfCap) / (2 * wallThickness))
```

The 75 mm branch, 2 mm constants, and output interpretations are copied from the prototype and need confirmation; do not extend or attribute them to a code requirement without authoritative review.

### Source and status

Transcribed from the PAUT section and `calcPAUT()` in [`ndt_flaw_acceptance_suite.html`](./reference/ndt_flaw_acceptance_suite.html). The reference's standard labels do not establish verified source editions or applicability.

## TOFD Formula HTML Prototype Behavior

These formulas transcribe the TOFD tab in the HTML reference. They are implementation candidates only, not verified TOFD procedures, sizing methods, or acceptance criteria. Confirm units, material velocity, wedge-delay convention, probe geometry, and interpretation with a qualified TOFD authority before engineering use.

### TOFD-PROT-001 — Focus depth and optimal probe center separation

For wall thickness `t` in mm, probe angle `θ` in degrees, and focus fraction `f`:

```text
d_focus = f * t
PCS = 2 * d_focus * tan(θ)
halfPCS = PCS / 2
```

The reference UI defaults to `t=25 mm`, `θ=60°`, and `f=0.67`; its focus buttons set fractions of 0.50, 0.6667, and 0.75. Its input controls indicate thickness ≥1 mm, angle 30°–80°, and focus fraction 0.1–1.0.

### TOFD-PROT-002 — Expected transit times and tip diffraction sizing

For active PCS `P` in mm, longitudinal velocity `Vₗ` in m/s, thickness `t` in mm, two-way wedge delay `tʷ₂` in µs, tip time `tᵢ` in µs, and `S=P/2`, the reference converts velocity to mm/µs:

```text
v = Vₗ / 1000
t_LW = tʷ₂ + P / v
t_BW = tʷ₂ + 2 * sqrt(S² + t²) / v
pathᵢ = v * max(0, tᵢ - tʷ₂) / 2
dᵢ = sqrt(pathᵢ² - S²), when pathᵢ > S; otherwise 0
flawHeight = max(0, d₂ - d₁)
```

The input widget defaults to PCS 58 mm, velocity 5920 m/s, thickness 25 mm, two-way wedge delay 6.40 µs, upper tip time 16.90 µs, and lower tip time 17.85 µs. The reference reports zero depth when the calculated path does not exceed the PCS half-path and clamps negative transit time after wedge delay to zero.

### TOFD-PROT-003 — Pulse duration and OD/ID dead zones

For frequency `f` in MHz, ring cycles `n`, thickness `t` in mm, PCS `P` in mm, and `v=Vₗ/1000` in mm/µs:

```text
τ = n / f
S = P / 2
OD_halfPath = S + v * τ / 2
OD_deadZone = sqrt(OD_halfPath² - S²), when OD_halfPath > S; otherwise 0
BW_halfPath = sqrt(S² + t²)
ID_halfPath = max(S, BW_halfPath - v * τ / 2)
ID_deadZone = max(0, t - sqrt(ID_halfPath² - S²))
```

The reference defaults to 10 MHz and 1.5 ring cycles; its input controls indicate frequency ≥1 MHz and 0.5–5 cycles. It shares PCS, velocity, and thickness with the transit-time calculator.

### Source and status

Transcribed from the TOFD section and `calcTOFD()` in [`ndt_flaw_acceptance_suite.html`](./reference/ndt_flaw_acceptance_suite.html). The reference does not identify authoritative sources or establish validity of the formulas, defaults, dead-zone interpretation, or sizing behavior.

## Validation Block CAD HTML Prototype Behavior

The following describes the Validation Block Sketch tab's sizing and drawing behavior. All acceptance-table-derived dimensions, tolerance notes, and fabrication details are unverified prototype content. The drawing is illustrative and must not be used as an approved fabrication drawing until its technical basis is reviewed.

### VB-CAD-PROT-001 — Prototype reflector sizing

The generator selects surface and subsurface dimensions from the same prototype table candidates described under FA-PROT-002 and FA-PROT-003. It uses a fixed `h/l = 0.25` for surface flaws and `h/l = 0.50` for B31 subsurface flaws. For Division 2, the selected surface height is the prototype effective height `a`; subsurface displayed through-wall height is `2a`. The reference derives reflector lengths from the respective table values and fixed aspect ratios, except the Division 2 Table 7.8 and Table 7.9 branches, which use `6.4 mm`.

The HTML scales each derived height and length by a user-selected fraction from 40% to 100%, preserving aspect ratio. The B31 size calculation clamps thickness to 6–300 mm. The Division 2 drawing calculation uses Table 7.8 through 13 mm, a constant-ratio branch through 25 mm, and Table 7.10 thereafter, interpolating its largest-thickness values from 300 to 400 mm and holding the 400 mm values above that. These are drawing-generator behaviors, not verified acceptance or manufacturing requirements.

### VB-CAD-PROT-002 — Compound groove sketch

For root gap `g`, effective root-face height `r`, effective hot-pass height `h_p`, fill height `h_f`, and left/right hot-pass and fill angles:

```text
h_f = max(0, T - r - h_p)
x_root = g / 2
x_HP,left/right = x_root + h_p * tan(HP_angle_left/right)
x_OD,left/right = x_HP,left/right + h_f * tan(fill_angle_left/right)
OD_groove_width = x_OD,left + x_OD,right
```

Angles are entered in degrees and converted to radians. If `rootFace + hotPassHeight >= T`, the reference clamps the effective heights so fill height becomes zero and displays a warning. Angles are clamped to 0–75 degrees in its geometry calculation. Cap height and ID penetration are shown as sketch details.

### VB-CAD-PROT-003 — Defect placement and block fit

Active defects are placed sequentially along the block starting at the left margin; each next position uses the current flaw length plus its configured spacing. The reference reports required length from active flaw lengths, spacings, and edge margins. Its auto-fit rounds the required length upward to 10 mm with a 150 mm minimum. It estimates width from `max(220, round((2*T*tan(65°) + 100)/10)*10)` and, for pipe geometry, limits that width to the circumference `π*OD`.

Subsurface depth `Z` is clamped for drawing to `0.5 <= Z <= T - h - 0.5`; ligaments are `S_OD=Z`, `S_ID=max(0,T-(Z+h))`. The prototype flags a subsurface reflector unless `min(S_OD,S_ID) > 0.5*h`. One-side access presets six reflectors; two-side access presets three. These layout rules and warning labels are prototype-only.

### Source and status

Transcribed from the Validation Block Sketch tab and its drawing helpers in [`ndt_flaw_acceptance_suite.html`](./reference/ndt_flaw_acceptance_suite.html). Existing FA-PROT table values and the CAD generator's additional branches have not been independently reviewed.