# Zig as a unifying C/C++ cross driver.
#   -DCMAKE_TOOLCHAIN_FILE=cmake/toolchains/zig-cc.cmake -DZIG_TARGET=x86_64-windows-gnu
#
# Wrapper scripts are used instead of CMAKE_C_COMPILER_ARG1 (which is not a
# stable public interface).
#
# zig can cross-compile C/C++ for many targets including wasm, but it cannot
# sign or notarize Apple outputs: .ipa/.dmg and signed installs still need
# macOS + Apple credentials.
set(ZIG_TARGET "x86_64-linux-musl" CACHE STRING "zig target triple")
get_filename_component(_sprt_tc_dir "${CMAKE_CURRENT_LIST_FILE}" DIRECTORY)

set(ENV{ZIG_TARGET} "${ZIG_TARGET}")
set(CMAKE_C_COMPILER   "${_sprt_tc_dir}/zig-cc.sh")
set(CMAKE_CXX_COMPILER "${_sprt_tc_dir}/zig-cxx.sh")
