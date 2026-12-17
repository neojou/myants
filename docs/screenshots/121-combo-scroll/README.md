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


| 檔名 | 內容 | 拍攝時的 commit |
|---|---|---|
| `main_day_graphics.png`／`main_night_graphics.png` | 修改前，日夜、Graphics 開著 | main `9c32288` |
| `main_day_params.png`／`main_night_params.png` | 修改前，日夜、Params 開著 | main `9c32288` |
| `pr_day_graphics.png`／`pr_night_graphics.png` | 修改後，日夜、Graphics 開著 | `1dc5e00` |
| `pr_day_params.png`／`pr_night_params.png` | 修改後，日夜、Params 開著 | `1dc5e00` |
| `pr_day_hover.png` | 滑鼠在 Renderer 欄位上（欄位 hover） | `1dc5e00` |
| `pr4_day_popup.png` | 點開 Quality 下拉（最終 HEAD） | `9daf28d` |
| `pr4_day_popup_hover.png` | 下拉打開，滑鼠在 Medium 項上（最終 HEAD） | `9daf28d` |
| `pr4_day_analysis.png`／`pr4_night_analysis.png` | Analysis 面板打開，日夜（最終 HEAD） | `9daf28d` |
| `main_style_day_popup_kool_default.png` | 下拉打開，kool 預設外觀（下拉底 `#143D52`；選取項比對用） | 舊 build `1dc5e00`（當時下拉仍是 kool 預設清單） |

SHA 說明：`pr_*.png` 拍自 `1dc5e00`；`1dc5e00` 之後到 `9daf28d`／HEAD 的程式差異只有 `MyantsComboBox.kt` 新增自訂下拉清單（`comboPopup`），欄位、ScrollArea、捲軸程式不變，所以靜態圖的量測對最終 HEAD 有效（Artist 也用 compare 確認）。下拉打開與 Analysis 的圖拍自最終程式 `9daf28d`（之後只有 docs commit）。main 基準是 `9c32288`。

## 驗收（實測值(headless)，除非標明單元測試）
| 項目 | 條件 | 結果 |
|---|---|---|
| X1 無預設色（Graphics 面板區） | `#286474`／`#219EBC`／`#143D52` 像素數 | main：12973／1642／0（日）、165／1642／0（夜）；PR：日夜皆 0／0／0 |
| X1 無預設色（Params 面板區） | 同上 | main：0／1028／105113；PR：日夜皆 0／0／0 |
| X1 欄位 | 底 `#2A2730`、外框 1dp | 兩個欄位底 `#2A2730`；框線像素對面板底：日 3.17／3.26、夜 3.49／3.38（≥3.0） |
| X2 文字對比 | ≥4.5 | 欄位字／箭頭 `#EEEEEE` 對 `#2A2730` 12.65；hover `#413D49` 9.12、下拉項 hover 字 5.00（單元測試 `x1_comboTextContrast`、`x3_popupTextContrast`） |
| X3 欄位 hover | 底 `#413D49` | `pr_day_hover.png` Renderer 欄位底 `#413D49`（Quality 欄位 rest `#2A2730`） |
| X3 捲軸 | bar `#78777C`、無 `#219EBC` | Params 面板右側 bar（x356,y520,8×131）為 `#78777C`；main 沒有這個色塊 |
| X3 下拉打開 | 底不透明 `#1C1822`、框 `#706E74`、蓋在面板上（寬度 §6 沒有規定） | `pr4_day_popup.png`：下拉區（x18–361、y430–585）底 `#1C1822`（51733 像素），面板內容（Renderer 欄位、Pheromone trails 等）被蓋住；框 `#706E74` 對下拉底 3.47；**下拉比欄位窄 2px**：含各自 1px 外框，下拉 x21–362 ＝ 342px，Quality 欄位 x20–363 ＝ 344px，左右各內縮 1px（不含框時下拉 x22–361 ＝ 340px、欄位 x21–362 ＝ 342px）。原因：欄位外框畫在包住 ComboBox 的外層 `Box`，自訂下拉的寬度取自內層 ComboBox 的寬度（比外層窄 2dp）。兩個寬度都含外框，所以 2px 是欄位外框造成的，不是量法不同。#115 §6 沒有規定寬度，視覺上幾乎看不出。量法與重跑：`python3 width121.py`。五個項目底皆 `#1C1822`，目前選取的 Medium 沒有特別標示 |
| X3 下拉項 hover | 底 `#6750A4`、字 `#EADDFF` | `pr4_day_popup_hover.png`：Medium 項底 `#6750A4`（9647 像素）；字中位 `#EADDFF`，對底 5.00 |
| X1 Analysis 面板 | 無預設色 | `pr4_day_analysis.png`／`pr4_night_analysis.png`：面板區 `#286474`／`#219EBC`／`#143D52` 皆 0。內容不到一頁，沒有捲軸；ScrollArea 底與 Params 共用 `MyantsScrollArea` |
| X4 Params 未填軌道對實際背景 | ≥3.0 | main 日夜皆 2.60（背景 `#143D52`）；PR 日：最小 3.19、中位 3.20；夜：最小 3.77、中位 3.78（背景為面板底，最大 4.06 是落在較暗 3D 地面上的滑桿）。Artist 在 #124 估日 3.20／夜 3.86，日一致，夜的中位 3.78 低 0.08 但遠超 3.0 |

## 選取項標示（PM 要求比對 main）
`main_style_day_popup_kool_default.png`（kool 預設下拉）：五個項目的底色都是 `#143D52`，目前選取的 Medium 沒有任何標示。PR 的 `pr4_day_popup.png` 同樣沒有標示選取項，所以沒有退步。
