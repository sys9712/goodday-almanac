# 系統架構說明（ARCHITECTURE.md）

> **最新基線**：`5487e8e`（2026-12-29）｜純 Flutter / Dart 離線優先＋Go 獨立視窗單檔封裝

---

## 1. 目錄結構

```text
goodday-almanac/
├── lib/
│   ├── main.dart                         # 入口、語系／主題／字級套用、Splash → HomePage
│   ├── models/
│   │   ├── day_almanac.dart              # DayAlmanac、HourFortune
│   │   └── user_settings.dart            # UserSettings、SystemCategory、AlmanacFontScale、支援區域
│   ├── theme/
│   │   └── almanac_themes.dart           # 12 套四字主題（8 亮 + 4 暗）、語意色 Tokens、M3 元件邊框綁定
│   ├── core/                             # 純 Dart 計算引擎（嚴禁耦合 Flutter UI）
│   │   ├── almanac_engine.dart           # lunar 封裝（1900–2100、早晚子時、閏月、節氣、daysInLunarMonth）
│   │   ├── auspicious_finder.dart        # 吉日查詢（條件／區間／排除生肖／LINE 文字）
│   │   ├── calligraphy_colophon_time.dart# 書畫落款 JSON 模型、三浣／農曆日／月相晦／小月除夕換算
│   │   ├── colophon_formatter.dart       # 簡易落款格式（供工具頁快捷 chips 使用）
│   │   ├── colophon_generator.dart       # 完整落款引擎（4 風格、6 日期記法、閏月、節氣、署名、多組合）
│   │   ├── countdown_service.dart        # 近期節日與釘選倒數
│   │   ├── era_converter.dart            # 西元 ⇄ 民國 ⇄ 干支／生肖
│   │   ├── fasting_filter.dart           # 初一十五、做牙、天赦日、六齋日、十齋日
│   │   ├── ics_exporter.dart             # RFC 5545 .ics、跨年農曆展開、Google Calendar URL
│   │   ├── leave_optimizer.dart          # 「請 X 休 Y」連假請假攻略
│   │   ├── quick_search_engine.dart      # 離線萬能快捷搜尋
│   │   ├── sun_times_calc.dart           # NOAA 離線日出日落／黃金時刻／簡易潮汐／節氣建議
│   │   └── variable_festival_calc.dart   # 8 大宗教節慶（Computus 復活節、感恩節、小月 30→29、year_overrides）
│   ├── data/
│   │   ├── custom_festival_store.dart    # 自訂分類／節日／單日備忘（CRUD、驗證預覽、3 合併策略）
│   │   ├── holiday_repository.dart       # 假日 JSON 載入、主次區域合併（loadMergedByDate）
│   │   ├── settings_store.dart           # SharedPreferences 讀寫與異常降級
│   │   └── yi_ji_dict.dart               # 宜忌白話與現代生活提示詞典
│   ├── ui/
│   │   ├── splash_page.dart              # 有底圖開機頁（預設 3 秒，可設 0–5 秒，點擊略過）
│   │   ├── home_page.dart                # 底部 4 分頁主頁（萬年曆／回到今天／工具／設定）＋黃曆／十二時辰
│   │   ├── tools_page.dart               # 工具中心（4 色系分類、搜尋、倒數、各工具彈窗、落款「自定格式」入口）
│   │   ├── colophon_page.dart            # 獨立書畫落款產生器（單行自動縮小預覽、偏好記憶）
│   │   ├── settings_page.dart            # 獨立設定分頁（12 主題、週起始、字級、開機秒數、語系、區域、分類開關）
│   │   ├── share_card_modal.dart         # LINE 1:1 ／ IG 9:16 美圖分享卡
│   │   └── widgets/
│   │       └── section_header.dart       # 統一左側色條＋圖示淡底分類標題元件
│   └── utils/
│       ├── s2t.dart                      # 零依賴簡轉繁（99 詞彙 + 354 字覆蓋 lunar-1.8.0）
│       ├── file_download*.dart           # 跨平台下載（Web Blob／原生 stub）
│       └── tray_sync*.dart               # Web 端 POST /_tray 同步今日摘要至桌面系統列
├── assets/
│   ├── data/
│   │   ├── calligraphy_colophon_time.json# 書畫落款對照表（已校訂 己未/壬戌/朏）
│   │   ├── cities.json                   # 11 個華人主要城市座標
│   │   ├── dictionary/yi_ji_terms_zh_{tw,cn}.json  # 各 142 筆宜忌詞典
│   │   ├── festivals/religious_festivals.json      # 63 筆 8 大宗教節慶種子
│   │   └── holidays/{manifest,tw_2026,tw_2027,cn_2026,hk_2026,sg_2026,my_2026}.json
│   ├── icons/                            # 彩色 App Icon 與單色 Tray Icon
│   └── images/splash_bg.jpg              # 43 KB 開機底圖
├── tools/
│   ├── convert_dgpa_holidays.dart        # 政府開放資料假日轉檔工具
│   ├── subset_fonts.py                   # 選用 CJK 宋體子集化工具
│   └── web_launcher/                     # Go 單檔桌面殼（內嵌 build/web + Tray + 獨立原生 WebView）
│       ├── main.go                       # 本機 HTTP 127.0.0.1:18868 + /_tray + 雙行程控制器
│       ├── window_windows.go             # go-webview2（免 CGO，內嵌 WebView2Loader.dll）
│       ├── window_linux.go               # GTK3 + WebKitGTK 4.1（DMA-BUF fallback + GIO 開外連）
│       ├── window_darwin.go              # Cocoa + WKWebView（Regular 焦點 + 編輯快速鍵 + 外連）
│       └── icon_{windows,other}.go       # 平台對應單色 Tray 圖示
├── test/                                 # 6 檔 28 項單元測試（含 WCAG 對比度與六日分色驗證）
└── .github/workflows/
    ├── build.yml                         # 手動勾選全平台／Web 單檔 CI 編譯
    └── update-holidays.yml               # 年度假日更新工作流（每年 6 月排程＋手動觸發）
```

