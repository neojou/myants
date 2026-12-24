# #143 PR 1 目錄重組：搬移前後畫面

分支 `chore/143-reorg`，基底 main `a22fcbf`。

| 檔名 | 說明 |
|---|---|
| `js-before-main-a22fcbf.png` | 搬移前 main `a22fcbf`，在另一個 worktree 建置 `koolApp/build/dist/js/productionExecutable`，HTTP 伺服（port 18921），headless Chrome + SwiftShader，`index.html?backend=gl&seed=12345&quality=medium`，載入後 20 秒截圖 |
| `js-after-kotlin.png` | 搬移後 `kotlin/koolApp/build/dist/js/productionExecutable`，同樣條件（port 18922）。場景、右側工具列、左上 HUD、小地圖都正常，HUD 圖示都是 SVG |
| `desktop-after-weston-x11.png` | 搬移後 desktop：weston（rdp backend）+ xfreerdp 顯示在 Xvfb `:143`，執行 `kotlin/koolApp/build/install/koolApp-desktop/bin/koolApp --backend=gl --seed=12345 --quality=medium --shot=day`，啟動約 40 秒後抓整個 X 畫面，視窗正常顯示 |
| `desktop-after-shot-day.png` | 同一次 desktop 執行，app 在第 90 frame 以 `--shot=day` 寫出的截圖 |

JS 兩張的 HTTP 紀錄：各 40 個回應全部 200（`index.html`、`koolApp.js`、模型 glb、20 個 `icons/*.svg`、字型），唯一 404 是瀏覽器自動要的 `/favicon.ico`，搬移前後相同。兩張的場景內容不同，是因為用真實時間等待，模擬進度與鏡頭位置不同；工具列區域逐像素相同。
