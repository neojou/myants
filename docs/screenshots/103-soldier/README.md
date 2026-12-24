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

## 兵蟻量測選項（#127）

`84-rim/contour.py`、`91-night-rim/night.py`、`84-rim/rim.py`、`91-night-rim/rim.py` 與 `79-chitin/measure.py` 加 `--soldier`，不必再複製腳本改框：

- `--soldier`：框換兵蟻框 x485–599、y420–465（numpy [420:466, 485:600]）。`night.py` 寬框 x480–600、y418–465（numpy [418:466, 480:601]），夜間頭前區 x583–598、y428–458（numpy [428:459, 583:599]）。`measure.py` 的 D1 換兵蟻框，D2 由 x590–680 換 x605–680（避開兵蟻觸角紅像素）。`--soldier` 用標準遮罩，不併入紅頭；輸出標籤印 `soldier`。
- `--redhead`（獨立旗標，`contour.py`、`night.py`、`rim.py`）：遮罩另外併入紅色頭殼（遮罩圖框內 R>1.8G 且 R>120，同 `rim.py` 瓢蟲殼判法）。兵蟻合格帶（ART_DIRECTION §6.8）的本體帶用 `--soldier --body --redhead`。
- `--soldier` 與 `--beetle` 同時出現：stderr 報錯、離開碼 2。
- 不帶選項時，工蟻與 `--beetle` 用法的輸出與修改前相同。

k0 圖：`k0_soldier_specimen.png`、`k0_soldier_specimen-night.png` 是 Artist 對 #125 審查時拍的（原在 `/workspace/m125/`），與 #109 相同作法：HEAD e41d5fa 的同一份程式只把 `RIM_DAY`、`RIM_NIGHT` 設 0 另建另拍，差異見 `k0_soldier_build.diff`（未提交、未 push 的本機 build）。sha256：正午 `afef4ab41acccaabff456abeab3f06073c09c3266035f2f72db862dbe61f4451`、夜間 `e395f82a10525518d8951f045e8f1872c90703e13b80d295eb4c12de772c2f3c`。

重跑（在本目錄；數字為實測值(headless)，r2 相同）：

```bash
python3 ../84-rim/contour.py k0_soldier_specimen.png --soldier --body pr_r1_soldier_specimen.png
python3 ../84-rim/contour.py k0_soldier_specimen.png --soldier --body --redhead pr_r1_soldier_specimen.png
python3 ../84-rim/contour.py k0_soldier_specimen-night.png --soldier --mask k0_soldier_specimen.png --body pr_r1_soldier_specimen-night.png
python3 ../84-rim/contour.py k0_soldier_specimen-night.png --soldier --mask k0_soldier_specimen.png --body --redhead pr_r1_soldier_specimen-night.png
python3 ../91-night-rim/night.py k0_soldier_specimen.png k0_soldier_specimen-night.png --soldier pr_r1_soldier_specimen-night.png
python3 ../84-rim/rim.py k0_soldier_specimen.png --soldier pr_r1_soldier_specimen.png
python3 ../84-rim/rim.py k0_soldier_specimen.png --soldier pr_r1_soldier_specimen-night.png
python3 ../79-chitin/measure.py --soldier pr_r1_soldier_specimen.png
python3 test_soldier.py
```

| 項目 | Artist #125 | 本選項實測 |
|---|---|---|
| 正午 `contour.py --soldier --body`：edgeGain／內部中位／內部平均／thinGain | 1.188／1.000／1.007／1.000 | 1.188／1.000／1.007／1.000 |
| 正午 `contour.py --soldier --body --redhead`：同上（帶／內部 px） | 1.112／1.000／1.003／1.000（324／555） | 1.112／1.000／1.003／1.000（324／555） |
| 夜間 `contour.py --soldier --body` | 2.554／1.145／1.375／thinGain 1.003 | 2.554／1.145／1.375／thinGain 1.000、thinGainOld 1.003 |
| 夜間 `contour.py --soldier --body --redhead` | 3.257／1.419／1.209／thinGain 1.009 | 3.257／1.419／1.209／thinGain 1.000、thinGainOld 1.009 |
| 夜間 `night.py --soldier`：thinGain(box)／頭前區 ≥3:1／Δ(B−R)／B/R／bandTop15 B−R | 1.003 [n=211]／0（k0 0）／+12.5／1.13／−2.0 | thinGain(box) 1.000、thinGainOld(box) 1.003 [n=211]／0（k0 0）／+12.5／1.13／−2.0 |
| `rim.py --soldier` 正午：px／core/gnd／hot%／shell/gnd | 842／4.98／0.0／1.62 | 842／4.98／0.0／1.62 |
| `rim.py --soldier` 夜間：core/gnd／hot% | 1.04／76.4 | 1.04／76.4 |
| `measure.py --soldier`：D1／D2 | 4.46／3.36 | 4.46／3.36 |

夜間 thinGain 的差別：Artist 的參考腳本是 #107 之前的版本，thinGain 是「中位數的比值」；#107 起 thinGain 改為逐像素增益中位數，舊算法另印 `thinGainOld`。所以上表 Artist 的夜間 thinGain 1.003／1.009 對應現行輸出的 `thinGainOld`。
