#include "../sprt_window.h"

#include <android/log.h>

namespace sprt::window {
namespace {

/*
 * Minimal stub: compiles in an NDK build but does not create a surface.
 * Wire android_native_app_glue (from the NDK samples) for a real ANativeWindow.
 */
class AndroidWindow final : public Window {
public:
    void show() override {}
    void set_title(const char *) override {}
    bool poll(Event &) override { return false; }
    void swap() override {}
};

} // namespace

Window *create(const char *, unsigned, unsigned) {
    __android_log_print(ANDROID_LOG_WARN, "sprt",
                        "window/android is a stub; wire android_native_app_glue for a real surface");
    return new AndroidWindow();
}

} // namespace sprt::window
