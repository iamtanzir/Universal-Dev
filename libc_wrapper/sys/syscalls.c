/*
 * Syscall surface.
 * Hosted OSes forward to libc; bare / wasm targets route to core/wasm.
 * Deliberately small: per-OS bodies live in core/<os>/.
 */
#include <stddef.h>

#if defined(_WIN32)
#include <io.h>
int sprt_read(int fd, void *buf, unsigned n) { return _read(fd, buf, n); }
int sprt_write(int fd, const void *buf, unsigned n) { return _write(fd, buf, n); }

#elif defined(__wasm__)
extern int sprt_wasm_read(int, void *, unsigned);
extern int sprt_wasm_write(int, const void *, unsigned);
int sprt_read(int fd, void *buf, unsigned n) { return sprt_wasm_read(fd, buf, n); }
int sprt_write(int fd, const void *buf, unsigned n) { return sprt_wasm_write(fd, buf, n); }

#else
#include <unistd.h>
long sprt_read(int fd, void *buf, size_t n) { return (long)read(fd, buf, n); }
long sprt_write(int fd, const void *buf, size_t n) { return (long)write(fd, buf, n); }
#endif
