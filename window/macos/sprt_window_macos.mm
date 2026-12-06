#import <Cocoa/Cocoa.h>

#include "../sprt_window.h"

namespace sprt::window {
namespace {

class MacWindow final : public Window {
public:
    explicit MacWindow(NSWindow *window) : window_(window) {}

    void show() override { [window_ makeKeyAndOrderFront:nil]; }

    void set_title(const char *title) override {
        [window_ setTitle:[NSString stringWithUTF8String:title]];
    }

    bool poll(Event &out) override {
        NSEvent *event = nil;
        while ((event = [NSApp nextEventMatchingMask:NSEventMaskAny
                                         untilDate:[NSDate distantPast]
                                            inMode:NSDefaultRunLoopMode
                                           dequeue:YES])) {
            [NSApp sendEvent:event];
        }
        if (closed_) {
            out.type = Event::Close;
            return true;
        }
        return false;
    }

    void swap() override {}

private:
    NSWindow *window_;
    bool closed_ = false;
};

} // namespace

Window *create(const char *title, unsigned width, unsigned height) {
    @autoreleasepool {
        [NSApplication sharedApplication];
        [NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];

        NSWindow *window = [[NSWindow alloc]
            initWithContentRect:NSMakeRect(0, 0, width, height)
                      styleMask:(NSWindowStyleMaskTitled | NSWindowStyleMaskClosable |
                                 NSWindowStyleMaskResizable)
                        backing:NSBackingStoreBuffered
                          defer:NO];
        [window setTitle:[NSString stringWithUTF8String:title]];
        [window center];

        return new MacWindow(window);
    }
}

} // namespace sprt::window
