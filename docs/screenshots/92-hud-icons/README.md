# #92 HUD SVG 圖示偶發退回文字

分支 `feat/92-hud-icon-load`，基底 main `54744cd`。紅燈測試 `7e8e6db`，修正 `ecafcd0`。

## 根因

不是載入失敗，而是 **HUD 在圖示非同步載入完成前就畫出來**。

- 修正前 `AntSimUi.addAntSimUi` 呼叫 `HudIcons.loadAll(coroutineScope)`，它對 `HudIcon.allAssetPaths()` 的 20 個 SVG 各開一個 `scope.launch` 就返回。UI 場景隨即建立，`IconButton` 只要 `HudIcons.texture(path) == null` 就畫文字 fallback。所以在圖示還沒載完的那段時間，按鈕顯示文字；圖示載完後 `loadedCount` 改變，下一次重組換成圖示。
- 載入本身沒有失敗：所有重現畫面的 console／MyLog 都沒有 WARN「Icon … missing」，kool 的 DEBUG 記錄 20 個 `icons/*.svg` 都 `Loaded`，web 的 HTTP 全部 200。
- web 上圖示載入比 desktop 慢很多：kool 0.19.0 `AssetLoader` 只有 `NUM_LOAD_WORKERS = 8` 個 worker，模型 glb、字型與 20 個 SVG 共用同一個佇列；SVG 在 js 端要經 `<img>` onload 與 `createImageBitmap`。實測（headless Chrome + SwiftShader）20 個 SVG 在頁面開啟後約 7–8 秒才全部 `Loaded`，desktop 則在第 2 個 frame（約 1.3–1.5 秒）全部載完。
- 因此 web 在啟動初期截圖就會看到文字。QE 的 `p89_def_r1` 只有 Aa、E、Rain 是文字，它們是 `HudIcon` enum 最後三個可見圖示（載入順序最後），代表截圖落在「前面的已載完、最後幾個還沒載完」的中間狀態；該張左上 HUD 顯示 `FPS: 1`、`Queen Age 0m 0s`，也表示畫面還在啟動初期。

## 重現步驟（main `54744cd`，web）

1. `./gradlew :koolApp:jsBrowserDistribution`，以 `python3 -m http.server <port>` 伺服 `koolApp/build/dist/js/productionExecutable`。
2. headless Chrome（SwiftShader）開 `index.html?backend=gl&seed=12345&quality=medium`，在 goto 後 0.5 秒截圖。
3. 右側工具列所有按鈕都是文字（`- + || >| + - o PNG ? S P E Rain Aa`），console 沒有 HudIcons WARN。等到約 10 秒後再截，全部是圖示。

3 次重載都在 0.5 秒時全部是文字。

## 圖

| 檔名 | 說明 |
|---|---|
| `web_main_early_0.5s.png` | main `54744cd` web，goto 後 0.5 秒：HUD 全部按鈕是文字 fallback |
| `web_fix_early_0.5s.png` | 修正 `ecafcd0` web，goto 後 0.5 秒：HUD 尚未出現（等圖示載完才建立 UI） |
| `web_main_20s.png` / `web_fix_20s.png` | 同一輪序列拍攝的最後一張（原定 goto 後 20 秒，因同一輪前面的截圖很慢，實際開始於 main 約 28.2 秒、fix 約 25.2 秒）：兩者都全是圖示 |
| `qe_p89_def_r1.png` | QE 原始發現（#89 程式碼）：只有 Aa、E、Rain 是文字 |
| `hud_crop2x_early_main_fix_qe.png` | 上、中、下依序為 main 0.5 秒、fix 0.5 秒（無 HUD）、QE p89_def_r1 的右側 HUD 2× 放大 |
| `desktop_main_day_run01.png` / `desktop_fix_day_run01.png` | desktop `--shot=day`，app 在第 90 frame 存的截圖，全是圖示 |
| `web_main_specimen_r1.png` / `web_fix_specimen_r1.png` | 正午 specimen，兩者逐像素相同 |

## 修正

`HudIcons.loadAll` 改成 suspend，用 `coroutineScope` 同時載入全部圖示並等每一個成功或失敗後才返回；`myantsApp` 改成 suspend，先 `HudIcons.loadAll()` 再 `addAntSimUi`。HUD 第一次被組合時，每個圖示不是已載入、就是已確定失敗（失敗仍畫文字並寫一行 WARN，與原本相同）。沒有改截圖時機（`shotFrame` 仍在第 90 frame），也沒有隱藏文字。

