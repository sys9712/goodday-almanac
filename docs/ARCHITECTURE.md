# 系統架構規格書（ARCHITECTURE）

- **版本**：v2.0（純 Flutter / Dart 全平台離線優先架構）

---

## 一、 技術選型決策紀錄（ADR-001：Flutter vs Go vs Rust）

- **背景**：專案要求跨 6 平台（iOS / Android / macOS / Windows / Linux / Web）、速度快、檔案小、好維護。
- **評估比較**：

| 維度 | 純 Flutter (Dart) 【採用】 | Flutter + Rust (FFI / FRB) | Flutter + Go (gomobile / CGo) |
| :--- | :--- | :--- | :--- |
| 跨全平台 | 一套程式碼直出 6 平台 | 需額外編譯多平台 native / WASM | CGo 跨平台與 Web 編譯門檻高 |
| 運算效能 | Dart AOT 極快；曆法運算 `< 5ms` | 極快但 FFI 邊界序列化可能抵銷優勢 | GC 與 FFI 邊界有額外開銷 |
| 檔案體積 | **最小**（不重複打包第二套 runtime） | 略增（多份 native lib + bridge code） | **明顯偏大**（帶 Go GC runtime） |
| 維護成本 | **最低**（單一語言、單一建置鏈） | 高（雙語言 + codegen 維護） | 高（雙語言 + CGo 維護） |

- **決策**：採用 **純 Flutter (Dart)** 單一語言架構，核心曆法採用零第三方依賴之純 Dart **`lunar` 套件**。
- **未來例外條件**：若未來需將曆法引擎獨立輸出為給 Swift / Kotlin / Python / Node 共用的跨語言 SDK，再評估將核心層抽離為 Rust。

---

## 二、 系統架構圖

```mermaid
flowchart TB
    subgraph Client["Flutter 全平台客戶端（iOS / Android / macOS / Windows / Linux / Web PWA）"]
        UI["UI 層 (lib/ui/)<br/>每日看板 / 萬年曆 / 連假攻略 / 快捷搜尋 / 吉日查詢<br/>手帳與自訂節日 / 節慶開關與倒數 / 美圖卡 / 生活節奏"]
        Theme["主題與模式系統 (lib/theme/)<br/>ThemeExtension&lt;AlmanacTheme&gt; + 雙預設模式(modern/elder)"]
        L10n["多語系層 (lib/l10n/)<br/>ARB: zh_TW / zh_CN / auto"]
        Core["核心純運算層 (lib/core/)<br/>almanac_engine / auspicious_finder / leave_optimizer<br/>quick_search_engine / variable_festival_calc / countdown_service<br/>sun_times_calc / ics_exporter / colophon_formatter / fasting_filter"]
        DataCode["資料存取層 (lib/data/)<br/>holiday_repository / custom_festival_store / settings_store"]
        Assets["靜態資源層 (assets/data/)<br/>holidays/ / festivals/ / dictionary/ / cities.json"]
        Models["模型契約層 (lib/models/)<br/>DayAlmanac / HolidayItem / FestivalItem / CustomFestivalDate / UserSettings"]
    end

    ExternalCal["外部行事曆<br/>Google / Apple Calendar"]
    CDN["選用靜態 CDN / GitHub Pages<br/>manifest.json + 年度假日 JSON"]
    NativeOS["原生系統能力<br/>Home Widget / 本機通知 (Web 優雅降級)"]

    UI --> Core
    UI --> DataCode
    UI -.->|"讀取 Tokens"| Theme
    UI -.->|"讀取文案"| L10n
    Core --> Assets
    DataCode --> Assets
    Core -->|"零第三方依賴"| LunarPkg["純 Dart lunar 套件"]
    Core -->|"單筆 URL / 多筆 .ics"| ExternalCal
    DataCode -.->|"選用背景更新（可關閉）"| CDN
    Core -.->|"iOS / Android 為主"| NativeOS
    UI -.-> Models
    Core -.-> Models
    DataCode -.-> Models
```

---

## 三、 資料模型與 ER 圖

