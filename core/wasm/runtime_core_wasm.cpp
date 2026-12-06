#include "../runtime_core.h"

#include <cstddef>
#include <cstdio>
#include <ctime>

#if defined(__EMSCRIPTEN__)
#include <emscripten/emscripten.h>
#endif

extern "C" void *wasm_malloc(size_t);
extern "C" void *wasm_realloc(void *, size_t);
extern "C" void  wasm_free(void *);

namespace sprt::core {

void *alloc(std::size_t n) { return wasm_malloc(n); }
void  dealloc(void *p) { wasm_free(p); }
void *realloc(void *p, std::size_t n) { return wasm_realloc(p, n); }

unsigned long long time_ns() {
#if defined(__EMSCRIPTEN__)
    return static_cast<unsigned long long>(emscripten_get_now() * 1e6);
#else
    return static_cast<unsigned long long>(std::clock()) *
           (1000000000ull / CLOCKS_PER_SEC);
#endif
}

void sleep_ms(unsigned long long ms) {
#if defined(__EMSCRIPTEN__)
    emscripten_sleep(static_cast<unsigned>(ms)); /* needs -sASYNCIFY */
#else
    (void)ms;
#endif
}

void log(const char *level, const char *msg) {
    std::printf("[%s] %s\n", level, msg);
}

} // namespace sprt::core
