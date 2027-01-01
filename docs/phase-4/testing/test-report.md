# Phase 4 Test Report (P4.07)

- **Project:** RooveyLearn
- **Date:** 2027-01-01 (replaces the fake-only run of 2026-12-11)
- **Gate:** GATE-2 Testing Ready
- **Status:** PASSED for the scope below; see "Not covered"

## 1. Environment

| Item | Value |
| --- | --- |
| Flutter / Dart | 3.47.9 (stable) / 3.13.7 |
| Backend | Supabase local stack (CLI 3.8.0): Postgres 17, Auth, PostgREST, all 6 repo migrations |
| Device | Android Emulator, Android 9 (API 28) x86_64, 720x1280 @ 320 dpi (360 dp wide) |
| Emulator mode | Software CPU emulation (host has no KVM), so timings are not performance data |

The hosted Supabase project was **not** used: the live tests create accounts and data.

## 2. Results

| Suite | Backend | Result | Evidence |
| --- | --- | --- | --- |
| `flutter analyze` | - | No issues found | `flutter-analyze.txt` |
| `flutter test` (unit 72, widget 38, headless E2E 3) | Fakes | **113 passed** (14 live tests skipped without credentials) | `flutter-test.txt` |
| `test/live/supabase_live_test.dart` | **Real Supabase** | **13 passed** | `live-supabase.txt` |
| `test/live/email_confirmation_live_test.dart` | **Real Supabase**, email confirmation on | **1 passed** | `live-email-confirmation.txt` |
| `supabase/tests/rls_verification.sql` | **Real Postgres** | **10/10 PASS** | `rls-verification.txt` |
| `integration_test/app_live_test.dart` | **Real Supabase, Android emulator** | **1 passed** | `emulator-test.txt`, `emulator/` |

## 3. Live coverage

Service level (production services, no fakes):

- Content for guests; answer key and private RPCs closed to guests.
- Sign-up with `profiles` trigger, duplicate email, wrong password, rename, sign-out.
- Email confirmation through the link in the delivered message.
- Sequential modules (`P0001`), module quiz at 80% (`P0004`), pre-test persistence.
- Final assessment prerequisite, 3-attempt limit (`P0003`), certificate issue, idempotency and public verification.
- Progress reload from a second client, all four simulation types, isolation between users, forged writes rejected.
- Unreachable server shows the connectivity message.

Emulator journey, driven through the UI with database assertions:

1. Register through the form; `profiles` row checked.
2. Complete a module without passing its quiz; server rejection shown.
3. Pass the quiz and complete all five modules.
4. Record a refractometer simulation.
5. Pass the final assessment; certificate row checked (score 100).
6. Rebuild the app; session and progress restored from the server.
7. Sign out, wrong password, correct password, progress still 100%.

The row written by the emulator run is in `emulator-database-result.txt`.

## 4. Requirement mapping

| Task | Evidence |
| --- | --- |
| P4.04 Unit tests | `test/unit/` (72) |
| P4.05 Widget tests | `test/widget/` (38) |
| P4.06 Integration tests | `integration_test/` (1, device), `test/live/` (14), `test/integration/` (3, fakes) |
| P4.07 Test report | This document |
| P4.08 Bug tracking | `bug-tracking.md` |
| P4.09 Regression | Full rerun after the fixes, `test-evidence/` |

## 5. Not covered

- The team's hosted Supabase project, including whether its schema matches the repo migrations and its real email delivery.
- Physical Android devices and Android versions other than 9.
- Session restore after the Android process is killed (step 6 rebuilds the app in the same process).
- Losing the connection midway through a quiz on the device.
- Three of the four simulations through the emulator UI (their database writes are covered at service level).
- Performance and accessibility (P4.10 to P4.13).

## 6. Gate decision

GATE-2 Testing Ready: **PASSED** for local Supabase and the Android emulator. Five product defects were fixed; the three open ones are low severity (`bug-tracking.md`).
