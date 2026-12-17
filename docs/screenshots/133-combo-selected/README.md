# #133 ComboBox 下拉清單標示目前選取項（左側色條）

規格：Artist https://github.com/neojou/myants/issues/133#issuecomment-7797187248 ；範圍：PM https://github.com/neojou/myants/issues/133#issuecomment-7797201120 （程式、截圖、CHANGELOG 一行、ART_DIRECTION §3 一行，不動 PLAN）。

## 改了什麼
- `MyantsComboBox.kt` 的 `comboPopup`：每個項目改成 `Box` 包住原本的 `Text`；hover 底色、hover 追蹤與點擊移到 `Box`。目前選取的項目（`combo.selectedIndex`）在 `Box` 內加一個 3×16dp 的 `Box`，靠左、垂直置中、左邊距 3dp，填 `primaryContainer`，圓角 1.5dp。色條畫在項目左內距（10dp）裡，文字位置不變。
- 新純函式 `comboItemVisual(selected, hovered)`：回傳底色、文字色、是否畫色條與色條顏色。選取項底色與文字同一般項；hover 不變；選取＋hover 保留色條。
- 色條不掛任何 pointer callback；kool 0.19 只在節點有 `onClick` 時才消費點擊，所以點在色條上仍由項目 `Box` 處理。
- 不新增 token，不寫死新的 `Color(...)`。

## 量法
同一個 build、Playwright + Chrome headless、1600×900、seed=12345、quality=medium、`cinematic=false`、假時鐘模擬 10 秒，`shot=day`／`shot=night`。
- 先點 Graphics（click 1255,172），再點 Quality 欄位（click 150,414）打開下拉；目前選取是 Medium。
- `*_popup_sel`：之後不再移動滑鼠（滑鼠停在欄位上，不在任何項目上）。
- `*_popup_sel_hover`：滑鼠移到 Medium（move 180,507）。
- `*_popup_other_hover`：滑鼠移到 High（move 180,537）。
- P10：`pr_day_click_bar` 打開下拉後點 Medium 的色條位置（click 29,507）；`pr_day_click_bar_low` 打開下拉後點 Low 的左側內距（click 29,477）。
- 每次只拍一張，port 18914，`setsid` + `flock /tmp/myants-shoot.lock`；每張都 >800KB（非空白）。

幾何（沿用 #132 實測）：下拉外框 x21–362、y429–586；項目底色左緣 x25；五項各高 30px，Medium y493–522。
重跑：在本目錄 `python3 measure133.py pr_day_popup_sel.png …`（只讀本目錄圖）。色塊以距目標色 ≤2／通道判定；色條＝項目左側 x25–34 內 `#EADDFF`（±2）像素的外框；文字色＝文字區 x35–120 內 `#EEEEEE` 或 `#EADDFF`（±2）核心像素的中位色；底色＝x250–350 的中位色；文字左緣＝x31–120 內第一個與底色差 >60 的欄。輸出在 `measure133.txt`。

| 檔名 | 內容 | 拍攝時的 commit |
|---|---|---|
| `pr_day_popup_sel.png` | 日間，下拉打開，滑鼠不在任何項目上 | `ae50faa` |
| `pr_day_popup_sel_hover.png` | 日間，滑鼠停在選取項 Medium 上 | `ae50faa` |
| `pr_day_popup_other_hover.png` | 日間，滑鼠停在非選取項 High 上 | `ae50faa` |
| `pr_night_popup_sel.png` | 夜間，同 sel | `ae50faa` |
| `pr_night_popup_sel_hover.png` | 夜間，同 sel_hover | `ae50faa` |
| `pr_night_popup_other_hover.png` | 夜間，同 other_hover | `ae50faa` |
| `main_day_popup.png` | main，日間，下拉打開（比對用） | main `2787c87` |
| `pr_day_click_bar.png` | 點 Medium 色條位置後：下拉關閉，Quality 仍為 Medium | `ae50faa` |
| `pr_day_click_bar_low.png` | 點 Low 左側內距後：下拉關閉，Quality 變 Low | `ae50faa` |

`ae50faa` 之後只有 docs、CHANGELOG、ART_DIRECTION commit，程式不變。

## 驗收（實測值(headless)，除非標明單元測試）
| 編號 | 條件 | 結果 | 判定 |
|---|---|---|---|
| P1 | 選取項左側 `#EADDFF` 色條，寬 3±1、高 16±1、左緣距項目左緣 3±1、上下空隙差 ≤2、對底 ≥3.0 | 日夜 `*_popup_sel`：色條 x28–30（寬 3）、y500–515（高 16），距項目左緣 3px，上空隙 7、下空隙 7，色條 `#EADDFF`，對底 `#1C1822` 13.54（`#EADDFF` 像素 44 個，少於 3×16＝48 是因為兩端 1.5px 圓角） | 過 |
| P2 | 其他四項左側內距無 `#EADDFF` | 六張圖中其他四項左側內距 `#EADDFF` 像素皆 0 | 過 |
| P3 | 選取項（非 hover）底 `#1C1822`、字 `#EEEEEE`，對比 ≥4.5 | 日夜：底 `#1C1822`、字 `#EEEEEE`，15.04 | 過 |
| P4 | 選取＋hover：底 `#6750A4`、字 `#EADDFF` ≥4.5，色條仍在且位置同 P1，色條對底 ≥3.0 | 日夜：Medium 底 `#6750A4`、字 `#EADDFF`，5.00；色條 x28–30、y500–515，對 `#6750A4` 5.00 | 過 |
| P5 | hover 非選取項：底 `#6750A4`、字 `#EADDFF`、左側無色條；選取項仍有色條、底 `#1C1822` | 日夜：High 底 `#6750A4`、字 `#EADDFF`，左側 `#EADDFF` 0；Medium 有色條、底 `#1C1822` | 過 |
| P6 | 文字左緣同 #132（x35–36，±1）；下拉外框不變（x21–362、y429–586） | 六張 PR 圖與 main 五項文字左緣皆 x36；外框皆 x21–362、y429–586（342×158） | 過 |
| P7 | 去飽和後選取項左側仍有亮條（對底 ≥3.0），其他項沒有 | 以線性光亮度轉灰階後，色條對底 13.54（非 hover）、5.00（選取＋hover）；其他項左側無亮條 | 過 |
| P8 | 夜間色值與日間相同 | 三種狀態日夜下拉內部（外框內縮 1px）逐像素差 0；色條、底色、文字色數值日夜相同。外框線上的小差異只在圓角外框與日夜背景的混色 | 過 |
| P9 | 下拉區無 `#286474`／`#219EBC`／`#143D52`；下拉以外與 main 同 seed 比對不變（3D 地面除外） | 六張下拉區三色皆 0。`main_day_popup` 對 `pr_day_popup_sel`：下拉外框內只有色條 48 像素不同，其餘 0。下拉以外，半透明面板與 3D 場景的差異呈散布狀，屬拍攝間動畫差異；面板文字、控制項位置目視相同 | 過 |
| P10 | 點選取項色條位置仍能選到該項並關閉下拉 | `pr_day_click_bar`：點 (29,507) 後下拉關閉、Quality 仍 Medium。`pr_day_click_bar_low`：點 (29,477) 後下拉關閉、Quality 變 Low。單元測試 `barDoesNotHandleClicksAndItemClickSelects` 鎖住色條無 click／pointer callback、項目點擊會選取並關閉 | 過 |

桌面版日夜實機畫面仍由 Neo 截圖做最終視覺驗收。
