# 角色可讀性量測說明

現行門檻以 [`docs/ART_DIRECTION.md`](../ART_DIRECTION.md) §6.8 為準。本檔說明怎麼量、用哪支腳本、拍什麼構圖。

各次 PR 資料夾（例如 `79-chitin/`、`94-ant-normals/`）裡的「門檻」欄若與本檔不同，那些表是當時的紀錄。審查新的對比或可讀性變更時，用本檔與 ART_DIRECTION 的現行規則。

## 1. 拍攝條件

- 構圖：正午用 `shot=specimen`，夜間用 `shot=specimen-night`。要把鍬形蟲擺進同一構圖時，加 `specimenCritter=beetle`。敵蟻量測加 `specimenRival=1`（見 §10）。兵蟻量測加 `specimenCaste=soldier`（見 §11）。
- 環境：Playwright 加 Chrome headless（swiftshader）、1600×900、seed=12345、quality=medium。
- 建置與伺服：先在 `kotlin/` 下跑 `./gradlew jsBrowserDistribution`，再用 HTTP 伺服開出 `kotlin/koolApp/build/dist/js/productionExecutable`（例如在 repo 根目錄執行 `python3 -m http.server 18911 --directory kotlin/koolApp/build/dist/js/productionExecutable`）。`shot_lock.py` 的第一個參數是這個 port。對 main 基準請另開目錄或 worktree（不要在正在改的 checkout 裡切走），checkout `origin/main` 後同樣建置，用另一個 port（例如 18912）。
- 鎖時鐘：用 `docs/screenshots/83-specimen-night/shot_lock.py`，避免畫面跟著真實時間走。用法：`python3 docs/screenshots/83-specimen-night/shot_lock.py PORT TAG SHOT [WAIT_MS]`，輸出 `{TAG}_{SHOT名}.png` 到當前目錄。SHOT 可帶額外 query（接在 `&shot=` 後面），例如 `"specimen&specimenCaste=soldier"`。
- 每次只拍一張：若一次把多個 SHOT 用逗號傳進 `shot_lock.py`，同一個瀏覽器開第二頁時有時會得到全空白圖（左側世界灰階 std 為 0）。這不是特定 PR 的問題。每次只傳一個 shot；拍完檢查畫面非空白（區域 `[112:790, 0:1180]` 的灰階 std 須 >8），空白就刪掉重拍。
- 正午驗收要拍兩輪，兩輪皆須達標。
- 桌面實機畫面仍等 Neo 補拍。headless 數字是**實測值(headless)**，不能寫成實機截圖。

## 2. 對比公式

對比值用 WCAG 相對亮度，與現有 `measure.py` 相同：`(L1 + 0.05) / (L2 + 0.05)`。

`L` 是 sRGB 轉線性後，以 `0.2126R + 0.7152G + 0.0722B` 得到的相對亮度。較亮的一邊當分子。門檻不能四捨五入：2.999 不算達到 3.0。

在報告裡標明每個數字是**計算值**還是**實測值**。

## 3. 本體填色與內部圖案（D1、D2、D3）

這三項的定義沒有改，改的是它們在驗收裡扮演的角色。D1 和 D3 是本體填色的地板，不再用來卡 rim 或描邊。D2 是瓢蟲殼與斑點的內部識別，和 rim 分開驗。

| 指標 | 定義 | 腳本與框 | 正午門檻 |
|---|---|---|---|
| D1 | specimen 固定框裡，蟻身最暗 10% 像素的中位數，對同一框裡較亮（≥第 60 百分位）的地面中位數。 | `79-chitin/measure.py` 或 `81-beetle/measure.py`（不加 `--beetle`）。蟻 ROI：x 505–600、y 420–470。 | ≥3.0（不再用 ≥4.5） |
| D2 | 瓢蟲紅殼中位數，對非紅像素中最暗 10%（斑點）的中位數。這是物件內部對比，不是對地面。 | 同上。瓢蟲 ROI：x 590–680、y 395–480。紅色判定：`R > 1.8G` 且 `R > 120`。 | ≥3.3 |
| D3 | 鍬形蟲固定框裡 L<0.15 的本體像素中位數，對另一個地面框的中位數。 | `81-beetle/measure.py --beetle`。本體框：x 615–695、y 422–462。地面框：x 700–740、y 470–500。 | ≥3.0（不再用 ≥3.25） |

