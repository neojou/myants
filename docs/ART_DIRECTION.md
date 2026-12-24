# myants 美術方向（Artist 審查前必讀）

這份是 Artist 審查的唯一依據。細節規格以下列文件為準，這裡只寫判斷原則和已定案的數值：
`docs/programming/ui_hud_aesthetics.md`（HUD 版面與色票）、`3d_visual_overhaul_overview.md`（3D 目標）、`world_scene_composition.md`（場景構圖）、`antsim_ui_ux_ref.md`（上游 UI）。
這份與程式衝突時，以 `kotlin/koolApp/src/commonMain/kotlin/com/neojou/myants/ui/Theme.kt` 為準，並回頭修正這份文件。

## 1. 核心理念
- 版位照 AntSim_V2：左邊是世界，右邊是巢穴；HUD 在左上，工具列在右上，面板放在左下。不另行發明版面。
- 質感要精緻、安靜。畫面的主角是螞蟻和地面，UI 只負責標示狀態，不搶戲。
- 世界佔視覺權重 ≥85%：HUD、工具列和收合狀態下的面板，合計面積 ≤15%。
- UI 低彩度、半透明、不發光：不加 glow、外陰影、漸層底。紫色只用在互動狀態。
- 夜間 UI 不變亮：日、夜、雨三種場景用同一組 token，UI 不隨場景調亮度。

## 2. 可檢查的原則
| 面向 | 原則（違反任一條就是必改） |
|---|---|
| 構圖 | 世界視窗不被 UI 切斷；HUD 離螢幕邊 12dp；面板可以收合；同一時間最多開一個側面板。 |
| 色彩與對比 | UI 只用 Theme token，程式裡不出現新的 `Color(...)` 寫死值；`primary` 系列只用於 hover、pressed、selected、focus、開關 on（方框底 `primary`、勾 `onPrimary`、外框 1dp `primaryContainer`）；文字按鈕與圖示按鈕同一套 hover／pressed／selected 規則，不使用 kool 預設青色與點擊擴散圈；Checkbox 與 Slider 區域無 kool 預設橙色或青色（見 §3）；文字對比度見 §4。 |
| 字體排版 | 用 kool 內建 Fira Sans MSDF，不改 `classloaderAssetPath`；字級只用 10／12／14／18sp；HUD 數字欄位固定寬（`size.hudDigit`），不隨數值跳動：幀率、蛋白質、糖仍用固定寬數字欄；族群列和蟻后年齡列整段放在固定寬容器內靠左，數值欄左緣和 HUD 卡片寬度不隨位數跳動，列內的括號、分隔詞與單位字可隨位數移動（#136 A 修訂）。HUD 為標籤欄＋數值欄兩欄，數值欄內數字靠左。 |
| 間距與層級 | 群組內 2dp、群組間 6dp、面板內距 8dp；層級只有兩層：`surface`（HUD）和 `surfaceRaised`（面板、tooltip），不疊第三層。 |
| 動效 | hover 120ms；按下縮到 0.96、120ms、不回彈；面板開關 160ms；tooltip 延遲 0.45s。沒有循環動畫，也沒有閃爍（時鐘石冒號屬於世界物件，不算 UI）。 |
| 光影與材質 | 世界物件的光影由 3D 管線負責（見 `3d_visual_overhaul_overview.md`）；蟲體可讀性見 §6.8，不以全域後處理取代可讀性層；UI 不吃 bloom、不受場景光照影響；發光只保留給世界裡本來就會發光的東西（例如屍體球），不用在 UI。 |
| 資訊密度 | HUD 一行一項資訊，不超過 6 行；次要資訊用 `onSurfaceVar`，不靠縮字級來降級；說明文字放 tooltip，不常駐。 |

## 3. 已定案 token（已核對 main 的 `Theme.kt`）
| Token | 值 | 來源 |
|---|---|---|
| `surface` | `#120F17` α0.72 | #3 → PR #16（從 α0.62 調高，原因是對比度） |
| `surfaceRaised` | `#1C1822` α0.86 | #3、PR #16 |
| `surfaceVariant` / `outline` | `#2A2730` / `#EADDFF` α0.10 | #3 |
| `outlineStrong` | `#EEEEEE` α0.40 | #87 |
| `onSurface` / `onSurfaceVar` | `#EEEEEE` / `#BDBDBD` | #3 → PR #16（從 #AAAAAA 改） |
| `onSurfaceDisabled` | `#EEEEEE` α0.38 | #3 |
| `primary` / `primaryVariant` / `primaryContainer` / `onPrimary` | `#6750A4` / `#4F378B` / `#EADDFF` / `#FFFFFF` | #3 |
| `primaryHover` / `primaryPressed` | `#EADDFF` α0.12 / α0.20 | #3、#5 |
| 按下時的底色 | 一般按鈕用 `primaryPressed`；選中的按鈕被按下時用 `primaryVariant` | #5、PR #23 |
| 選中狀態外框 | 1dp `primaryContainer` #EADDFF（`stroke.selected`） | PR #16 |
| `danger` / `onDanger` / `success` | `#601410` / `#F2B8B5` / `#6FDF6F` | #3 |
| 圓角 | sm 4dp、md 6dp（按鈕，kool 控制項也套用）、lg 10dp（面板） | #3、PR #16 |
| 間距 | s1–s6 = 4/8/12/16/20/24dp；組內 2dp、組間 6dp；面板內距 8dp；螢幕邊距 12dp | #3、PR #16 |
| 尺寸 | 按鈕 28dp、圖示 18dp、HUD 數字欄位 11dp | #5、PR #23 |
| 字級 | 10 / 12 / 14 / 18sp | #3 |
| 動效 | 按下縮到 0.96、120ms；tooltip 延遲 0.45s（原規格 0.6s，PM 改成 0.45s） | #5、PR #23 |

