# macOS arm64 cross toolchain.
# REQUIRES macOS + Xcode SDK, on a sandboxed macOS runner. Not on your machine.
# .dmg and SIGNED installs still need macOS + Apple credentials.
set(CMAKE_SYSTEM_NAME Darwin)
set(CMAKE_SYSTEM_PROCESSOR arm64)
set(CMAKE_OSX_ARCHITECTURES arm64)
set(CMAKE_OSX_SYSROOT macosx)
set(CMAKE_C_COMPILER clang)
set(CMAKE_CXX_COMPILER clang++)