用法：

```bash
python3 docs/screenshots/79-chitin/measure.py specimen.png
python3 docs/screenshots/81-beetle/measure.py --beetle specimen_beetle.png
```

## 4. 輪廓對比（用來驗 rim 或描邊）

對照同一構圖、同一 seed 的兩張圖：k=0（可讀性層關閉，且須對得上 #95 基準）與開啟可讀性層的圖。

- 只量固定幾何輪廓帶，不要用會把本體算進去的框去驗 rim。#84 試做時用的是 2px 邊帶。
- **邊帶增益**：輪廓帶內相對亮度中位數，相對 k=0 同一帶的比值。k=0 時增益應接近 1.000；加強時應單調上升。
- **本體內部**：輪廓帶以內的中位數增益須 ≤1.01（期望 1.000，超過時的條件見下方合格帶表附註）。若內部也被抬亮，代表公式帶了側面基底，或作用範圍過寬，不算通過。

正午正式判準（只用於 `shot=specimen`，不套用於 `specimen-night`）：`84-rim/contour.py --body` 的本體帶，每張單獨過、兩輪都要過。#98 定案時用預設 2px 帶，#105 Artist 復審改為本體帶。

| 對象 | 本體帶 edgeGain | 內部中位數 | 內部平均 |
|---|---|---|---|
| 工蟻 | 1.15–1.35 | ≤1.01 | ≤1.01 |
| 鍬形蟲 | 1.07–1.16 | ≤1.01 | ≤1.03 |

兵蟻另有一帶，見 ART_DIRECTION §6.8。

內部中位數：期望值 1.000。超過時，變動像素須只在本體邊緣往內 ≤3 px，而且每像素 ≤1 個 8-bit 級（#110：Copper 1.005 是量化造成）。

為什麼不用預設 2px 帶：蟻的 2px 帶約 38% 是不套 rim 的腳和觸角。#98 時觸角誤套 rim，2px 值（1.235）剛好和本體帶（1.237）一致；#105 把觸角移出 rim 後，2px 值降到 1.132，本體帶仍是 1.237，頭胸腹的邊光沒變。舊的 1.15 下限是在觸角誤套 rim 的狀態下校出來的。所以預設 2px 的數字只記錄，不判合格；也不要拿 1px、3px 的數字解讀蟻的邊光寬度。不要為了把 2px 拉回 1.15 而調高 `RIM_DAY`。

帶寬來源（計算值）：rim 是線性加上去的 emission，以 `RIM_DAY` 0.10 的本體帶實測值線性換算到 k 0.07–0.15（上限對齊測試鎖住的 `RIM_DAY` 0.15）。蟻 1.237 換算為 1.166–1.356，k=0.05（#98 認定幾乎看不出邊光）約 1.12，不及格，所以 1.15–1.35 照舊。鍬形蟲 1.105 換算為 1.074–1.158，取整為 1.07–1.16。兵蟻以同法、用 ART_DIRECTION §6.8 的正午實測值(headless) 1.112，換算為 1.078–1.168，k=0.05 約 1.056，不及格，取整為 1.08–1.17（#103 Artist 定案）。低 k 端的實際增益略低於線性，帶界是近似值；以後動 `RIM_DAY` 時請附本體帶的 k 掃描再校。rim 參數仍共用（`RIM_DAY` 0.10、`RIM_EXP` 4.0）。#105 正午實測值(headless)：蟻本體帶 1.237、內部中位 1.000、內部平均 1.001；鍬形蟲 1.105、1.000、1.018。預設 2px（紀錄）：蟻 1.132、鍬形蟲 1.135。

含側面基底的舊試做（邊帶增益約 1.066–1.092）只作歷史紀錄，不是現行合格帶。

