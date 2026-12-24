package main

import (
	"context"
	"embed"
	"encoding/json"
	"fmt"
	"io/fs"
	"net"
	"net/http"
	"os/exec"
	"runtime"
	"time"

	"fyne.io/systray"
)

//go:embed all:web
var embeddedWeb embed.FS

type trayPayload struct {
	Tooltip string `json:"tooltip"`
	Summary string `json:"summary"`
}

func openBrowser(url string) {
	var cmd *exec.Cmd
	switch runtime.GOOS {
	case "darwin":
		cmd = exec.Command("open", url)
	case "windows":
		cmd = exec.Command("rundll32", "url.dll,FileProtocolHandler", url)
	default:
		cmd = exec.Command("xdg-open", url)
	}
	_ = cmd.Start()
}

func main() {
	sub, err := fs.Sub(embeddedWeb, "web")
	if err != nil {
		return
	}

	// 優先使用固定連接埠，確保瀏覽器 localStorage 設定跨次啟動可保留
	ln, err := net.Listen("tcp", "127.0.0.1:18868")
	if err != nil {
		ln, err = net.Listen("tcp", "127.0.0.1:0")
		if err != nil {
			return
		}
	}
	url := fmt.Sprintf("http://%s", ln.Addr().String())

	var mSummary *systray.MenuItem
	mux := http.NewServeMux()
	mux.HandleFunc("/_tray", func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodPost {
			w.WriteHeader(http.StatusMethodNotAllowed)
			return
		}
		var p trayPayload
		if err := json.NewDecoder(http.MaxBytesReader(w, r.Body, 4096)).Decode(&p); err == nil {
			if p.Tooltip != "" {
				systray.SetTooltip(p.Tooltip)
			}
			if p.Summary != "" && mSummary != nil {
				mSummary.SetTitle(p.Summary)
			}
		}
		w.WriteHeader(http.StatusNoContent)
	})
	mux.Handle("/", http.FileServer(http.FS(sub)))

	server := &http.Server{Handler: mux}
	go func() { _ = server.Serve(ln) }()

	systray.Run(func() {
		systray.SetTemplateIcon(trayIconBytes, trayIconBytes)
		systray.SetTooltip("看好日 GoodDay Almanac")

		mSummary = systray.AddMenuItem("今日資訊載入中…（開啟頁面同步）", "點擊開啟看好日")
		systray.AddSeparator()
		mOpen := systray.AddMenuItem("開啟看好日", "在預設瀏覽器開啟")
		mAddr := systray.AddMenuItem("網址："+url, "本機服務位址")
		mAddr.Disable()
		systray.AddSeparator()
		mQuit := systray.AddMenuItem("結束看好日", "關閉常駐圖示與本機服務")

		// 啟動後自動在預設瀏覽器開啟主頁（Windows 以 -H=windowsgui 隱藏黑框）
		openBrowser(url)

		go func() {
			for {
				select {
				case <-mSummary.ClickedCh:
					openBrowser(url)
				case <-mOpen.ClickedCh:
					openBrowser(url)
				case <-mQuit.ClickedCh:
					systray.Quit()
					return
				}
			}
		}()
	}, func() {
		ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
		defer cancel()
		_ = server.Shutdown(ctx)
	})
}
