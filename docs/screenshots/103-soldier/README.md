# #103 兵蟻 specimen 構圖（第一步）

量法與構圖說明：[`../MEASURE.md`](../MEASURE.md) §11。重跑：`bash verify.sh`（不需要重拍）。

- 開法：`?shot=specimen&specimenCaste=soldier`（`specimen-night` 同）；桌面 `--specimen-caste=soldier`。
- 拍攝：逐步指令（建置、serve port、`shot_lock.py` 怎麼傳 `specimenCaste`、每次只拍一張、空白檢查、`cmpfps.py` 呼叫與預期輸出）見 [`../MEASURE.md`](../MEASURE.md) §11。每張單獨一次載入。兵蟻框與夜間頭前區座標也在 §11。
- build：`main_*` = origin/main `0f6b8d8`；`pr_*` = PR build `1afdc0a`（與其後 docs commit 的程式碼相同）。
- 檔名：`main_specimen*` 對 `pr_specimen*`（無參數，須逐像素相同）；`pr_r1／r2_soldier_specimen*`（兩輪兵蟻）；`*_gray*` 為 `84-rim/gray.py` 產生的灰階與 3× 局部。

## 結果（實測值(headless)）

| 項目 | 結果 |
|---|---|
| 無參數 日：main 對 PR | 差異 0 px（排除 FPS 區；world 0、panel 0） |
| 無參數 夜：main 對 PR | 差異 0 px |
| 兵蟻 日 兩輪 | 逐像素相同（0 px） |
| 兵蟻 夜 兩輪 | 逐像素相同（0 px） |
| 兵蟻對工蟻構圖（日） | 3D 世界差異只在 x487–598、y430–478（2122 px）；巢穴剖面 79 px（兵蟻離巢、工蟻留巢） |
| 兵蟻對工蟻構圖（夜） | 3D 世界差異在 x494–641、y430–483（4067 px）；巢穴剖面同 79 px |

本 PR 不量 edgeGain、不判兵蟻合格帶（第二步 Artist）。
