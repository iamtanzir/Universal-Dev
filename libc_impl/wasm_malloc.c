#ifdef __wasm__
#include <stddef.h>
#include <stdint.h>
#include <string.h>

/*
 * SKETCH allocator for WASM: first-fit free list.
 * NOT production hardened: no coalescing, no memory.grow, no thread safety.
 * Use mimalloc or dlmalloc for real workloads.
 */
typedef struct Block {
    size_t size;
    int free;
    struct Block *next;
} Block;

#define HDR ((size_t)sizeof(Block))

extern unsigned char __heap_base;

static Block *head = 0;
static unsigned char *brk = 0;

static size_t align8(size_t n) { return (n + 7u) & ~(size_t)7u; }

void *wasm_malloc(size_t n) {
    if (n == 0) return 0;
    n = align8(n);

    if (!head) {
        brk = &__heap_base;
        head = (Block *)brk;
        head->size = 0;
        head->free = 1;
        head->next = 0;
    }

    for (Block *b = head; b; b = b->next) {
        if (b->free && b->size >= n) {
            if (b->size >= n + HDR + 8) {
                Block *rest = (Block *)((unsigned char *)b + HDR + n);
                rest->size = b->size - n - HDR;
                rest->free = 1;
                rest->next = b->next;
                b->size = n;
                b->next = rest;
            }
            b->free = 0;
            return (unsigned char *)b + HDR;
        }
    }

    Block *b = (Block *)brk;
    b->size = n;
    b->free = 0;
    b->next = 0;
    if (!head) head = b;
    else {
        Block *t = head;
        while (t->next) t = t->next;
        t->next = b;
    }
    brk += HDR + n;
    return (unsigned char *)b + HDR;
}

void wasm_free(void *p) {
    if (!p) return;
    ((Block *)((unsigned char *)p - HDR))->free = 1; /* no coalescing (sketch) */
}

void *wasm_realloc(void *p, size_t n) {
    if (!p) return wasm_malloc(n);
    if (n == 0) { wasm_free(p); return 0; }
    Block *b = (Block *)((unsigned char *)p - HDR);
    size_t old = b->size;
    void *np = wasm_malloc(n);
    if (!np) return 0;
    memcpy(np, p, old < n ? old : n);
    wasm_free(p);
    return np;
}
#endif /* __wasm__ */
