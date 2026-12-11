# Test Evidence (P4.09)

Artifacts for GATE-2.

| File | Description |
| --- | --- |
| `flutter-test.log` | Full `flutter test --reporter expanded` output (111 passed). |
| `flutter-analyze.log` | Full `flutter analyze` output (no issues). |

## Reproduce

From the repository root:

```bash
flutter pub get
flutter test --reporter expanded
flutter analyze
```

Expected: all tests pass and analysis reports no issues.

## Composition

- Unit: `test/unit/` – 71 tests.
- Widget: `test/widget/` – 37 tests.
- End-to-end (headless): `test/integration/` – 3 tests.

See `../test-report.md` and `../bug-tracking.md` for details. Manual checks are in `../manual-checklist.md`.
