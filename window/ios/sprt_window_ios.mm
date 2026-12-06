#import <UIKit/UIKit.h>

#include "../sprt_window.h"

@interface SprtViewController : UIViewController
@end

@implementation SprtViewController
- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor systemBackgroundColor];

    UILabel *label = [[UILabel alloc] initWithFrame:self.view.bounds];
    label.text = @"Universal Dev";
    label.textAlignment = NSTextAlignmentCenter;
    label.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [self.view addSubview:label];
}
@end

namespace sprt::window {
namespace {

class IosWindow final : public Window {
public:
    IosWindow(UIWindow *window) : window_(window) {}
    void show() override { [window_ makeKeyAndVisible]; }
    void set_title(const char *) override {}
    bool poll(Event &) override { return false; }
    void swap() override {}

private:
    UIWindow *window_;
};

} // namespace

Window *create(const char *, unsigned, unsigned) {
    UIWindow *window = [[UIWindow alloc] init];
    window.rootViewController = [[SprtViewController alloc] init];
    return new IosWindow(window);
}

} // namespace sprt::window
