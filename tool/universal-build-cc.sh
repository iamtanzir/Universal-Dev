#!/usr/bin/env bash
# Universal Dev - C/C++ core builder.
# Builds NATIVE outputs for every target whose toolchain is provisioned, and
# ADDS a web/WASM output. Never web-only.
#
#   ./tool/universal-build-cc.sh [SRC] [OUT] [BUILD]
#
# Exits non-zero if any attempted target failed (no silent success).
set -uo pipefail

SRC="${1:-.}"
OUT="${2:-dist}"
BUILD="${3:-build}"

mkdir -p "$OUT" "$BUILD"

OK=()
FAILED=()
SKIPPED=()
LOGS=()

build_one() {
    local name="$1" tc="$2"
    local bdir="$BUILD/$name"

    if [ -n "$tc" ] && [ -f "$SRC/cmake/toolchains/$tc" ]; then
        :
    elif [ -n "$tc" ]; then
        SKIPPED+=("$name (missing $tc)")
        return 0
    fi

    local args=(-S "$SRC" -B "$bdir" -DCMAKE_BUILD_TYPE=Release)
    if [ -n "$tc" ]; then
        args+=("-DCMAKE_TOOLCHAIN_FILE=$SRC/cmake/toolchains/$tc")
    fi

    echo "== building $name"
    if cmake "${args[@]}" >"$bdir.log" 2>&1 \
       && cmake --build "$bdir" --config Release -j"$(nproc 2>/dev/null || echo 4)" >>"$bdir.log" 2>&1; then
        OK+=("$name")
    else
        FAILED+=("$name")
        LOGS+=("$bdir.log")
        echo "   FAILED: $name (see $bdir.log)"
    fi
}

build_one windows-x64   clang-x86_64-windows.cmake
build_one linux-x64     clang-x86_64-linux.cmake
build_one macos-arm64   clang-aarch64-darwin.cmake
build_one ios-arm64     clang-aarch64-ios.cmake
build_one android-arm64 clang-aarch64-android.cmake
build_one wasm          emscripten-wasm.cmake

echo
echo "Succeeded: ${OK[*]:-none}"
echo "Failed:    ${FAILED[*]:-none}"
echo "Skipped:   ${SKIPPED[*]:-none}"
echo "Native outputs are produced where toolchains exist; web/WASM is added, not web-only."
[ "${#FAILED[@]}" -eq 0 ]
