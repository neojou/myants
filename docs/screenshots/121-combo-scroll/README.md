# #121 ComboBox／ScrollArea／捲軸改用 MyantsTheme

規格：Artist #115 §6 https://github.com/neojou/myants/issues/115#issuecomment-7341426391 ；驗收 X1–X3 與 PM 追加的 X4（Params 滑桿未填軌道對實際背景 ≥3.0）見 https://github.com/neojou/myants/issues/121 。ART_DIRECTION 不動。

## 改了什麼
- 新 `MyantsComboBox`／`comboBoxVisual`（`ui/MyantsComboBox.kt`）：欄位底 `surfaceVariant`、hover 疊 `primaryHover`（`#413D49`）、字與箭頭 `onSurface`、外包 1dp `outlineStrong`；下拉底 `surfaceRaised` 取不透明色、項目 hover 底 `primary`／字 `primaryContainer`、下拉框 `outlineStrong` 疊在下拉底上。
- 下拉清單改自訂 `popupContent`。原因：kool 0.19 的預設下拉在 `popupBackgroundColor` 之上又放一個 `LazyColumn`，它自帶 `#143D52`，把 `popupBackgroundColor` 整個蓋住（第一次實測下拉底為 `#143D52`）。自訂清單由 popup 根節點畫框與底，項目沒有自己的底；寬度至少等於欄位；`zLayer` 用 `UiSurface.LAYER_POPUP`。
- 新 `MyantsScrollArea`／`scrollVisual`（`ui/MyantsScroll.kt`）：ScrollArea 底透明（面板 `surfaceRaised` 透出）；捲軸 bar `#78777C`、hover `onSurfaceVar`、track 透明、trackHover `outline`。
- Graphics 兩個 ComboBox、Params 與 Analysis 的 ScrollArea 換成上述包裝，`panels/` 內不再直接呼叫 kool 的 `ComboBox`／`ScrollArea`（`MyantsComboScrollTest.panelsUseTheWrappersNotKoolDefaults` 鎖住）。
- 不新增基礎 token，不動全域 surface `Colors`、sim、`HeadlessInvariantsTest`、版本、ART_DIRECTION。兩個 ComboBox 因 1dp 外框各多 2dp 高。

## 量法
同一個 build、Playwright + Chrome headless、1600×900、seed=12345、quality=medium、`cinematic=false`、假時鐘模擬 10 秒後點開 Graphics（click 1255,172）或 Params（click 1347,172）。每次只拍一張，port 18911，`flock /tmp/myants-shoot.lock`。色塊以距目標色 ≤2／通道判定。重跑：`python3 measure121.py graphics|params IMG.png [MAIN.png]`（只讀本目錄圖）。X4 的「實際背景」＝每條未填軌道上緣上方 6px 的中位數色。
基準 main `9c32288`；PR 靜態圖拍自 `1dc5e00`（元件程式與最終 HEAD 相同，之後只改下拉清單，靜態畫面不受影響；下拉打開的圖拍自後續 build，見下）。

| 檔名 | 內容 |
|---|---|
| `main_／pr_ day_graphics`、`night_graphics` | 修改前／後，日夜、Graphics 開著 |
| `main_／pr_ day_params`、`night_params` | 修改前／後，日夜、Params 開著 |
| `pr_day_hover.png` | 滑鼠在 Renderer 欄位上（欄位 hover） |
| `pr4_day_popup.png`、`pr4_day_popup_hover.png` | 下拉打開、項目 hover（補拍中，見 PR 本文） |

## 驗收（實測值(headless)，除非標明單元測試）
| 項目 | 條件 | 結果 |
|---|---|---|
| X1 無預設色（Graphics 面板區） | `#286474`／`#219EBC`／`#143D52` 像素數 | main：12973／1642／0（日）、165／1642／0（夜）；PR：日夜皆 0／0／0 |
| X1 無預設色（Params 面板區） | 同上 | main：0／1028／105113；PR：日夜皆 0／0／0 |
| X1 欄位 | 底 `#2A2730`、外框 1dp | 兩個欄位底 `#2A2730`；框線像素對面板底：日 3.17／3.26、夜 3.49／3.38（≥3.0） |
| X2 文字對比 | ≥4.5 | 欄位字／箭頭 `#EEEEEE` 對 `#2A2730` 12.65；hover `#413D49` 9.12、下拉項 hover 字 5.00（單元測試 `x1_comboTextContrast`、`x3_popupTextContrast`） |
| X3 hover | 欄位 hover | `pr_day_hover.png` Renderer 欄位底 `#413D49`（Quality 欄位 rest `#2A2730`） |
| X3 捲軸 | bar `#78777C`、無 `#219EBC` | Params 面板右側 bar（x356,y520,8×131）為 `#78777C`；main 沒有這個色塊 |
| X3 下拉 | 底不透明、項目 hover `primary`／`primaryContainer` | 色值有單元測試；打開下拉的實測圖補拍中 |
| X4 Params 未填軌道對實際背景 | ≥3.0 | main 日夜皆 2.60（背景 `#143D52`）；PR 日：最小 3.19、中位 3.20；夜：最小 3.77、中位 3.78（背景為面板底，最大 4.06 是落在較暗 3D 地面上的滑桿）。Artist 在 #124 估日 3.20／夜 3.86，日一致，夜的中位 3.78 低 0.08 但遠超 3.0 |
