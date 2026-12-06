#ifndef SPRT_STDIO_H
#define SPRT_STDIO_H

#include <sprt/runtime/__sprt_types.h>

#ifdef __cplusplus
extern "C" {
#endif

int    sprt_printf(const char *fmt, ...);
int    sprt_fprintf(void *stream, const char *fmt, ...);
int    sprt_snprintf(char *buf, size_t cap, const char *fmt, ...);
size_t sprt_fwrite(const void *ptr, size_t size, size_t n, void *stream);
size_t sprt_fread(void *ptr, size_t size, size_t n, void *stream);
int    sprt_puts(const char *s);
int    sprt_putchar(int c);
int    sprt_fflush(void *stream);

#ifdef __cplusplus
}
#endif

/* Chain to the platform header. Requires -idirafter include_libc.
   MSVC has no #include_next: it includes the CRT header directly. */
#if defined(_MSC_VER) && !defined(__clang__)
#include <stdio.h>
#else
#include_next <stdio.h>
#endif

#endif /* SPRT_STDIO_H */
