# Emscripten / WebAssembly toolchain (emscripten provisioned by the sandbox).
# WASM output is ADDED to native outputs, never web-only.
set(CMAKE_SYSTEM_NAME Emscripten)
set(CMAKE_C_COMPILER emcc)
set(CMAKE_CXX_COMPILER em++)
set(CMAKE_EXECUTABLE_SUFFIX ".js")