```mermaid
erDiagram
    DAY_ALMANAC ||--o{ HOUR_FORTUNE : contains
    DAY_ALMANAC ||--o{ HOLIDAY_ITEM : matches
    DAY_ALMANAC }o--o{ FESTIVAL_ITEM : matches
    DAY_ALMANAC }o--o{ YI_JI_TERM : lists
    CUSTOM_CATEGORY ||--o{ CUSTOM_FESTIVAL_DATE : contains
    USER_SETTINGS }o--|| CITY_COORD : references

    DAY_ALMANAC {
        string solarDate PK "YYYY-MM-DD"
        string lunarDate "農曆年月日(含閏月標記)"
        string yearGanZhi "干支紀年"
        string monthGanZhi "干支紀月"
        string dayGanZhi "干支紀日"
        string solarTerm "節氣名稱(若無則空)"
        string solarTermTime "交節精確時刻 HH:mm"
        string chongSha "今日沖煞"
        string jianChu "十二建除"
        string xingXiu "二十八星宿"
        string pengZu "彭祖百忌"
        string taiShen "胎神占方"
        string luckyDirections "財/喜/福/貴人方位"
        string moonPhase "月相"
        string monthAlias "月份雅稱"
        string dayAlias "日期別稱"
        string fastingTag "齋期標記(六齋/十齋/初一十五)"
    }

    HOUR_FORTUNE {
        string hourBranch PK "時辰地支(子~亥)"
        string timeRange "時段"
        string ganZhi "干支紀時"
        string fortune "吉/凶"
        string yiList "宜事項"
        string jiList "忌事項"
    }

    YI_JI_TERM {
        string term PK "傳統詞彙"
        string plainTitle "白話簡稱"
        string description "白話解釋"
        string modernHint "年輕人/現代生活對應提示"
        string category "分類(婚嫁/居家/商業/出行/生活)"
    }

    HOLIDAY_ITEM {
        string date PK "YYYY-MM-DD"
        string name "假日或補班名稱"
        string type "national_holiday / makeup_work"
        boolean isOffDay "是否放假"
        string region "TW / CN / HK / MY / SG"
        string source "來源標識(如 dgpa / holiday-cn)"
    }

    FESTIVAL_ITEM {
        string id PK "唯一代碼"
        string category "buddhism/taoism/folk/yikuantao/christianity/catholicism/islam/other"
        string name "節慶名稱"
        string calendar "lunar / solar / variable"
        int month "月份(variable 可空)"
        int day "日期(variable 可空)"
        string note "說明與備註"
    }

    CUSTOM_CATEGORY {
        string id PK "UUID"
        string name "類別名稱(如 家族/社團/手帳備忘)"
        string colorToken "引用 ThemeExtension 語意色鍵名"
        boolean visible "是否顯示於月曆/看板"
        string updatedAt "ISO-8601"
    }

    CUSTOM_FESTIVAL_DATE {
        string id PK "UUID"
        string categoryId FK "所屬類別"
        string title "標題"
        string calendarType "solar / lunar"
        int year "選填，單日備忘時使用"
        int month "月"
        int day "日"
        boolean repeatYearly "true=每年重複, false=單日手帳備忘"
        boolean isLeapMonth "農曆閏月比對"
        boolean pinned "是否釘選至倒數清單頂端"
        int remindDaysBefore "本機提醒提前天數(-1=不提醒)"
        string note "簡短備註"
    }

    CITY_COORD {
        string id PK "如 taipei / hk / sg"
        string name "城市名稱"
        double lat "緯度"
        double lng "經度"
        double utcOffset "時區偏移"
    }

    USER_SETTINGS {
        string profileMode "modern / elder"
        string themeId "paper / dark / glass / high_contrast"
        string fontSize "normal(1.0) / large(1.25) / xlarge(1.45)"
        string localeMode "auto / zh_TW / zh_CN"
        string primaryRegion "TW / CN / HK / MY / SG"
        string additionalRegions "JSON 陣列"
        boolean enableRemoteHolidaySync "可選 CDN 靜默更新(預設 true)"
        string selectedCityId "預設城市(零 GPS)"
        string enabledCategoriesJson "統一存放系統子分類與 8 大宗教開關之版本化 JSON"
        string lastExcludedZodiac "上次排除之生肖"
    }
```

