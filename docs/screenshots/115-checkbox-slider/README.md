# #115 Checkbox／Slider 改用 MyantsTheme 色票

規格：Artist https://github.com/neojou/myants/issues/115#issuecomment-7341426391（§3 Checkbox、§4 Slider、§5 對比、§7、§8 驗收 C1–C6、S1–S4、G1–G2）。範圍：PM https://github.com/neojou/myants/issues/115#issuecomment-7341460466（只做 Checkbox 與 Slider；C4 必做、S4 選做已做；ComboBox／ScrollArea／捲軸改 #121；全域標籤 `onBackground`→`onSurface` 改 #122；ART_DIRECTION 由 PM 另開文件 PR，本目錄與本 PR 都不改）。G1 合格語句依 PM：Checkbox 與 Slider 區域無 kool 預設橙色或青色。

## 改了什麼
- 新 `MyantsCheckbox`／`MyantsSlider` 與純函式 `checkboxVisual`／`sliderVisual`（寫法同 #87 的 `textButtonVisual`）。不新增基礎 token；派生色 `#413D49`、`#504B59`、`#7761AF`、`#78777C` 都用 `MyantsTheme.over(...)` 算。
- 取代 8 個 kool `Checkbox`（Toolbar 1、Graphics 7）與 27 條 kool `Slider`（Graphics 4、Params 23）。`commonMain` 已無直接呼叫。
- on 外框是疊在 Checkbox 上層的 overlay Box：kool 先畫節點的 border、再畫子節點（`UiNode.kt:205-208`），外框放在外層會被方框蓋住半像素（修正前實測 `#A997D2`，改 overlay 後是 `#EADDFF`）。
- 不動：surface `Colors` 全域、enabled 標籤字（#122）、ComboBox／捲軸（#121）、sim、`HeadlessInvariantsTest`、版本、ART_DIRECTION。

## 量法
Playwright + Chrome headless（swiftshader），1600×900、seed=12345、quality=medium、`cinematic=false`（寫入 `localStorage antsim.ui.v1`）、假時鐘。一次一張，port 18911（不用 8782）。3D 構圖 `shot=day`／`shot=night` 模擬 10 秒；互動狀態圖模擬 3 秒後再移動或按下。色塊以距目標色 ≤2／通道的連通區找。對比是 WCAG 相對亮度，門檻不四捨五入。

重跑：`./verify.sh`（只讀本目錄已提交的圖；缺的圖會跳過）。`measure115.py`、`states.py`、`shot115.py` 在本目錄。

PR 畫面是 overlay 修正後的程式（`9bfbaf3` 與之後的文件 commit 同碼）。main 基準是 `0f6b8d8`。

| 檔名 | 內容 |
|---|---|
| `main_day_graphics.png`／`pr_day_graphics.png` | 修改前／後，正午、Graphics 面板開著 |
| `main_night_graphics.png`／`pr_night_graphics.png` | 同上，夜間 |
| `main_day_params.png`／`pr_day_params.png` | 修改前／後，正午、Params 面板開著 |
| `main_night_params.png`／`pr_night_params.png` | 同上、夜間 |
| `pr_hover_cinema.png` | Cinema camera（off）hover |
| `pr_hover_on.png` | SSAO（on）hover；同圖 Shadows 為 on rest |
| `pr_down_cinema.png` | Cinema camera 按住 |
| `pr_click_cinema.png` | 點擊 Cinema camera 後（滑鼠仍在上，應為 on hover） |
| `pr_slider_hover.png` | Graphics 第一條滑桿，滑鼠在拇指上 |
| `pr_slider_drag.png` | 同一條滑桿拖曳中 |

所有圖都大於 200KB，沒有重拍。

## 驗收（實測值(headless)，除非標明計算值或單元測試）

### C1 off rest
Cinema camera（工具列 Rival colony 預設是 on，量不到 off）：方框底 `#2A2730`、框線 `#78777C`。框線對面板底：日 3.28、夜 3.67（皆 ≥3.0）。**過**

### C2 on rest
6 個 on 方框（工具列 Rival colony + Graphics 5 個 enabled on）：底 `#6750A4`，勾 `#FFFFFF`（33 像素）對方框底 6.44（≥4.5），外框 `#EADDFF` 對底 10.15（工具列）／10.99–13.99（日面板）／12.46–13.99（夜面板）。Params 畫面只有工具列那一顆 Checkbox，數字相同。**過**

### C3 灰階可分
on 有勾（對底 6.44）與外框（≥10）；off 沒有。**過**

### C4 hover／pressed
`states.py` 全部過（容差 ±2／通道）：off hover `#413D49`、off pressed `#504B59`、on hover `#7761AF`、同圖未指到的 on rest `#6750A4`。on pressed `#4F378B` 以單元測試為準（headless 截不到穩定的 on＋按下畫面）。勾對底 hover 5.11、pressed 9.33（計算值，≥4.5）。點擊穿透 overlay：`pr_click_cinema.png` 在 (24,677) 量到 `#7761AF`（點擊後變 on，滑鼠仍在上）。**過**

