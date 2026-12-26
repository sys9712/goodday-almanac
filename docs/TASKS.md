# 開發任務與驗收清單（TASKS）

- **版本**：v2.4（2026-12-26｜純 Flutter / Dart 全平台版｜12 種四字主題｜Phase 1–3 核心完成｜獨立書畫落款頁）
- **最新驗證**：`flutter analyze` 0 issues、`flutter test` 27/27 passed

---

## Phase 1：核心引擎、萬年曆與設定頁（MVP / P0）

- [x] **專案骨架與資源設定**：建立 `lib/models/`、`lib/core/`、`lib/data/`、`lib/theme/`、`lib/ui/`、`lib/utils/`、`assets/data/`、`assets/icons/`、`assets/images/`、`tools/` 分層目錄，並於 `pubspec.yaml` 宣告靜態資源。
- [x] **預設繁體中文與 `lunar` 繁化層**：導入 `flutter_localizations`（預設 `Locale('zh', 'TW')`）與零依賴 `lib/utils/s2t.dart`（完整覆蓋 `lunar-1.8.0` 輸出繁轉）。
- [x] **核心曆法引擎**：整合純 Dart `lunar` 套件實作 `lib/core/almanac_engine.dart`（1900–2100 邊界防護、早晚子時、閏月、節氣交接時刻、`daysInLunarMonth` 大小月判斷）與單元測試。
- [x] **12 種全四字主題與 UI/UX Pro Max 字體**：實作 `lib/theme/almanac_themes.dart`（8 套亮色 + 4 套暗色獨立排於主題列最下方）、8 層 `TextTheme`、`settings_store.dart`（移除雙預設模式，改為直接任選）。
- [x] **完整宜忌白話與現代詞典**：建立 `assets/data/dictionary/yi_ji_terms_zh_tw.json`（完整收錄 `LunarUtil.YI_JI` 共 142 筆詞彙與現代生活提示）。
- [x] **有底圖開機頁與獨立設定分頁**：`splash_page.dart`（43 KB 底圖、預設 3 秒可設 0–5 秒、點擊略過）；底部工作列（`萬年曆`／`回到今天`／`工具`／`設定`）與獨立 `settings_page.dart`（含每週開始日預設週日）。
- [x] **萬年曆主頁與雙向跳轉**：月曆快取、左右滑動切月、國定假日／補班日／節慶／自訂日期細線框與標籤標示、今天農曆字體特別高亮、初一／十五／節氣色點、國曆 ⇄ 農曆（含閏月）跳轉視窗；下方選取日黃曆卡含「複製今日黃曆文字」。
- [x] **十二時辰吉凶一行兩列**：2 欄 × 6 列排版、高亮目前所在時辰、點擊彈出時辰宜忌明細；再點「吉凶說明」關閉後返回上一層時辰明細（不跳回頂層）。
- [x] **全平台原生 App Icon 與單檔 Tray Launcher**：套用彩色 App Icon 至 Android / iOS / macOS / Windows / Web；GitHub Actions 支援各平台與 Web 單檔（無黑框＋常駐單色 Tray、macOS `.app` `LSUIElement: true`）獨立勾選編譯。
- [x] **Web 體積基準紀錄**：`flutter build web --release` 實測 `main.dart.js` 3.5 MB（gzip **1.00 MB**）、`assets/` 3.0 MB、MaterialIcons **99.7% tree-shaken**（5 KB）、Wasm dry-run 通過。

---

## Phase 2：效率工具、在地化與跨世代功能（P0～P1）

