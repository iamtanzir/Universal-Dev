/*
 * sprt core unit tests.
 *
 * A plain C test binary: no framework, no network. CHECK always evaluates
 * (unlike assert, which NDEBUG disables in Release builds).
 *
 * Built and run by CMake/CTest on the host:
 *   cmake -S . -B build && cmake --build build && ctest --test-dir build -C Release
 */
#include <stdio.h>
#include <string.h>

#include <sprt/c/__sprt_stdio.h>
#include <sprt/c/__sprt_stdlib.h>
#include <sprt/c/__sprt_string.h>

static int failures = 0;

#define CHECK(cond)                                                            \
    do {                                                                       \
        if (!(cond)) {                                                         \
            fprintf(stderr, "FAIL %s:%d: %s\n", __FILE__, __LINE__, #cond);     \
            failures++;                                                        \
        }                                                                      \
    } while (0)

static void test_allocator(void) {
    char *p = (char *)sprt_malloc(32);
    CHECK(p != NULL);
    if (p) {
        sprt_memset(p, 'a', 31);
        p[31] = '\0';
        CHECK(sprt_strlen(p) == 31);
        sprt_free(p);
    }

    int *zeroed = (int *)sprt_calloc(8, sizeof(int));
    CHECK(zeroed != NULL);
    if (zeroed) {
        for (int i = 0; i < 8; i++) CHECK(zeroed[i] == 0);
        sprt_free(zeroed);
    }

    char *r = (char *)sprt_malloc(8);
    CHECK(r != NULL);
    if (r) {
        sprt_strcpy(r, "abc");
        char *grown = (char *)sprt_realloc(r, 64);
        CHECK(grown != NULL);
        if (grown) {
            CHECK(sprt_strcmp(grown, "abc") == 0);
            sprt_free(grown);
        } else {
            sprt_free(r);
        }
    }
}

static void test_string(void) {
    char buf[16];
    sprt_strcpy(buf, "hello");
    CHECK(sprt_strlen(buf) == 5);
    CHECK(sprt_strcmp(buf, "hello") == 0);
    CHECK(sprt_strncmp(buf, "help", 3) == 0);
    CHECK(sprt_strchr(buf, 'l') != NULL);
    CHECK(sprt_strchr(buf, 'z') == NULL);

    char dst[8];
    sprt_memcpy(dst, "hi", 3);
    CHECK(sprt_strcmp(dst, "hi") == 0);

    char overlap[8] = "abcdef";
    sprt_memmove(overlap + 1, overlap, 5);
    CHECK(sprt_memcmp(overlap, "aabcde", 6) == 0);
}

static void test_stdio(void) {
    char sbuf[32];
    int n = sprt_snprintf(sbuf, sizeof sbuf, "%s-%d", "n", 42);
    CHECK(n == 4);
    CHECK(sprt_strcmp(sbuf, "n-42") == 0);

    n = sprt_snprintf(sbuf, 4, "%s", "truncated");
    CHECK(n == 9); /* snprintf returns the untruncated length */
    CHECK(sprt_strcmp(sbuf, "tru") == 0);
}

static void test_credit(void) {
    const char *credit = sprt_credit();
    CHECK(credit != NULL);
    if (!credit) return;
    CHECK(strstr(credit, "Tanzir Ahmed") != NULL);
    CHECK(strstr(credit, "github.com/iamtanzir") != NULL);
    CHECK(strstr(credit, "GPL-3.0") != NULL);
}

int main(void) {
    test_allocator();
    test_string();
    test_stdio();
    test_credit();

    if (failures) {
        fprintf(stderr, "%d check(s) failed\n", failures);
        return 1;
    }
    puts("sprt tests passed");
    return 0;
}
