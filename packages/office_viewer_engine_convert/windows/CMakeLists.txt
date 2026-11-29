# Office Oxide prebuilt for Windows (FFI plugin). Nothing is compiled here; the
# DLL is bundled next to the app's .exe for Dart to load.
cmake_minimum_required(VERSION 3.14)

set(PROJECT_NAME "office_viewer_engine_convert")
project(${PROJECT_NAME} LANGUAGES CXX)

# Flutter passes FLUTTER_TARGET_PLATFORM (windows-x64 / windows-arm64);
# fall back to the generator platform for older tool versions.
if(FLUTTER_TARGET_PLATFORM STREQUAL "windows-arm64"
    OR CMAKE_GENERATOR_PLATFORM MATCHES "^(ARM64|arm64)$")
  set(OFFICE_OXIDE_ARCH "arm64")
else()
  set(OFFICE_OXIDE_ARCH "x64")
endif()

set(office_viewer_engine_convert_bundled_libraries
  "${CMAKE_CURRENT_SOURCE_DIR}/../native/windows/${OFFICE_OXIDE_ARCH}/lib/office_oxide.dll"
  PARENT_SCOPE
)
