//go:build windows

package main

import _ "embed"

//go:embed tray_icon.ico
var trayIconBytes []byte
