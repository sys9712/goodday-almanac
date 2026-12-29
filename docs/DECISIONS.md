# 關鍵架構決策與避坑紀錄（DECISIONS.md）

> 本文件僅保留**最終定案**，協助新對話快速避開已否決方案與已知地雷。

---

## 1. 已否決的方案（Rejected Approaches）

| 議題 | 已否決方案 | 最終定案 | 原因 |
| :--- | :--- | :--- | :--- |
| App 核心語言 | Go / Rust FFI 混合架構 | **純 Flutter (Dart) + `lunar`** | 曆法計算純 Dart 已 `< 5ms`；引入雙語言會增加建置與體積維護成本。Go 僅用於 `tools/web_launcher` 單檔包裝。 |
| 介面模式 | 「長輩／現代」雙預設模式 | **移除雙預設，12 主題直接任選** | 使用者偏好直覺挑選主題與字級，不希望被模式預設綁定。 |
| 主題數量與命名 | 4 套／6 套／8 套混搭命名 | **12 套全四字名稱（8 亮＋4 暗）** | 4 套暗色獨立排在主題列最下方，所有語意色需過 WCAG ≥ 4.5:1。 |
| Web 單檔啟動方式 | 預設瀏覽器分頁（`open` / `rundll32` / `xdg-open`） | **雙行程＋原生獨立 WebView 視窗** | 使用者要求不開在 browser 內，須以獨立視窗執行且保留常駐 Tray。 |
| 跨平台 WebView 套件 | `github.com/webview/webview_go` | **分平台精簡實作**（Win `go-webview2` / Linux `webkit2gtk-4.1` / macOS `WKWebView`） | `webview_go` 硬編碼 `webkit2gtk-4.0`（Ubuntu 24.04 已移除），且 Windows 需 CGO。 |
| 書畫落款預覽 | 橫／直排切換與每欄字數滑桿 | **僅保留單行自動縮小預覽** | 取消直排預覽與 `vertical_colophon_preview.dart`，改用 `FittedBox(fit: BoxFit.scaleDown)` 確保單行不折行；按鈕命名「自定格式」。 |
| 毛玻璃透明度 | 高透明毛玻璃 | **94% 不透明（`0xF0FFFFFF`）＋霧藍底＋細邊框** | 舊版過透明導致文字與底層內容混色難以閱讀。 |
| 時辰詞彙說明導航 | 點擊宜忌詞先 `Navigator.pop` 再開新 Sheet | **直接疊開 `_openTermSheet`** | 關閉說明頁必須回到上層「該時辰明細」，而非跳回萬年曆頂層。 |
| 打包完整中文字型 | 內嵌完整 `Noto Serif/Sans TC`（20–35 MB） | **系統字型 fallback**（保留 `tools/subset_fonts.py`） | 維持體積精簡與跨平台快速啟動。 |

---

## 2. 踩過的坑與避坑方式（Pitfalls & Workarounds）

1. **Flutter 3.50 Import 異動**：
   - `package:flutter/material.dart` 已棄用，統一改用 `package:material_ui/material_ui.dart`。
   - `GlobalMaterialLocalizations` 已由 `material_ui.dart` 提供；`flutter_localizations` 須寫 `show GlobalWidgetsLocalizations;`，否則會 `ambiguous_import`。
2. **`lunar-1.8.0` 全欄位輸出簡體字**：
   - 必須一律經過 `lib/utils/s2t.dart`（含 `馀/诸/佣` 修正與 99 詞彙 + 354 字對照），並以 `almanac_engine_test.dart` 防退化。
3. **M3 邊框不隨主題變色**：
   - 只設 `ColorScheme` 的 `primary`/`surface` 不夠；**必須**同時指定 `outline`、`outlineVariant`、`chipTheme`、`inputDecorationTheme`、`outlinedButtonTheme`，否則 `ChoiceChip`、`ActionChip`、`OutlineInputBorder`、`OutlinedButton` 會卡死在預設灰框。
4. **`web` 套件依賴警告**：
   - 直接引用 `package:web/web.dart` 須在 `pubspec.yaml` 明列 `web: ^1.1.0`，避免 `depend_on_referenced_packages`。
5. **Ubuntu 24.04 Linux WebKit 踩坑**：
   - 使用 `libwebkit2gtk-4.1-dev`（非 `4.0`）。
   - 預設設 `WEBKIT_DISABLE_DMABUF_RENDERER=1`（若未設），避開 WebKitGTK 2.42+ 畫面空白／點擊失靈。
   - 外連改用 GIO `g_app_info_launch_default_for_uri`，禁止組裝 shell `system("xdg-open '...'")`。
6. **macOS `.app` 單檔與焦點**：
   - GitHub Actions 須將內部暫存 `_internal-web-assets` 與公開 `goodday-web-pwa` 分開上傳，避免使用者誤下載。
   - 主 Tray 行程維持 `LSUIElement: true`，`--window` 子行程切 `NSApplicationActivationPolicyRegular` 才能取得焦點與 `Cmd+C/V/A/X/Q`；`WKUIDelegate` 須實作 `createWebViewWithConfiguration` 將外連交給 `NSWorkspace`。
7. **Windows 單檔無黑框與持久化**：
   - 使用 `CGO_ENABLED=0 go build -ldflags="-s -w -H=windowsgui"` 隱藏主控台。
   - 固定連接埠 `127.0.0.1:18868`＋`WebView2Options.DataPath`（`%APPDATA%/GoodDayAlmanac/WebView2`），確保 `localStorage` 跨次啟動保留。
8. **GitHub Actions `macos-latest` 排隊時間**：
   - macOS runner 常需 5–10 分鐘排隊（Windows/Linux 約 1 分鐘內完成），屬正常現象。
9. **Google Drive API 限流**：
   - 連續大量呼叫 `gdrive` 會觸發暫時性 `403 rateLimitExceeded`，錯開或 `sleep` 後重試即可。
10. **`build_context` 非同步安全與 Dart doc comment**：
    - `await` 前先擷取 `ScaffoldMessenger.of(context)`；doc comment 內的 `<arg>` 須用反引號包覆。

---

## 3. 確定不做的 Out of Scope 項目
- 命理算命、八字排盤、紫微斗數、五行缺補、稱骨、周公解夢、抽籤、擲筊、眼皮跳。
- 後端 API、雲端同步資料庫、會員帳號／登入、廣告版位、數據追蹤 SDK。
- GPS 即時定位權限。
- 預設強制網路連線（所有核心計算、節慶、落款、日出日落皆離線運作）。
- 書畫落款直排預覽模式。
- 修改或刪除 Google Drive 原始 `參考/` 目錄檔案。
