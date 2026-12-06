#ifndef SPRT_STRING_H
#define SPRT_STRING_H

#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

void   *sprt_memcpy(void *dst, const void *src, size_t n);
void   *sprt_memmove(void *dst, const void *src, size_t n);
void   *sprt_memset(void *dst, int c, size_t n);
int     sprt_memcmp(const void *a, const void *b, size_t n);
size_t  sprt_strlen(const char *s);
int     sprt_strcmp(const char *a, const char *b);
int     sprt_strncmp(const char *a, const char *b, size_t n);
char   *sprt_strcpy(char *dst, const char *src);
char   *sprt_strncpy(char *dst, const char *src, size_t n);
char   *sprt_strchr(const char *s, int c);

#ifdef __cplusplus
}
#endif

#if defined(_MSC_VER) && !defined(__clang__)
#include <string.h>
#else
#include_next <string.h>
#endif

#endif /* SPRT_STRING_H */
