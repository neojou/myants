# ADR 0004：repo 目錄結構：kotlin/ 與 moonbit/

- 狀態：已接受（軟體總監依 PM 建議定案 D1–D13，2026-12-24）
- 日期：2026-12-24
- 相關：#143、ADR 0003（版本管理與發布流程）

## 背景
myants 之後可能另外做一個 MoonBit 版。原本 Kotlin 版的 Gradle 專案放在 repo 根目錄，MoonBit 版若也放在根目錄，兩個版本的建置設定會混在一起。#143 把 repo 分成 `kotlin/` 與 `moonbit/` 兩個版本目錄（PR 1，PR #144）。

## 決策

### 兩個版本各自獨立
- `kotlin/` 是完整的 Gradle 專案，所有 Kotlin 版指令都在 `kotlin/` 內執行（例如 `cd kotlin && ./gradlew ...`、`cd kotlin && ./configure.sh version x.y.z`）。
- `moonbit/` 之後是完整的 MoonBit 專案（`moon.mod.json` 等），指令在 `moonbit/` 內執行。
- 兩者不互相引用程式或建置設定。

### 根目錄只放共用的東西
- 根目錄放 `.github/`、`.gitignore`、`AGENTS.md`、`LICENSE`、根 `README.md`，以及 `docs/`。
- `CHANGELOG.md` 留在根目錄（D4）。之後 MoonBit 版要不要自己的 CHANGELOG，等 MoonBit 開始時再定。
- `docs/` 留在根目錄（D1）。目前是 Kotlin 版文件；MoonBit 版文件放 `moonbit/docs/`（D2）。

### CI
- 這次：`ci.yml` 維持一個 job，只把路徑改到 `kotlin/`；docs-only 判斷加上 `moonbit/docs/**`。
- MoonBit 開始寫程式時：拆成 `ci-kotlin.yml`（`paths: kotlin/**`、共用設定）與 `ci-moonbit.yml`（`paths: moonbit/**`），或在同一個 workflow 用 paths-filter 分成兩個 job。
- Pages：目前只發佈 Kotlin 版 JS。MoonBit 版要不要上 Pages、放在哪個子路徑，之後再定。

### 版本與 tag
- Kotlin 版沿用 `vX.Y.Z`（ADR 0003）。MoonBit 版的版本規則之後再定。

## 考慮過但不採用
- Gradle wrapper 與設定留在根目錄，只把 `koolApp/` 搬進 `kotlin/`：這樣 `kotlin/` 不是完整專案，指令要跨目錄，MoonBit 加入時根目錄會同時有 Gradle 設定。

## 後果
- 文件與指令中原本指向根目錄的 `koolApp/`、`scripts/`、`tools/`、`./gradlew`、`./configure.sh`，改為 `kotlin/` 下的位置，指令在 `kotlin/` 下執行（#143 PR 2）。
- 歷史文件、`CHANGELOG.md` 舊條目與 ADR 0003 原文保留當時的路徑（D5）；ADR 0003 末尾另加路徑變更說明。
- `handoff.md` 是歷史交接文件，保留舊路徑（D5）。
