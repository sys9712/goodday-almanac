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
	"strings"
	"sync"
	"time"

	"fyne.io/systray"
)

//go:embed all:web
var embeddedWeb embed.FS

const (
	appTitle     = "看好日 GoodDay Almanac"
	fixedAddr    = "127.0.0.1:18868"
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

// isAllowedLocalOrigin 防止其他網站透過本機 CSRF 竄改系統列或觸發開啟視窗
func isAllowedLocalOrigin(r *http.Request, expectedOrigin string) bool {
	origin := r.Header.Get("Origin")
	return origin == "" || origin == expectedOrigin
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

	// 固定連接埠確保 localStorage 設定跨次啟動可保留；
	// 若已被既有實例佔用，改送 POST /_open 喚醒既有視窗，避免另開隨機埠導致設定看似遺失。
	ln, err := net.Listen("tcp", fixedAddr)
	if err != nil {
		client := &http.Client{Timeout: 800 * time.Millisecond}
		resp, reqErr := client.Post("http://"+fixedAddr+"/_open", "application/json", nil)
		if reqErr == nil {
			_ = resp.Body.Close()
			if resp.StatusCode == http.StatusNoContent {
				return
			}
		}
		// 僅在固定埠確實由其他非本程式服務佔用時才退回隨機埠
		ln, err = net.Listen("tcp", "127.0.0.1:0")
		if err != nil {
			return
		}
	}
	url := fmt.Sprintf("http://%s", ln.Addr().String())

	win := &windowController{}
	var mSummary *systray.MenuItem
	mux := http.NewServeMux()
	mux.HandleFunc("/_open", func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodPost {
			w.WriteHeader(http.StatusMethodNotAllowed)
			return
		}
		if !isAllowedLocalOrigin(r, url) {
			w.WriteHeader(http.StatusForbidden)
			return
		}
		win.open(url)
		w.WriteHeader(http.StatusNoContent)
	})
	mux.HandleFunc("/_tray", func(w http.ResponseWriter, r *http.Request) {
		if r.Method != http.MethodPost {
			w.WriteHeader(http.StatusMethodNotAllowed)
			return
		}
		if !isAllowedLocalOrigin(r, url) {
			w.WriteHeader(http.StatusForbidden)
			return
		}
		ct := strings.ToLower(r.Header.Get("Content-Type"))
		if !strings.HasPrefix(ct, "application/json") {
			w.WriteHeader(http.StatusUnsupportedMediaType)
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