- ComboBox 下拉選取項：左側色條 3×16dp `primaryContainer`，底色與文字同一般項；選取＋hover 沿用 hover 底色與文字，色條保留（#133）。

**文字按鈕狀態**（#87；對比皆為 WCAG 公式的**計算值**，不四捨五入）

| 狀態 | 底 | 字 | 邊框 1dp |
|---|---|---|---|
| rest | `surfaceVariant` #2A2730 | `onSurface` #EEEEEE，**12.65** | `outlineStrong`（疊在底上 #78777C，對底 **3.29**） |
| hover | rest 再疊 `primaryHover`（= #413D49） | #EEEEEE，**9.12** | 同 rest |
| pressed | rest 再疊 `primaryPressed`（= #504B59），內容縮 0.96、120ms、不回彈 | #EEEEEE，**7.22** | 同 rest |
| selected（對應面板開著） | `primary` #6750A4 | `primaryContainer` #EADDFF，**5.00** | 1dp `primaryContainer` |
| selected + pressed | `primaryVariant` #4F378B | #EADDFF，**7.23** | 同上 |
| disabled | 無底 | `onSurfaceDisabled`（WCAG 豁免，3.11） | `outline`（#EADDFF α0.10） |
| danger（Restart）rest | `danger` #601410 | `onDanger` #F2B8B5，**7.66** | `onDanger` α0.55（= #B06E6B，對底 **3.30**） |
| danger hover／pressed | 疊 `primaryHover`／`primaryPressed`（#712C2D／#7C3C40） | **5.87**／**4.78** | 同 danger rest |

**Checkbox 狀態**（#115；不新增基礎 token。「疊」是 `MyantsTheme.over(上層, 底)`，結果是不透明色。同一組色票套用全部 8 個 Checkbox：工具列 Rival colony 1 個、Graphics 面板 7 個。Checkbox 的 hover／pressed 必做。）

| 狀態 | 方框底 | 框線（kool 在 off 時畫） | 勾 | on 外框 1dp | 標籤字（本張不改） |
|---|---|---|---|---|---|
| off rest | `surfaceVariant` `#2A2730` | `outlineStrong` | 無 | 無 | `onSurface` |
| off hover | 疊 `primaryHover` ＝ `#413D49` | 同 rest | 無 | 無 | 同 |
| off pressed | 疊 `primaryPressed` ＝ `#504B59` | 同 rest | 無 | 無 | 同 |
| on rest | `primary` `#6750A4` | （kool 不畫） | `onPrimary` `#FFFFFF` | `primaryContainer` `#EADDFF` | 同 |
| on hover | `primary` 疊 `primaryHover` ＝ `#7761AF` | — | `onPrimary` | 同 | 同 |
| on pressed | `primaryVariant` `#4F378B` | — | `onPrimary` | 同 | 同 |
| disabled（目前只有「Bloom 不可用」會出現，一律以 off 呈現） | 無底（alpha 0） | `outline`（`#EADDFF` α0.10） | 無 | 無 | `onSurfaceDisabled` |

- **on 的外框**：kool 的 on 狀態沒有框，而 `primary` 對工具列底只有 2.20:1（計算值），方框邊界不夠清楚。依 §4「選中三重提示」（`primary` 底、1dp 外框、符號），在方框外包一層 1dp `primaryContainer`（`stroke.selected`）；off 時用透明的 1dp 框，避免切換時位置跳動。圓角 `radius.sm` 4dp，與 kool 方框相同。
- **勾**：用 `onPrimary` 白色，因為對 `primary` 的對比（6.44，計算值）比 `primaryContainer`（5.00）高，而且這個 token 本來就是給「`primary` 上的內容」用的。
- hover／pressed 的邏輯與本節「文字按鈕狀態」同一套（hover 疊 `primaryHover`、pressed 疊 `primaryPressed`，選中被按下用 `primaryVariant`）。沒有縮放動畫（kool 沒有 layout scale，方框太小，不做）。
- 沒有 focus 狀態：kool 的 Checkbox 與 Slider 沒有鍵盤焦點，不在範圍內。
- **標籤字**（Rival colony、Pheromone trails 等）：目標色是 `onSurface`（`#EEEEEE`，對工具列底 12.21，對面板底 12.26／14.41，計算值）。現在是 kool 預設 `#DCF7FF`（12.67，及格但帶青色）。整個 UI 的 `Text` 都是這個預設色，#115 不單獨改標籤；全域把 `UiSurface` 的 `onBackground` 換成 `onSurface` 見 #122。
- 幾何不改：方框約 16px、圓角 4dp（實測值(headless)）。
- 派生色（`#413D49`、`#504B59`、`#7761AF`、`#78777C`）用 `MyantsTheme.over(...)` 計算，不寫死 hex（§2「程式裡不出現新的 `Color(...)`」）。