一般使用者的影響：修正前 HUD 較早出現，但初期按鈕是文字，之後換成圖示；修正後 HUD 晚到圖示載完才出現，一出現就是圖示，不會再看到文字閃一下。world 場景在等待期間照常繪製。headless web 上圖示約在 7–8 秒載完，desktop 約 1.3–1.5 秒。

## 連續重載結果

判定：`all-icons` 表示語言鈕、敵人、下雨三格與參考圖示相同；`WARN` 是 `HudIcons` 的警告行數；`Loaded` 是 kool DEBUG 記錄已載入的 `icons/*.svg` 數。

### web main `54744cd`（真實時間，goto 後 20 秒截圖，每次重新開頁）
| 次 | 結果 | WARN | Loaded | 大小 (B) |
|---|---|---|---|---|
| r01_t20000.png | all-icons | 0 | 20 | 1312668 |
| r02_t20000.png | all-icons | 0 | 20 | 862936 |
| r03_t20000.png | all-icons | 0 | 20 | 773448 |
| r04_t20000.png | all-icons | 0 | 20 | 1238653 |
| r05_t20000.png | all-icons | 0 | 20 | 848549 |
| r06_t20000.png | all-icons | 0 | 20 | 863906 |
| r07_t20000.png | all-icons | 0 | 20 | 819307 |
| r08_t20000.png | all-icons | 0 | 20 | 806904 |
| r09_t20000.png | all-icons | 0 | 20 | 811101 |
| r10_t20000.png | all-icons | 0 | 20 | 873824 |
| r11_t20000.png | all-icons | 0 | 20 | 863937 |
| r12_t20000.png | all-icons | 0 | 20 | 844944 |
| r13_t20000.png | all-icons | 0 | 20 | 1250191 |
| r14_t20000.png | all-icons | 0 | 20 | 809579 |
| r15_t20000.png | all-icons | 0 | 20 | 835735 |
| r16_t20000.png | all-icons | 0 | 20 | 840143 |
| r17_t20000.png | all-icons | 0 | 20 | 863649 |
| r18_t20000.png | all-icons | 0 | 20 | 823967 |
| r19_t20000.png | all-icons | 0 | 20 | 806093 |
| r20_t20000.png | all-icons | 0 | 20 | 1264504 |

### web 修正 `ecafcd0`（同上）
| 次 | 結果 | WARN | Loaded | 大小 (B) |
|---|---|---|---|---|
| r01_t20000.png | all-icons | 0 | 20 | 1202771 |
| r02_t20000.png | all-icons | 0 | 20 | 811295 |
| r03_t20000.png | all-icons | 0 | 20 | 848022 |
| r04_t20000.png | all-icons | 0 | 20 | 875760 |
| r05_t20000.png | all-icons | 0 | 20 | 837344 |
| r06_t20000.png | all-icons | 0 | 20 | 818959 |
| r07_t20000.png | all-icons | 0 | 20 | 798307 |
| r08_t20000.png | all-icons | 0 | 20 | 818990 |
| r09_t20000.png | all-icons | 0 | 20 | 1253542 |
| r10_t20000.png | all-icons | 0 | 20 | 861274 |
| r11_t20000.png | all-icons | 0 | 20 | 845722 |
| r12_t20000.png | all-icons | 0 | 20 | 762441 |
| r13_t20000.png | all-icons | 0 | 20 | 823855 |
| r14_t20000.png | all-icons | 0 | 20 | 824738 |
| r15_t20000.png | all-icons | 0 | 20 | 818375 |
| r16_t20000.png | all-icons | 0 | 20 | 819210 |
| r17_t20000.png | all-icons | 0 | 20 | 836572 |
| r18_t20000.png | all-icons | 0 | 20 | 808284 |
| r19_t20000.png | all-icons | 0 | 20 | 872011 |
| r20_t20000.png | all-icons | 0 | 20 | 1196178 |

