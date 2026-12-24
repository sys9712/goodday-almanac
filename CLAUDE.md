# 純大眾服務型「全功能農民曆」AI 開發規範（CLAUDE.md）

> **版本**：v2.0（純 Flutter / Dart 全平台版｜跨世代雙預設模式｜零後端離線優先｜體積與效能預算）  
> **相關文件**：`PRD.md`、`ARCHITECTURE.md`、`TASKS.md`、`DATA_SPEC.md`

---

## 1. 專案定位與技術選型

- **技術棧**：**純 Flutter (Dart) 單一程式碼**（iOS / Android / macOS / Windows / Linux / Web PWA）。
  - **不引入 Go 或 Rust FFI**：農民曆核心運算在純 Dart 下耗時 `< 5ms`；不為了非瓶頸的運算增加雙語言建置維護成本與額外 native/WASM 體積（詳見 `ARCHITECTURE.md` ADR-001）。
- **核心原則**：純大眾服務、零後端（Zero-Backend）、離線優先（Offline-First）、支援 **1900–2100 年**查詢。
- **跨世代定位**：同時照顧**長輩**（清晰大字、高對比、一鍵精簡首頁）與**年輕人**（現代白話宜忌、連假請假攻略、快捷搜尋、IG/LINE 美圖分享卡、桌面 Widget）。
- **隱私原則**：無會員、無登入、無追蹤 SDK、**零 GPS 定位權限**。所有偏好、自訂節日與極簡手帳備忘一律僅存於本機。

---

## 2. 絕對紅線（Strict Guardrails）

- **禁止命理與卜卦**：不得新增八字排盤、紫微斗數、五行缺補、稱骨算命、周公解夢、抽籤、擲筊、眼皮跳吉凶。
- **禁止後端、廣告與追蹤**：不得導入 API 伺服器、雲端資料庫、登入註冊、蓋板廣告、彈跳視窗或第三方追蹤 SDK。
- **禁止寫死查表取代曆法運算**：一律使用純 Dart **`lunar` 套件**（零第三方依賴），禁止寫死一兩年的靜態日期表取代天文曆法運算。（例外：僅「各國國定假日/補班」與「依新月觀測而有地區差異之伊斯蘭曆節慶」採靜態 JSON 與 `year_overrides`。）
- **禁止 GPS 與強制網路權限**：日出日落／黃金時刻一律由內建城市座標表＋純天文公式離線計算；遠端假日 `manifest.json` 增量更新僅限選用且可於設定關閉，斷網須無縫退回內建 JSON。
- **禁止硬編碼樣式與介面字串**：
  - 禁止直接套用預設 Material 3 `Card` 厚重陰影或寫死色碼（如 `Colors.red`）；所有樣式一律只能引用 `ThemeExtension<AlmanacTheme>` Design Tokens。
  - 禁止在 Widget 中硬編碼中文 UI 字串；一律透過 `lib/l10n/` ARB 資源檔讀取（支援 `auto` / `zh_TW` / `zh_CN`）。
- **禁止未子集化打包完整 CJK 字型**：禁止直接內嵌完整 20–35 MB 的 `Noto Serif TC` / `Noto Sans TC` 字型檔。

---

## 3. 分層目錄規範

AI 在新增或修改檔案時，必須嚴格遵守以下職責分層：

- `lib/models/`：集中定義不可變 Dart 資料模型（`DayAlmanac`、`HourFortune`、`HolidayItem`、`FestivalItem`、`CustomCategory`、`CustomFestivalDate`、`DailyMemo`、`UserSettings`、`CityCoord`）。
- `lib/core/`：純運算邏輯與服務，**嚴禁耦合 Flutter UI 元件**。
  - `almanac_engine.dart`：封裝純 Dart `lunar` 套件（公農曆轉換、干支、早晚子時、閏月、節氣精確交節時刻、宜忌、沖煞、建除、二十八星宿、吉神／胎神方位、月相）。
  - `auspicious_finder.dart`：大眾版條件篩選吉日查詢器（事件、區間、排除生肖、僅週末/國定假日）。
  - `leave_optimizer.dart`：連假與請假攻略計算機（依主要區域假日 JSON 自動計算「請 X 休 Y」最佳排休組合）。
  - `quick_search_engine.dart`：離線萬能快捷搜尋解析器（關鍵字與規則比對，支援「搬家 週末」「中秋」「媽祖生」「下個初一」等查詢）。
  - `variable_festival_calc.dart`：變動節日離線計算（Computus 復活節與衍生節日、感恩節等第 N 個星期幾規則、小月 30→29 規則與 `year_overrides`）。
  - `countdown_service.dart`：依已開啟的節日子分類與釘選項目，計算近期即將到來之國農曆倒數天數與排序。
  - `sun_times_calc.dart`：零定位純天文公式計算日出、日落、黎明／黃昏黃金時刻（搭配內建華人主要城市座標）。
  - `ics_exporter.dart`：農曆轉未來 N 年國曆 `.ics` 產生器，以及單筆 Google Calendar URL 深連結與原生系統行事曆喚起介面（`url_launcher`、`add_2_calendar`、`share_plus` / `open_filex`）。
  - `colophon_formatter.dart`：書畫落款日期生成器（干支紀年、季節／月份／日期雅稱組合）。
  - `fasting_filter.dart`：年度拜拜與齋期清單篩選器（初一十五、做牙、天赦日、六齋日／十齋日）。
