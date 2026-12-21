cmake_minimum_required(VERSION 3.22)
project(universal_dev VERSION 2.0.0 LANGUAGES C CXX)

# ─────────────────────────────── options ─────────────────────────────────────
option(SPRT_USE_MIMALLOC            "Link mimalloc allocator"                    OFF)
option(SPRT_ENABLE_WASM             "Allow WebAssembly build"                    ON)
option(SPRT_ENABLE_WINDOW           "Build windowing layer"                      ON)
option(SPRT_UMBRELLA_HEADERS        "Install sprt umbrella headers before system" OFF)
option(SPRT_ENABLE_OPTIONAL_NUB     "Optional NUB adapter (verify first)"        OFF)
option(SPRT_ENABLE_OPTIONAL_STACKYARD "Optional Stackyard adapter (verify first)" OFF)

set(CMAKE_C_STANDARD 11)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)
set(CMAKE_EXPORT_COMPILE_COMMANDS ON)

if(NOT CMAKE_BUILD_TYPE AND NOT CMAKE_CONFIGURATION_TYPES)
  set(CMAKE_BUILD_TYPE Release CACHE STRING "" FORCE)
endif()

# ─────────────────────────────── library ─────────────────────────────────────
add_library(sprt STATIC
  libc_wrapper/c/sprt_wrapper.c
  libc_wrapper/cxx/sprt_wrapper.cpp
  libc_wrapper/sys/syscalls.c
  core/runtime_core.cpp
  libc_impl/wasm_malloc.c
)

target_include_directories(sprt PUBLIC
  ${CMAKE_CURRENT_SOURCE_DIR}/include
  ${CMAKE_CURRENT_SOURCE_DIR}/include/sprt
)

# Platform headers are searched AFTER the umbrella headers but BEFORE system
# headers only where a platform has no system libc. On hosted OSes the system
# libc wins, which is what #include_next is for.
target_include_directories(sprt SYSTEM PUBLIC
  ${CMAKE_CURRENT_SOURCE_DIR}/include_libc
)
if(NOT MSVC)
  target_compile_options(sprt PUBLIC -idirafter ${CMAKE_CURRENT_SOURCE_DIR}/include_libc)
endif()

if(SPRT_UMBRELLA_HEADERS)
  # MSVC has no #include_next, so the umbrella chain cannot work there.
  if(MSVC AND NOT CMAKE_C_COMPILER_ID MATCHES "Clang")
    message(WARNING "SPRT_UMBRELLA_HEADERS forced OFF: MSVC has no #include_next. Use clang-cl or leave it off.")
    set(SPRT_UMBRELLA_HEADERS OFF)
  endif()
endif()

if(SPRT_UMBRELLA_HEADERS)
  target_include_directories(sprt BEFORE PUBLIC
    ${CMAKE_CURRENT_SOURCE_DIR}/include/sprt/c
    ${CMAKE_CURRENT_SOURCE_DIR}/include/sprt/cxx
  )
endif()

if(SPRT_USE_MIMALLOC)
  include(${CMAKE_CURRENT_SOURCE_DIR}/libc_impl/mimalloc.cmake)
endif()

# ─────────────────────────── per-OS core / window ────────────────────────────
if(WIN32)
  target_sources(sprt PRIVATE core/windows/runtime_core_windows.cpp)
  if(SPRT_ENABLE_WINDOW)
    target_sources(sprt PRIVATE window/windows/sprt_window_windows.cpp)
    target_link_libraries(sprt PUBLIC user32 gdi32)
  endif()

elseif(APPLE AND CMAKE_SYSTEM_NAME STREQUAL "iOS")
  target_sources(sprt PRIVATE core/darwin/runtime_core_darwin.cpp)
  if(SPRT_ENABLE_WINDOW)
    enable_language(OBJCXX)
    target_sources(sprt PRIVATE window/ios/sprt_window_ios.mm)
    target_link_libraries(sprt PUBLIC "-framework UIKit" "-framework QuartzCore")
  endif()

elseif(APPLE)
  target_sources(sprt PRIVATE core/darwin/runtime_core_darwin.cpp)
  if(SPRT_ENABLE_WINDOW)
    enable_language(OBJCXX)
    target_sources(sprt PRIVATE window/macos/sprt_window_macos.mm)
    target_link_libraries(sprt PUBLIC "-framework Cocoa" "-framework AppKit")
  endif()

elseif(ANDROID)
  target_sources(sprt PRIVATE core/android/runtime_core_android.cpp)
  if(SPRT_ENABLE_WINDOW)
    target_sources(sprt PRIVATE window/android/sprt_window_android.cpp)
    target_link_libraries(sprt PUBLIC android log)
  endif()

elseif(EMSCRIPTEN)
  target_sources(sprt PRIVATE core/wasm/runtime_core_wasm.cpp)
  if(SPRT_ENABLE_WINDOW)
    target_sources(sprt PRIVATE window/wasm/sprt_window_wasm.cpp)
  endif()

elseif(UNIX)
  target_sources(sprt PRIVATE core/linux/runtime_core_linux.cpp)
  if(SPRT_ENABLE_WINDOW)
    target_sources(sprt PRIVATE window/linux/sprt_window_linux.cpp)
    find_package(PkgConfig REQUIRED)
    pkg_check_modules(GTK3 REQUIRED IMPORTED_TARGET gtk+-3.0)
    target_link_libraries(sprt PUBLIC PkgConfig::GTK3)
  endif()
endif()

# ─────────────────────────────── sample app ──────────────────────────────────
add_executable(app examples/c/main.c)
target_link_libraries(app PRIVATE sprt)

# ─────────────────────────────── unit tests ─────────────────────────────────
enable_testing()
add_executable(sprt_test tests/c/sprt_test.c)
target_link_libraries(sprt_test PRIVATE sprt)
add_test(NAME sprt_test COMMAND sprt_test)

# ─────────────────────── optional adapters (default OFF) ─────────────────────
# Never core. Never claimed. Enable only after verifying purpose/API/license.
if(SPRT_ENABLE_OPTIONAL_NUB)
  message(WARNING "NUB optional: verify purpose/API/license first. NOT required. NOT claimed integration.")
endif()
if(SPRT_ENABLE_OPTIONAL_STACKYARD)
  message(WARNING "Stackyard optional: verify purpose/API/license first. NOT required. NOT claimed integration.")
endif()

install(TARGETS app RUNTIME DESTINATION bin)
