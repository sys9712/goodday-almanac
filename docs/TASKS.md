# 開發任務與驗收清單（TASKS）

- **版本**：v2.3（純 Flutter / Dart 全平台版｜8 種四字主題｜繁體化修正｜獨立設定頁）

---

## Phase 1：核心引擎、萬年曆與設定頁（MVP / P0）

- [x] **專案骨架與資源設定**：建立 `lib/models/`、`lib/core/`、`lib/data/`、`lib/theme/`、`lib/ui/`、`lib/utils/`、`assets/data/`、`assets/icons/`、`assets/images/`、`tools/` 分層目錄，並於 `pubspec.yaml` 宣告靜態資源。
- [x] **預設繁體中文與 `lunar` 繁化層**：導入 `flutter_localizations`（預設 `Locale('zh', 'TW')`）與零依賴 `lib/utils/s2t.dart`（完整覆蓋 `lunar-1.8.0` 輸出繁轉）；簡繁 ARB 切換留待 Phase 2。
- [x] **核心曆法引擎**：整合純 Dart `lunar` 套件實作 `lib/core/almanac_engine.dart`（1900–2100 邊界防護），完成早晚子時、閏月、節氣交接時刻與全年無簡體殘留單元測試。
- [x] **8 種全四字主題與 UI/UX Pro Max 字體**：實作 `lib/theme/almanac_themes.dart`（宣紙極簡、黛藍墨夜、雲霧玻璃、清晰高對、青瓷水墨、赤金暖韻、櫻粉和風、松煙竹韻）與 8 層 `TextTheme`、`settings_store.dart`（移除雙預設模式，改為直接任選）。
- [x] **完整宜忌白話與現代詞典**：建立 `assets/data/dictionary/yi_ji_terms_zh_tw.json`（完整收錄 `LunarUtil.YI_JI` 共 142 筆詞彙與現代生活提示）。
- [x] **有底圖開機頁與獨立設定分頁**：`splash_page.dart`（43 KB 底圖、預設 3 秒可設 0–5 秒、點擊略過）；底部工作列（`萬年曆`／`回到今天`／`設定`）與獨立 `settings_page.dart`（含每週開始日預設週日）。
- [x] **萬年曆主頁與雙向跳轉**：月曆快取、左右滑動切月、初一／十五／節氣色點、國曆 ⇄ 農曆（含閏月）跳轉視窗；下方選取日黃曆卡含「複製今日黃曆文字」。
- [x] **十二時辰吉凶一行兩列**：2 欄 × 6 列排版、高亮目前所在時辰、點擊彈出時辰宜忌明細。
- [x] **全平台原生 App Icon 與單檔 Tray Launcher**：套用彩色 App Icon 至 Android / iOS / macOS / Windows / Web；GitHub Actions 支援各平台與 Web 單檔（無黑框＋常駐單色 Tray）獨立勾選編譯。
- [ ] **Phase 1 體積基準紀錄**：記錄實際 release Android split APK 與 Web gzip 體積基準。

---

## Phase 2：效率工具、在地化與跨世代功能（P0～P1）

- [ ] **假日資料與轉檔腳本**：撰寫 `tools/convert_dgpa_holidays.dart` 將台灣人事行政總處資料轉為 `assets/data/holidays/tw_YYYY.json`，並建立 `manifest.json`（含 CN/HK/MY/SG 基礎架構與年度更新說明）。
- [ ] **假日倉儲與靜默更新**：實作 `lib/data/holiday_repository.dart`（內建離線優先＋主次區域合併＋可選 CDN `manifest.json` 靜默增量更新＋斷網無縫退回）。
- [ ] **連假與請假攻略計算機**：實作 `lib/core/leave_optimizer.dart` 與 UI，自動算出年度「請 X 休 Y」最佳組合，並附 LINE 攻略文字一鍵複製與單元測試。
- [ ] **萬能快捷搜尋**：實作 `lib/core/quick_search_engine.dart` 與搜尋列 UI，支援節日、節氣、事件條件（例：`搬家 週末`）、農曆日期與下個初一等離線解析。
- [ ] **大眾版吉日查詢器**：實作 `lib/core/auspicious_finder.dart` 與 UI（事件、區間、排除生肖、僅週末/假日），含「客戶溝通版 LINE 快篩文字輸出」。
- [ ] **8 大宗教節慶與變動算法**：建立 `assets/data/festivals/religious_festivals.json`（依 `DATA_SPEC.md`），實作 `lib/core/variable_festival_calc.dart`（小月 30→29、閏月不重複、Computus 復活節與衍生節日、感恩節、伊斯蘭曆 `year_overrides`）及單元測試。
- [ ] **節日子分類開關與倒數日**：實作階層式子分類開關（國定假日主附、初一十五、做牙、傳統節日、齋日、生日、手帳備忘、節氣、8 大宗教分類）與 `lib/core/countdown_service.dart`（支援釘選頂端）。
- [ ] **自訂節日與極簡手帳／農曆備忘**：實作 `lib/data/custom_festival_store.dart`（共用 `almanac_custom_festivals_v2` Schema），含單日備忘、重複國農曆日期、JSON 匯出、匯入預覽與衝突合併策略（僅新增／覆蓋／忽略重複）。
- [ ] **行事曆匯出分流**：實作 `lib/core/ics_exporter.dart`，單筆支援 Google Calendar URL 與 `add_2_calendar`；多筆批次 `.ics`（未來 10 年農曆生日、年度齋期）原生端 `share_plus` / `open_filex`，Web 顯示下載匯入提示。
- [ ] **落款生成器與齋期清單**：實作 `colophon_formatter.dart`（干支／季月日雅稱一鍵複製）與 `fasting_filter.dart`（初一十五、做牙、天赦日、六齋／十齋日＋`.ics` 批次匯出）。
- [ ] **Phase 2 驗收**：`flutter analyze`、`flutter test` 全綠；驗證 `.ics` 可正確匯入 Google / Apple Calendar；確認 JSON 匯入毀損檔不會覆寫本機資料。

---

## Phase 3：社群分享、戶外生活節奏、Widget 與全平台部署（P2）

- [ ] **字型子集化優化**：撰寫並執行 `tools/subset_fonts.py`，確認內嵌標題宋體 `< 300 KB`，內文維持系統字型 fallback。
- [ ] **IG 限動／LINE 美圖分享卡**：透過 `RepaintBoundary` 產生 `9:16`（IG 限動）與 `1:1 / 4:5`（LINE）兩種比例圖卡，支援 `paper` / `dark` / `glass` 風格與純文字排版一鍵複製。
- [ ] **零定位戶外與生活節奏卡**：建立 `assets/data/cities.json`，實作 `lib/core/sun_times_calc.dart`（離線計算日出日落／黃金時刻），整合月相潮汐提示、下一節氣倒數、傳統農諺與時令飲食建議。
- [ ] **Home Widget 與本機提醒**：實作 iOS / Android 原生 Home Widget（今日農曆、宜忌精選、最近倒數）與本機排程提醒（當天／提前 1、3、7 天）；桌面端選用通知；Web 端確認零權限優雅降級。
- [ ] **文史年代雙向換算**：實作西元／民國／干支／農曆快速對照跳轉 UI。
- [ ] **全平台打包與體積驗收**：
  - 執行 `flutter analyze` 與 `flutter test`。
  - 建置並檢核 Android `--split-per-abi` APK / AAB、Web PWA（Wasm/Skwasm）gzip 體積與冷啟動速度。
  - 完成 GitHub Actions 每年定期更新台灣人事行政總處假日 JSON 工作流。
