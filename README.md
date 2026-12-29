# 看好日 · GoodDay Almanac（簡稱 GoodDay）

<p align="center">
  <img src="assets/icons/app_icon_192.png" width="112" alt="看好日 App Icon" />
</p>

免費、**離線優先（Offline-First）**、**零後端（Zero-Backend）**、**跨全平台**（iOS / Android / macOS / Windows / Linux / Web PWA）的現代農民曆工具。

- **中文名**：看好日
- **英文名**：GoodDay Almanac（簡稱 **GoodDay**）
- **技術棧**：純 Flutter (Dart) + `lunar`（零第三方依賴）+ `shared_preferences` + `web`
- **絕對紅線**：無命理算命、無卜卦、無會員登入、無廣告追蹤、零 GPS 定位權限

## 主要功能
- **萬年曆與黃曆（1900–2100）**：雙向國農曆跳轉（含閏月）、國定假日／補班日細線框標示、今天農曆高亮、十二時辰吉凶（一行兩列＋明細＋詞解返回不跳頂層）
- **十二套四字主題**：8 套亮色 + 4 套暗色（獨立列於最下方）、可調字級、開機底圖頁（0–5 秒）、每週起始日（週日／週一）
- **工具中心**：萬能快捷搜尋、吉日查詢（含 Google 日曆）、連假請假攻略、拜拜齋期 `.ics`、自訂手帳／JSON 匯入預覽、跨年農曆 `.ics` 匯出、戶外日出落與潮汐、年代換算、IG／LINE 美圖分享卡
- **獨立書畫落款產生器**：依離線 `calligraphy_colophon_time.json` 支援 4 種風格、6 種日期記法、分類式月份／季節雅稱、月相「晦」與小月除夕自動對應、直排（右→左）與橫排預覽、署名印章、多種組合一覽與偏好記憶

## 圖示資產
- **App Icon（彩色）**：`assets/icons/app_icon_*.png`
- **Tray Icon（純單色、無雜色點）**：`assets/icons/tray_icon_dark_*.png`（淺色列）與 `assets/icons/tray_icon_light_*.png`（深色列）

## 規格文件
- [CLAUDE.md](CLAUDE.md) — 精簡版專案規範（紅線、技術棧、工作流）
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — 目錄結構、資料流與核心設計
- [docs/DECISIONS.md](docs/DECISIONS.md) — 已否決方案、避坑方式與 Out of Scope
- [docs/TASKS.md](docs/TASKS.md) — 已完成項目、已知問題與下一步待辦
- [docs/DATA_SPEC.md](docs/DATA_SPEC.md) — 靜態資料 Schema 與 8 大宗教節慶預設種子

## 開發指令
```bash
flutter pub get
flutter analyze   # 0 issues
flutter test      # 28/28 passed
```