**Slider 狀態**（#115；同一組色票套用全部約 27 條：Graphics 4 條、Params 約 23 條。hover／拖曳為選做：做了就照下表驗，沒做在實作 PR 本文註明。）

| 部位 | rest | hover（選做） | 拖曳中（選做） | disabled（目前沒有，出現時用） |
|---|---|---|---|---|
| 已填軌道 `trackColorActive` | `primary` `#6750A4` | 同 rest | 疊 `primaryHover` ＝ `#7761AF` | `onSurfaceDisabled` 疊在底上 |
| 未填軌道 `trackColor` | `outlineStrong` 疊 `surfaceVariant` ＝ `#78777C` | 同 | 同 | `outline` 疊在底上 |
| 拇指 `knobColor` | `primaryContainer` `#EADDFF` | `onPrimary` `#FFFFFF` | `#FFFFFF` | `onSurfaceDisabled` 疊在底上 |

- **拇指不用 `primary`**：`primary` 拇指對底只有 2.20:1，對已填軌道（同色）更看不見。拇指用 `primaryContainer`，對底 10.98、對已填軌道 5.00、對未填軌道 3.45（計算值）。
- 未填軌道用 `#78777C`，與文字按鈕的框線同一個值（`outlineStrong` 疊在 `surfaceVariant` 上），不另造色。
- 軌道高度與拇指大小用 kool 預設，不改：軌道高約 7px、拇指直徑約 17px（實測值(headless)）。
- hover／拖曳的變化很小（拇指從 `#EADDFF` 變 `#FFFFFF`），所以列為選做。

#115 驗收句為「**Checkbox 與 Slider 區域**無 kool 預設橙色或青色」（不含 `#FFB703`、`#FB8500`、`#8ECAE6`、`#219EBC`、`#5E7A8A` 附近、ΔE <5 的像素）。同一畫面裡 ComboBox、ScrollArea 底與捲軸仍是 kool 預設青色，改色見 #121，不在本張範圍，也不把 #121 的色票寫成已實作。
量法：同一個 build、`shot=day`／`shot=night`、1600×900、seed=12345，點開 Graphics 與 Params；像素取方框／軌道／拇指中央與邊緣，容差 ±2／通道。G2（其他畫面不變）：同一個 seed 的同一張圖，Checkbox／Slider／標籤範圍以外，與修改前逐像素差為 0（3D 地面會因動畫略有差，ROI 只比工具列與面板外框）。

## 4. 無障礙
- **對比度**：文字對背景 ≥ 4.5:1。最差情況是半透明底疊在最亮的日景天空 `#C8D8E8` 上：`#EEEEEE` 為 7.93:1，`#BDBDBD` 為 4.90:1，選中圖示 `#EADDFF` 對 `primary` 為 5.0:1，外框對 HUD 底為 7.15:1（以上都是 WCAG 公式的**計算值**，`ThemeTest` 有守住）。disabled 狀態可以低於標準，這是 WCAG 豁免。
- **Checkbox／Slider 對比（#115）**：未填軌道對底的門檻用面板底**中位數**，不用最亮像素。
  - 底色基準為**實測值(headless)**：工具列底（`surface` α0.72 疊在巢穴畫面 `#806C5D`）日夜皆 `#31292B`，也等於公式算出來的值；Graphics／Params 面板底（`surfaceRaised` α0.86 疊在 3D 地面）中位數日 `#2F292D`、夜 `#211C24`；面板底最亮像素日 `#363026`、夜 `#332C24`（只記錄，不當門檻）。最壞情況（本節日景天空 `#C8D8E8`）只記錄：面板底 `#34333E`、工具列底 `#454752`。
  - 未填軌道 `#78777C` 對工具列底 3.18、對面板底日中位數 3.19、夜中位數 3.75、日最亮像素 **2.93**（計算值）。
  - 已填軌道 `primary` 對底 2.20（日）、2.60（夜），對未填軌道只有 1.45（計算值）；已填是拇指位置的重複資訊（拇指在哪就填到哪，Params 還有數值文字），WCAG 1.4.11 不要求重複資訊。
  - 拇指 `#EADDFF` 對底 10.98（工具列；面板日 11.03、夜 12.96）、對已填軌道 **5.00**、對未填軌道 **3.45**（計算值）。
  - Checkbox off 框線（`#78777C`）對工具列底 **3.18**，對面板底日中位數／夜中位數／日最亮像素 3.26／3.42／3.15（計算值）；on 勾 `#FFFFFF` 對 `primary` **6.44**（hover 5.11、pressed 9.33）；on 外框 `#EADDFF` 對工具列底 **10.98**（對面板底日 11.03、夜 12.96）；on 方框底 `primary` 對工具列底 2.20（有外框，不是辨識依據）。標籤 `#EEEEEE` 對工具列底／面板底日／夜 12.21／12.26／14.41；disabled 標籤 `onSurfaceDisabled` 對工具列底 3.08（WCAG 豁免）。
