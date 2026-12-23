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
