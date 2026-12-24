# #109 敵蟻 `rivalChitin`、`specimenRival`、Inspect 所屬群

規格：Artist #109 留言 7193131900；派工：PM 7193163396。ART_DIRECTION 條文在 #117（不在本 PR）。量法：`docs/screenshots/MEASURE.md` §10。

## 改了什麼

- `WorldPalette.rivalChitin = (0.0857, 0.0644, 0.0104)`（線性，Y 0.0650）：Gold `#d9bf52` 走自選色管線（×0.52、`CHITIN_Y_MAX` 鉗制）的字面值。`outdoorAntTint(1, …)` 仍不理會玩家 antColor。
- `specimenRival=1`：specimen 蟻位改放 colony 1 第一隻工蟻，並複製 colony 0 specimen 蟻的 `sizeVar`、`forageSeed`、`lastX/lastY`，84-rim 遮罩才能直接套用（c1ad7c3 未複製時 hot% 3.2，遮罩吃到地面；cb33316／e1e4eab 才過）。
- Inspect 蟻卡片加「群」一列（四語）：玩家群顯示 `1`，敵群顯示 `rivalColonyLabel`；該列 `wide`，長標籤不被 64 dp 欄位截斷。
- 不動：`rivalEye`、`rivalJaw`、兵蟻紅頭、2D、巢穴剖面、hex、名稱、`CHITIN_*`、rim。ART_DIRECTION 不在本 PR。

## 量法

Playwright + Chrome headless（swiftshader），1600×900、seed 12345、quality medium、shot_lock（假時鐘 10 秒後 resume）。一次一張。色票用 init script 預寫 `localStorage antsim.ui.v1 = antColor=<hex>`；Copper 不寫（預設）。敵蟻構圖加 `specimenRival=1`。

| 檔名 | 來源 |
|---|---|
| `pr_r{1,2}_rival_specimen{,-night}.png` | PR build（程式 commit `e1e4eab`；與 merge 後 HEAD `cb33316` 的 koolApp 相同，#117 只改文件），兩次獨立啟動 |
| `k0_rival_specimen{,-night}.png` | **同一 commit**，只把 `RIM_DAY`、`RIM_NIGHT` 設 0 的量測用 build（未提交，差異見 `k0_build.diff`） |
| `old_rival_specimen{,-night}.png` | 同一 commit，只把 `rivalChitin` 還原成舊暗褐 (0.20, 0.11, 0.07)（未提交，差異見 `old_build.diff`），前後對照用 |
| `pr_{copper,black,gold,sage,blue}_specimen.png`、`main_*_specimen.png` | 不帶 `specimenRival` 的 specimen；main 圖用 Artist 的 `a4393b9` CI js-distribution（與 main `b2856f5` 的 koolApp 相同，只差文件） |
| `pr_copper_specimen_beetle.png` | PR build，`specimenCritter=beetle`，供 R4 鍬形蟲本體 |
| `pr_card_*`、`main_card_zh_own.png` | Inspect 點蟻（click 543,447）後的卡片；四語敵群與中文玩家群 |
| `main_default_specimen-night.png`、`pr_default_specimen-night.png` | R2／R6：不帶參數的夜間 specimen，排除 FPS 區 0 px |
| `{main,pr}_classic_day.png` | R6 目視：Classic 2D `shot=day`（構圖不凍結，不能做逐像素） |

重跑全部數字：`./verify.sh`（只讀已提交的圖；量法 MEASURE.md §10）。灰階表：`python3 graygrid.py`（含敵蟻）。單張灰階：`84-rim/gray.py`。N4 加上的光：`python3 n4d.py`（複製自 Artist `/workspace/m110/n4d.py`，`night.py` 在 #112 前不印 Δ(B−R)）。R4 本體中位色：`python3 antcol.py`（同 Artist `m109/rcol.py`、#86 `antcol.py`）。

## 結果（實測值(headless)，`verify.sh` 輸出；r2 與 r1 排除 FPS 區後 0 px 不同）

### R2／R6 不帶參數：main 對 PR 逐像素（排除 FPS 區 y0–59、x0–199）

| 比對 | 全圖（排除 FPS） | world x&lt;1180 | panel/nest x≥1180 |
|---|---|---|---|
| Copper／Black／Gold／Sage／Blue specimen | **0／0／0／0／0** | 0 | 0 |
| 不帶參數的 `specimen-night` | **0** | 0 | 0 |
| Classic 2D `shot=day&renderer=classic` | 見下（此構圖不凍結，不能做逐像素） | — | — |

程式 diff 未改 `classic2d` 或 `Colony.workerTints`。敵蟻構圖（`specimenRival=1`）強制兩群，面板與 main Copper 不必相同（R6 不要求此圖）。

