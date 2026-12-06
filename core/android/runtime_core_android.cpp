#include "../runtime_core.h"

#include <android/log.h>

#include <chrono>
#include <cstdlib>
#include <ctime>
#include <thread>

namespace sprt::core {

void *alloc(std::size_t n) { return std::malloc(n); }
void  dealloc(void *p) { std::free(p); }
void *realloc(void *p, std::size_t n) { return std::realloc(p, n); }

unsigned long long time_ns() {
    timespec ts{};
    clock_gettime(CLOCK_MONOTONIC, &ts);
    return static_cast<unsigned long long>(ts.tv_sec) * 1000000000ull +
           static_cast<unsigned long long>(ts.tv_nsec);
}

void sleep_ms(unsigned long long ms) {
    std::this_thread::sleep_for(std::chrono::milliseconds(ms));
}

void log(const char *level, const char *msg) {
    __android_log_print(ANDROID_LOG_INFO, "sprt", "[%s] %s", level, msg);
}

} // namespace sprt::core