腳本：`84-rim/contour.py`（#84 補上）。遮罩只由 k=0 圖決定：固定框內 L < 0.5 × k=0 地面中位 L（蟻框 x 505–600、y 420–470；鍬形蟲框 x 615–695、y 422–462；地面框 x 700–740、y 470–500）。預設輪廓帶＝遮罩減去侵蝕 2px 後的遮罩（框邊不算輪廓），本體內部＝侵蝕後的遮罩。加 `--body` 時，遮罩先 `binary_opening` 2 次去掉 ≤4px 的細結構，本體帶＝本體減去侵蝕 2px 的本體，內部＝本體侵蝕 2px；另印細結構（遮罩減本體）的 `thinGain`（逐像素 L_IMG/L_K0 中位數，#107）、對照欄 `thinGainOld`（舊的中位數比值），以及 `thinLifted>1.05=N/n`（逐像素增益 >1.05 的像素數／總數；中位數對少於一半被抬亮不敏感）。夜間加 `--mask`，借同一 build 的正午 k=0 圖當幾何（夜間地面太暗，夜圖本身選不出遮罩）。

```bash
python3 docs/screenshots/84-rim/contour.py k0_specimen.png --body pr_specimen.png
python3 docs/screenshots/84-rim/contour.py k0_specimen_beetle.png --beetle --body pr_specimen_beetle.png
```

輸出 `edgeGain`（輪廓帶中位數增益）、`interiorGain`（內部中位數增益，須 ≤1.01，期望 1.000；超過時的條件見合格帶表附註），另附 mean 增益與變動像素落在輪廓帶的比例，供 Artist 校準。灰階檢查用圖可用 `84-rim/gray.py` 產生（見下一節）。

## 5. 灰階檢查

把正午（以及夜間，見下一節）的 specimen 截圖去飽和（`python3 docs/screenshots/84-rim/gray.py IMG.png` 會輸出原尺寸灰階圖與 3× 局部），在實際遊戲尺度下看，應能立刻指出工蟻、兵蟻、鍬形蟲、瓢蟲。這是 Artist 審查項，不必第一次就自動化。審查留言裡註明看的是哪一張圖、哪一個 HEAD sha。

## 6. 夜間

夜間用 `shot=specimen-night`（鍬形蟲加 `specimenCritter=beetle`）。

- **不要套用正午的 D1／D3 門檻，也不要套用 §4 的正午輪廓合格帶。** 本體填色可以低於 3。把 D1、D2、D3 記成參考值即可。
- 夜間驗收看同一套可讀性層的輪廓對比，以及灰階「找得到」。強度與色溫可以和白天不同。
- 夜間合格帶（#105 Artist 定案，#103 另定兵蟻帶）以 ART_DIRECTION §6.8 為準。量準是本體帶，遮罩用同一 build 的正午 k=0 圖：工蟻 edgeGain 1.75–2.55、內部中位 ≤1.10、內部平均 ≤1.20；鍬形蟲 2.10–3.25、≤1.20、≤1.75；core/gnd 都 ≤1.5。兵蟻帶見 ART_DIRECTION §6.8。預設 2px 帶只記錄。
- 帶寬來源（計算值）：以 #105 修正後 `RIM_NIGHT` 0.45 的本體帶實測（蟻 2.163、鍬形蟲 2.672）線性換算到 k 0.30–0.60，取整。兵蟻以同法、同 k 範圍，用 ART_DIRECTION §6.8 的夜間實測值(headless) 3.257／1.419／1.209 換算為 edgeGain 2.505–4.009、內部中位 1.28–1.56、內部平均 1.14–1.28，邊界取整並放到 1.60／1.30（#103 Artist 定案）。#105 修正前的本體帶被觸角根部與大顎基部的 rim 峰值灌高（蟻 2.275、鍬形蟲 3.146），不再使用。
- 細結構、頭前亮點與 N4 用 `91-night-rim/night.py`：

  ```bash
  python3 docs/screenshots/91-night-rim/night.py MASK_NOON_K0.png NIGHT_K0.png [--beetle] IMG.png
  ```

  細結構增益（`thinGain`，逐像素 L_IMG/L_K0 中位數，#107）≤1.05。頭前細結構區（不含頭殼）對地 ≥3:1 的像素不得多於 k0；區域：鍬形蟲 x590–616、y428–457（含兩端；numpy [428:458, 590:617]）；蟻 x571–581、y430–461（含兩端；numpy [430:462, 571:582]）。鍬形蟲區在 #105 由 numpy [428:458, 590:618]（含兩端 x590–617）改窄一欄：原區吃進頭殼前緣，頭殼邊光屬本體帶。改窄後仍抓得到原本的錯（#105 修正前 26 px、k0 0）。N4（rim 色溫）：本體帶上被抬亮（增益 >1.2）的像素，rim 加上的光必須偏冷：同像素「IMG − 同 build 夜 k0」的逐像素 Δ(B−R)（sRGB 8-bit）中位 ≥0，且加上的線性光總和 B ≥ R。本體帶最亮 15% 的中位，仍要求絕對 B−R ≥0。理由：自選暖色殼（例如 Copper）本身 R>B，被抬亮的像素絕對 B−R 不代表 rim 的色溫（#110 裁決）。 `night.py` 印絕對 B−R、逐像素 Δ(B−R) 中位與加上的線性光 B/R（#112）。
