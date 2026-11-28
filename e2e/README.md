# End-to-end tests

This project is Flutter/mobile, not a web app — Playwright does not apply.

| Path | What |
| --- | --- |
| `test/e2e_flows_test.dart` | Host flow specs (FakeOfficeEngine) — same cases as `e2e/f01_controller_flows_test.dart` |
| `example_app/integration_test/viewer_smoke_test.dart` | Device smoke (F01–F05) against the Leafpane host: Word / Excel / PDF / PowerPoint samples, part switch, zoom buttons |
| `example_app/test/fake_fallback_banner_test.dart` | F01-N1 Leafpane chrome with `FakeOfficeEngine` |

The pub sample in `example/` has no tests; device smoke runs against `example_app/`.

```bash
# Host
flutter test test/

# Android or iOS device
cd example_app && flutter test integration_test/viewer_smoke_test.dart -d <device-id>
```
