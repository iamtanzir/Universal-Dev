#include <cstddef>
#include <new>

/*
 * C++ dispatcher: routes global allocation to the sprt allocator.
 * The C++ standard library itself is upstream libc++ (not reimplemented here).
 */
extern "C" void *sprt_malloc(std::size_t);
extern "C" void  sprt_free(void *);

void *operator new(std::size_t n) {
    if (void *p = sprt_malloc(n)) return p;
    throw std::bad_alloc();
}
void *operator new[](std::size_t n) {
    if (void *p = sprt_malloc(n)) return p;
    throw std::bad_alloc();
}
void operator delete(void *p) noexcept { sprt_free(p); }
void operator delete[](void *p) noexcept { sprt_free(p); }
void operator delete(void *p, std::size_t) noexcept { sprt_free(p); }
void operator delete[](void *p, std::size_t) noexcept { sprt_free(p); }
