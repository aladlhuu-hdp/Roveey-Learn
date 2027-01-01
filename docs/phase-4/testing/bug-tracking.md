# Phase 4 Bug Tracking (P4.08)

- **Project:** RooveyLearn
- **Date:** 2026-12-11, updated 2027-01-01
- **Scope:** Defects found while building and running the Phase 4 test suite.

## Summary

| Severity | Found | Fixed | Open |
| --- | ---: | ---: | ---: |
| High (product) | 2 | 2 | 0 |
| Medium (product) | 2 | 2 | 0 |
| Low (product) | 4 | 1 | 3 |
| High / Medium (test harness) | 7 | 7 | 0 |
| Low (lint) | 2 | 2 | 0 |

The fake-backed run of 2026-12-11 found no product defects. Running against a real Supabase backend found the product defects BT-010 to BT-017.

## Product defects (real backend)

| ID | Severity | Area | Description | Resolution | Status |
| --- | --- | --- | --- | --- | --- |
| BT-010 | High | Auth | With email confirmation on, sign-up returns no session, but the app treated the user as signed in. Every later RPC would be refused. | `register()` now stops and asks the user to confirm the email. | Fixed |
| BT-011 | High | Profile | The app selected `profiles.email`, a column that does not exist. The error was swallowed, so the profile table was never read and names came from auth metadata. | Removed the column from the query; email comes from the auth user. | Fixed |
| BT-012 | Medium | Auth | After sign-out the profile screen stayed open with the old user's data. | Return to the first screen after sign-out. | Fixed |
| BT-013 | Medium | Errors | Sign-in while offline showed the raw `ClientException` text, including the server URL. | Network errors are checked before `AuthException`. | Fixed |
| BT-014 | Low | Copy | Unconfirmed email was reported as a wrong password, and three screens said accounts are stored only on the device. | Corrected the messages. | Fixed |
| BT-015 | Low | UI | At 360 dp the home header breaks "ROOVEYLEARN" into "ROOVEYLEAR / N" (`test-evidence/emulator/05-sesi-dipulihkan.png`). | - | Open |
| BT-016 | Low | Auth | "Lupa kata sandi?" only shows a notice about local passwords; there is no reset flow. | - | Open |
| BT-017 | Low | Explore | Sign-out clears explored topics in memory but not in `SharedPreferences`, so they return on the next start (found by code reading, not reproduced). | - | Open |

## Test harness and lint defects (2026-12-11)

| ID | Severity | Area | Description | Resolution | Status |
| --- | --- | --- | --- | --- | --- |
| BT-001 | High | Integration | `flutter test integration_test` aborts with "No supported devices connected" on a machine without emulators. | Moved the suite to `test/integration/app_flow_test.dart` so it runs headlessly with `flutter test`. | Fixed |
| BT-002 | High | Integration | Bottom-nav tap after the module-completion loop hit an in-transition route overlay. | Added extra settle frames before the navigation tap. | Fixed |
| BT-003 | Medium | Widget | Quiz "Kirim Jawaban" / "Pertanyaan Berikutnya" not found because `ListView` builds lazily below the fold. | Scroll the target into view, `ensureVisible`, then tap. | Fixed |
| BT-004 | Medium | Widget | Certificate claim button found but its center was outside the 800x600 viewport, so the tap missed. | `ensureVisible` before tapping. | Fixed |
| BT-005 | Medium | Widget | Plantation reset test asserted feedback before scrolling to it; reset button then became unreachable. | Scroll to feedback, then scroll back to the reset button. | Fixed |
| BT-006 | Medium | Widget | Responsive test assumed the guest button/greeting were built at 320x568; lazy lists had not built them. | Scroll into view before asserting/tapping. | Fixed |
| BT-007 | Low | Lint | `prefer_const_declarations` in `app_controller_test.dart`. | Used `const` declaration. | Fixed |
| BT-008 | Low | Lint | `prefer_initializing_formals` in `AppController`, `LoginScreen`, `RegisterScreen`. | Converted to initializing formals; public parameter names preserved. | Fixed |
| BT-009 | High | Unit (merge) | After merging `main` (P4.02 refactor, `33d467f`) with the test suite (`6643a37`), `test/unit/models_test.dart` failed to compile: it referenced APIs the refactor removed as dead code (`QuizQuestion.question`/`answers`, `learningModules`, `UserProfile.toMap`/`fromMap`/`storageId`). `flutter analyze` reported 8 errors, and the shared test compiler crash also failed `app_flow_test.dart`. No code in `lib/` used these APIs. | Removed the 3 assertions and 3 `UserProfile` tests that covered the deleted APIs; `lib/` unchanged. Suite total 114 → 111. | Fixed |

## Notes

- BT-003 through BT-006 are test-automation issues, not runtime bugs; the widgets behaved correctly.
- `flutter analyze` now reports **No issues found**.
- The unit test for BT-014 asserted the old, wrong message and was updated with the fix.
- Re-run after BT-009: `flutter test` → 111 passed; `flutter analyze` → No issues found.