### C5 disabled（Bloom，headless 無 compute → 預設不可用）
日：方框內部＝面板底 `#2F292D`（maxdiff 0，無底），標籤峰值 `#787477`（預期 `#787476`）。夜：內部 `#201C23` 對底 `#201C24`（maxdiff 1），標籤峰值 `#727074`（預期 `#6E6C71`，maxdiff 4；面板半透明疊在會變的 3D 地面上，預測底與實測字像素不完全同一點）。1dp `outline`（α0.10）的框線探針不易鎖點（日 `#3A3238`／預期 `#423B42`，夜 `#2A262E`／預期 `#342F3A`），顏色以單元測試為準。不改色值、不改門檻。無底與標籤變淡成立。**過**（框線像素見上，誠實記錄）

### C6 標籤
enabled 時 `checkboxVisual.label` 為 `null`，呼叫端未改標籤色（#122）。證據：Params 日／夜面板亮字遮罩 XOR 0；Graphics 的 XOR（日 89、夜 93）都在 Bloom 的 disabled 標籤，屬 C5 預期。**過**

### S1 rest 色
已填 `#6750A4`、未填 `#78777C`、拇指 `#EADDFF`。Graphics 與 Params、日與夜皆同。**過**

### S2 對比
拇指對已填 5.00、對未填 3.44（皆 ≥3.0）。拇指對底：Graphics 日 10.88–13.99、夜 12.35–13.99。Params 圖上「拇指上方 6px」探針常打到標籤字（對比值 1.08–1.15，無效）；改對面板 `surfaceRaised` 實測底 `#30292D` 為 11.00，對 ScrollArea `#143D52` 為 8.95（皆 ≥3.0）。

未填軌道對底中位數：Graphics 日 3.19／3.20／4.06、夜 3.78／3.78／4.06／4.06（≥3.0）。Params 的腳本「軌道上方 8px 條」打到仍是 kool 預設的 ScrollArea `#143D52`（#121，本張不做），對比 2.60；Artist 表的「面板底」是 `surfaceRaised`（日中位 `#2F292D`／實測 `#30292D`），對未填軌道為 3.20／3.19（≥3.0）。不改色值、不改門檻。**過**（Params 對 ScrollArea 的 2.60 見上，屬 #121）

### S3 幾何
與 main 同圖逐項對照：on 方框 15×15、軌道高 6、拇指 15–16、座標逐一相同（Graphics 日／夜、Params 日／夜皆同）。**過**

### S4 hover／拖曳（選做，已做）
`states.py` 過：hover 拇指 `#FFFFFF`、hover 時已填軌道仍為 rest `#6750A4`；拖曳中拇指 `#FFFFFF`、已填軌道 `#7761AF`。**過**

### G1 無預設色
Checkbox／Slider ROI 內，與 kool 預設 `#FFB703`、`#FB8500`、`#8ECAE6`、`#219EBC`、`#5E7A8A` 的 ΔE2000<5 像素：

| 畫面 | PR | main |
|---|---|---|
| Graphics 日 | 0 | 9521 |
| Graphics 夜 | 0 | 9523 |
| Params 日 | 13（全是 `#5E7A8A` 附近） | 10885 |
| Params 夜 | 13（全是 `#5E7A8A` 附近） | 10885 |

Params 的 13 點都在軌道上方 7–9px 的 ROI padding，0 點落在軌道或拇指上；PR 與 main 同座標同色，是 ScrollArea／文字抗鋸齒，不是滑桿本體殘留的預設橙或青。實際方框、軌道、拇指上沒有預設橙色或 `#8ECAE6`／`#219EBC`。**過**（13 點見上，不改門檻）

### G2 其他畫面不變
工具列（Checkbox ROI 外）：四張對照圖皆 0／66631 像素不同。on 方框與滑桿軌道座標與 main 逐一相同。面板亮字遮罩：Params 日／夜 XOR 0（首末文字列也相同）；Graphics 日 XOR 89、夜 XOR 93，殘差在 Bloom disabled 標籤（C5 預期）。3D 地面會因動畫略有差，不拿整塊面板做逐像素比。**過**

## 誠實註記
- 工具列 Rival colony 預設是 on，量不到它的 off。
- Bloom 在 headless 是 disabled，C5 用這一顆。
- on pressed `#4F378B` 只有單元測試，沒有截圖。
- 實機日、夜 Graphics 面板截圖合併前請 Neo 補（PM 裁決）。
- Params 未填軌道下方／周圍的 ScrollArea 底仍是 `#143D52`、捲軸仍是預設青，屬 #121，本張不做。