---

## 2. 核心資料流

```mermaid
flowchart LR
  User["使用者操作"] --> UI["lib/ui/* (Home / Tools / Colophon / Settings)"]
  UI --> Core["lib/core/* (純 Dart 引擎)"]
  Core --> Lunar["lunar 套件 + s2t.dart"]
  UI --> Data["lib/data/*"]
  Data --> Assets["assets/data/*.json (離線打包)"]
  Data --> Prefs["SharedPreferences (本機持久化)"]
  UI --> Theme["AlmanacTheme (12 主題 Tokens)"]
  UI -->|"Web 端 POST /_tray"| Launcher["tools/web_launcher (Go)"]
  Launcher -->|"--window 子行程"| WebView["WebView2 / WebKitGTK 4.1 / WKWebView"]
```

- **啟動流程**：`main.dart` → `SettingsStore.load()` + `YiJiDict.load()` → `SplashPage`（預設 3s，0s 直跳）→ `HomePage`（萬年曆主頁＋底部 4 分頁）。
- **月曆疊加層**：`_loadOverlaysForYear(year)` 合併主／附加地區假日、`VariableFestivalCalc` 宗教節慶、`CustomFestivalStore` 自訂節日與備忘，並依 `enabledSystemCategories` / `enabledFestivalCategories` 篩選。
- **時辰明細返回**：`HomePage._openHourSheet` 點擊宜忌詞彙時直接疊開 `_openTermSheet`（不 `Navigator.pop`），關閉詞解頁即返回該時辰明細。
- **書畫落款獨立頁**：`ToolsPage` 保留快捷 chips 與「自定格式」按鈕 → push `ColophonPage`，預覽區以 `FittedBox(fit: BoxFit.scaleDown)` 維持單行不折行，偏好存於 `colophon_prefs_v1`。

---

## 3. 主題與視覺架構（`almanac_themes.dart`）
- **12 套全四字主題**：8 亮（宣紙極簡、雲霧玻璃、清晰高對、青瓷水墨、赤金暖韻、櫻粉和風、松煙竹韻、紫藤霧韻）＋ 4 暗（黛藍墨夜、墨玉玄夜、琥珀燭夜、暮紫宵夜，獨立排於設定頁最底列）。
- **關鍵語意色 Tokens**：`background` / `surface` / `headerTint` / `headingColor` / `saturdayColor`（藍系）/ `sundayColor`（紅系）/ `holidayColor`+`holidayBg` / `makeupColor`+`makeupBg` / `solarTermColor` / `festivalColor` / `customColor` / `yiColor`+`yiBg` / `jiColor`+`jiBg`。
- **邊框連動**：`toThemeData()` 明確設定 `ColorScheme.outline`、`outlineVariant`、`chipTheme`、`inputDecorationTheme`、`outlinedButtonTheme`，確保所有框線隨主題同步切換。
- **對比保證**：`test/theme_contrast_test.dart` 強制驗證 12 套主題皆區分六／日，且 13 個前景語意色對卡片底色達 WCAG AA ≥ 4.5:1。

---

## 4. 桌面單檔獨立視窗架構（`tools/web_launcher/`）
- **為何採雙行程**：`fyne.io/systray` 與原生 WebView 皆需獨占主執行緒事件迴圈（Cocoa `NSApp` / GTK `gtk_main` / Win32 loop）；因此主行程負責 `127.0.0.1:18868` HTTP 服務與常駐 Tray，並以 `os.Executable() --window <url>` 子行程開啟獨立原生視窗。
- **行為**：關閉視窗後 Tray 仍常駐選單列，點「開啟看好日」重開視窗（不重複開多視窗）；點「結束看好日」同步終止子視窗與 HTTP 服務；缺少 WebView 執行環境時自動退回預設瀏覽器，選單保留「改以瀏覽器開啟」。
- **CI 產物**：`goodday-web-windows-single`（單一 `.exe`）、`goodday-web-linux-single`（單一二進位）、`goodday-web-macos-single`（`GoodDay.app`，`LSUIElement: true`），與 `goodday-web-pwa` 完全分離。