- 其餘夜間條款：N5 地面 RGB 每個 channel ±2；N6 ≥1.35；夜 D2 ≥1.8；rim 線性峰值低於 bloom 門檻 1.2。hot% 夜間不適用。
- 量法附註：`contour.py --body` 與 `night.py` 的 `thinGain` 是逐像素增益（L_IMG / L_K0）的中位數（#107）；舊的「中位數的比值」另印 `thinGainOld`。中位數對少於一半細結構被抬亮不敏感，故另印 `thinLifted>1.05=N/n`（逐像素增益 >1.05 的像素數／總數，不另設門檻）。91-night-rim 已提交圖重跑：正午鍬形蟲 thinGain 1.000（thinGainOld 1.084；thinLifted>1.05=3/41），夜間蟻 thinGain 1.000、thinLifted>1.05=15/109（wide 15/111），夜間鍬形蟲 1.000、3/41（wide 3/167）。正午不設細結構門檻。`night.py` 另在行尾印 N4 pass／N4 FAIL；加光紅分量為 0 且藍 >0 印 B/R=inf，任一 channel 加光為負印 B/R=nan(neg)。
- 既有參考（#83／#90，實測值(headless)）：夜間 D1 1.29、D2 1.84；鍬形蟲鞘翅／前胸對地約 1.04／1.05。

## 7. 回歸：k=0 須對上 #95

任何可讀性層在關閉（k=0）時，正午畫面須與 #95 基準一致。這是為了避免「為了可讀又把材質弄壞」。

#95 正午 headless 兩輪實測值：D1 4.62、D2 3.31、D3 3.28。圖在 `docs/screenshots/94-ant-normals/`（`n94_r1_specimen*.png`、`n94_r2_specimen*.png`）。

優先用度量對上這組數字。若要比像素，沿用 `83-specimen-night/compare.py` 的作法，排除左上 FPS 區塊（x 0–199、y 0–59）後再比。

## 8. 仍保留的輔助條件

這些條件沒有隨方案 C 取消：

- 瓢蟲觀感與 shell／gnd 不變。
- hot%≤2%。
- mid 不高於同 build、同色票 k0 的 1.10 倍（#110 Artist 裁決；色票 albedo 沒變的 PR，也可對照 main 同色票；倍數沿用 #84 量測裡 G3／G6 的慣例）。色票本身亮度由 CHITIN_Y_MAX 0.065、D1 ≥3.0、hot% ≤2% 管，不靠這條。
- 正午兩輪數字一致。
- 花色 ΔE 走自己的標準（見 `75-clover/`）。UI 文字對比仍見 ART_DIRECTION §4，不和蟲體共用這份說明。

## 9. 歷史資料夾

| 資料夾 | 內容 |
|---|---|
| `76-specimen/`、`79-chitin/` | #79 開工前的淡灰蟻身，以及 roughness／斑點修正後的 D1／D2。當時目標是 ≥3:1，後來 Artist 以 D2 ≥3.3 退回過中間版。 |
| `81-beetle/` | 鍬形蟲 D3 腳本與截圖。 |
| `83-specimen-night/` | 夜間構圖、鎖時鐘，以及夜間 D1／D2 參考值。 |
| `94-ant-normals/` | #94／#95 法線與 albedo 基準圖。當時驗收曾用 D1≥4.5、D3≥3.25；那是歷史門檻，不是現行規則。 |

