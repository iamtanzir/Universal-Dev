#pragma once

namespace sprt::window {

struct Event {
    enum Type { None, Close, Resize, Key, Mouse } type = None;
    int x = 0, y = 0;
    unsigned w = 0, h = 0;
    int key = 0;
};

class Window {
public:
    virtual ~Window() = default;
    virtual void show() = 0;
    virtual void set_title(const char *title) = 0;
    virtual bool poll(Event &out) = 0;
    virtual void swap() = 0;
};

/**
 * Creates the platform window. Implemented once per target in
 * window/<os>/sprt_window_<os>.*; only one is linked at a time.
 */
Window *create(const char *title, unsigned width, unsigned height);

} // namespace sprt::window