- **色弱**：用 Machado 2009 模擬 protan／deutan／tritan，CIEDE2000 ΔE < 12 視為分不開，這時一定要有非顏色提示（形狀、線型、標籤、文字名稱）。
  - 3D 室外鉗制後的 Copper 與 Gold（敵群），protan／deutan 分不開（ΔE 1.3／3.7，計算值）；非顏色提示為 Inspect 的所屬群列（#109）。
  - Checkbox／Slider（#115，ΔE ＝ CIEDE2000，Machado 2009 完整嚴重度，計算值）。on 方框底 `#6750A4` 對 off 方框底 `#2A2730`：26.7／25.6／25.1／20.3（一般／protan／deutan／tritan）；on 外框 `#EADDFF` 對 off 框線 `#78777C`：32.8／32.0／32.0／31.1；勾 `#FFFFFF` 對 `primary`：52.3／50.8／51.4／46.3；Slider 已填 `primary` 對未填 `#78777C`：23.9／21.7／21.9／12.3。全部 ≥12，沒有分不開的組合。灰階下 on 與 off 靠「白勾（對 `primary` 6.44）＋淺色外框」區分，**不靠色相**；on 與 off 的方框底亮度對比只有 2.28，所以勾與外框是必要的，不是裝飾。
- **AntSim 資料色不改**（糖 `#FFD700`、蛋白 `#CD5C5C`、蟻色預設、圖表四色）。分不開時加非顏色提示，不調色。
  - 蟻色的 hex 和名稱不改。3D 室外的 albedo 可以由 hex 換算、鉗制（§6.7 `CHITIN_Y_MAX`），或由 Artist 指定字面值（Copper、Black）（#86）。
  - 費洛蒙 home 色因 #87 改為 `#0088D9`（紋理位元組；3D 室外位元組當線性值乘 boost，巢穴與 Classic 2D 為顯示空間加法）；sugar、protein、danger 不變。理由：舊色在正午褐土上讀成紫／洋紅，與 danger 分不開。
- **選中狀態三重提示**：`primary` 底色、1dp 外框、實心版圖示（如果圖示沒有實心版，至少要有前兩種）。
- **圖示視覺重量一致**：同一列不要實心、空心混用到明顯一輕一重；播放控制一律用實心版。

## 5. 圖示
- 來源是 Material Symbols Rounded，參數 `FILL 0`、`wght 400`、`GRAD 0`、`opsz 20`；選中時改用 `_fill`（FILL 1）。SVG 只能有單一路徑、填色為 `#FFFFFF`，由 tint 上色。
- 顯示尺寸 18dp，放在 28dp 按鈕裡；載入時點陣化成 54px（3 倍）。
- 每個圖示都要有 EN/DE tooltip，只寫實際有綁定的快捷鍵；圖示載入失敗時退回 ASCII 文字。
- 新增圖示時，要同時更新 `docs/programming/THIRD_PARTY_NOTICES.md` 的檔名清單（Apache-2.0）。對照表在 #5。

## 6. 審查流程與清單
1. 讀 PR 描述、diff、留言和 CI；只看 HEAD sha，並寫在留言裡。
2. 逐項對照 §2–§5。若 PR 涉及室外蟲體或可讀性層，也要對照 §6.7–§6.8 與 `docs/screenshots/MEASURE.md`。若涉及費洛蒙軌跡，也要對照 §6.9。若涉及 Checkbox 或 Slider，也要對照 §3 狀態表與 §4 未填軌道門檻。
3. 留言開頭標 `[Artist]`，分成「必改」（擋合併）和「建議」（可以另開 issue），每點都寫出要改哪裡、改成什麼值。
4. 每個數字都要標明是**計算值**還是**實測值**。
5. 用 headless Chrome 渲染 SVG 或 mock 只算**預覽**，不等於 kool 的實機畫面；留言中不能把預覽寫成截圖。
6. 結論寫 `[Artist] PASS` 或 `[Artist] FAIL`。PASS 時要註明還沒做的確認項目。
7. 桌面版日、夜實機畫面的最終驗收由 Neo 在 macOS 的 `kotlin/` 下執行 `./gradlew :koolApp:runDesktop` 並截圖；Artist 看過截圖後才算完成視覺驗收。

## 6.7 室外蟻殼（正確法線下的 albedo，#94／#95）

原則：**不以錯誤法線把殼壓暗來換 D1**。甲殼 NORMAL 必須與外向 winding 一致；對比靠材質與光照，不靠 faceforward 或朝內法線。材質與光照的正午基準以 #95 為準，之後不再為了對比去改 albedo、roughness 或法線（#86 自選色亮度上限除外）。可讀性層與驗收門檻見 §6.8。

色票名稱必須和 2D、巢穴剖面、室外 3D 三處畫面看到的顏色相符。可讀性不足時用亮度鉗制處理，不用改名掩蓋（#86）。