## 10. 敵蟻構圖 `specimenRival`（#109）

門檻以 ART_DIRECTION §6.8 為準。本節說明怎麼開構圖、量什麼。規格見 #109 Artist 留言 7193131900；參數與構圖依實作分支 `feat/109-rival-chitin`（`c1ad7c3`）的程式。

### 怎麼開

- 瀏覽器：`?shot=specimen&specimenRival=1`。`specimen-night` 同樣加 `specimenRival=1`。URL query 由 `browserLaunch()` 拆開後交給 `parseLaunch`。
- 桌面：`--specimen-rival=1`（也接受 `specimenRival=1`、`--specimen-rival=true`；值為 `1` 或 `true`，大小寫不拘）。`specimenRival=0` 或不帶此參數則不開敵蟻構圖。
- 只對 `shot=specimen` 與 `shot=specimen-night` 有效；其他 shot 忽略此參數。
- 與 `shot=specimen*` 同時開啟時，`AppSession` 強制 `colonies=2`（構圖需要 colony 1）。只帶 `specimenRival`、沒有 specimen shot 時，不改群數。

### 構圖內容

沿用既有 specimen 構圖，只把蟻位上的那隻蟻換成敵群（colony 1）第一隻工蟻：

- 相機：x=420、y=300、zoom=6；正午 `timeOfDay` 0.45，夜間 0.92；不下雨；模擬暫停。
- 蟻位：(411, 300)（`SPECIMEN_X - SPECIMEN_GAP`）、朝向 0、`location=WORLD`。選法：colony 1 的工蟻裡，優先已在 WORLD 的第一隻，否則取第一隻工蟻。
- critter（預設瓢蟲；加 `specimenCritter=beetle` 則換成鍬形蟲）在 (429, 300)、朝向 π。
- 位置、朝向、相機、光與 critter 與一般 specimen 相同，84-rim 遮罩與量框可直接套用。

拍攝條件同 §1（Playwright + Chrome headless、1600×900、seed 12345、quality medium、shot_lock；正午兩輪各自判）。

### R2 無參數須與 main 逐像素一致

不帶 `specimenRival` 的 `shot=specimen`（及 `specimen-night`）必須和 main 逐像素相同，排除左上 FPS 區（x 0–199、y 0–59；作法見 §7、`83-specimen-night/compare.py`）。單元測試鎖住：`specimenRival=false` 時，構圖快照與預設 `ShotPose.apply` 相同。

### R3 正午可讀性

用 `shot=specimen&specimenRival=1`（桌面則加 `--specimen-rival=1`）。兩輪各自判：

- 敵蟻正午 D1 ≥3.0、hot% ≤2%。期望約 3.58／0.0（實測值(headless)，規格用 colony 0 選 Gold 當代理測得）。
- D2 3.31、瓢蟲 shell/gnd 1.62 不變（實測值(headless)，與 #86 相同）。
- 腳本與蟻 ROI 同 §3：`79-chitin/measure.py`，蟻框 x 505–600、y 420–470。

### R4 正午可分辨

量敵蟻本體中位色的 CIEDE2000。用本節構圖，或 colony 0 換色票的對照圖。量法見 #109 Artist 規格：84-rim 正午 k0 遮罩、本體中位色 CIEDE2000，同 #86 `antcol.py`。

- 遮罩由 84-rim 正午 k0 圖決定，規則同 §4：蟻框 x 505–600、y 420–470；地面框 x 700–740、y 470–500；遮罩為框內 L < 0.5 × k0 地面中位 L。鍬形蟲本體框同 §3：x 615–695、y 422–462。
- 取遮罩內像素的中位 sRGB，再算 CIEDE2000。色相差以本體中位色的 CIELAB 色相 `h = atan2(b*, a*)`（度）取較小夾角；規格表本案 84°、Copper 48°，相差 36°。精確腳本尚未進入本 repo（Artist 工作機 `#86 antcol.py`、`m109/rcol.py`），**待確認**是否隨實作 PR #118 提交到 `docs/screenshots/109-rival/`。

門檻（期望值均為實測值(headless)，Gold 代理）：

