#ifndef SPRT_WRAP_STRING
#define SPRT_WRAP_STRING

/* Interpose only for C translation units (see stdio.h). */
#ifdef __cplusplus
#include_next <string.h>
#else
#include "__sprt_string.h"
#endif

#endif
