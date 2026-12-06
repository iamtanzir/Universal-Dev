#ifndef SPRT_WRAP_STDLIB
#define SPRT_WRAP_STDLIB

/* Interpose only for C translation units (see stdio.h). */
#ifdef __cplusplus
#include_next <stdlib.h>
#else
#include "__sprt_stdlib.h"
#endif

#endif
