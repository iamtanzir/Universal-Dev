# Android arm64 toolchain (Android NDK provisioned by the sandbox).
set(CMAKE_SYSTEM_NAME Android)
set(CMAKE_SYSTEM_VERSION 24)
set(CMAKE_SYSTEM_PROCESSOR aarch64)
set(CMAKE_ANDROID_ARCH_ABI arm64-v8a)
set(CMAKE_ANDROID_NDK $ENV{ANDROID_NDK_ROOT})
set(CMAKE_ANDROID_STL_TYPE c++_shared)
set(CMAKE_C_COMPILER clang)
set(CMAKE_CXX_COMPILER clang++)