| 參數 | 字面值（線性） | 備註 |
|---|---|---|
| `WorldPalette.antChitin`（Black 色票，#86 起） | `(0.036, 0.036, 0.039)` | 計算值起點（由錯誤法線下 0.07、D1 3.53→目標 ≈4.71 反推 k≈0.52）；實測微調容許 0.035–0.038 |
| `WorldPalette.copperChitin` | `(0.165, 0.040, 0.002)` | Copper（預設）在 3D 室外用的真銅色，Y 0.0638；不經 ×0.52 與鉗制。正午 D1 3.82（實測值(headless)，#86 Artist 規格） |
| `WorldPalette.rivalChitin` | `(0.0857, 0.0644, 0.0104)` | 敵群（colony 1）＝ Gold `#d9bf52` 走自選色管線（×0.52，`CHITIN_Y_MAX` 鉗制）的結果，Y 0.065；不理會玩家 antColor；正午 D1 3.58（實測值(headless)，Gold 代理，#109） |
| `CHITIN_ALBEDO_SCALE` | `0.52` | 自選色 `outdoorChitin`：`toLinear()` 後再乘此係數，避免法線翻正後自選色再亮一截。鉗制見 `CHITIN_Y_MAX` |
| `CHITIN_Y_MAX` | `0.065` | 自選色 `toLinear×0.52` 後，線性亮度 Y＝0.2126R＋0.7152G＋0.0722B 超過此值就把 RGB 等比縮小，色相與 channel 比例不變；不設下限；Y 已 ≤0.065 的顏色照原樣。適用 Copper、Black 以外的色票與設定檔裡的任意 hex，以及敵群（#86、#109） |
| `CHITIN_ROUGHNESS` | `1.0` | 不動（#79） |
| `antEye`／瓢蟲／鍬形蟲／地面／光照 | — | #94／#95 未改 |

觀感：陰影核可暗，但體節受光明暗要留住。正午驗收數字見 §6.8。

## 6.8 角色可讀性（方案 C，2026-11-11 定案）

研究依據見 `docs/research/character-readability.md`（#96）。量法與腳本見 `docs/screenshots/MEASURE.md`。

原則：把「甲殼看起來的樣子」和「讓蟲找得到」分開。材質與光照維持 #95 的正午基準。可讀性另外做一層，只作用在蟲體輪廓。

可讀性層的作法如下。

- 優先用沒有側面基底的 fresnel／rim，而且所有後端行為一致。
- 若俯視小尺寸仍不夠，再試薄的深度描邊，或角色後方的分隔墊。
- 全域 tone mapping、LUT、bloom 不能當角色分離的主手段。
- 可讀性層關閉（k=0）時，正午畫面須與 #95 基準一致（像素或度量）。#95 正午 headless 兩輪實測值：D1 4.62、D2 3.31、D3 3.28。

驗收在正午 `shot=specimen` 進行，兩輪皆須達標。對比值用 WCAG 相對亮度，公式與 `docs/screenshots/79-chitin/measure.py`、`81-beetle/measure.py` 相同，不能四捨五入。

| 指標 | 門檻 | 用途 |
|---|---|---|
| D1 蟻身／地（本體填色） | ≥3.0 | 地板：本體不要和地面糊在一起。不再用 ≥4.5。這是 #79 當初的目標。 |
| D3 鍬形蟲本體／地（本體填色） | ≥3.0 | 同上。不再用 ≥3.25。 |
| D2 瓢蟲殼／斑點（內部識別） | ≥3.3 | 物件內部圖案，與 rim 分開驗。 |
| 輪廓對比 | 見下方合格帶；量法見 `docs/screenshots/MEASURE.md`。 | 用來驗 rim 或描邊。k=0 時增益接近 1.000，加強時單調上升；本體內部中位數維持 ≤1.01（期望 1.000）。 |
| 灰階檢查 | `shot=specimen` 去飽和後，在實際遊戲尺度下能立刻指出工蟻、兵蟻、鍬形蟲、瓢蟲。 | Artist 審查項，不必第一次就自動化。 |

正午輪廓合格帶（`shot=specimen`；#98 定案，#105 Artist 復審改量準，#103 另定兵蟻帶）：量準是 `docs/screenshots/84-rim/contour.py --body` 的本體帶。遮罩先去掉 ≤4px 的腳、觸角、大顎，再取外緣 2px。每張單獨過、兩輪都要過。預設 2px 帶的數字只記錄，不判合格（原因見 MEASURE.md §4）。兵蟻構圖用 `shot=specimen&specimenCaste=soldier`，量測前提見下。

| 對象 | 本體帶 edgeGain | 內部中位數 | 內部平均 |
|---|---|---|---|
| 工蟻 | 1.15–1.35 | ≤1.01 | ≤1.01 |
| 兵蟻 | 1.08–1.17 | ≤1.01 | ≤1.01 |
| 鍬形蟲 | 1.07–1.16 | ≤1.01 | ≤1.03 |

內部中位數：期望值 1.000。超過時，變動像素須只在本體邊緣往內 ≤3 px，而且每像素 ≤1 個 8-bit 級（#110：Copper 1.005 是量化造成）。

鍬形蟲剪影較圓，同樣 k 下邊帶增益較低，所以另定帶；rim 參數仍共用。兵蟻剪影與紅頭殼不同，同樣 rim 參數下增益也不同，所以另定兵蟻帶（#103 Artist 定案）。`RIM_DAY`、`RIM_NIGHT`、`RIM_EXP`、工蟻帶、鍬形蟲帶都不改。#105 正午實測值(headless)：蟻本體帶 1.237、鍬形蟲 1.105；內部中位數皆 1.000，內部平均 1.001／1.018。#103 兵蟻正午實測值(headless)：本體帶 1.112，內部中位數 1.000，內部平均 1.003。不要為了把預設 2px 帶拉回舊下限而調高 `RIM_DAY`。

