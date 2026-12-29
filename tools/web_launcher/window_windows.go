//go:build windows

package main

import (
	"errors"
	"os"
	"path/filepath"

	"github.com/jchv/go-webview2"
)

func runStandaloneWindow(url string) error {
	dataPath := ""
	if dir, err := os.UserConfigDir(); err == nil {
		dataPath = filepath.Join(dir, "GoodDayAlmanac", "WebView2")
		_ = os.MkdirAll(dataPath, 0o755)
	}

	w := webview2.NewWithOptions(webview2.WebViewOptions{
		AutoFocus: true,
		DataPath:  dataPath,
		WindowOptions: webview2.WindowOptions{
			Title:  appTitle,
			Width:  windowWidth,
			Height: windowHeight,
			Center: true,
		},
	})
	if w == nil {
		return errors.New("WebView2 runtime unavailable")
	}
	defer w.Destroy()

	w.SetSize(windowWidth, windowHeight, webview2.HintNone)
	w.Navigate(url)
	w.Run()
	return nil
}
