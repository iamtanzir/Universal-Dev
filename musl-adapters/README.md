# musl-adapters

Uses **upstream musl-libc** (do not fork it). This directory holds per-target
syscall glue for environments where the system libc is absent (wasm, bare
targets). On Linux and macOS, calls go to the system libc instead.

musl stays under its own license (MIT) with attribution preserved.
