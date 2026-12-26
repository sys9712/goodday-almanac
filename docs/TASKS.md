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

- [x] **假日資料與轉檔腳本**：已撰寫 `tools/convert_dgpa_holidays.dart`，並建立 `assets/data/holidays/manifest.json`、`tw_2026.json`、`tw_2027.json`。
- [x] **假日倉儲（離線優先）**：已實作 `lib/data/holiday_repository.dart`（靜態 JSON 離線優先＋缺失年份靜默降級）。
- [x] **連假與請假攻略計算機**：已實作 `lib/core/leave_optimizer.dart` 與 `ToolsPage` UI（自動計算「請 X 休 Y」並附 LINE 攻略複製與單元測試）。
- [x] **萬能快捷搜尋**：已實作 `lib/core/quick_search_engine.dart` 與搜尋列 UI（國曆日期、下個初一/十五、農曆月日、節慶、節氣、「搬家 週末」）。
- [x] **大眾版吉日查詢器**：已實作 `lib/core/auspicious_finder.dart` 與 UI（事件、區間、排除生肖、僅週末/假日、LINE 快篩文字輸出）。
- [x] **8 大宗教節慶與變動算法**：已匯入 63 筆 `assets/data/festivals/religious_festivals.json`，實作 `lib/core/variable_festival_calc.dart`（小月 30→29、閏月不重複、Computus 復活節、感恩節、伊斯蘭曆對照）及單元測試。
- [x] **節慶分類開關與倒數日**：已在 `SettingsPage` 實作 8 大宗教分類開關（全開／全關）與 `lib/core/countdown_service.dart`（支援釘選頂端）。
- [x] **自訂節日與極簡手帳／農曆備忘**：已實作 `lib/data/custom_festival_store.dart`（共用 `almanac_custom_festivals_v2` Schema），含單日備忘、重複國農曆日期、JSON 匯出、匯入嚴格驗證與 3 種合併策略。
- [x] **行事曆匯出引擎**：已實作 `lib/core/ics_exporter.dart`（標準 CRLF `.ics` 產生＋Google Calendar 深連結）；`ToolsPage` 支援一鍵複製 `.ics`。
- [x] **落款生成器與齋期清單**：已實作 `colophon_formatter.dart`（干支／季月日雅稱一鍵複製）與 `fasting_filter.dart`（初一十五、做牙、天赦日、六齋／十齋日＋`.ics` 匯出）。
- [x] **Phase 2 單元測試與靜態分析**：`flutter analyze` 零問題、`flutter test` 全綠。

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
