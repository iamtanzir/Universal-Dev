#include "runtime_core.h"

/*
 * Declarations only: the per-OS translation unit linked for the current target
 * provides the bodies (core/<os>/runtime_core_<os>.cpp).
 *
 * Keeping this TU empty of definitions makes a missing platform implementation
 * a link error instead of a silent wrong one.
 */
namespace sprt::core {
namespace {
constexpr int kCoreApiVersion = 1;
}
int core_api_version() { return kCoreApiVersion; }
} // namespace sprt::core
