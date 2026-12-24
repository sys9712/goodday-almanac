# 靜態資料規格與預設種子（DATA_SPEC）

- **版本**：v2.0
- **存放目錄**：所有靜態 JSON 統一置於 **`assets/data/`**（於 `pubspec.yaml` 宣告），`lib/data/` 僅放 Dart 存取程式碼。

---

## 一、 `assets/data/` 目錄結構

```text
assets/data/
├── cities.json                         # 零 GPS 預設華人主要城市座標清單
├── dictionary/
│   ├── yi_ji_terms_zh_tw.json          # 宜忌傳統詞彙白話＋現代生活對應（繁體）
│   └── yi_ji_terms_zh_cn.json          # 宜忌傳統詞彙白話＋現代生活對應（簡體）
├── festivals/
│   └── religious_festivals.json        # 8 大宗教與民俗節慶預設種子清單
└── holidays/
    ├── manifest.json                   # 多區域年度假日版本索引（離線內建＋可選 CDN 增量更新）
    ├── tw_2025.json                    # 台灣（行政院人事行政總處）
    ├── tw_2026.json
    ├── cn_2026.json                    # 中國大陸（holiday-cn）
    ├── hk_2026.json                    # 香港（GovHK 公眾假期）
    ├── my_2026.json                    # 馬來西亞（聯邦公假）
    └── sg_2026.json                    # 新加坡（MOM Public Holidays）
```

---

## 二、 多區域假日與年度更新流程

### 2.1 官方／開源資料來源
| 區域代碼 | 區域 | 建議來源 | 年度公告時間 |
| :--- | :--- | :--- | :--- |
| `TW` | 台灣 | 行政院人事行政總處「政府行政機關辦公日曆表」（data.gov.tw CSV/JSON） | 每年約 5–6 月 |
| `CN` | 中國大陸 | 國務院辦公廳節假日安排／開源 `holiday-cn` 專案 | 每年約 10–11 月 |
| `HK` | 香港 | 香港政府「公眾假期」公開資料（1823 / GovHK / iCal） | 每年年中 |
| `SG` | 新加坡 | 新加坡人力部（MOM）Public Holidays 公開資料 | 每年公告隔年 |
| `MY` | 馬來西亞 | 首相署內閣部（Kabinet）聯邦公假表（未來可擴充州屬） | 每年公告隔年 |

### 2.2 `holidays/manifest.json` 範例
```json
{
  "schemaVersion": 1,
  "updatedAt": "2026-12-01T00:00:00Z",
  "files": {
    "TW": {
      "2026": { "path": "holidays/tw_2026.json", "version": 2, "sha256": "..." },
      "2027": { "path": "holidays/tw_2027.json", "version": 1, "sha256": "..." }
    },
    "CN": {
      "2026": { "path": "holidays/cn_2026.json", "version": 1, "sha256": "..." }
    }
  }
}
```

### 2.3 單年假日檔 Schema（如 `tw_2026.json`）
```json
{
  "region": "TW",
  "year": 2026,
  "source": "dgpa",
  "items": [
    { "date": "2026-01-01", "name": "開國紀念日", "type": "national_holiday", "isOffDay": true },
    { "date": "2026-02-07", "name": "補行上班", "type": "makeup_work", "isOffDay": false }
  ]
}
```
- **零後端自動化**：每年由 GitHub Actions 定期執行 `tools/convert_dgpa_holidays.dart` 更新靜態 JSON 與 `manifest.json`，App 離線優先，有網路且設定開啟時才背景比對下載單年快取。

---

## 三、 宜忌白話與現代生活詞典 Schema（`yi_ji_terms_*.json`）

同時服務長輩（白話直覺）與年輕人（現代生活對應情境）：

```json
[
  {
    "term": "沐浴",
    "plainTitle": "清潔沐浴／放鬆身心",
    "description": "古指齋戒淨身，去除穢氣與疲憊。",
    "modernHint": "適合泡澡、做 SPA、深度清潔保養或徹底放鬆休息。",
    "category": "life"
  },
  {
    "term": "開市",
    "plainTitle": "開店營業／啟動事業",
    "description": "商家開張、開業或恢復營業的吉利日子。",
    "modernHint": "適合新店開幕、網拍上架、專案正式啟動或發布作品。",
    "category": "business"
  }
]
```

---

## 四、 零 GPS 預設城市座標清單（`assets/data/cities.json`）

