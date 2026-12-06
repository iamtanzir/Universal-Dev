# iOS arm64 cross toolchain.
# REQUIRES macOS + Xcode SDK, and Apple signing for a signed .ipa
# (sandboxed macOS runner). Not on your machine.
set(CMAKE_SYSTEM_NAME iOS)
set(CMAKE_SYSTEM_PROCESSOR arm64)
set(CMAKE_OSX_ARCHITECTURES arm64)
set(CMAKE_OSX_SYSROOT iphoneos)
set(CMAKE_C_COMPILER clang)
set(CMAKE_CXX_COMPILER clang++)
set(CMAKE_XCODE_ATTRIBUTE_CODE_SIGNING_REQUIRED YES)