| 對象 | 門檻 | 期望 |
|---|---|---|
| 對 Copper | ΔE ≥10，色相差 ≥20° | 14.8、36° |
| 對 Black、Sage、Blue | 各 ΔE ≥10 | 12.0／15.3／22.6 |
| 對鍬形蟲本體 | ΔE ≥6（另外靠體型分辨） | 8.0 |
| 對地面 | ΔE ≥25 | 32.9 |
| 玩家選 Gold | ΔE 0，接受 | 兩群在 3D 同色；非顏色提示見 ART_DIRECTION §4 |

### R5 夜間可讀性

用同一構圖：`shot=specimen-night&specimenRival=1`，k0 必須是**同 build**（`RIM_DAY`、`RIM_NIGHT` 設 0 的量測 build）。不要用 #86 Copper 的 k0：規格註明代理圖的 k0 是 Copper 的、albedo 不同，那些夜間增益只作參考。

門檻同工蟻夜間合格帶（見 §6 與 ART_DIRECTION §6.8）：本體帶 1.75–2.55，內部中位 ≤1.10、平均 ≤1.20，core/gnd ≤1.5；細結構 ≤1.05，頭前 ≥3:1 的像素 ≤k0；N4 照 #110 條文（抬亮像素的 Δ(B−R) 中位 ≥0、加上的線性光 B≥R，本體帶最亮 15% 的絕對 B−R ≥0）；N5 地面不變。夜間只驗可讀性，對 Copper 的夜間 ΔE 只記錄。

### 待確認

- R4 量測腳本尚未進入本 repo（見上方 R4）。#118 的 CHANGELOG 寫量測與圖在 `docs/screenshots/109-rival/`，該目錄在 `c1ad7c3` 尚未提交。
- 正式驗收數字以 QE 用新構圖、同 build k0 的兩輪實測為準；規格表的 3.58、14.8、36° 等是 Gold 代理的實測值(headless)。
- R9 兩群模式桌機日、夜實拍仍待 Neo。

## 11. 兵蟻構圖 `specimenCaste=soldier`（#103）

#103 第一步：讓 specimen 有可重現的兵蟻構圖。本節說怎麼開、構圖內容、無參數須與 main 逐像素相同，以及量測用的兵蟻框與夜間頭前區。兵蟻合格帶另定、不沿用工蟻帶；條文見 [`docs/ART_DIRECTION.md`](../ART_DIRECTION.md) §6.8（由 PM 另開 docs PR 寫入，本 PR 不改該檔）。`contour.py` 的判準與工蟻、鍬形蟲合格帶本 PR 都沒動；腳本加兵蟻選項另開 issue。

### 怎麼開

- 瀏覽器：`?shot=specimen&specimenCaste=soldier`。`specimen-night` 同樣加 `specimenCaste=soldier`。URL query 由 `browserLaunch()` 拆開後交給 `parseLaunch`。
- 桌面：`--specimen-caste=soldier`（也接受 `specimenCaste=soldier`；值大小寫不拘）。
- 值只有 `soldier`、`worker`；`worker`、空值、不認得的值（如 `queen`）都等於沒帶參數（工蟻，舊構圖）。
- 只對 `shot=specimen` 與 `shot=specimen-night` 有效；其他 shot 忽略此參數。可和 `specimenCritter=beetle` 同時用；與 `specimenRival=1` 同時給時組合使用、不擇一：`shot=specimen`／`specimen-night` 同時給 `specimenCaste=soldier` 與 `specimenRival=1`（桌面 `--specimen-caste=soldier --specimen-rival=1`）時，蟻位放 colony 1 的第一隻兵蟻（#128；caste 決定兵蟻型，rival 決定陣營 colony 1）。
- 命名：沿用 `specimenCritter`／`specimenRival` 的 camelCase 加 kebab-case 雙寫法，名稱依 issue 建議，沒有調整。

### 構圖內容

沿用既有 specimen 構圖，只把蟻位上的那隻蟻換成 colony 0 的第一隻兵蟻：

