#include "../runtime_core.h"

#include <windows.h>

#include <cstdio>
#include <cstdlib>

namespace sprt::core {

void *alloc(std::size_t n) { return std::malloc(n); }
void  dealloc(void *p) { std::free(p); }
void *realloc(void *p, std::size_t n) { return std::realloc(p, n); }

unsigned long long time_ns() {
    LARGE_INTEGER freq{}, counter{};
    QueryPerformanceFrequency(&freq);
    QueryPerformanceCounter(&counter);
    return static_cast<unsigned long long>(
        static_cast<double>(counter.QuadPart) * 1e9 / static_cast<double>(freq.QuadPart));
}

void sleep_ms(unsigned long long ms) { Sleep(static_cast<DWORD>(ms)); }

void log(const char *level, const char *msg) {
    char buf[1024];
    _snprintf_s(buf, sizeof(buf), _TRUNCATE, "[%s] %s\n", level, msg);
    OutputDebugStringA(buf);
    std::fputs(buf, stderr);
}

} // namespace sprt::core
