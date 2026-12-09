#include <stdio.h>
#include <string.h>
#include <stdlib.h>

#include <sprt/c/__sprt_stdlib.h>

/*
 * Sample user code for the C/C++ core.
 *
 * It is deliberately ordinary: <stdio.h>, <string.h>, <stdlib.h> come from the
 * sprt umbrella headers, which chain to the platform libc with #include_next.
 * The same source compiles for Windows, Linux, macOS, Android, iOS and WASM.
 *
 * Native + web output, never web-only.
 */
int main(void) {
    const char *msg = "Universal Dev: one code, native + web, not web-only.";
    char *copy = (char *)malloc(strlen(msg) + 1);
    if (copy) {
        strcpy(copy, msg);
        puts(copy);
        free(copy);
    }

    /* The credit is embedded in the library; keep it printed too. */
    puts(sprt_credit());
    return 0;
}