兵蟻量測前提（其餘同本節與 MEASURE.md；構圖與座標見 MEASURE.md §11，由 #125 補）：兵蟻框 x485–599、y420–465（numpy [420:466, 485:600]）；遮罩把紅頭殼併入（同 build 正午 k0 圖，「L < 0.5×地面中位 L（地面框 x700–740、y470–500）」聯集「R>1.8G 且 R>120」）；再 `binary_opening` 2 次去掉 ≤4 px 細結構。夜間遮罩同樣借同 build 的正午 k0 圖。

自選蟻色（#86）：每個色票都要過正午 D1 ≥3.0、hot% ≤2%，兩輪各自判。預設色票（Copper）另外要過正午與夜間的輪廓合格帶，k0 圖用同 build 的銅色圖。Black：3D 室外（x<1180，排除 FPS 區）與 main `b405ae4` 預設 specimen 逐像素相同；面板／巢穴剖面（x≥1180）與 main 同色票（`#222222`）的 specimen 逐像素相同（#110 更正）。

仍保留：瓢蟲觀感與 shell／gnd 不變；hot%≤2%；mid 不高於同 build、同色票 k0 的 1.10 倍（色票 albedo 沒變的 PR，也可對照 main 同色票；色票本身亮度由 CHITIN_Y_MAX 0.065、D1、hot% 管）；兩輪一致。桌面實機畫面仍等 Neo 補拍（見 §6）。

敵蟻（#109）：3D 室外 `rivalChitin` 走 Gold `#d9bf52` 自選色管線（見 §6.7）。驗收用含敵蟻的可重現構圖（例如 `specimenRival=1`），或 colony 0 換色票的對照圖；兩輪各自判。

- 正午可讀性（R3）：敵蟻正午 D1 ≥3.0、hot% ≤2%。期望約 3.58／0.0（實測值(headless)，Gold 代理）。D2 3.31、瓢蟲 shell/gnd 1.62 不變（實測值(headless)，與 #86 相同）。
- 正午分辨（R4）：量敵蟻本體中位色的 CIEDE2000。對 Copper ≥10（期望 14.8，實測值(headless)），色相差 ≥20°（期望 36°）；對 Black、Sage、Blue 各 ≥10（期望 12.0／15.3／22.6，實測值(headless)）；對鍬形蟲本體 ≥6（期望 8.0，實測值(headless)），另外靠體型分辨；對地面 ≥25（期望 32.9，實測值(headless)）。玩家選 Gold 時 ΔE 0，接受（兩群在 3D 同色；非顏色提示見 §4）。
- 夜間可讀性（R5）：用同一構圖與同 build 的 k0（`RIM_DAY`、`RIM_NIGHT` 設 0 的量測 build）。夜間合格帶同工蟻（本體帶 1.75–2.55，內部中位 ≤1.10、平均 ≤1.20，core/gnd ≤1.5）；細結構 ≤1.05，頭前 ≥3:1 的像素 ≤k0；N4 照本節 #110 條文（抬亮像素的 Δ(B−R) 中位 ≥0、加上的線性光 B≥R，本體帶最亮 15% 的絕對 B−R ≥0）；N5 地面不變。夜間只驗可讀性，對 Copper 的夜間 ΔE 只記錄。
- 不變視圖（R6）：巢穴剖面與面板（x≥1180）與 main 逐像素相同；Classic 2D 不變；colony 0 五個色票的 3D 室外（x<1180，排除 FPS 區）與 main 0 px 不同。

夜間（`shot=specimen-night`）不要套用正午的 D1／D3 門檻，也不要套用上面的正午輪廓合格帶。本體填色可以低於 3。夜間用同一套可讀性層，強度與色溫可以不同，以輪廓對比和灰階「找得到」為驗收。

夜間合格帶（#91，#105 Artist 定案，#103 另定兵蟻帶）：量準同樣是 `contour.py --body` 的本體帶，遮罩用同一 build 的正午 k=0 圖（`--mask`）。每張單獨過、兩輪都要過，不平均。兵蟻構圖用 `shot=specimen-night&specimenCaste=soldier`，量測前提同正午（紅頭殼併入遮罩）。

| 對象 | 本體帶 edgeGain | 內部中位數 | 內部平均 | core/gnd |
|---|---|---|---|---|
| 工蟻 | 1.75–2.55 | ≤1.10 | ≤1.20 | ≤1.5 |
| 兵蟻 | 2.50–4.00 | ≤1.60 | ≤1.30 | ≤1.5 |
| 鍬形蟲 | 2.10–3.25 | ≤1.20 | ≤1.75 | ≤1.5 |

