# Office Oxide prebuilt for Linux (FFI plugin). Nothing is compiled here; the
# shared library is bundled next to the app (lib/) for Dart to dlopen.
cmake_minimum_required(VERSION 3.10)

set(PROJECT_NAME "office_viewer_engine_convert")
project(${PROJECT_NAME} LANGUAGES CXX)

if(CMAKE_SYSTEM_PROCESSOR MATCHES "^(aarch64|arm64|ARM64)$")
  set(OFFICE_OXIDE_ARCH "arm64")
else()
  set(OFFICE_OXIDE_ARCH "x64")
endif()

set(office_viewer_engine_convert_bundled_libraries
  "${CMAKE_CURRENT_SOURCE_DIR}/../native/linux/${OFFICE_OXIDE_ARCH}/lib/liboffice_oxide.so"
  PARENT_SCOPE
)
