# #67 CJK 字型子集補「鍬」、Inspect 繁中「鍬形蟲」

分支 `feat/67-cjk-kuwagata`，程式 commit `8746f61`（基底 main `4ed9cb2`）。截圖都用 `8746f61` 建置。

## 圖

| 檔名 | 平台 | commit | 語言 | 操作 |
|---|---|---|---|---|
| `desktop_zh_inspect_beetle.png` | desktop（JVM 桌面版，`--backend=gl`，1600×900 視窗） | `8746f61` | 繁中 | `--seed=12345 --quality=medium --shot=specimen --specimen-critter=beetle`，Inspect 已選，點鍬形蟲身體（655, 480），卡片標題顯示「鍬形蟲」 |
| `desktop_ja_inspect_beetle.png` | desktop（同上） | `8746f61` | 日文 | 同上，卡片標題顯示「甲虫」 |
| `web_zh_inspect_beetle.png` | web（js 發行版，Chrome headless + SwiftShader，1600×900） | `8746f61` | 繁中 | `?backend=gl&seed=12345&quality=medium&shot=specimen&specimenCritter=beetle`，Inspect 已選，點 (655, 480)，卡片標題顯示「鍬形蟲」 |
| `web_ja_inspect_beetle.png` | web（同上） | `8746f61` | 日文 | 同上，卡片標題顯示「甲虫」 |
| `desktop_zh_card_crop4x.png` | desktop 繁中卡片局部 4× 放大 | `8746f61` | 繁中 | 由 `desktop_zh_inspect_beetle.png` 裁 (640, 395)–(830, 500) |
| `desktop_ja_card_crop4x.png` | desktop 日文卡片局部 4× 放大 | `8746f61` | 日文 | 由 `desktop_ja_inspect_beetle.png` 裁 (640, 395)–(830, 500) |
| `web_zh_card_crop4x.png` | web 繁中卡片局部 4× 放大 | `8746f61` | 繁中 | 由 `web_zh_inspect_beetle.png` 裁 (670, 405)–(850, 510) |
| `web_ja_card_crop4x.png` | web 日文卡片局部 4× 放大 | `8746f61` | 日文 | 由 `web_ja_inspect_beetle.png` 裁 (670, 405)–(850, 510) |

語言：desktop 以 `-Duser.home=<暫存目錄>` 指向只寫了 `language=ZH_TW` 或 `language=JA` 的 `.myants/antsim.ui.v1.txt`；web 以 init script 預寫 `localStorage antsim.ui.v1`。

## desktop 拍攝方式（Linux box）

kool 0.19.0 在 Linux 強制走 Wayland，box 原本沒有 Wayland compositor，所以另外裝了 `weston`，用 `weston --backend=rdp` 當 headless compositor，再以 `xfreerdp3` 把畫面顯示在自有的 `Xvfb :67` 上，用 `xdotool` 點擊、`ffmpeg -f x11grab` 擷取，最後裁出 1600×900 的視窗。

這個 headless 環境沒有送出鍵盤配置，GLFW 在 `glfwGetKeyName` 會因 xkb 狀態為空而當掉；拍攝時用 `LD_LIBRARY_PATH` 載入一個只在本機的 libxkbcommon 轉接庫，在狀態為空時回傳 0（只影響鍵盤按鍵名稱查詢，不影響畫面與滑鼠點選）。圖中下方的螢幕鍵盤和頂端的日期列是 weston 自己的介面，不是 myants 的畫面。

每次拍攝都在 `flock /tmp/myants-shoot.lock` 內以 setsid 執行；web 用 port 18916。

## 看到的結果

- 繁中：desktop 與 web 的卡片標題都是「鍬形蟲」，「鍬」筆畫完整，不是空白或方框。
- 日文：desktop 與 web 的卡片標題都是「甲虫」，沒有缺字。