---

## 四、 `shared_preferences` 統一儲存契約

為避免鍵值分散與衝突，統一僅使用少量明確鍵名（全部包裹於 `settings_store.dart` 安全讀寫，無痕模式自動 `try/catch` 降級回預設值）：

- `almanac_user_settings_v2`：序列化之 `USER_SETTINGS` JSON 字串（含 `profileMode`、`themeId`、`fontSize`、`localeMode`、`primaryRegion`、`additionalRegions`、`selectedCityId`、`enableRemoteHolidaySync`、`enabledCategories`）。
- `almanac_custom_festivals_v2`：共用本機儲存之 `CUSTOM_CATEGORY` 與 `CUSTOM_FESTIVAL_DATE`（含極簡單日手帳備忘），Schema 詳見 `DATA_SPEC.md`。
- `almanac_holiday_cache_<region>_<year>`：可選 CDN 下載之單年假日 JSON 快取與 `manifest` 版本號。

**`enabledCategories` 預設開關**：
- 系統子分類：`national_holiday: true`、`first_fifteenth: true`、`zuoya: false`、`traditional: true`、`fasting: false`、`solar_term: true`、`custom_birthday: true`、`daily_memo: true`
- 宗教與民俗分類（8 類）：`buddhism: true`、`taoism: true`、`folk: true`、`yikuantao: false`、`christianity: false`、`catholicism: false`、`islam: false`、`other: false`

---

## 五、 主題 Design Tokens 規範（取代獨立 `.dart` 樣板）

透過 `ThemeExtension<AlmanacTheme>` 管理，全 App 嚴禁硬編碼色碼與預設 Material 3 厚重陰影：

| Token | `paper`（宣紙極簡） | `dark`（黛藍墨夜） | `glass`（毛玻璃現代） | `high_contrast`（高對比長輩） |
| :--- | :--- | :--- | :--- | :--- |
| `background` | `#F8F5EE` | `#151922` | `#ECEFF4` | `#FFFFFF` |
| `surface` | `#FDFBF7` | `#1E2430` | `#B3FFFFFF` | `#FFFFFF` |
| `border` | `#E2DDD2` | `#30394A` | `#66FFFFFF` | `#111111` |
| `textPrimary` | `#1E1E1E` | `#ECE7DD` | `#1D222C` | `#000000` |
| `textSecondary` | `#5F5B53` | `#A7B0C0` | `#566070` | `#222222` |
| `accent` | `#B83B3B` | `#D16A63` | `#C24949` | `#A00000` |
| `yiColor` / `yiBg` | `#2F5D50` / `#EAF2EF` | `#7BB8A4` / `#1E332D` | `#28725D` / `#1F28725D` | `#004D2A` / `#E6F4EC` |
| `jiColor` / `jiBg` | `#B83B3B` / `#FAECEC` | `#E07A73` / `#382325` | `#C24949` / `#1FC24949` | `#990000` / `#FDEAEA` |
| `borderWidth` / `cardRadius` | `0.8` / `12.0` | `0.8` / `12.0` | `1.0` / `16.0` | `1.5` / `8.0` |
| 裝飾開關 | `enablePaperTexture: true` | 皆 `false` | `enableBlurSurface: true` | 皆 `false`（去雜訊） |

---

## 六、 核心演算法與體積優化設計

### 6.1 字型子集化與打包策略（最小體積關鍵）
1. **內文**：直接使用平台系統字型（iOS/macOS `PingFang TC`、Android `Noto Sans CJK TC`、Windows `Microsoft JhengHei`），零額外體積。
2. **標題／干支裝飾宋體**：由 `tools/subset_fonts.py` 提取常用字（數字、干支、農曆月日、24 節氣、宜忌核心詞、常用標點與介面標題，約 400–800 字）產出輕量 `.ttf`/`.woff2` 子集（目標 `< 300 KB`），並設定系統字型為 fallback。
3. **打包指令建議**：
   - Android：`flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols`（上架改用 `appbundle`）。
   - Web：`flutter build web --release --wasm`（依套件相容性自動回退 CanvasKit）。