### desktop main `54744cd`（`--backend=gl --seed=12345 --quality=medium --shot=day`，app 第 90 frame 截圖，每次重新啟動）
| 次 | 結果 | WARN | Loaded | 大小 (B) |
|---|---|---|---|---|
| run_01 | all-icons | 0 | 20 | 1005162 |
| run_02 | all-icons | 0 | 20 | 1004568 |
| run_03 | all-icons | 0 | 20 | 969871 |
| run_04 | all-icons | 0 | 20 | 962293 |
| run_05 | all-icons | 0 | 20 | 964689 |
| run_06 | all-icons | 0 | 20 | 965723 |
| run_07 | all-icons | 0 | 20 | 972503 |
| run_08 | all-icons | 0 | 20 | 1152569 |
| run_09 | all-icons | 0 | 20 | 964053 |
| run_10 | all-icons | 0 | 20 | 1007542 |
| run_11 | all-icons | 0 | 20 | 958805 |
| run_12 | all-icons | 0 | 20 | 973824 |
| run_13 | all-icons | 0 | 20 | 1151289 |
| run_14 | all-icons | 0 | 20 | 961634 |
| run_15 | all-icons | 0 | 20 | 959153 |
| run_16 | all-icons | 0 | 20 | 965564 |
| run_17 | all-icons | 0 | 20 | 664458 |
| run_18 | all-icons | 0 | 20 | 990708 |
| run_19 | all-icons | 0 | 20 | 959730 |
| run_20 | all-icons | 0 | 20 | 966578 |

### desktop 修正 `ecafcd0`（同上）
| 次 | 結果 | WARN | Loaded | 大小 (B) |
|---|---|---|---|---|
| run_01 | all-icons | 0 | 20 | 945784 |
| run_02 | all-icons | 0 | 20 | 929605 |
| run_03 | all-icons | 0 | 20 | 1002844 |
| run_04 | all-icons | 0 | 20 | 874050 |
| run_05 | all-icons | 0 | 20 | 945719 |
| run_06 | all-icons | 0 | 20 | 1006640 |
| run_07 | all-icons | 0 | 20 | 960900 |
| run_08 | all-icons | 0 | 20 | 988046 |
| run_09 | all-icons | 0 | 20 | 960320 |
| run_10 | all-icons | 0 | 20 | 1006184 |
| run_11 | all-icons | 0 | 20 | 967049 |
| run_12 | all-icons | 0 | 20 | 861598 |
| run_13 | all-icons | 0 | 20 | 667059 |
| run_14 | all-icons | 0 | 20 | 915538 |
| run_15 | all-icons | 0 | 20 | 1157364 |
| run_16 | all-icons | 0 | 20 | 1009183 |
| run_17 | all-icons | 0 | 20 | 936187 |
| run_18 | all-icons | 0 | 20 | 900465 |
| run_19 | all-icons | 0 | 20 | 976921 |
| run_20 | all-icons | 0 | 20 | 989806 |

另：web main 假時鐘模式（同 `docs/screenshots/83-specimen-night/shot_lock.py` 的 clock，noon）3 次，3/3 all-icons、WARN 0；該模式每次約 13 分鐘，被腳本自身的 timeout 結束，所以 20 次驗收改用上面的真實時間模式。

## specimen 與 D1／D2

web，`shot_lock.py`，`shot=specimen`，正午，1600×900，seed 12345，quality medium。

| 比較 | 排除 FPS 區（x0–199、y0–59）不同像素 | 最大差 | 含 FPS 全圖不同像素 |
|---|---|---|---|
| main r1 vs fix r1 | 0 | 0 | 0 |
| main r2 vs fix r2 | 0 | 0 | 0 |
| main r1 vs main r2 | 0 | 0 | 0 |
| fix r1 vs fix r2 | 0 | 0 | 0 |

`docs/screenshots/79-chitin/measure.py`：四張都是 D1=3.84、D2=3.31（門檻 D1 ≥3.0、D2 ≥3.3），沒有退步。

---

# 補修正（PM 留言 8002905587，`907ddf3`）

紅燈 `f156a2c`，綠燈 `907ddf3`。

## 變更

- 啟動順序抽成 `startHudAndInput`（`HudStartup.kt`），`myantsApp` 實際呼叫它：`addAntSimInput` → `HudIcons.loadAll()` → `addAntSimUi` → 把輸入場景移回 UI 場景之後。
- 為什麼要移回：kool 0.19.0 的場景依加入順序更新，`AntSimScene.kt` 註明輸入場景要在 UI 場景之後更新，HUD 按鈕用掉的指標事件才不會又被當成世界點擊。輸入場景提早加入後排在 UI 場景之前，所以 UI 建立後把它移到最後，恢復和 main 相同的順序。
- `loadAll` 最多等 20 秒。載入在不是呼叫端子項的 scope（`coroutineContext.minusKey(Job) + SupervisorJob()`，保留呼叫端的 dispatcher）中執行，逾時只停止等待，不取消載入；逾時後完成的載入仍寫入 `textures` 並更新 `loadedCount`，失敗仍寫一行 WARN。
- 20 秒的理由：正常載入 headless web 約在 goto 後 7–8 秒完成，desktop 約 1.3–1.5 秒。20 秒約為 web 正常時間的 2.5 倍，正常啟動不會碰到逾時；某個 SVG 卡住時 HUD 最多等 20 秒就出現。