供 `sun_times_calc.dart` 離線計算日出日落與黃金時刻使用：

```json
[
  { "id": "taipei", "name": "台北", "region": "TW", "lat": 25.0330, "lng": 121.5654, "utcOffset": 8.0 },
  { "id": "taichung", "name": "台中", "region": "TW", "lat": 24.1477, "lng": 120.6736, "utcOffset": 8.0 },
  { "id": "tainan", "name": "台南", "region": "TW", "lat": 22.9999, "lng": 120.2269, "utcOffset": 8.0 },
  { "id": "kaohsiung", "name": "高雄", "region": "TW", "lat": 22.6273, "lng": 120.3014, "utcOffset": 8.0 },
  { "id": "hualien", "name": "花蓮", "region": "TW", "lat": 23.9872, "lng": 121.6016, "utcOffset": 8.0 },
  { "id": "hongkong", "name": "香港", "region": "HK", "lat": 22.3193, "lng": 114.1694, "utcOffset": 8.0 },
  { "id": "macau", "name": "澳門", "region": "HK", "lat": 22.1987, "lng": 113.5439, "utcOffset": 8.0 },
  { "id": "singapore", "name": "新加坡", "region": "SG", "lat": 1.3521, "lng": 103.8198, "utcOffset": 8.0 },
  { "id": "kuala_lumpur", "name": "吉隆坡", "region": "MY", "lat": 3.1390, "lng": 101.6869, "utcOffset": 8.0 },
  { "id": "shanghai", "name": "上海", "region": "CN", "lat": 31.2304, "lng": 121.4737, "utcOffset": 8.0 },
  { "id": "beijing", "name": "北京", "region": "CN", "lat": 39.9042, "lng": 116.4074, "utcOffset": 8.0 }
]
```

---

## 五、 自訂節日與極簡手帳備忘共用 Schema（`almanac_custom_festivals`, `schemaVersion: 2`）

本機儲存鍵 `almanac_custom_festivals_v2` 與 `.json` 匯出／匯入檔共用同一套結構；`repeatYearly: false` 即作為「單日極簡手帳／農曆備忘」：

```json
{
  "format": "almanac_custom_festivals",
  "schemaVersion": 2,
  "exportedAt": "2026-12-24T00:00:00Z",
  "categories": [
    {
      "id": "cat-family",
      "name": "家族紀念日",
      "colorToken": "accent",
      "visible": true,
      "updatedAt": "2026-12-24T00:00:00Z"
    },
    {
      "id": "cat-memo",
      "name": "我的手帳備忘",
      "colorToken": "yiColor",
      "visible": true,
      "updatedAt": "2026-12-24T00:00:00Z"
    }
  ],
  "dates": [
    {
      "id": "evt-grandma-bday",
      "categoryId": "cat-family",
      "title": "外婆農曆生日",
      "calendarType": "lunar",
      "year": null,
      "month": 8,
      "day": 12,
      "repeatYearly": true,
      "isLeapMonth": false,
      "pinned": true,
      "remindDaysBefore": 3,
      "note": "提前訂蛋糕"
    },
    {
      "id": "memo-2027-01-15",
      "categoryId": "cat-memo",
      "title": "牙醫回診",
      "calendarType": "solar",
      "year": 2027,
      "month": 1,
      "day": 15,
      "repeatYearly": false,
      "isLeapMonth": false,
      "pinned": false,
      "remindDaysBefore": 1,
      "note": "下午 3 點"
    }
  ]
}
```

- **匯入驗證規則**：須檢查 `format == "almanac_custom_festivals"` 與 `schemaVersion`（向下相容 `v1`，自動補上預設欄位 `year: null`、`pinned: false`、`remindDaysBefore: -1`）；格式損毀時禁止清空或覆寫既有本機資料。
- **合併策略**：匯入前顯示預覽摘要（新增類別數、新增日期數、衝突數），提供「僅新增」、「合併覆蓋（依 ID 更新）」、「忽略重複」三種選項。

---

## 六、 宗教與民俗節慶預設開關與種子（`assets/data/festivals/religious_festivals.json`）

