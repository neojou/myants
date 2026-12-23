# #122 全域 UI 文字改 onSurface

範圍與驗收：PM https://github.com/neojou/myants/issues/122#issuecomment-7797103671 ；依據 Artist #115 §3 標籤字 https://github.com/neojou/myants/issues/115#issuecomment-7341426391 。ART_DIRECTION 不動。

## 改了什麼
- `Theme.kt`：`UiSurface.applyControlRadius()` 多一行 `colors = myantsSurfaceColors(colors)`；新純函式 `myantsSurfaceColors(base)` 只把 `onBackground` 換成 `MyantsTheme.colors.onSurface`（`#EEEEEE`），其他 kool 色不動。
- 所有 `UiSurface`（HUD、工具列、Graphics／Params／Stats／Analysis 面板、About、Restart、語言選單、Inspect 卡片）原本就在結尾呼叫 `applyControlRadius()`；語言選單的透明遮罩原本沒呼叫，這次補上（遮罩沒有文字，畫面不變）。Tooltip 與 ComboBox 下拉是同一個 surface 的 popup，沿用 surface 的 colors。
- 沒有元件寫死 `#DCF7FF`，也沒有程式直接讀 kool 的 `onBackground`（測試鎖住）。已明確設 `textColor` 的文字（Inspect 卡片、TextButton、IconButton、蟻色名稱、ComboBox 等）本來就是 token，不變。
- 不動 #121 的 ComboBox／Slider／ScrollArea token、sim、`HeadlessInvariantsTest`、版本、ART_DIRECTION。

## 量法
同一個 build、Playwright + Chrome headless、1600×900、seed=12345、quality=medium、`cinematic=false`、假時鐘模擬 10 秒，`shot=day`／`shot=night`。
- Analysis：點 Analysis（click 1478,172）。
- ComboBox 展開：點 Graphics（click 1255,172），再點 Quality 欄位（click 150,414）。
- 每次只拍一張，port 18913，`flock /tmp/myants-shoot.lock`；每張都 >1MB（非空白）。
- 重跑：在本目錄 `python3 measure122.py pr_day_analysis.png main_day_analysis.png`。量法寫在腳本開頭：全畫面數 `#DCF7FF` 像素（±2／±3／±6 每通道）；文字區塊以 `#EEEEEE` 或 `#DCF7FF`（±2）核心像素連通分組，文字色取核心像素中位色，底色取區塊外擴 4px 框內亮度最低 40% 像素的中位色，算 WCAG 對比。輸出在 `measure122.txt`。

| 檔名 | 內容 | 拍攝時的 commit |
|---|---|---|
| `main_day_analysis.png`／`main_night_analysis.png` | 修改前，Analysis 開著，日夜 | main `2787c87` |
| `main_day_popup.png`／`main_night_popup.png` | 修改前，Graphics 開著、Quality 下拉展開，日夜 | main `2787c87` |
| `pr_day_analysis.png`／`pr_night_analysis.png` | 修改後，Analysis 開著，日夜 | `3f172b1` |
| `pr_day_popup.png`／`pr_night_popup.png` | 修改後，Graphics 開著、Quality 下拉展開，日夜 | `3f172b1` |

每張都含工具列與左上 HUD。`3f172b1` 之後只有 docs、CHANGELOG、PLAN commit，程式不變。

## 結果（實測值(headless)）

| 圖 | 全畫面 `#DCF7FF` ±3 | HUD 文字 | 工具列文字 | 側面板文字 |
|---|---|---|---|---|
| main 日 Analysis | 817 | `#DCF7FF`，17.51 | `#DCF7FF`（Speed／Zoom／Rival colony） | `#DCF7FF` |
| PR 日 Analysis | **0** | `#EEEEEE`，16.87 | `#EEEEEE`，對工具列底 `#31292B` **12.21** | `#EEEEEE`，最小 **12.26** |
| main 夜 Analysis | 840 | `#DCF7FF` | `#DCF7FF` | `#DCF7FF` |
| PR 夜 Analysis | **0** | `#EEEEEE`，16.87 | `#EEEEEE`，12.21 | `#EEEEEE`，**14.46** |
| main 日 popup | 508 | `#DCF7FF` | `#DCF7FF` | 標題等 `#DCF7FF` |
| PR 日 popup | **0** | `#EEEEEE` | `#EEEEEE`，12.21 | `#EEEEEE`；下拉項 `#EEEEEE` 對下拉底 `#1C1822` 15.04；最小 9.10（Quality 欄位 hover 底 `#413D49`） |
| main 夜 popup | 505 | `#DCF7FF` | `#DCF7FF` | 標題等 `#DCF7FF` |
| PR 夜 popup | **0** | `#EEEEEE` | `#EEEEEE`，12.21 | `#EEEEEE`；最小 9.10（同上） |

- PR 四張的 `#DCF7FF` 在 ±2、±3、±6 每通道都是 0。
- 工具列按鈕字（Graphics、Params 等）與 ComboBox 欄位／下拉項在 main 就已經是 `#EEEEEE`（#87、#121），本張不變。
- 對比全部 ≥4.5。token 計算值：`onSurface` 對 Artist #115 §2 底色，工具列 12.21、面板日 12.26、夜 14.41，與實測一致。HUD 底較暗（`#0D0B11`），16.87。
- 其餘視圖：3D 場景在不同次拍攝之間本來就會有動畫差異；面板是半透明，底下場景的差異會透出來，所以沒有做逐像素比對。目視比對 main 與 PR 同構圖，版面、按鈕、ComboBox、下拉、滑桿、Checkbox 顏色與位置相同，只有預設文字由帶青變中性灰。
