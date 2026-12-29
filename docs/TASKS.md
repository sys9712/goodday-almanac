# 任務狀態與交接清單（TASKS.md）

> **最新基線**：`5487e8e`（2026-12-29）｜`flutter analyze` 0 issues｜`flutter test` 28/28 passed  
> **最新三平台單檔 CI**：[run 52462017049](https://github.com/sys9712/goodday-almanac/actions/runs/52462017049)（commit `bd9f814`，Win / Linux / macOS 全數 `success`）

---

## 1. 已完成且穩定（Done）

### Phase 1：核心引擎、萬年曆與設定
- [x] 分層架構與資源設定（`lib/{models,core,data,theme,ui,utils}`、`assets/data/`、`tools/`）。
- [x] 預設繁體中文與 `lunar-1.8.0` 完整繁化層（`lib/utils/s2t.dart`）。
- [x] 純 Dart 核心曆法引擎（1900–2100、早晚子時、閏月、節氣時刻、`daysInLunarMonth` 大小月判斷）。
- [x] 142 筆繁體宜忌白話與現代生活提示詞典（`yi_ji_terms_zh_tw.json`）。
- [x] 有底圖開機頁（43 KB、預設 3s、可設 0–5s、點擊略過）。
- [x] 底部 4 分頁工作列（`萬年曆`／`回到今天`／`工具`／`設定`）與獨立 `SettingsPage`。
- [x] 萬年曆月曆快取、左右滑動、週日／週一起始（預設週日）、國農曆雙向跳轉（含閏月）。
- [x] 週六藍／週日紅分色、國定假日／補班／節氣／節慶／自訂細線框與底色＋圖例列、今天農曆字體高亮。
- [x] 十二時辰吉凶（一行兩列、高亮目前時辰、點擊宜忌詞解關閉後返回上一層時辰明細）。
- [x] 12 套四字主題（8 亮＋4 暗底列）與 `ui-ux-pro-max` 語意色／`SectionHeader` 視覺分層＋WCAG ≥ 4.5:1 測試。
- [x] M3 全域邊框綁定（`outline`、`outlineVariant`、`chipTheme`、`inputDecorationTheme`、`outlinedButtonTheme`）。
- [x] 彩色 App Icon（全平台原生資源）＋純單色 Tray Icon。

### Phase 2：工具、在地化與獨立落款頁
- [x] 多區域假日資料（`TW 2026/2027`、`CN/HK/SG/MY 2026`、`manifest.json`）與 `convert_dgpa_holidays.dart`。
- [x] 假日主次區域合併與設定頁切換。
- [x] 萬能快捷搜尋、吉日查詢器（含一鍵 Google 日曆）、連假請假攻略計算機。
- [x] 8 大宗教節慶（63 筆種子）＋變動算法（小月 30→29、閏月略過、Computus 復活節、感恩節、伊斯蘭曆對照）。
- [x] 7 項系統子分類＋8 大宗教分類開關（全開／全關）、近期倒數。
- [x] 自訂節日與極簡手帳（自訂分類、閏月、JSON 匯出下載、JSON 匯入驗證預覽與 3 合併策略、萬年曆同步標記）。
- [x] 跨年農曆 `.ics` 與齋期 `.ics` 匯出器（Web 實檔 Blob 下載）。
- [x] 獨立書畫落款產生器（`colophon_page.dart`）：離線 `calligraphy_colophon_time.json`、4 風格、6 日期記法、分類雅稱、月相「晦」與小月除夕自動對應、單行自動縮小預覽、偏好記憶、工具頁按鈕改名「自定格式」。
- [x] 語系切換設定（`zh_TW` / `zh_CN` / `auto`）與 142 筆 `yi_ji_terms_zh_cn.json`。

### Phase 3：分享、生活節奏與全平台 CI
- [x] 零定位戶外節奏卡（11 城市座標、NOAA 日出日落／黃金時刻／簡易潮汐／節氣建議）。
- [x] 文史年代雙向換算（西元 ⇄ 民國 ⇄ 干支／生肖）。
- [x] IG 9:16 ／ LINE 1:1 美圖分享卡（`RepaintBoundary`）。
- [x] `tools/subset_fonts.py` 宋體子集化工具、`.github/workflows/update-holidays.yml` 年度假日工作流。
- [x] `tools/web_launcher` 升級為**獨立原生 WebView 視窗＋常駐 Tray**（Win `go-webview2` / Linux `GTK3+WebKitGTK 4.1` / macOS `Cocoa+WKWebView`），CI 三平台編譯通過。

---

## 2. 已知問題／待驗證（Known Issues）
- [ ] **尚未以最新 commit `5487e8e` 重跑 CI**：上次 `run 52462017049` 是 `bd9f814`，尚未包含落款邊框連動、「自定格式」與單行縮放修正；需手動重跑 `.github/workflows/build.yml` 才能取得最新三平台產物。
- [ ] **實機 UI 目視與互動測試缺漏**：目前僅有純邏輯單元測試與對比度公式測試，尚未在實機截圖目視檢查 12 主題、獨立落款頁、以及 Win/Linux/macOS 原生 WebView 視窗實際開啟效果（Linux 桌面端須具備 `libwebkit2gtk-4.1` 執行期套件）。
- [ ] **落款預覽區不可滑鼠反白選取**：因改用 `FittedBox` + `Text` 達成單行自動縮小，需透過下方「複製落款」按鈕複製。
- [ ] **`zh_CN` 未完整翻譯**：目前僅切換 `MaterialApp.locale` 並附帶簡體詞典 JSON，介面字串與 `YiJiDict.load()` 仍載入繁體。
- [ ] **遠端假日同步未接通**：`enableRemoteHolidaySync` 設定旗標已存在，但背景 HTTP 抓取與快取邏輯尚未實作。

---

## 3. 下一步待辦清單（Next Steps）
1. **重跑 CI 並實機驗收**：觸發 `.github/workflows/build.yml`（`5487e8e` 之後），實測 Windows / Linux / macOS 獨立視窗、Tray 同步、12 主題視覺與落款單行縮小表現。
2. **微調配色與版面**（依實機截圖回饋調整個別主題色碼或 `share_card_modal.dart`）。
3. **補 Widget Tests**（可選）：針對萬年曆六日分色、時辰→詞解返回棧、落款頁單行縮放補基礎 widget test。
4. **選用功能（視需求開啟）**：
   - [ ] `zh_CN` ARB 介面翻譯與 `YiJiDict` 簡體切換。
   - [ ] CDN `manifest.json` 靜默假日同步與離線快取。
   - [ ] 原生擴充（`add_2_calendar` / `share_plus` / `open_filex`、Home Widget、本地排程通知）。
