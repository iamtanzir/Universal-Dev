#include "../sprt_window.h"

#include <gtk/gtk.h>

namespace sprt::window {
namespace {

class GtkWindow final : public Window {
public:
    GtkWindow(GtkWidget *window, GtkWidget *widget)
        : window_(window), widget_(widget) {
        g_signal_connect(window_, "destroy", G_CALLBACK(on_destroy), this);
    }

    void show() override { gtk_widget_show_all(window_); }

    void set_title(const char *title) override {
        gtk_window_set_title(GTK_WINDOW(window_), title);
    }

    bool poll(Event &out) override {
        while (gtk_events_pending()) {
            gtk_main_iteration_do(false);
        }
        if (closed_) {
            out.type = Event::Close;
            return true;
        }
        return false;
    }

    void swap() override {}

private:
    static void on_destroy(GtkWidget *, gpointer self) {
        static_cast<GtkWindow *>(self)->closed_ = true;
    }

    GtkWidget *window_;
    GtkWidget *widget_;
    bool closed_ = false;
};

} // namespace

Window *create(const char *title, unsigned width, unsigned height) {
    if (!gtk_init_check(nullptr, nullptr)) return nullptr;

    GtkWidget *window = gtk_window_new(GTK_WINDOW_TOPLEVEL);
    gtk_window_set_title(GTK_WINDOW(window), title);
    gtk_window_set_default_size(GTK_WINDOW(window),
                                static_cast<int>(width),
                                static_cast<int>(height));

    GtkWidget *label = gtk_label_new("Universal Dev");
    gtk_container_add(GTK_CONTAINER(window), label);

    return new GtkWindow(window, label);
}

} // namespace sprt::window
