# 看好日 · GoodDay Almanac（簡稱 GoodDay）

<p align="center">
  <img src="assets/icons/app_icon_192.png" width="112" alt="看好日 App Icon" />
</p>

免費、**離線優先（Offline-First）**、**零後端（Zero-Backend）**、**跨全平台**（iOS / Android / macOS / Windows / Linux / Web PWA）的現代農民曆工具。

- **中文名**：看好日
- **英文名**：GoodDay Almanac（簡稱 **GoodDay**）
- **技術棧**：純 Flutter (Dart) + `lunar`（零第三方依賴）+ `shared_preferences`
- **絕對紅線**：無命理算命、無卜卦、無會員登入、無廣告追蹤、零 GPS 定位權限

## 圖示資產
- **App Icon（彩色）**：`assets/icons/app_icon_*.png`
- **Tray Icon（純單色、無雜色點）**：`assets/icons/tray_icon_dark_*.png`（淺色列）與 `assets/icons/tray_icon_light_*.png`（深色列）

## 規格文件（v2.0）
- [CLAUDE.md](CLAUDE.md) — AI 開發規範與體積/效能預算
- [docs/PRD.md](docs/PRD.md) — 產品需求與跨世代雙預設模式
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — 系統架構、ADR-001 與四套主題 Design Tokens
- [docs/TASKS.md](docs/TASKS.md) — Phase 1～3 開發與驗收清單
- [docs/DATA_SPEC.md](docs/DATA_SPEC.md) — 靜態資料 Schema 與 8 大宗教節慶預設種子

## 開發指令
```bash
flutter pub get
flutter analyze
flutter test
```