夜間另外必過：
- 細結構（遮罩減本體）中位增益 ≤1.05。
- 頭前細結構區（不含頭殼）對地 ≥3:1 的像素不得多於 k0。區域：鍬形蟲 x590–616、y428–457（含兩端；numpy [428:458, 590:617]）；工蟻 x571–581、y430–461（含兩端；numpy [430:462, 571:582]）；兵蟻 x583–598、y428–458（含兩端；numpy [428:459, 583:599]）。頭殼前緣的邊光屬本體帶，由本體帶 edgeGain 管。
- N4（rim 色溫）：本體帶上被抬亮（增益 >1.2）的像素，rim 加上的光必須偏冷：同像素「IMG − 同 build 夜 k0」的逐像素 Δ(B−R)（sRGB 8-bit）中位 ≥0，且加上的線性光總和 B ≥ R。本體帶最亮 15% 的中位，仍要求絕對 B−R ≥0。理由：自選暖色殼（例如 Copper）本身 R>B，被抬亮的像素絕對 B−R 不代表 rim 的色溫（#110 裁決）。兵蟻：Δ(B−R) 中位 ≥0 與加上的線性光 B≥R 仍必過（實測值(headless) +12.5、B/R 1.13；紅頭遮罩 +13.0、B/R 1.11）。本體帶最亮 15% 的絕對 B−R ≥0 對兵蟻只記錄、不判合格（實測值(headless) −2.0，含頭殼 −7.0）。理由同 #110 Copper（#103 裁決）。
- N5 地面 RGB 每個 channel ±2；N6 ≥1.35；夜 D2 ≥1.8；瓢蟲殼與黑點觀感可辨；rim 線性峰值低於 bloom 門檻 1.2。

hot% 夜間不適用。D1／D3 夜間只記參考。觀感：暗身加冷色細邊，不整隻發亮，沒有 bloom，沒有正面亮斑，沒有懸空亮點或斷續閃點。#105 夜間實測值(headless)：蟻本體帶 2.163、內部 1.024／1.100；鍬形蟲 2.672、1.115／1.575。#103 兵蟻夜間實測值(headless)：本體帶 3.257、內部中位數 1.419、內部平均 1.209、core/gnd 1.04。

UI 文字對比仍見 §4（≥4.5），不和蟲體共用這張表。

## 6.9 費洛蒙可讀性（#87 Artist 規格）

**費洛蒙 home 色（P5）量法與門檻。**
1. 對照圖：同 build、同 seed、同模擬秒數的兩張圖，一張正常，一張把費洛蒙關成零光（headless 用 localStorage `pheromoneIntensity=0.0001`，不要用 `pheromones=false`，後者會讓 3D 土壤變黑）。
2. home 像素：正常圖減對照圖，B 增量 > R 增量＋8，B 增量 >0，G 增量 ≥0，且 ΔE2000 ≥5。排除糖（黃）、danger（洋紅）、蟻影（變暗）。
3. 取「ΔE 大於等於 home 像素 ΔE 中位數」的上半群，量下列兩項的**中位數**。
4. **可見度**：上半群對對照圖同位置地面的 ΔE2000，正午 ≥15、夜間 ≥30。
5. **色相**：用位移向量（對照圖到正常圖的 Lab Δa*、Δb*）的色相，範圍 190–270°（藍青；排除 ≥290° 的紫／洋紅）。**不用像素本身的 Lab 色相**：褐土加藍光後彩度低於約 10，色相無定義。夜間像素本身色相 190–250° 另作參考。
6. 全 home 像素（含低濃度光暈）的 ΔE 只記錄，不作門檻。
7. 正午的 home 軌跡在褐土上讀成冷灰白，夜間讀成青藍，這是加法混色的結果，接受；桌機實拍不得出現光暈（P7）。