## 啟動初期取樣

web，真實時間，每次重新開頁；goto 後 0.5 秒截第一張，之後連續截圖，HUD 出現後再截數張。截圖本身要數秒，所以第二張約在 8–10 秒開始。

### web 啟動初期取樣：main `54744cd`

| 次 | 各張結果（依序） | 各張開始時間 | 第一次出現的 HUD | WARN | Loaded |
|---|---|---|---|---|---|
| r01 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 8.95s, 11.58s | FALLBACK:language,enemy,rain | 0 | 20 |
| r02 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 8.73s, 11.77s | FALLBACK:language,enemy,rain | 0 | 20 |
| r03 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 10.40s, 13.13s | FALLBACK:language,enemy,rain | 0 | 20 |
| r04 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 8.75s, 11.49s | FALLBACK:language,enemy,rain | 0 | 20 |
| r05 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 8.80s, 11.59s | FALLBACK:language,enemy,rain | 0 | 20 |
| r06 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 8.80s, 11.60s | FALLBACK:language,enemy,rain | 0 | 20 |
| r07 | HUD-not-yet → FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 1.38s, 8.43s, 11.16s | FALLBACK:language,enemy,rain | 0 | 20 |
| r08 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 9.42s, 12.29s | FALLBACK:language,enemy,rain | 0 | 20 |
| r09 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 8.94s, 11.72s | FALLBACK:language,enemy,rain | 0 | 20 |
| r10 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.51s, 8.72s, 11.50s | FALLBACK:language,enemy,rain | 0 | 20 |
| r11 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 8.89s, 11.79s | FALLBACK:language,enemy,rain | 0 | 20 |
| r12 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 8.74s, 11.61s | FALLBACK:language,enemy,rain | 0 | 20 |
| r13 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 8.90s, 11.64s | FALLBACK:language,enemy,rain | 0 | 20 |
| r14 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 8.83s, 11.66s | FALLBACK:language,enemy,rain | 0 | 20 |
| r15 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 8.73s, 11.56s | FALLBACK:language,enemy,rain | 0 | 20 |
| r16 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 9.40s, 12.17s | FALLBACK:language,enemy,rain | 0 | 20 |
| r17 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 8.80s, 11.65s | FALLBACK:language,enemy,rain | 0 | 20 |
| r18 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 8.82s, 11.46s | FALLBACK:language,enemy,rain | 0 | 20 |
| r19 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 8.75s, 11.56s | FALLBACK:language,enemy,rain | 0 | 20 |
| r20 | FALLBACK:language,enemy,rain → all-icons → all-icons | 0.50s, 8.88s, 11.61s | FALLBACK:language,enemy,rain | 0 | 20 |

共 20 次：第一次出現的 HUD 為全圖示 0 次，為文字 20 次。

### web 啟動初期取樣：補修正 `907ddf3`

| 次 | 各張結果（依序） | 各張開始時間 | 第一次出現的 HUD | WARN | Loaded |
|---|---|---|---|---|---|
| r01 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 9.96s, 13.13s, 16.35s | all-icons | 0 | 20 |
| r02 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 8.34s, 10.89s, 13.69s | all-icons | 0 | 20 |
| r03 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 9.31s, 12.22s, 15.75s | all-icons | 0 | 20 |
| r04 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 8.91s, 11.74s, 14.98s | all-icons | 0 | 20 |
| r05 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 8.68s, 12.10s, 16.55s | all-icons | 0 | 20 |
| r06 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 9.10s, 11.94s, 15.22s | all-icons | 0 | 20 |
| r07 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 8.69s, 11.41s, 14.30s | all-icons | 0 | 20 |
| r08 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 8.45s, 11.21s, 13.86s | all-icons | 0 | 20 |
| r09 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 8.58s, 11.26s, 13.99s | all-icons | 0 | 20 |
| r10 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 8.21s, 10.69s, 13.09s | all-icons | 0 | 20 |
| r11 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 8.52s, 11.34s, 14.19s | all-icons | 0 | 20 |
| r12 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 8.51s, 11.36s, 14.28s | all-icons | 0 | 20 |
| r13 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 8.66s, 11.47s, 14.73s | all-icons | 0 | 20 |
| r14 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 8.62s, 11.50s, 14.29s | all-icons | 0 | 20 |
| r15 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 8.58s, 11.47s, 14.30s | all-icons | 0 | 20 |
| r16 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 8.69s, 11.44s, 14.33s | all-icons | 0 | 20 |
| r17 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 8.70s, 11.59s, 15.13s | all-icons | 0 | 20 |
| r18 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 8.69s, 11.59s, 14.60s | all-icons | 0 | 20 |
| r19 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 9.43s, 12.46s, 15.55s | all-icons | 0 | 20 |
| r20 | HUD-not-yet → all-icons → all-icons → all-icons | 0.50s, 8.97s, 12.44s, 16.04s | all-icons | 0 | 20 |

