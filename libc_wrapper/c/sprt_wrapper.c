#include <sprt/c/__sprt_stdio.h>
#include <sprt/c/__sprt_string.h>
#include <sprt/c/__sprt_stdlib.h>

#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

/* ── stdio ─────────────────────────────────────────────────────────────────── */
int sprt_printf(const char *fmt, ...) {
    va_list ap; va_start(ap, fmt);
    int r = vfprintf(stdout, fmt, ap);
    va_end(ap); return r;
}
int sprt_fprintf(void *stream, const char *fmt, ...) {
    va_list ap; va_start(ap, fmt);
    int r = vfprintf((FILE *)stream, fmt, ap);
    va_end(ap); return r;
}
int sprt_snprintf(char *buf, size_t cap, const char *fmt, ...) {
    va_list ap; va_start(ap, fmt);
    int r = vsnprintf(buf, cap, fmt, ap);
    va_end(ap); return r;
}
size_t sprt_fwrite(const void *ptr, size_t size, size_t n, void *stream) {
    return fwrite(ptr, size, n, (FILE *)stream);
}
size_t sprt_fread(void *ptr, size_t size, size_t n, void *stream) {
    return fread(ptr, size, n, (FILE *)stream);
}
int sprt_puts(const char *s) { return puts(s); }
int sprt_putchar(int c) { return putchar(c); }
int sprt_fflush(void *stream) { return fflush((FILE *)stream); }

/* ── string ────────────────────────────────────────────────────────────────── */
void *sprt_memcpy(void *d, const void *s, size_t n) { return memcpy(d, s, n); }
void *sprt_memmove(void *d, const void *s, size_t n) { return memmove(d, s, n); }
void *sprt_memset(void *d, int c, size_t n) { return memset(d, c, n); }
int   sprt_memcmp(const void *a, const void *b, size_t n) { return memcmp(a, b, n); }
size_t sprt_strlen(const char *s) { return strlen(s); }
int   sprt_strcmp(const char *a, const char *b) { return strcmp(a, b); }
int   sprt_strncmp(const char *a, const char *b, size_t n) { return strncmp(a, b, n); }
char *sprt_strcpy(char *d, const char *s) { return strcpy(d, s); }
char *sprt_strncpy(char *d, const char *s, size_t n) { return strncpy(d, s, n); }
char *sprt_strchr(const char *s, int c) { return strchr(s, c); }

/* ── allocator: wasm -> wasm_malloc, mimalloc if linked, else system ────────── */
#if defined(__wasm__)
extern void *wasm_malloc(size_t);
extern void *wasm_realloc(void *, size_t);
extern void  wasm_free(void *);
void *sprt_malloc(size_t n) { return wasm_malloc(n); }
void *sprt_calloc(size_t n, size_t z) { void *p = wasm_malloc(n * z); if (p) memset(p, 0, n * z); return p; }
void *sprt_realloc(void *p, size_t n) { return wasm_realloc(p, n); }
void  sprt_free(void *p) { wasm_free(p); }

#elif defined(SPRT_USE_MIMALLOC) && !defined(SPRT_FALLBACK_ALLOC)
extern void *mi_malloc(size_t);
extern void *mi_calloc(size_t, size_t);
extern void *mi_realloc(void *, size_t);
extern void  mi_free(void *);
void *sprt_malloc(size_t n) { return mi_malloc(n); }
void *sprt_calloc(size_t n, size_t z) { return mi_calloc(n, z); }
void *sprt_realloc(void *p, size_t n) { return mi_realloc(p, n); }
void  sprt_free(void *p) { mi_free(p); }

#else
void *sprt_malloc(size_t n) { return malloc(n); }
void *sprt_calloc(size_t n, size_t z) { return calloc(n, z); }
void *sprt_realloc(void *p, size_t n) { return realloc(p, n); }
void  sprt_free(void *p) { free(p); }
#endif

int   sprt_atexit(void (*fn)(void)) { return atexit(fn); }
void  sprt_exit(int code) { exit(code); }
char *sprt_getenv(const char *name) { return getenv(name); }
int   sprt_system(const char *cmd) { return system(cmd); }

/*
 * Mandatory, non-removable developer credit (GPL-3.0 + NOTICE).
 * Kept referenced so the string stays in every linked binary.
 */
const char *sprt_credit(void) {
    static const char notice[] =
        "Universal Dev - Developed by Tanzir Ahmed (https://github.com/iamtanzir) - GPL-3.0";
    return notice;
}
