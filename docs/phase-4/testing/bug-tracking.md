# Phase 4 Bug Tracking (P4.08)

- **Project:** RooveyLearn
- **Date:** 2026-12-11
- **Scope:** Defects found while building and running the Phase 4 test suite.

## Summary

| Severity | Found | Fixed | Open |
| --- | ---: | ---: | ---: |
| Critical (product) | 0 | 0 | 0 |
| High (test harness) | 3 | 3 | 0 |
| Medium (test harness) | 4 | 4 | 0 |
| Low (lint) | 5 | 5 | 0 |

No product defects were discovered. All issues below were in the test harness or carried pre-existing lint debt.

## Defects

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
- Re-run after BT-009: `flutter test` → 111 passed; `flutter analyze` → No issues found.