實測值(headless，#116 HEAD `300e0fb`)：正午上半群 ΔE 20.2、位移色相 251°；夜間上半群 ΔE 33.1、位移色相 237°。

夜間最大強度 bloom 亮度 ≤1.4；與五個蟻色票的 ΔE ≥10；公式保持「無 home 像素不變」。bloom ≤1.4 是計算值（夜間最大強度 0.37R+0.41G+0.22B × boost × 0.85），因為 headless 不啟用 bloom；桌面實機要等 Neo 拍日景、夜景各一張，確認沒有光暈。

deutan 下 home 對 danger 的 ΔE 為 5–10，接受現況（與舊色相當）；danger 色不動，以 Inspect 點地面時各費洛蒙通道的文字名稱與數值當非顏色提示。

## 7. 參考資料
- 原作截圖：`docs/programming/antsim_screenshots/`
- 3D 參考與比較圖：`docs/programming/3d_refs/references/`（說明見該目錄的 README）
- 現況截圖與自評：`docs/programming/3d_refs/shots/REVIEW.md`、`docs/screenshots/`
- 角色可讀性量測：`docs/screenshots/MEASURE.md`；研究：`docs/research/character-readability.md`（#96）
- 圖示資產：`kotlin/koolApp/assets/icons/`

## 8. 待決事項與修訂紀錄
**待決**
- 日、夜實機截圖的視覺驗收（#3、#5、PR #16、PR #23）還沒做，等 Neo 補拍。
- 兵蟻紅頭正午對地對比 1.47:1（實測值(headless)），待 Neo 用桌面實機圖確認頭在 1× 下夠明顯（#103 Artist）。
- #115 的桌面實機驗收：等 Neo 拍日、夜各一張 Graphics 面板開著的畫面（規格數字為 headless）。
- ComboBox／ScrollArea／捲軸仍是 kool 預設青色（#121）。
- 全域 `onBackground` → `onSurface`（#122）；#115 不改 Checkbox／Slider 標籤字。
- 是否加薄描邊仍待評估。
- Stats 圖表用線型區分（#19）。
- 次要文字、tooltip 快捷鍵改用 `onSurfaceVar` 顯示（#18）。
- `search` 圖示沒有實心差異，是否換成其他圖示還沒決定。

**修訂紀錄**
| 日期 | 變更 |
|---|---|
| 2026-12-02 | #103：§6.8 夜間頭前區補「含兩端」；§8 待決補紅頭正午對地 1.47:1，待 Neo 用桌面實機圖確認。MEASURE §4／§6 補兵蟻帶寬計算值。 |
| 2026-12-02 | #103 Artist 定案：§6.8 另定兵蟻正午／夜間輪廓合格帶；夜間 N4 最亮 15% 絕對 B−R 對兵蟻只記錄，改看 Δ(B−R) 中位與 B/R（理由同 #110 Copper）。`RIM_DAY`／`RIM_NIGHT`、工蟻帶、鍬形蟲帶不改。量測前提與座標見本節，構圖見 MEASURE.md §11。 |
| 2026-12-02 | #123：依 Artist 審查建議，§3 補 #115 量法與 G2，Checkbox 表標籤欄標「本張不改」。 |
| 2026-12-02 | #115 Artist 規格：工具列／面板 Checkbox 與 Slider 用 MyantsTheme `primary`（不新增基礎 token）。寫入 §2「開關 on」補句、§3 Checkbox／Slider 狀態表、§4 未填軌道門檻用面板底中位數。Checkbox hover 必做、Slider hover 選做。ComboBox／ScrollArea／捲軸見 #121，全域 `onBackground`→`onSurface` 見 #122。 |
| 2026-12-02 | #109：§6.8 補 R6 不變視圖；`docs/screenshots/MEASURE.md` 寫入 `specimenRival` 構圖與 R2–R5 量法。 |
| 2026-11-26 | #109 Artist 規格：敵蟻 3D 室外 `rivalChitin` 改為 Gold `#d9bf52` 走自選色管線的字面值 (0.0857, 0.0644, 0.0104)，Y 0.065。寫入 §4 色弱加註、§6.7 表（含 `CHITIN_Y_MAX` 適用敵群）、§6.8 敵蟻驗收 R3–R5。 |
| 2026-11-26 | #116 Artist 裁決：P5 改用位移向量色相與上半群 ΔE；headless 用 `pheromoneIntensity=0.0001` 當對照 |
| 2026-11-25 | #87 Artist 規格：文字按鈕用 MyantsTheme（新 token `outlineStrong` `#EEEEEE` α0.40）；費洛蒙 home 改為 `#0088D9`。寫入 §2、§3 文字按鈕狀態表、§4 加註與 §6.9。 |
| 2026-11-25 | #110 Artist 裁決：§6.8 mid 條改為不高於同 build、同色票 k0 的 1.10 倍（色票 albedo 沒變的 PR 也可對照 main 同色票）。色票本身亮度由 CHITIN_Y_MAX 0.065、D1、hot% 管。#110 Copper 對 k0 1.011 倍通過，對 main 1.26 倍接受。 |
| 2026-11-12 | #110 Artist 裁決：正午本體帶內部中位數改為 ≤1.01（期望 1.000，附量化條件）；夜間 N4 改看 rim 加上的光 Δ(B−R) 中位 ≥0 且加光 B ≥ R，最亮 15% 仍要絕對 B−R ≥0；#86 Black 驗收改為室外與巢穴分區比對。 |
| 2026-11-12 | #86 Artist 規格：Copper 在 3D 室外改用真銅色 `copperChitin` (0.165, 0.040, 0.002)，名稱、hex、2D、設定檔不動；Black 改用 `antChitin`；自選色加 `CHITIN_Y_MAX` 0.065 等比鉗制。§4 補註、§6.7 表與原則、§6.8 自選色驗收。 |
| 2026-11-12 | #105 合併後依 Artist 復審改寫 §6.8：正午量準改為 `contour.py --body` 本體帶（工蟻 1.15–1.35、鍬形蟲 1.07–1.16），預設 2px 只記錄；寫入夜間合格帶（工蟻 1.75–2.55、鍬形蟲 2.10–3.25）與夜間必過項；鍬形蟲頭前區改為 x590–616、不含頭殼。 |
| 2026-11-11 | #98 合併後寫入正午輪廓合格帶：工蟻 edgeGain 1.15–1.35、鍬形蟲 1.10–1.22；內部中位數 1.000；內部平均蟻 ≤1.01、鍬形蟲 ≤1.03。量法見 `docs/screenshots/MEASURE.md`。夜間門檻仍待 #91。 |
| 2026-11-11 | 方案 C 定案：可讀性層與材質分離；正午 D1／D3 放寬為 ≥3.0，D2 維持 ≥3.3；rim 改用輪廓對比與灰階檢查。見 §6.8 與 `docs/screenshots/MEASURE.md`（研究 #96）。 |
| 2026-10-21 | 初版：整理 #3、#5、PR #16、PR #23 的定案。 |
