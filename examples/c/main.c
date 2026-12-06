#include <stdio.h>
#include <string.h>
#include <stdlib.h>

/*
 * Sample user code for the C/C++ core.
 *
 * It is deliberately ordinary: <stdio.h>, <string.h>, <stdlib.h> come from the
 * sprt umbrella headers, which chain to the platform libc with #include_next.
 * The same source compiles for Windows, Linux, macOS, Android, iOS and WASM.
 *
 * NOT a web app. Native artifacts are produced; the web/WASM target is added,
 * never web-only.
 */
int main(void) {
    const char *msg = "Universal Dev: one code, native + web, not web-only.";
    char *copy = (char *)malloc(strlen(msg) + 1);
    if (copy) {
        strcpy(copy, msg);
        puts(copy);
        free(copy);
    }
    return 0;
}