| 分類代碼 (`category`) | 顯示名稱 | 預設狀態 | 變動日期／特殊規則 |
| :--- | :--- | :--- | :--- |
| `buddhism` | 佛教節慶 | `true` | 農曆 7/30、9/30 遇小月自動改比對 29 日 |
| `taoism` | 道教節慶 | `true` | 閏月預設不重複比對 |
| `folk` | 民間信仰 | `true` | 農曆 7/30 關鬼門遇小月自動改比對 29 日 |
| `yikuantao` | 一貫道 | `false` | 依農曆固定月日比對 |
| `christianity` | 基督教（新教） | `false` | 復活節與衍生節日用 Computus 算法；感恩節用 11 月第 4 個星期四 |
| `catholicism` | 天主教 | `false` | 聖灰禮儀日／耶穌升天節用 Computus 算法衍生 |
| `islam` | 伊斯蘭教 | `false` | 採 `year_overrides` 年份對照表（依新月觀測略有地區差異） |
| `other` | 其他宗教／多元文化 | `false` | 國曆／農曆或未來擴充 `year_overrides` |

> 同日多分類命中（例如農曆七月十五同時對應佛教「盂蘭盆節」與道教「中元節／地官大帝聖誕」）時，依已開啟分類**完整條列顯示**，不可互相覆蓋。

### 6.1 預設種子 JSON

