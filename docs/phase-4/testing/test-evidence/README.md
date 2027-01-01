# Test Evidence (P4.09)

| File | Description |
| --- | --- |
| `flutter-analyze.txt` | Static analysis |
| `flutter-test.txt` | Unit, widget and headless E2E with fakes |
| `live-supabase.txt` | Production services against real Supabase |
| `live-email-confirmation.txt` | Sign-up with email confirmation on |
| `rls-verification.txt` | RLS and RPC suite on real Postgres |
| `emulator-test.txt` | Full UI journey on the Android emulator |
| `emulator-database-result.txt` | Row left in the database by the emulator run |
| `emulator/` | Screenshots taken during the emulator run |

Logs are `.txt` because `*.log` is ignored by Git.

## Reproduce

Requires Docker, Node.js and an Android emulator.

1. Start Supabase from the repository root. `supabase init` adds `supabase/config.*`; the migrations are applied on start.

```bash
npx supabase init
```

```bash
npx supabase start
```

2. Create `env.json` with `SUPABASE_URL` = `http://127.0.0.1:54321` and the printed anon key, then run the live tests.

```bash
flutter test test/live --dart-define-from-file=env.json
```

3. For the emulator, set `SUPABASE_URL` to `http://10.0.2.2:54321`. On an emulator without hardware acceleration also add `"LIVE_TEST_WAIT_SECONDS": 300`.

```bash
flutter test integration_test --dart-define-from-file=env.json
```

The email confirmation test needs a backend with `auth.email.enable_confirmations = true` and `MAILPIT_URL` in the same file; otherwise it is skipped.

Live tests create accounts, so they refuse a non-local backend unless `LIVE_TEST_ALLOW_REMOTE` is `true`. Use that only with a staging project.