- `lib/data/`：Dart 層資料存取與快取邏輯（**不放 JSON 檔**）。
  - `holiday_repository.dart`：管理內建打包假日 JSON、主次區域合併、可選 GitHub Pages/CDN `manifest.json` 靜默增量更新與離線降級。
  - `custom_festival_store.dart`：共用本機 JSON 儲存層，管理自訂節日類別、國農曆日期、**極簡手帳／單日備忘**之 CRUD、匯出序列化、Schema 驗證與匯入衝突合併。
  - `settings_store.dart`：`shared_preferences` 安全讀寫（含無痕模式 `try/catch` 降級）。
- `lib/theme/`：`almanac_themes.dart`（`ThemeExtension<AlmanacTheme>`、四套主題 Tokens 與長輩／現代雙預設模式設定）。
- `lib/l10n/`：多語系 ARB 資源檔（`app_zh_TW.arb`、`app_zh_CN.arb`）。
- `lib/utils/`：無狀態通用工具（日期格式化、LINE 文字排版、Share Card 版面常數）。
- `lib/ui/`：畫面與頁面元件（首頁看板、雙向萬年曆、吉日查詢、連假攻略、萬能搜尋、手帳與自訂節日、節慶開關與倒數、落款、月相與日出日落生活卡、拜拜齋期、文史年代換算、設定頁、分享圖卡元件）。
- `assets/data/`：**所有靜態 JSON 統一存放於此**，並於 `pubspec.yaml` 宣告（詳見 `DATA_SPEC.md`）：
  - `assets/data/holidays/`：`manifest.json` 與 `tw_YYYY.json`、`cn_YYYY.json`、`hk_YYYY.json`、`my_YYYY.json`、`sg_YYYY.json`。
  - `assets/data/festivals/`：`religious_festivals.json`（8 大分類預設種子）。
  - `assets/data/dictionary/`：`yi_ji_terms_zh_tw.json`、`yi_ji_terms_zh_cn.json`（含傳統白話與現代生活對應翻譯）。
  - `assets/data/cities.json`：華人主要城市座標清單。
- `tools/`：根目錄維護腳本（如 `convert_dgpa_holidays.dart`、字型子集化腳本 `subset_fonts.py`）。

---

## 4. 體積與效能預算（Size & Performance Budgets）

- **字型體積**：系統預設字型優先（PingFang / Noto Sans CJK / Microsoft JhengHei）；標題／干支裝飾宋體須子集化為常用字（`< 300 KB`）。
- **核心運算耗時**：單日黃曆運算 `< 1ms`；全年 365 天宜忌/吉日篩選 `< 15ms`（在主執行緒即可流暢完成，必要時可選 `Isolate.run`）。
- **打包最佳化**：
  - Android 發布須使用 AAB 或 `--split-per-abi --obfuscate --split-debug-info=build/symbols`。
  - Web 發布須啟用 Wasm/Skwasm（若套件相容）並開啟 Icon tree-shaking。
  - `assets/data/holidays/` 僅預載主要區域當年度與前後一年，其餘年份與附加區域按需 Lazy Load。
- **原生整合邊界**：iOS / Android Home Widget 與本機通知僅在原生端啟用；桌面端通知為選用；Web 端零權限優雅降級（以 `.ics` 匯出與倒數頁為主）。

---

## 5. UI / UX 與跨世代無障礙原則

- **只換皮與密度，不換骨**：四套主題（`paper` 宣紙極簡、`dark` 黛藍墨夜、`glass` 毛玻璃現代、`high_contrast` 高對比長輩友好）共用同一套頁面骨架。
- **雙預設模式**：
  - `modern`（現代模式）：預設 `paper` 主題、標準字體、完整資訊與快捷工具入口。
  - `elder`（長輩模式）：預設 `high_contrast` 主題、大／超大字體、首頁僅留核心重點（國農曆日期、白話宜忌、沖煞、最近節氣／初一十五）。
- **去 Material 化與字體排版**：以 `0.5px–1.5px` 細線邊框與留白取代陰影；日期與月曆數字一律啟用 Tabular Figures。
- **克制微互動**：使用 `AnimatedSwitcher`、`AnimatedSize` 與輕微觸覺回饋 `HapticFeedback.lightImpact()`。

---

## 6. 工作流與驗證規則

1. **先計畫再實作**：修改超過 2 個檔案或涉及架構變更前，先列出修改清單與影響範圍。
2. **單一任務與小步提交**：每次只完成一個獨立功能，驗證通過後立即進行小步 `git commit`。
3. **驗證必備**：每次改動後必須執行 `flutter analyze` 與 `flutter test`，確認無錯誤且早晚子時、閏月、節氣交接、小月 30→29、Computus 復活節、連假請假攻略運算正確。
4. **體積監控**：每個 Phase 完成時量測並記錄 Android split APK 與 Web gzip 產出體積，避免意外引入肥大依賴。
5. **語言規範**：所有文件、註解與預設介面文字（`zh_TW`）一律使用**繁體中文（台灣慣用語）**。
