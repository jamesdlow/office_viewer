# Desktop Office Oxide libraries

- Upstream: https://github.com/yfedoseev/office_oxide
- Tag: `v0.1.2` — prebuilt `native-<os>-<arch>` release archives (the shared
  library from each; static libs and headers are not vendored)
- Refreshed by: `tool/fetch_desktop_oxide.sh`
- License: MIT OR Apache-2.0 (see package THIRD_PARTY_LICENSES.md)

| File | From | SHA-256 |
|---|---|---|
| `native/linux/x64/lib/liboffice_oxide.so` | `native-linux-x86_64.tar.gz` | `6f4c425b42b303d9627999e73b03d814e087f73bbcd0180aebc2d0a16a5dfa01` |
| `native/linux/arm64/lib/liboffice_oxide.so` | `native-linux-aarch64.tar.gz` | `9c5ef9a82121c54d2b08a822b8cc1ad5e875c9e8f39a773eb91e178addde0193` |
| `native/windows/x64/lib/office_oxide.dll` | `native-windows-x86_64.zip` | `0617043330e243a69886536f2ca0c1772c3eb381e024febbc537013081e084d1` |
| `native/windows/arm64/lib/office_oxide.dll` | `native-windows-aarch64.zip` | `b7be672e32d8d2629f727281e814807919cd1f2d30cf26232e3973bb7472569e` |
| `macos/Libraries/liboffice_oxide.dylib` | `native-macos-aarch64.tar.gz` + `native-macos-x86_64.tar.gz`, `lipo`'d, id `@rpath/liboffice_oxide.dylib`, ad-hoc signed | `1ba80259f9c4728cc34bc9cb0a56ba706e8083674fb5d367f0b8c2294cfc4a59` |

The universal macOS library's arm64 slice is the one previously checked in at
`native/macos/arm64/lib/` (built by upstream CI); its x86_64 slice is from the
v0.1.2 `native-macos-x86_64` archive.

How each platform loads it:

- **macOS** — the plugin podspec vendors the dylib; CocoaPods embeds it in the
  app's `Contents/Frameworks`. Dart opens `@rpath/liboffice_oxide.dylib`.
- **Windows** — `windows/CMakeLists.txt` bundles the DLL next to the `.exe`.
  Dart opens `office_oxide.dll`.
- **Linux** — `linux/CMakeLists.txt` bundles the `.so` into the app's `lib/`.
  Dart opens `liboffice_oxide.so`.
- **`flutter test` / `dart run`** (no app bundle) — Dart falls back to the
  package's own copy at the paths above.