```json
[
  {
    "id": "buddhism_maitreya_birthday",
    "category": "buddhism",
    "name": "彌勒菩薩聖誕",
    "calendar": "lunar",
    "month": 1,
    "day": 1,
    "note": "正月初一，佛教尊奉之當來下生彌勒尊佛聖誕"
  },
  {
    "id": "buddhism_guanyin_birthday",
    "category": "buddhism",
    "name": "觀音菩薩聖誕",
    "calendar": "lunar",
    "month": 2,
    "day": 19,
    "note": "觀世音菩薩三大紀念日之一"
  },
  {
    "id": "buddhism_samantabhadra_birthday",
    "category": "buddhism",
    "name": "普賢菩薩聖誕",
    "calendar": "lunar",
    "month": 2,
    "day": 21,
    "note": "象徵大行願的普賢菩薩聖誕"
  },
  {
    "id": "buddhism_manjushri_birthday",
    "category": "buddhism",
    "name": "文殊菩薩聖誕",
    "calendar": "lunar",
    "month": 4,
    "day": 4,
    "note": "象徵大智慧的文殊師利菩薩聖誕"
  },
  {
    "id": "buddhism_vesak",
    "category": "buddhism",
    "name": "浴佛節（釋迦牟尼佛誕辰）",
    "calendar": "lunar",
    "month": 4,
    "day": 8,
    "note": "佛教重要節慶，寺院常舉行浴佛法會"
  },
  {
    "id": "buddhism_guanyin_enlightenment",
    "category": "buddhism",
    "name": "觀音菩薩成道日",
    "calendar": "lunar",
    "month": 6,
    "day": 19,
    "note": "觀世音菩薩三大紀念日之一"
  },
  {
    "id": "buddhism_ullambana",
    "category": "buddhism",
    "name": "盂蘭盆節（佛歡喜日）",
    "calendar": "lunar",
    "month": 7,
    "day": 15,
    "note": "僧眾結夏安居圓滿日，佛教重視孝親報恩"
  },
  {
    "id": "buddhism_ksitigarbha_birthday",
    "category": "buddhism",
    "name": "地藏王菩薩聖誕",
    "calendar": "lunar",
    "month": 7,
    "day": 30,
    "note": "若當月為小月（29日），多提前於七月廿九紀念"
  },
  {
    "id": "buddhism_guanyin_renunciation",
    "category": "buddhism",
    "name": "觀音菩薩出家日",
    "calendar": "lunar",
    "month": 9,
    "day": 19,
    "note": "觀世音菩薩三大紀念日之一"
  },
  {
    "id": "buddhism_medicine_buddha",
    "category": "buddhism",
    "name": "藥師佛聖誕",
    "calendar": "lunar",
    "month": 9,
    "day": 30,
    "note": "若當月為小月（29日），多提前於九月廿九紀念"
  },
  {
    "id": "buddhism_amitabha_birthday",
    "category": "buddhism",
    "name": "阿彌陀佛聖誕",
    "calendar": "lunar",
    "month": 11,
    "day": 17,
    "note": "西方極樂世界阿彌陀佛聖誕"
  },
  {
    "id": "buddhism_bodhi_day",
    "category": "buddhism",
    "name": "臘八節（佛陀成道日）",
    "calendar": "lunar",
    "month": 12,
    "day": 8,
    "note": "釋迦牟尼佛成道紀念日，寺院多有施臘八粥習俗"
  },
  {
    "id": "taoism_tiangong",
    "category": "taoism",
    "name": "天公生（玉皇大帝萬壽）",
    "calendar": "lunar",
    "month": 1,
    "day": 9,
    "note": "道教重要大典，常見初八深夜至初九凌晨祭拜"
  },
  {
    "id": "taoism_shangyuan",
    "category": "taoism",
    "name": "上元節（天官大帝聖誕）",
    "calendar": "lunar",
    "month": 1,
    "day": 15,
    "note": "三元節之一，天官賜福"
  },
  {
    "id": "taoism_laozi_birthday",
    "category": "taoism",
    "name": "太上老君聖誕",
    "calendar": "lunar",
    "month": 2,
    "day": 15,
    "note": "道教三清之一道德天尊（老子）聖誕"
  },
  {
    "id": "taoism_xuantian_birthday",
    "category": "taoism",
    "name": "玄天上帝聖誕",
    "calendar": "lunar",
    "month": 3,
    "day": 3,
    "note": "北極玄天上帝（上帝公）聖誕"
  },
  {
    "id": "taoism_baosheng_birthday",
    "category": "taoism",
    "name": "保生大帝聖誕",
    "calendar": "lunar",
    "month": 3,
    "day": 15,
    "note": "醫藥之神大道公聖誕"
  },
  {
    "id": "taoism_lu_dongbin",
    "category": "taoism",
    "name": "孚佑帝君聖誕（呂仙祖）",
    "calendar": "lunar",
    "month": 4,
    "day": 14,
    "note": "純陽祖師呂洞賓聖誕"
  },
  {
    "id": "taoism_zhang_tianshi",
    "category": "taoism",
    "name": "張天師聖誕",
    "calendar": "lunar",
    "month": 5,
    "day": 18,
    "note": "正一派祖師張道陵天師聖誕"
  },
  {
    "id": "taoism_zhongyuan",
    "category": "taoism",
    "name": "中元節（地官大帝聖誕）",
    "calendar": "lunar",
    "month": 7,
    "day": 15,
    "note": "三元節之一，地官赦罪，民間同步舉行普渡"
  },
  {
    "id": "taoism_doumu_birthday",
    "category": "taoism",
    "name": "斗姥元君聖誕",
    "calendar": "lunar",
    "month": 9,
    "day": 9,
    "note": "北斗眾星之母斗姥元君聖誕"
  },
  {
    "id": "taoism_xiayuan",
    "category": "taoism",
    "name": "下元節（水官大帝聖誕）",
    "calendar": "lunar",
    "month": 10,
    "day": 15,
    "note": "三元節之一，水官解厄"
  },
  {
    "id": "folk_welcome_gods",
    "category": "folk",
    "name": "接神日",
    "calendar": "lunar",
    "month": 1,
    "day": 4,
    "note": "恭迎灶神與眾神返回人間"
  },
  {
    "id": "folk_welcome_wealth",
    "category": "folk",
    "name": "迎財神（破五節）",
    "calendar": "lunar",
    "month": 1,
    "day": 5,
    "note": "店家常見開市迎財神習俗"
  },
  {
    "id": "folk_touya_earth_god",
    "category": "folk",
    "name": "頭牙（土地公聖誕）",
    "calendar": "lunar",
    "month": 2,
    "day": 2,
    "note": "福德正神聖誕，商家一年中首次做牙"
  },
  {
    "id": "folk_wenchang_birthday",
    "category": "folk",
    "name": "文昌帝君聖誕",
    "calendar": "lunar",
    "month": 2,
    "day": 3,
    "note": "考生與學子常參拜祈求功名順遂"
  },
  {
    "id": "folk_mazu_birthday",
    "category": "folk",
    "name": "媽祖聖誕",
    "calendar": "lunar",
    "month": 3,
    "day": 23,
    "note": "台灣民間重要慶典，三月瘋媽祖繞境活動"
  },
  {
    "id": "folk_xia_hai_city_god",
    "category": "folk",
    "name": "霞海城隍爺聖誕",
    "calendar": "lunar",
    "month": 5,
    "day": 13,
    "note": "台北大稻埕等地區重要民俗慶典"
  },
  {
    "id": "folk_guandi_birthday",
    "category": "folk",
    "name": "關聖帝君聖誕",
    "calendar": "lunar",
    "month": 6,
    "day": 24,
    "note": "武財神關公聖誕，受警界與商界敬奉"
  },
  {
    "id": "folk_ghost_gate_open",
    "category": "folk",
    "name": "開鬼門",
    "calendar": "lunar",
    "month": 7,
    "day": 1,
    "note": "農曆七月初一，民俗普渡祭祀月開始"
  },
  {
    "id": "folk_qixi_qiniangma",
    "category": "folk",
    "name": "七娘媽生（七夕）",
    "calendar": "lunar",
    "month": 7,
    "day": 7,
    "note": "孩童守護神七星娘娘聖誕，有做十六歲習俗"
  },
  {
    "id": "folk_ghost_gate_close",
    "category": "folk",
    "name": "關鬼門",
    "calendar": "lunar",
    "month": 7,
    "day": 30,
    "note": "農曆七月最後一日，小月則為七月廿九"
  },
  {
    "id": "folk_moon_elder_birthday",
    "category": "folk",
    "name": "月老星君聖誕",
    "calendar": "lunar",
    "month": 8,
    "day": 15,
    "note": "中秋節同日，祈求姻緣之神聖誕"
  },
  {
    "id": "folk_third_prince",
    "category": "folk",
    "name": "中壇元帥聖誕（三太子）",
    "calendar": "lunar",
    "month": 9,
    "day": 9,
    "note": "重陽節同日，哪吒三太子聖誕"
  },
  {
    "id": "folk_weiya",
    "category": "folk",
    "name": "尾牙",
    "calendar": "lunar",
    "month": 12,
    "day": 16,
    "note": "一年最後一次做牙，祭拜土地公感謝庇佑"
  },
  {
    "id": "folk_send_gods",
    "category": "folk",
    "name": "送神日",
    "calendar": "lunar",
    "month": 12,
    "day": 24,
    "note": "送灶神與眾神返天庭述職，並開始清屯大掃除"
  },
  {
    "id": "yikuantao_spring_ceremony",
    "category": "yikuantao",
    "name": "春季大典（老母大典）",
    "calendar": "lunar",
    "month": 3,
    "day": 15,
    "note": "一貫道四大季典之一，祭祀無極老母"
  },
  {
    "id": "yikuantao_summer_ceremony",
    "category": "yikuantao",
    "name": "夏季大典（老母大典）",
    "calendar": "lunar",
    "month": 6,
    "day": 15,
    "note": "一貫道四大季典之一，祭祀無極老母"
  },
  {
    "id": "yikuantao_autumn_ceremony",
    "category": "yikuantao",
    "name": "秋季大典（老母大典）",
    "calendar": "lunar",
    "month": 9,
    "day": 15,
    "note": "一貫道四大季典之一，祭祀無極老母"
  },
  {
    "id": "yikuantao_winter_ceremony",
    "category": "yikuantao",
    "name": "冬季大典（老母大典）",
    "calendar": "lunar",
    "month": 11,
    "day": 15,
    "note": "一貫道四大季典之一，祭祀無極老母"
  },
  {
    "id": "yikuantao_shizun_memorial",
    "category": "yikuantao",
    "name": "師尊成道紀念日",
    "calendar": "lunar",
    "month": 8,
    "day": 15,
    "note": "天然古佛成道紀念日"
  },
  {
    "id": "yikuantao_shimu_memorial",
    "category": "yikuantao",
    "name": "師母成道紀念日",
    "calendar": "lunar",
    "month": 2,
    "day": 23,
    "note": "中華聖母成道紀念日"
  },
  {
    "id": "christianity_palm_sunday",
    "category": "christianity",
    "name": "棕枝主日",
    "calendar": "variable",
    "note": "復活節前一週日，日期依當年曆法推算，建議搭配 year_overrides"
  },
  {
    "id": "christianity_good_friday",
    "category": "christianity",
    "name": "受難日",
    "calendar": "variable",
    "note": "復活節前兩天禮拜五，日期依當年曆法推算，建議搭配 year_overrides"
  },
  {
    "id": "christianity_easter",
    "category": "christianity",
    "name": "復活節",
    "calendar": "variable",
    "note": "春分月圓後首個主日，日期依當年曆法推算，建議搭配 year_overrides"
  },
  {
    "id": "christianity_pentecost",
    "category": "christianity",
    "name": "聖靈降臨節",
    "calendar": "variable",
    "note": "復活節後第50天，日期依當年曆法推算，建議搭配 year_overrides"
  },
  {
    "id": "christianity_reformation_day",
    "category": "christianity",
    "name": "宗教改革紀念日",
    "calendar": "solar",
    "month": 10,
    "day": 31,
    "note": "紀念馬丁路德提出九十五條論綱"
  },
  {
    "id": "christianity_thanksgiving",
    "category": "christianity",
    "name": "感恩節",
    "calendar": "variable",
    "note": "11月第四個星期四，日期依當年曆法推算，建議搭配 year_overrides"
  },
  {
    "id": "christianity_christmas",
    "category": "christianity",
    "name": "聖誕節",
    "calendar": "solar",
    "month": 12,
    "day": 25,
    "note": "慶祝耶穌基督降生之節慶"
  },
  {
    "id": "catholicism_epiphany",
    "category": "catholicism",
    "name": "主顯節",
    "calendar": "solar",
    "month": 1, 
    "day": 6,
    "note": "紀念耶穌顯現給世人（賢士朝拜）"
  },
  {
    "id": "catholicism_ash_wednesday",
    "category": "catholicism",
    "name": "聖灰禮儀日",
    "calendar": "variable",
    "note": "四旬期開始首日，日期依當年曆法推算，建議搭配 year_overrides"
  },
  {
    "id": "catholicism_ascension",
    "category": "catholicism",
    "name": "耶穌升天節",
    "calendar": "variable",
    "note": "復活節後第40天（或其後主日），日期依當年曆法推算，建議搭配 year_overrides"
  },
  {
    "id": "catholicism_assumption",
    "category": "catholicism",
    "name": "聖母蒙召升天節",
    "calendar": "solar",
    "month": 8,
    "day": 15,
    "note": "天主教四大聖母節日之一"
  },
  {
    "id": "catholicism_all_saints",
    "category": "catholicism",
    "name": "諸聖節",
    "calendar": "solar",
    "month": 11,
    "day": 1,
    "note": "紀念所有在天國的聖人聖女"
  },
  {
    "id": "catholicism_all_souls",
    "category": "catholicism",
    "name": "追思已亡節",
    "calendar": "solar",
    "month": 11,
    "day": 2,
    "note": "天主教為煉獄靈魂祈禱之日"
  },
  {
    "id": "catholicism_immaculate_conception",
    "category": "catholicism",
    "name": "聖母無染原罪節",
    "calendar": "solar",
    "month": 12,
    "day": 8,
    "note": "紀念聖母瑪利亞自受孕之始無原罪"
  },
  {
    "id": "catholicism_christmas",
    "category": "catholicism",
    "name": "聖誕節（主降生節）",
    "calendar": "solar",
    "month": 12,
    "day": 25,
    "note": "天主教四大節慶之一"
  },
  {
    "id": "islam_ramadan_start",
    "category": "islam",
    "name": "齋戒月開始",
    "calendar": "variable",
    "note": "伊斯蘭曆9月1日，日期依當年曆法推算，建議搭配 year_overrides"
  },
  {
    "id": "islam_eid_al_fitr",
    "category": "islam",
    "name": "開齋節",
    "calendar": "variable",
    "note": "伊斯蘭曆10月1日，標誌齋月結束，日期依當年曆法推算，建議搭配 year_overrides"
  },
  {
    "id": "islam_eid_al_adha",
    "category": "islam",
    "name": "古爾邦節（宰牲節）",
    "calendar": "variable",
    "note": "伊斯蘭曆12月10日，朝覲期重要節日，日期依當年曆法推算，建議搭配 year_overrides"
  },
  {
    "id": "islam_mawlid",
    "category": "islam",
    "name": "聖紀節",
    "calendar": "variable",
    "note": "伊斯蘭曆3月12日，紀念先知穆罕默德誕辰，日期依當年曆法推算，建議搭配 year_overrides"
  },
  {
    "id": "islam_new_year",
    "category": "islam",
    "name": "伊斯蘭新年",
    "calendar": "variable",
    "note": "伊斯蘭曆1月1日，日期依當年曆法推算，建議搭配 year_overrides"
  },
  {
    "id": "other_confucius_birthday",
    "category": "other",
    "name": "孔子誕辰紀念日（教師節）",
    "calendar": "solar",
    "month": 9,
    "day": 28,
    "note": "各地孔廟舉行釋奠典禮"
  }
]
```
