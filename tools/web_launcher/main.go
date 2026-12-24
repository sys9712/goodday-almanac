package main

import (
	"embed"
	"fmt"
	"io/fs"
	"log"
	"net"
	"net/http"
	"os/exec"
	"runtime"
)

//go:embed all:web
var embeddedWeb embed.FS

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
		log.Fatalf("failed to open embedded web assets: %v", err)
	}

	// 優先使用固定連接埠，確保瀏覽器 localStorage 設定跨次啟動可保留
	ln, err := net.Listen("tcp", "127.0.0.1:18868")
	if err != nil {
		ln, err = net.Listen("tcp", "127.0.0.1:0")
		if err != nil {
			log.Fatalf("failed to bind local port: %v", err)
		}
	}

	url := fmt.Sprintf("http://%s", ln.Addr().String())
	fmt.Printf("看好日 GoodDay Almanac (Web 單檔版) 已啟動：%s\n按 Ctrl+C 關閉。\n", url)
	openBrowser(url)

	log.Fatal(http.Serve(ln, http.FileServer(http.FS(sub))))
}