共 20 次：第一次出現的 HUD 為全圖示 20 次，為文字 0 次。

## 等待期間的滑鼠輸入

web，用 route 把所有 `icons/*.svg` 延遲 16 秒回應，拉長 HUD 出現前的空窗（圖示約在 22–24 秒才 `Loaded`）。每個動作各用一次新載入，在 goto 後 4 秒送出，約 6 秒開始截圖。比較 main `54744cd`、`a0ef2ce`（補修正前）與 `907ddf3`。

| 動作（goto 後 4 秒） | main | a0ef2ce | 907ddf3 |
|---|---|---|---|
| 不動作 | HUD 已出現（文字） | 無 HUD | 無 HUD |
| 世界滾輪放大 | 畫面放大 | 沒有放大 | 畫面放大，和 main 相同 |
| 世界拖曳平移 | 鏡頭平移 | 沒有平移（畫面變亮是時間經過） | 鏡頭平移，和 main 相同 |
| 世界點擊 | 出現 Inspect 標記 | 沒有標記 | 出現 Inspect 標記，和 main 相同 |
| 點在之後會被暫停鈕蓋住的位置 (1362,36) | HUD 已在，暫停並顯示 Pause/Resume tooltip | 無 HUD；巢穴畫面沒有可見變化 | 無 HUD；巢穴畫面沒有可見變化，之後 HUD 出現時仍是暫停前的狀態 |

右側 HUD 位於 x≥1184，屬於巢穴區而不是世界（世界是左側 74%）。在 3D 模式下點巢穴區會做巢穴檢視；這次點的位置沒有看到可見變化，三個版本都沒有因此暫停以外的差異：main 因為 HUD 已出現而暫停，`a0ef2ce` 與 `907ddf3` 都沒有反應。

## 扣住一個 SVG

用 route 扣住 `icons/language.svg` 不回應，約 51.4 秒後放行。

| 版本 | HUD 出現 | 語言鈕 | 放行後 |
|---|---|---|---|
| `907ddf3` | 約 21 秒開始的那張首次看到 HUD（逾時 20 秒） | 文字「Aa」，其他按鈕都是圖示 | 語言鈕換成圖示（`language.svg` 在 51.68 秒 Loaded） |
| `a0ef2ce` | 放行前一直沒有 HUD | — | 放行後 HUD 出現，全圖示 |

## desktop 與 specimen

- desktop `--shot=day`，`907ddf3`，3 次：3/3 all-icons。圖示在 1.6 秒（第 2 frame）載完，截圖在 28.5 秒，仍在圖示就緒之後。
- web specimen 正午，main 與 `907ddf3` 各 2 次：main r1 vs fix2 r1、main r2 vs fix2 r2 排除 FPS 區皆 0 px。四張 D1=3.84、D2=3.31，皆 all-icons。

## 補修正新增的圖

| 檔名 | 說明 |
|---|---|
| `early_main_r01_0.5s.png` | main，goto 後 0.5 秒：文字 HUD |
| `early_fix2_r01_0.5s.png` | `907ddf3`，goto 後 0.5 秒：HUD 尚未出現 |
| `early_fix2_r01_first_hud.png` | `907ddf3`，第一次看到 HUD：全圖示 |
| `held_fix2_timeout_hud_text.png` | 扣住 language.svg，逾時後 HUD 出現，語言鈕是「Aa」 |
| `held_fix2_after_release_icon.png` | 放行後語言鈕換成圖示 |
| `held_a0ef2ce_no_hud.png` | `a0ef2ce` 扣住 language.svg，約 42 秒仍無 HUD |
| `input_*_wheel.png`、`input_*_drag.png`、`input_*_click.png`、`input_*_hudpos.png` | 等待期間輸入實測 |
| `desktop_fix2_day_run1.png` | desktop `--shot=day` |
| `web_main_specimen2_r1.png`、`web_fix2_specimen_r1.png` | 重拍的 specimen |