### 6.2 變動宗教節日與小月處理（`variable_festival_calc.dart`）
- **農曆小月 30 日**：若目標 `day == 30` 且該農曆月實際僅 29 天，自動改比對該月 29 日（如地藏王菩薩聖誕、藥師佛聖誕、關鬼門）。
- **閏月**：預設僅比對非閏月（`isLeapMonth == false`），避免同一年出現兩次節慶。
- **基督教／天主教復活節與衍生節日**：以 **Computus（Meeus/Jones/Butcher）** 純數學演算法離線計算（1900–2100 精準無誤），再推算棕枝主日（-7）、受難日（-2）、聖灰禮儀日（-46）、耶穌升天節（+39）、聖靈降臨節（+49）。
- **感恩節**：11 月第 4 個星期四純規則計算。
- **伊斯蘭教節慶**：因新月觀測各地略有差異，採用 `religious_festivals.json` 內的 `year_overrides` 年份對照表處理。

### 6.3 零定位日出日落與黃金時刻（`sun_times_calc.dart`）
- 使用 NOAA / Meeus 簡化太陽赤緯與時角公式，輸入 `DateTime` 與使用者選取的 `CITY_COORD`（緯度、經度、UTC 偏移），離線輸出日出、日落、日照長度與黃金時刻區間（日出後／日落前約 45–60 分鐘）。**無須任何 GPS 權限。**

### 6.4 連假與請假攻略計算機（`leave_optimizer.dart`）
- 讀取主要區域當年（及下一年）假日陣列，標記「已放假（週末＋`isOffDay: true`）」與「需補班（`type: makeup_work`）」。
- 以滑動視窗掃描所有可請假長度 `k ∈ [1..4]` 天的工作日區間，找出連續總休假天數最長且「請假槓桿比 = 總休假 / 請假天數」最高的組合，輸出「請 X 休 Y」卡片清單。

### 6.5 平台能力與優雅降級策略
| 能力 | iOS / Android | macOS / Windows / Linux | Web (PWA) |
| :--- | :--- | :--- | :--- |
| 曆法、搜尋、攻略、手帳 | ✅ 完整離線 | ✅ 完整離線 | ✅ 完整離線（`localStorage`） |
| 單筆行事曆 | Google Calendar URL / `add_2_calendar` | Google Calendar URL / `.ics` | Google Calendar URL / `.ics` 下載 |
| 多筆批次 `.ics` | `share_plus` / `open_filex` | 存檔並開啟預設程式 | 瀏覽器下載＋簡短匯入提示 |
| Home Widget | 原生 Widget（Swift/Kotlin） | 不列入初期範圍 | 不支援（以首頁看板／倒數替代） |
| 本機提醒通知 | 原生排程通知 | 選用桌面通知 | 零權限降級（改引導 `.ics`） |

---

## 七、 錯誤處理與邊界降級契約

1. **邊界日期防護**：`almanac_engine` 若收到超出 `1900–2100` 年之日期，回傳明確提示訊息，嚴禁崩潰或靜默錯誤。
2. **`shared_preferences` 降級**：無痕模式或儲存受限時捕捉例外，自動退回預設值（`modern` 模式、`paper` 主題、標準字體），不阻斷核心查詢。
3. **假日 JSON 缺失與遠端更新失敗**：某年度 JSON 不存在或 CDN 逾時／校驗失敗時，靜默退回內建打包資料，畫面照常顯示曆法與民俗節日。
4. **JSON 匯入驗證**：自訂節日／手帳備忘匯入前必須驗證 `format == "almanac_custom_festivals"` 與 `schemaVersion`；格式損毀時友善報錯，禁止覆寫既有本機資料。
5. **`.ics` 小月與閏月容錯**：遇閏月或小月無 30 日時，明確標示處理規則並於匯出前提供清單預覽。
