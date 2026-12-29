package main

import (
	"context"
	"embed"
	"encoding/json"
	"fmt"
	"io/fs"
	"net"
	"net/http"
	"os"
	"os/exec"
	"runtime"
	"sync"
	"time"

	"fyne.io/systray"
)

//go:embed all:web
var embeddedWeb embed.FS

const (
	appTitle     = "看好日 GoodDay Almanac"
	windowWidth  = 500
	windowHeight = 840
)

type trayPayload struct {
	Tooltip string `json:"tooltip"`
	Summary string `json:"summary"`
}

type windowController struct {
	mu  sync.Mutex
	cmd *exec.Cmd
}

func (wc *windowController) open(url string) {
	wc.mu.Lock()
	defer wc.mu.Unlock()

	if wc.cmd != nil {
		return
	}

	exe, err := os.Executable()
	if err != nil {
		openExternalURL(url)
		return
	}

	cmd := exec.Command(exe, "--window", url)
	if err := cmd.Start(); err != nil {
		openExternalURL(url)
		return
	}

	wc.cmd = cmd
	go func(c *exec.Cmd) {
		_ = c.Wait()
		wc.mu.Lock()
		if wc.cmd == c {
			wc.cmd = nil
		}
		wc.mu.Unlock()
	}(cmd)
}

func (wc *windowController) close() {
	wc.mu.Lock()
	cmd := wc.cmd
	wc.cmd = nil
	wc.mu.Unlock()

	if cmd != nil && cmd.Process != nil {
		_ = cmd.Process.Kill()
	}
}

func openExternalURL(url string) {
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
	// 子行程模式：僅開啟原生獨立視窗（WebView2 / WKWebView / WebKitGTK），
	// 與常駐系統列（systray）分離，避免三平台主執行緒事件迴圈衝突。
	if len(os.Args) >= 3 && os.Args[1] == "--window" {
		if err := runStandaloneWindow(os.Args[2]); err != nil {
			// 若系統缺少 WebView 執行階段（極少數舊系統），才退回預設瀏覽器
			openExternalURL(os.Args[2])
		}
		return
	}

	sub, err := fs.Sub(embeddedWeb, "web")
	if err != nil {
		return
	}

	// 優先使用固定連接埠，確保 localStorage 設定跨次啟動可保留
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

	win := &windowController{}

	systray.Run(func() {
		systray.SetTemplateIcon(trayIconBytes, trayIconBytes)
		systray.SetTooltip(appTitle)

		mSummary = systray.AddMenuItem("今日資訊載入中…（開啟視窗同步）", "點擊開啟看好日獨立視窗")
		systray.AddSeparator()
		mOpen := systray.AddMenuItem("開啟看好日", "開啟獨立應用程式視窗")
		mBrowser := systray.AddMenuItem("改以瀏覽器開啟", "在預設瀏覽器開啟")
		mAddr := systray.AddMenuItem("網址："+url, "本機服務位址")
		mAddr.Disable()
		systray.AddSeparator()
		mQuit := systray.AddMenuItem("結束看好日", "關閉視窗、常駐圖示與本機服務")

		// 啟動後自動以原生獨立視窗開啟，不開啟在瀏覽器分頁內
		win.open(url)

		go func() {
			for {
				select {
				case <-mSummary.ClickedCh:
					win.open(url)
				case <-mOpen.ClickedCh:
					win.open(url)
				case <-mBrowser.ClickedCh:
					openExternalURL(url)
				case <-mQuit.ClickedCh:
					win.close()
					systray.Quit()
					return
				}
			}
		}()
	}, func() {
		win.close()
		ctx, cancel := context.WithTimeout(context.Background(), 2*time.Second)
		defer cancel()
		_ = server.Shutdown(ctx)
	})
}
