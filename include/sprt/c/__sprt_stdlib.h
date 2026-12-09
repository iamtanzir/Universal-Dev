#ifndef SPRT_STDLIB_H
#define SPRT_STDLIB_H

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

void  *sprt_malloc(size_t n);
void  *sprt_calloc(size_t n, size_t size);
void  *sprt_realloc(void *p, size_t n);
void   sprt_free(void *p);
int    sprt_atexit(void (*fn)(void));
void   sprt_exit(int code);
char  *sprt_getenv(const char *name);
int    sprt_system(const char *cmd);

/* Mandatory developer credit embedded in the library. */
const char *sprt_credit(void);

#ifdef __cplusplus
}
#endif

#if defined(_MSC_VER) && !defined(__clang__)
#include <stdlib.h>
#else
#include_next <stdlib.h>
#endif

#endif /* SPRT_STDLIB_H */
