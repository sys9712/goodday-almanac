//go:build darwin

package main

/*
#cgo CFLAGS: -x objective-c
#cgo LDFLAGS: -framework Cocoa -framework WebKit
#import <Cocoa/Cocoa.h>
#import <WebKit/WebKit.h>
#include <stdlib.h>

@interface GoodDayAppDelegate : NSObject <NSApplicationDelegate, NSWindowDelegate, WKUIDelegate>
@property (strong, nonatomic) NSWindow *window;
@property (strong, nonatomic) WKWebView *webView;
@property (copy, nonatomic) NSString *initialURL;
@property (copy, nonatomic) NSString *windowTitle;
@property (assign, nonatomic) int winW;
@property (assign, nonatomic) int winH;
@end

@implementation GoodDayAppDelegate
- (void)setupMainMenu {
    NSMenu *menubar = [[NSMenu alloc] init];
    NSMenuItem *appMenuItem = [[NSMenuItem alloc] init];
    [menubar addItem:appMenuItem];
    NSMenu *appMenu = [[NSMenu alloc] init];
    [appMenu addItemWithTitle:@"結束視窗" action:@selector(terminate:) keyEquivalent:@"q"];
    [appMenuItem setSubmenu:appMenu];

    NSMenuItem *editMenuItem = [[NSMenuItem alloc] init];
    [menubar addItem:editMenuItem];
    NSMenu *editMenu = [[NSMenu alloc] initWithTitle:@"編輯"];
    [editMenu addItemWithTitle:@"剪下" action:@selector(cut:) keyEquivalent:@"x"];
    [editMenu addItemWithTitle:@"拷貝" action:@selector(copy:) keyEquivalent:@"c"];
    [editMenu addItemWithTitle:@"貼上" action:@selector(paste:) keyEquivalent:@"v"];
    [editMenu addItemWithTitle:@"全選" action:@selector(selectAll:) keyEquivalent:@"a"];
    [editMenuItem setSubmenu:editMenu];

    [NSApp setMainMenu:menubar];
}

- (void)applicationDidFinishLaunching:(NSNotification *)notification {
    [self setupMainMenu];

    NSRect frame = NSMakeRect(0, 0, self.winW, self.winH);
    NSWindowStyleMask mask = NSWindowStyleMaskTitled |
                             NSWindowStyleMaskClosable |
                             NSWindowStyleMaskMiniaturizable |
                             NSWindowStyleMaskResizable;
    self.window = [[NSWindow alloc] initWithContentRect:frame
                                              styleMask:mask
                                                backing:NSBackingStoreBuffered
                                                  defer:NO];
    [self.window setTitle:self.windowTitle];
    [self.window setDelegate:self];
    [self.window center];

    WKWebViewConfiguration *config = [[WKWebViewConfiguration alloc] init];
    self.webView = [[WKWebView alloc] initWithFrame:[[self.window contentView] bounds]
                                      configuration:config];
    [self.webView setUIDelegate:self];
    [self.webView setAutoresizingMask:NSViewWidthSizable | NSViewHeightSizable];
    [self.window setContentView:self.webView];

    NSURL *nsUrl = [NSURL URLWithString:self.initialURL];
    if (nsUrl != nil) {
        [self.webView loadRequest:[NSURLRequest requestWithURL:nsUrl]];
    }

    [self.window makeKeyAndOrderFront:nil];
    [NSApp activateIgnoringOtherApps:YES];
}

- (BOOL)applicationShouldTerminateAfterLastWindowClosed:(NSApplication *)sender {
    return YES;
}

- (WKWebView *)webView:(WKWebView *)webView
    createWebViewWithConfiguration:(WKWebViewConfiguration *)configuration
               forNavigationAction:(WKNavigationAction *)navigationAction
                    windowFeatures:(WKWindowFeatures *)windowFeatures {
    NSURL *targetURL = navigationAction.request.URL;
    if (targetURL != nil) {
        [[NSWorkspace sharedWorkspace] openURL:targetURL];
    }
    return nil;
}
@end

static void open_macos_window(const char *url, const char *title, int width, int height) {
    @autoreleasepool {
        NSApplication *app = [NSApplication sharedApplication];
        // 子行程切換為一般視窗模式，取得焦點與系統剪貼簿快速鍵；關閉視窗後常駐 Tray 仍留在選單列
        [app setActivationPolicy:NSApplicationActivationPolicyRegular];

        GoodDayAppDelegate *delegate = [[GoodDayAppDelegate alloc] init];
        delegate.initialURL = [NSString stringWithUTF8String:url];
        delegate.windowTitle = [NSString stringWithUTF8String:title];
        delegate.winW = width;
        delegate.winH = height;

        [app setDelegate:delegate];
        [app run];
    }
}
*/
import "C"
import (
	"runtime"
	"unsafe"
)

func runStandaloneWindow(url string) error {
	runtime.LockOSThread()

	cURL := C.CString(url)
	defer C.free(unsafe.Pointer(cURL))
	cTitle := C.CString(appTitle)
	defer C.free(unsafe.Pointer(cTitle))

	C.open_macos_window(cURL, cTitle, C.int(windowWidth), C.int(windowHeight))
	return nil
}
