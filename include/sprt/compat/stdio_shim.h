#ifndef SPRT_COMPAT_STDIO_SHIM
#define SPRT_COMPAT_STDIO_SHIM

/*
 * For platform targets that have no POSIX-ish stdio to chain to.
 * Prefer #include_next; use this only when it cannot find a header.
 */
#define printf   sprt_printf
#define fprintf  sprt_fprintf
#define fwrite   sprt_fwrite
#define fread    sprt_fread
#define puts     sprt_puts
#define putchar  sprt_putchar
#define fflush   sprt_fflush

#endif /* SPRT_COMPAT_STDIO_SHIM */
