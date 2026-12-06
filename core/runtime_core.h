#pragma once
#include <cstddef>

namespace sprt::core {

void *alloc(std::size_t n);
void  dealloc(void *p);
void *realloc(void *p, std::size_t n);

unsigned long long time_ns();
void sleep_ms(unsigned long long ms);

void log(const char *level, const char *msg);

} // namespace sprt::core