- [x] **多區域假日資料與轉檔腳本**：已撰寫 `tools/convert_dgpa_holidays.dart`，並建立 `manifest.json`、`tw_2026.json`、`tw_2027.json`、`cn_2026.json`、`hk_2026.json`、`sg_2026.json`、`my_2026.json`。
- [x] **假日倉儲（主次區域合併）**：已實作 `HolidayRepository.loadMergedByDate()` 與 `SettingsPage` 主要／附加區域切換；`HomePage` 與 `ToolsPage` 即時連動。
- [ ] **可選 CDN `manifest.json` 靜默增量更新**：目前僅保留 `enableRemoteHolidaySync` 設定欄位與離線降級，尚未實作背景 HTTP 抓檔快取。
- [x] **連假與請假攻略計算機**：已實作 `leave_optimizer.dart` 與 `ToolsPage` UI（自動依主要區域計算「請 X 休 Y」並附 LINE 攻略複製）。
- [x] **萬能快捷搜尋**：已實作 `quick_search_engine.dart` 與搜尋列 UI（國曆日期、下個初一/十五、農曆月日、節慶、節氣、「搬家 週末」）。
- [x] **大眾版吉日查詢器**：已實作 `auspicious_finder.dart` 與 UI（事件、區間、排除生肖、僅週末/假日、LINE 快篩文字、單筆加入 Google 日曆）。
- [x] **8 大宗教節慶與變動算法**：已匯入 63 筆 `religious_festivals.json`，實作 `variable_festival_calc.dart`（小月 30→29、閏月不重複、Computus 復活節、感恩節、伊斯蘭曆對照）。
- [x] **系統子分類＋宗教分類開關與倒數日**：已在 `SettingsPage` 實作 7 項系統子分類（國定假日、補班日、初一十五、做牙、節氣、自訂生日紀念日、極簡手帳備忘）與 8 大宗教分類開關（全開／全關），並與 `HomePage`／`CountdownService` 即時連動。
- [x] **自訂節日與極簡手帳（完整 UI）**：已實作 `custom_festival_store.dart` 與 `ToolsPage` UI（新增／刪除、自訂類別新增與顯示開關、農曆閏月、JSON 匯出下載、JSON 匯入嚴格驗證預覽與 3 種合併策略、月曆格與當日卡同步顯示）。
- [x] **行事曆匯出分流（Web 實檔下載＋Google 日曆）**：已實作 `ics_exporter.dart`、`ToolsPage` 未來 N 年農曆生日 `.ics` 匯出器與齋期 `.ics` 匯出（Web 直接下載 `.ics`/`.json` 並另開 Google 日曆分頁；原生暫採複製連結/內容 Fallback）。
- [x] **齋期清單**：已實作 `fasting_filter.dart` 與齋期彈窗（含 `.ics` 匯出）。
- [x] **獨立書畫落款產生器頁面**：參考 Google Drive `落款/` 資料表，匯入 `assets/data/calligraphy_colophon_time.json`（含 `己未`、`壬戌`、`朏` 校訂），實作 `calligraphy_colophon_time.dart`、`colophon_generator.dart`、`vertical_colophon_preview.dart`、`colophon_page.dart`（獨立頁，支援 4 風格、6 日期記法、分類式雅稱、月相「晦」與小月除夕自動對應、橫／直排預覽、署名印章、多種組合一覽與偏好記憶），並於 `ToolsPage` 保留快捷複製與「開啟頁面」入口；原有 `colophon_formatter.dart` 維持相容。
- [x] **語系切換與簡體宜忌詞典**：已實作 `SettingsPage` 語系切換（`zh_TW` / `zh_CN` / `auto`）、`main.dart` `MaterialApp.locale` 動態切換與 142 筆 `yi_ji_terms_zh_cn.json`（UI 介面字串 ARB 翻譯待後續視需求補齊）。
- [ ] **可選原生行事曆／檔案分享外掛**：`add_2_calendar` / `share_plus` / `open_filex`（目前維持零額外原生外掛）。

---

## Phase 3：社群分享、戶外生活節奏與全平台部署（P2）

- [x] **字型子集化優化工具**：已建立 `tools/subset_fonts.py`（自動蒐集專案常用字並以 `pyftsubset` 輸出 `< 300 KB` 標題宋體子集），App 預設維持系統字型零額外體積。
- [x] **IG 限動／LINE 美圖分享卡**：已實作 `lib/ui/share_card_modal.dart`（`RepaintBoundary` 渲染 `1:1` LINE 方圖與 `9:16` IG 限動、套用主題風格、高解析 PNG 渲染與純文字複製）。
- [x] **零定位戶外與生活節奏卡**：已建立 `assets/data/cities.json`（11 個華人主要城市），實作 `lib/core/sun_times_calc.dart`（NOAA 離線日出日落／黃金時刻／簡易潮汐／節氣時令建議），並持久化 `selectedCityId`。
- [x] **文史年代雙向換算**：已實作 `lib/core/era_converter.dart`（西元 ⇄ 民國 ⇄ 干支／生肖）與 `ToolsPage` UI（含一鍵跳轉該年萬年曆）。
- [x] **GitHub Actions 年度假日更新工作流**：已建立 `.github/workflows/update-holidays.yml`（每年 6 月排程＋手動指定年份與 CSV 網址轉檔）。
- [ ] **可選原生擴充（Phase 4）**：iOS / Android 原生 Home Widget（Swift/Kotlin）與本機排程通知。

---

## 待辦與下次接續建議
- [ ] Web／桌面端實際目視檢查獨立書畫落款頁（直排捲動、印章、深色主題對比）並視需要補 widget test。
- [ ] 視需求補齊 `zh_CN` ARB 介面翻譯與 `YiJiDict` 簡體載入切換。
- [ ] 視需求實作 `manifest.json` 遠端靜默假日同步。

