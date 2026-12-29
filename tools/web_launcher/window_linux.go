//go:build linux

package main

/*
#cgo pkg-config: gtk+-3.0 webkit2gtk-4.1
#include <gtk/gtk.h>
#include <webkit2/webkit2.h>
#include <stdlib.h>

static void on_destroy(GtkWidget *widget, gpointer data) {
    (void)widget;
    (void)data;
    gtk_main_quit();
}

static GtkWidget* on_create_new_window(
    WebKitWebView *web_view,
    WebKitNavigationAction *action,
    gpointer user_data
) {
    (void)web_view;
    (void)user_data;
    WebKitURIRequest *req = webkit_navigation_action_get_request(action);
    const gchar *uri = webkit_uri_request_get_uri(req);
    if (uri != NULL) {
        g_app_info_launch_default_for_uri(uri, NULL, NULL);
    }
    return NULL;
}

static void open_gtk_window(const char *url, const char *title, int width, int height) {
    gtk_init(NULL, NULL);

    GtkWidget *window = gtk_window_new(GTK_WINDOW_TOPLEVEL);
    gtk_window_set_title(GTK_WINDOW(window), title);
    gtk_window_set_default_size(GTK_WINDOW(window), width, height);
    gtk_window_set_position(GTK_WINDOW(window), GTK_WIN_POS_CENTER);
    g_signal_connect(window, "destroy", G_CALLBACK(on_destroy), NULL);

    WebKitWebView *webview = WEBKIT_WEB_VIEW(webkit_web_view_new());
    g_signal_connect(webview, "create", G_CALLBACK(on_create_new_window), NULL);

    WebKitSettings *settings = webkit_web_view_get_settings(webview);
    webkit_settings_set_enable_javascript(settings, TRUE);
    webkit_settings_set_enable_html5_local_storage(settings, TRUE);

    gtk_container_add(GTK_CONTAINER(window), GTK_WIDGET(webview));
    webkit_web_view_load_uri(webview, url);

    gtk_widget_show_all(window);
    gtk_main();
}
*/
import "C"
import (
	"os"
	"runtime"
	"unsafe"
)

func runStandaloneWindow(url string) error {
	runtime.LockOSThread()
	// 避免部分 Linux GPU/X11 驅動在 WebKitGTK 2.42+ 因 DMA-BUF 導致畫面空白或點擊無反應
	if os.Getenv("WEBKIT_DISABLE_DMABUF_RENDERER") == "" {
		_ = os.Setenv("WEBKIT_DISABLE_DMABUF_RENDERER", "1")
	}

	cURL := C.CString(url)
	defer C.free(unsafe.Pointer(cURL))
	cTitle := C.CString(appTitle)
	defer C.free(unsafe.Pointer(cTitle))

	C.open_gtk_window(cURL, cTitle, C.int(windowWidth), C.int(windowHeight))
	return nil
}