- 相機：x=420、y=300、zoom=6；正午 `timeOfDay` 0.45，夜間 0.92；不下雨；模擬暫停。與 `specimen` 完全相同。
- 蟻位：(411, 300)（`SPECIMEN_X - SPECIMEN_GAP`）、朝向 0、`location=WORLD`。全新的世界一開始就有一隻兵蟻（`World.populateColony`），取 colony 0 的第一隻兵蟻；原本的工蟻留在巢內（`location=NEST`，不畫出來）。
- 外形與比例：用現有的 `soldier.glb` 與 `ActorsRenderer` 的兵蟻身長（16，工蟻 12）。兵蟻保留自己的 `sizeVar`（種子固定時固定），**沒有**為了這個構圖設計或調整任何外觀。
- 步態姿勢：`forageSeed`、`lastX`、`lastY` 取自原工蟻（渲染用它們選腿的姿勢），所以腿的相位與工蟻構圖一致。
- critter（預設瓢蟲）在 (429, 300)、朝向 π，與一般 specimen 相同。
- 因為兵蟻比工蟻長、頭較大，**既有工蟻蟻框（x505–600、y420–470）框不住兵蟻**（尾部從 x494 起，見下一節）。正午兵蟻對工蟻構圖的像素差異外框為 x487–598、y430–478，夜間為 x494–641、y430–483（含月光 rim 與頭前亮區）；#103 的圖在 `docs/screenshots/103-soldier/`。

### 量測框與夜間頭前區

既有工蟻蟻框（x505–600、y420–470）框不住兵蟻：尾部（腹）從 x494 起，框從 x505 起會切掉腹部。量測改用下列座標（含兩端；括號為 numpy 切片）。

- 兵蟻框：x485–599、y420–465（numpy `[420:466, 485:600]`）。
- 夜間頭前細結構區（不含頭殼）：x583–598、y428–458（numpy `[428:459, 583:599]`）。工蟻頭前區 x571–581 已落在兵蟻頭殼內，不能沿用。

