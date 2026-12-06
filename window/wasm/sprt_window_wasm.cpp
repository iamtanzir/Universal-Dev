#include "../sprt_window.h"

#if defined(__EMSCRIPTEN__)
#include <emscripten.h>
#include <emscripten/html5.h>
#endif

namespace sprt::window {
namespace {

class WasmWindow final : public Window {
public:
    void show() override {}

    void set_title(const char *title) override {
#if defined(__EMSCRIPTEN__)
        EM_ASM({ document.title = UTF8ToString($0); }, title);
#else
        (void)title;
#endif
    }

    bool poll(Event &out) override {
        if (closed_) {
            out.type = Event::Close;
            return true;
        }
        return false;
    }

    void swap() override {}

private:
    bool closed_ = false;
};

} // namespace

Window *create(const char *title, unsigned width, unsigned height) {
#if defined(__EMSCRIPTEN__)
    emscripten_set_canvas_element_size("#canvas", static_cast<int>(width),
                                       static_cast<int>(height));
    EM_ASM({ document.title = UTF8ToString($0); }, title);
#else
    (void)title;
    (void)width;
    (void)height;
#endif
    return new WasmWindow();
}

} // namespace sprt::window
