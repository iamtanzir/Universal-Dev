#include "sprt_window.h"

#include <windows.h>

namespace sprt::window {
namespace {

constexpr wchar_t kClassName[] = L"SprtWindow";

LRESULT CALLBACK WindowProc(HWND hwnd, UINT msg, WPARAM wparam, LPARAM lparam) {
    switch (msg) {
    case WM_CLOSE:
        DestroyWindow(hwnd);
        return 0;
    case WM_DESTROY:
        PostQuitMessage(0);
        return 0;
    default:
        return DefWindowProcW(hwnd, msg, wparam, lparam);
    }
}

class WinWindow final : public Window {
public:
    explicit WinWindow(HWND hwnd) : hwnd_(hwnd) {}

    void show() override { ShowWindow(hwnd_, SW_SHOW); }
    void set_title(const char *title) override { SetWindowTextA(hwnd_, title); }
    void swap() override { UpdateWindow(hwnd_); }

    bool poll(Event &out) override {
        MSG msg;
        while (PeekMessageW(&msg, nullptr, 0, 0, PM_REMOVE)) {
            if (msg.message == WM_QUIT) {
                closed_ = true;
                continue;
            }
            TranslateMessage(&msg);
            DispatchMessageW(&msg);
        }
        if (closed_) {
            out.type = Event::Close;
            return true;
        }
        return false;
    }

private:
    HWND hwnd_;
    bool closed_ = false;
};

} // namespace

Window *create(const char *title, unsigned width, unsigned height) {
    HINSTANCE instance = GetModuleHandleW(nullptr);

    WNDCLASSW wc{};
    wc.lpfnWndProc = WindowProc;
    wc.hInstance = instance;
    wc.lpszClassName = kClassName;
    wc.hCursor = LoadCursor(nullptr, IDC_ARROW);
    RegisterClassW(&wc);

    HWND hwnd = CreateWindowExW(0, kClassName, L"Universal Dev", WS_OVERLAPPEDWINDOW,
                               CW_USEDEFAULT, CW_USEDEFAULT,
                               static_cast<int>(width), static_cast<int>(height),
                               nullptr, nullptr, instance, nullptr);
    if (!hwnd) return nullptr;

    SetWindowTextA(hwnd, title);
    return new WinWindow(hwnd);
}

} // namespace sprt::window
