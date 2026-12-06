#ifndef SPRT_WRAP_STDIO
#define SPRT_WRAP_STDIO

/*
 * Interpose only for C translation units.
 *
 * C++ code (e.g. libstdc++'s <cstdio>) includes <stdio.h> and expects the real
 * header; routing it through the sprt umbrella breaks the C++ standard library.
 * C++ users should include <sprt/cxx/...> or <sprt/c/__sprt_stdio.h> directly.
 */
#ifdef __cplusplus
#include_next <stdio.h>
#else
#include "__sprt_stdio.h"
#endif

#endif