Classic 2D：`shot=day` 不會像 specimen 那樣凍結模擬與運鏡，main 與 PR 各啟動一次後（假時鐘跑 10 秒再截圖）排除 FPS 區仍有 494875 px 不同（world 493277、panel 1598），這是構圖本身不穩定，不是改了 2D 色。未自行改參數或另做凍結。圖已提交供目視：`main_classic_day.png`、`pr_classic_day.png`。

### R3 正午（每張單獨判：D1 ≥3.0、hot% ≤2%）

| 圖 | D1 | hot% | D2 | 瓢蟲 shell/gnd | core/gnd |
|---|---|---|---|---|---|
| 敵蟻 r1 | **3.57** | **0.0** | 3.31 | 1.62 | 4.98 |
| 敵蟻 r2 | **3.57** | **0.0** | 3.31 | 1.62 | 4.98 |
| Gold 代理（colony 0 選 Gold，對照） | 3.58 | 0.0 | 3.31 | 1.62 | 4.98 |
| 修改前（舊暗褐，同構圖） | 2.61 | 0.0 | 3.31 | 1.62 | 4.30 |

規格期望約 3.58／0.0。c1ad7c3 未複製體型／步態時 hot% 3.2，該圖不採用。

正午 `contour.py --body`（同 build k0）：本體帶 edgeGain **1.228**（1.15–1.35）、內部中位 **1.007**（≤1.01）、平均 **1.002**（≤1.01）；r1／r2 相同。

### R4 正午分辨（84-rim k0 遮罩，本體中位色 CIEDE2000）

敵蟻本體中位 sRGB (69, 57, 33)，L* 24.6，色相 85°。

| 對象 | ΔE00 | 色相差 | 門檻 |
|---|---|---|---|
| Copper | **15.0** | **37°** | ≥10，色相差 ≥20°（期望 14.8／36°） |
| Black | **12.3** | 10° | ΔE ≥10（期望 12.0） |
| Sage | **15.3** | 63° | ΔE ≥10（期望 15.3） |
| Blue | **22.9** | 173° | ΔE ≥10（期望 22.6） |
| 鍬形蟲本體 | **8.2** | 25° | ΔE ≥6（期望 8.0），另外靠體型 |
| 地面 | **32.6** | 5° | ΔE ≥25（期望 32.9） |
| 玩家選 Gold | **0.5** | 1° | 規格接受 ΔE 0（設計上相同；中位色差 0.5 來自兩隻蟻的取樣，非改色） |

### R5 夜間可讀性（同 build k0）

k0 來源見上表與 `k0_build.diff`（commit `e1e4eab`／HEAD `cb33316` 的 koolApp，只改兩行 `RIM_*`）。不要用 #86 Copper 的 k0。

| 項目 | 門檻 | r1 | r2 |
|---|---|---|---|
| 本體帶 edgeGain | 1.75–2.55 | **2.018** | 2.018 |
| 內部中位／平均 | ≤1.10／≤1.20 | **1.057／1.087** | 同 |
| core/gnd | ≤1.5 | 1.04 | 1.04 |
| 細結構 thinGain | ≤1.05 | 1.000（寬框 1.000） | 同 |
| 頭前 ≥3:1 像素 | ≤k0（1） | 1 | 1 |
| N4 抬亮像素 Δ(B−R) 中位 | ≥0 | **+7.0**（100% 像素 ≥0） | 同 |
| N4 加上的線性光 | B≥R | B/R **1.21** | 同 |
| N4 本體帶最亮 15% 絕對 B−R | ≥0 | **+7.5** | 同 |
| N5 地面 | 不變 | [30 28 27] | 同 |
| 對 Copper 的夜間 ΔE | 只記錄 | 7.2 | — |

夜間 hot% 不適用。對 Copper 夜圖取 `#86` 已提交的 `86-copper/pr_r1_copper_specimen-night.png`（同一套 `RIM_*` 值）。

### R7 Inspect 所屬群

點蟻後卡片第 5 列為「群」：玩家群顯示「1」，敵群顯示 `rivalColonyLabel`（中「敵群 2 · 金 #d9bf52」、英「Rival colony 2 · Gold #d9bf52」、日「敵コロニー 2 · 金 #d9bf52」、德「Rivalenkolonie 2 · Gold #d9bf52」）。見 `card_*_crop.png`。單元測試鎖四語與 `wide`。

### R8 灰階（含敵蟻）

`gray_grid_3x.png`（正午：敵蟻、Copper 工蟻、Copper+鍬形蟲；上彩色、下灰階）、`gray_grid_night_3x.png`（夜間敵蟻對 #86 Copper）。Artist 審查項；#118 Artist 已 PASS（含敵蟻）。灰階下敵蟻、工蟻、鍬形蟲、瓢蟲都找得到；敵我在灰階下明暗接近，靠色相與 Inspect。

### R9 桌機實拍

待 Neo 用桌機拍兩群模式的日景、夜景各一張。headless 做不了。
