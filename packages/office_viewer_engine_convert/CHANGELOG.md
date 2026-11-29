## Unreleased

* Desktop FFI plugin for macOS, Windows and Linux: the app bundles upstream's
  prebuilt Office Oxide v0.1.2 library (macOS universal dylib via CocoaPods;
  Windows/Linux x64 + arm64 via CMake `bundled_libraries`).
* Desktop loading tries the app-bundled library first, then the package's own
  copy (for `flutter test`).
* macOS library moved from `native/macos/arm64/lib/` to
  `macos/Libraries/liboffice_oxide.dylib` (universal arm64 + x86_64).
* `tool/fetch_desktop_oxide.sh` refreshes the desktop libraries;
  `native/PROVENANCE.md` records sources and checksums.
* Lower the SDK floor to Flutter `>=3.41.0` / Dart `>=3.11.0`.

## 0.1.0

* Initial release: `ConvertOfficeEngine` converts DOC / XLS / PPT to OOXML via
  Office Oxide FFI, then opens with `DartOfficeEngine` (`^0.1.1` for convert
  list/sheet layout fixes).
* Android arm64 + macOS arm64 + iOS XCFramework (device/sim dynamic prebuilds).
* iOS: `tool/build_ios_oxide.sh` builds a dynamic `OfficeOxide.xcframework`;
  Dart opens `OfficeOxide.framework/OfficeOxide`.
* View-only: temp convert path never overwrites the source file.
