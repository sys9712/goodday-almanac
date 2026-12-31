# 好日 GoodDay Almanac — 專案開發規範（CLAUDE.md）

> **最新基線**：`5487e8e`（2026-12-29）｜`flutter analyze` 0 issues｜`flutter test` 28/28 passed  
> **App 名稱**：中文「看好日」／英文 `GoodDay Almanac`（簡稱 `GoodDay`）  
> **配套文件**：`docs/ARCHITECTURE.md`、`docs/DECISIONS.md`、`docs/TASKS.md`、`docs/DATA_SPEC.md`

---

## 1. 絕對紅線（Strict Guardrails）
- **零命理／零卜卦**：禁止八字、紫微、五行缺補、稱骨、解夢、抽籤、擲筊、眼皮跳吉凶。
- **零後端／零廣告／零追蹤**：無 API 伺服器、雲端資料庫、登入註冊、廣告或追蹤 SDK。
- **零 GPS 定位權限**：日出日落／黃金時刻一律由 `assets/data/cities.json` ＋純天文公式離線計算。
- **禁止寫死曆法表**：1900–2100 曆法一律透過純 Dart `lunar` 套件即時計算（僅各國假日／補班與伊斯蘭曆 `year_overrides` 使用靜態 JSON）。
- **禁止硬編碼色碼與厚重陰影**：所有色彩、邊框與圓角一律取自 `ThemeExtension<AlmanacTheme>`（含 `ColorScheme.outline`、`chipTheme`、`inputDecorationTheme`、`outlinedButtonTheme`）；禁止預設厚陰影 `Card`。
- **禁止打包完整 CJK 字型**：沿用系統襯線／無襯線 fallback；若需嵌字型須以 `tools/subset_fonts.py` 子集化（`< 300 KB`）。
- **語言規範**：預設繁體中文（台灣慣用語）；所有 `lunar` 輸出必須經 `lib/utils/s2t.dart` 繁轉。

---

## 2. 技術棧
- **App 核心**：純 **Flutter (Dart)**（Flutter 3.50 / Dart ^3.14），單一程式碼支援 iOS / Android / macOS / Windows / Linux / Web PWA。
- **依賴清單**（`pubspec.yaml`）：
  - `material_ui: ^1.1.0`（取代已棄用的 `package:flutter/material.dart`）
  - `flutter_localizations`（僅 `show GlobalWidgetsLocalizations`）
  - `lunar: ^1.8.0`（零第三方依賴）
  - `shared_preferences: ^2.5.6`（本機持久化，無痕降級）
  - `web: ^1.1.0`（Web 端 Blob 下載與 `POST /_tray` 同步）
- **桌面單檔封裝**（`tools/web_launcher/`，Go 1.22+）：**僅**用於將 `build/web` 打包為單一執行檔＋單色 Tray Icon＋獨立原生 WebView 視窗（Windows `go-webview2` 免 CGO、Linux `GTK3 + WebKitGTK 4.1`、macOS `Cocoa + WKWebView`）。Flutter App 核心**不使用** Go/Rust FFI。

---

## 3. 工作流與驗證
1. **先檢視再修改**：維持職責分層（`lib/core/` 嚴禁引入 UI），改動保持最小完整。
2. **驗證指令**（每次修改必跑）：
   ```bash
   flutter analyze   # 必須 0 issues
   flutter test      # 必須全部通過（目前 28/28）
   ```
3. **建置與發布**：
   - 透過 GitHub Actions `.github/workflows/build.yml` 手動勾選建置目標（`build_android_arm64`、`build_android_arm32`、`build_android_x64`、`build_web_pwa`、`build_web_win`、`build_web_linux`、`build_web_macos`、`build_linux`、`build_windows`、`build_macos`、`build_ios`）。
   - 修改 `tools/web_launcher/` 後須至少驗證 Windows 交叉編譯（`CGO_ENABLED=0 GOOS=windows GOARCH=amd64 go build -ldflags="-s -w -H=windowsgui"`）並以 CI 實測三平台。
4. **小步提交**：通過驗證後立即 `git commit` 並 `git push origin main`。
5. **圖示規範**：彩色圖示＝App Icon（`assets/icons/app_icon_*.png`）；純單色無雜點圖示＝Tray Icon（`assets/icons/tray_icon_{dark,light}_*.png` 與 `tools/web_launcher/tray_icon.{ico,png}`）。