**數值來源**：Artist review [6154048526](https://github.com/neojou/myants/pull/125#pullrequestreview-6154048526) 第七節規格定案（實測值(headless)，HEAD e41d5fa 的 CI js-distribution；Artist 自拍的日／夜 r1 與本目錄已提交的 `pr_r1_soldier_specimen*.png` 逐像素 0 px 相同）。PM 裁決 [comment 7350699070](https://github.com/neojou/myants/pull/125#issuecomment-7350699070) 第 3 點採用該組座標。本節沒有另行推算或改動這些數字。已提交的正午圖可核對：兵蟻對工蟻構圖的 3D 世界差異外框為 x487–598、y430–478，腹側從 x487 起、身體約 x494 起，故工蟻框 x505 會切到腹部。

遮罩規則與兵蟻合格帶見 ART_DIRECTION §6.8，本節不重寫。

拍攝條件同 §1（Playwright + Chrome headless、1600×900、seed 12345、quality medium；正午兩輪）。下面是可照做的逐步指令。

### 怎麼拍（逐步指令）

已提交的圖要重跑比對時，直接做「重跑已提交的圖」，不必重拍、也不必再建置。

**1. 建本分支（或 PR）的 JS 並開伺服**（gradle 在 `kotlin/` 下執行，HTTP 伺服在 repo 根目錄；本機若需指定 JDK，在前面加 `JAVA_HOME=…`）：

```bash
(cd kotlin && ./gradlew jsBrowserDistribution)
python3 -m http.server 18911 --directory kotlin/koolApp/build/dist/js/productionExecutable
```

另開一個終端。每次只拍一張（不要把多個 shot 用逗號一次傳給 `shot_lock.py`，第二頁有時會全空白）。輸出在當前目錄：

```bash
python3 docs/screenshots/83-specimen-night/shot_lock.py 18911 pr_r1 "specimen&specimenCaste=soldier"
python3 docs/screenshots/83-specimen-night/shot_lock.py 18911 pr_r2 "specimen&specimenCaste=soldier"
python3 docs/screenshots/83-specimen-night/shot_lock.py 18911 pr_r1 "specimen-night&specimenCaste=soldier"
python3 docs/screenshots/83-specimen-night/shot_lock.py 18911 pr_r2 "specimen-night&specimenCaste=soldier"
python3 docs/screenshots/83-specimen-night/shot_lock.py 18911 pr specimen
python3 docs/screenshots/83-specimen-night/shot_lock.py 18911 pr specimen-night
```

`shot_lock.py` 只把 `&specimenCritter=` 換成 `_`，所以兵蟻檔名是 `pr_r1_specimen&specimenCaste=soldier.png`（含 `&` 與 `=`，後續指令請加引號）。腳本把它接在 URL 的 `&shot=` 後面，等同 `?shot=specimen&specimenCaste=soldier`。

**2. 檢查非空白**（每一張都做；區域是 numpy 切片 `[112:790, 0:1180]`，也就是 y 112–789、x 0–1179 的左側世界）：

```bash
python3 -c "from PIL import Image; import numpy as np; a=np.asarray(Image.open('pr_r1_specimen&specimenCaste=soldier.png').convert('L')); print(a[112:790,0:1180].std())"
```

預期 std > 8（實測約 15–18）。若為 0 或 ≤8 就是空白，刪掉該檔重拍。圖檔也須 >200KB。

**3. main 基準**：另開目錄或 worktree，checkout `origin/main`，同樣在 `kotlin/` 下跑 `./gradlew jsBrowserDistribution`，用另一個 port serve，例如：

```bash
python3 -m http.server 18912 --directory kotlin/koolApp/build/dist/js/productionExecutable
python3 docs/screenshots/83-specimen-night/shot_lock.py 18912 main specimen
python3 docs/screenshots/83-specimen-night/shot_lock.py 18912 main specimen-night
```

拍完同樣做第 2 步的非空白檢查。

桌面 `--specimen-caste=soldier` 的解析由單元測試覆蓋；桌面程式本身尚未在實機跑過，實機畫面仍待 Neo。

### 無參數須與 main 逐像素一致

不帶 `specimenCaste` 的 `shot=specimen`（及 `specimen-night`）必須和 main 逐像素相同，排除左上 FPS 區（x 0–199、y 0–59）。比對用 `docs/screenshots/86-copper/cmpfps.py`（它另外把畫面分成世界 x<1180 與面板／巢穴 x≥1180；§7 講的是同一種排除 FPS 的作法，腳本是較舊的 `83-specimen-night/compare.py`）。

以已提交的圖為例（路徑相對 repo 根目錄）：

```bash
python3 docs/screenshots/86-copper/cmpfps.py docs/screenshots/103-soldier/main_specimen.png docs/screenshots/103-soldier/pr_specimen.png
python3 docs/screenshots/86-copper/cmpfps.py docs/screenshots/103-soldier/main_specimen-night.png docs/screenshots/103-soldier/pr_specimen-night.png
```

預期每一行都是（數字必須是 0，不是「接近 0」）：

```
… diffpx(excl FPS)= 0 max 0 | world x<1180: 0 | panel/nest x>=1180: 0
```

自己拍的圖把路徑換成第 1–3 步的輸出即可。兵蟻兩輪之間同樣須 0 px（`pr_r1_*` 對 `pr_r2_*`）。兵蟻構圖對無參數構圖，用 `docs/screenshots/103-soldier/diffbox.py A.png B.png`；預期（實測值(headless)，與已提交的圖一致）：正午世界 2122 px、bbox x487–598 y430–478，巢穴剖面 79 px（x1386–1396、y440–459）；夜間世界 4067 px、bbox x494–641 y430–483，巢穴剖面同 79 px。

單元測試鎖住：`specimenCaste` 未帶或為 `worker` 時，構圖快照（相機、光、每隻蟻的位置／姿勢／種子、每隻昆蟲）與預設 `ShotPose.apply` 相同。`AppSession` 會把 `launch.specimenCaste` 傳給 `ShotPose.apply`（走 `AppSession` 建構路徑的測試鎖住：帶 `specimenCaste=soldier` 的 launch，蟻位是兵蟻）。

### 重跑已提交的圖

不需要重拍、也不需要再建置。在 repo 根目錄：

```bash
bash docs/screenshots/103-soldier/verify.sh
```

預期：無參數日／夜 main 對 PR 都是 0 px；兵蟻日／夜兩輪都是 0 px；`diffbox.py` 印出上一節的世界／面板外框與像素數。腳本結尾會列出本目錄 `*.png` 的檔案大小。
