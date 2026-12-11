# Phase 4 Test Report (P4.07)

- **Project:** RooveyLearn
- **Branch:** `development-by-adhan`
- **Date:** 2026-12-11
- **Gate:** GATE-2 Testing Ready
- **Status:** PASSED (headless / fake-backed)

## 1. Environment

| Item | Value |
| --- | --- |
| Flutter | 3.47.9 (stable) |
| Dart | 3.13.7 |
| OS | Linux Mint 22 (6.8.0) |
| Runner | `flutter test` (flutter_tester, headless) |
| Backend | In-memory fakes (no live Supabase) |
| Device | None (no Android emulator, `ANDROID_HOME` unset) |

## 2. Commands and Results

| Command | Result |
| --- | --- |
| `flutter test` | **111 passed, 0 failed** |
| `flutter analyze` | **No issues found** |

Raw logs: `test-evidence/flutter-test.log`, `test-evidence/flutter-analyze.log`.

## 3. Test Inventory

| Layer | Location | Tests | Scope |
| --- | --- | ---: | --- |
| Unit | `test/unit/` | 71 | Models, error mapping, constants, controller logic |
| Widget | `test/widget/` | 37 | Auth gate, welcome/shell, explore, learn, progress, quiz, simulations, responsive layout |
| End-to-end | `test/integration/` | 3 | Guest journey, full completion + certificate, simulation recording |

Total: **111**.

> Post-merge note: after merging `main` (P4.02 refactor) into this branch, 3 `UserProfile` tests and 3 assertions in `models_test.dart` targeted APIs removed by the refactor. They were dropped (114 → 111). See BT-009 in `bug-tracking.md`.

### Unit coverage

- `models_test.dart` – JSON parsing, defaults, module unlock helpers, certificate data.
- `app_error_mapper_test.dart` – PostgREST/Auth/network/generic error translation.
- `app_constants_test.dart` – 80% passing score, preference keys, responsive widths.
- `app_controller_test.dart` – init, welcome, profile activation, module unlock/completion, quiz scoring, certificate, simulation recording, guest behaviour, error paths.

### Widget coverage

- `auth_gate_test.dart` – guard prompts, guest banner, login gating.
- `welcome_and_shell_test.dart` – onboarding, guest entry, bottom navigation.
- `explore_page_test.dart` – discovery counter, topic details, callback.
- `learn_page_test.dart` – module list, lock states, module reader.
- `progress_page_test.dart` – guest prompt, partial progress, certificate states.
- `quiz_screen_test.dart` – empty bank, module quiz, final assessment.
- `simulation_test.dart` – refractometer, planting sequence, diagnostic feedback.
- `responsive_layout_test.dart` – 320x568, 360x640, 1600x1000 without overflow.

### End-to-end coverage

- Guest explores a topic and reads a learning module.
- Authenticated user completes all five modules, earns a certificate (100%), sees 85% final score.
- Authenticated simulation attempt is recorded with the correct simulation type.

## 4. Requirement Mapping (P4.04–P4.09)

| Task | Evidence |
| --- | --- |
| P4.04 Unit tests | `test/unit/` (71 tests) |
| P4.05 Widget tests | `test/widget/` (37 tests) |
| P4.06 Integration tests | `test/integration/` (3 headless journeys) |
| P4.07 Test report | This document |
| P4.08 Bug tracking | `bug-tracking.md` |
| P4.09 Evidence | `test-evidence/` |

## 5. Test Harness Notes

- All Supabase-backed services are replaced with fakes (`test/helpers/fake_services.dart`), so no network or credentials are required.
- `MangroveScene` runs a repeating animation; tests use fixed-frame pumps (`settleFrames`) instead of `pumpAndSettle` to avoid timeouts.
- `integration_test/` was not used because `flutter test integration_test` requires a connected device. The same end-to-end journeys run headlessly from `test/integration/app_flow_test.dart`.

## 6. Known Limitations

- No live Supabase, SMTP, or certificate storage validation. See `manual-checklist.md`.
- No Android/iOS device execution; platform channels (secure storage, deep links) are not exercised.
- Visual regression is not covered; only layout/overflow assertions.

## 7. Gate Decision

GATE-2 Testing Ready: **PASSED** for the headless, fake-backed scope. Live-backend and on-device validation remain in the manual checklist.
