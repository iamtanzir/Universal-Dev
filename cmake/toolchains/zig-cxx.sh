#!/usr/bin/env sh
# Zig C++ cross driver for CMake (see zig-cc.cmake).
exec zig c++ -target "${ZIG_TARGET:-x86_64-linux-musl}" "$@"
