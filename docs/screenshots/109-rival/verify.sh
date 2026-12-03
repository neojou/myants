#!/bin/bash
# verify.sh — 用本目錄已提交的圖重跑 #109 的全部數字，不需要重拍（量法：docs/screenshots/MEASURE.md §10）。
# main_*：main b2856f5 之前的程式（Artist 的 a4393b9 CI build，與 b2856f5 只差文件）；pr_*：PR build（見 README 的 sha）；
# k0_*：同一 commit 只把 RIM_DAY、RIM_NIGHT 設 0 的量測 build（未提交）；old_rival_*：同一 commit 只把 rivalChitin 還原成舊暗褐 (0.20,0.11,0.07)（未提交）。
cd "$(dirname "$0")"; R=..; K=$R/84-rim; N=$R/91-night-rim; B=$R/81-beetle; C=$R/86-copper/cmpfps.py
echo "## R2/R6 不帶參數：main 對 PR 逐像素（排除 FPS 區 y0–59,x0–199；world x<1180、panel/nest x≥1180）"
for s in copper black gold sage blue; do python3 $C main_${s}_specimen.png pr_${s}_specimen.png; done
python3 $C main_default_specimen-night.png pr_default_specimen-night.png
python3 $C main_classic_day.png pr_classic_day.png
echo "## R3 正午（每張單獨判：D1 ≥3.0、hot% ≤2%；D2 3.31、瓢蟲 shell/gnd 1.62）"
for f in pr_r1_rival_specimen pr_r2_rival_specimen pr_gold_specimen old_rival_specimen; do python3 $B/measure.py $f.png; python3 $N/rim.py $K/pr_r1_specimen.png $f.png | sed 's/^/   /'; done
echo "## R3 兩輪逐像素"; python3 $C pr_r1_rival_specimen.png pr_r2_rival_specimen.png; python3 $C pr_r1_rival_specimen-night.png pr_r2_rival_specimen-night.png
echo "## R3 contour --body（同 build k0；本體帶 1.15–1.35、內部中位 ≤1.01、平均 ≤1.01）"
for r in r1 r2; do python3 $K/contour.py k0_rival_specimen.png --body pr_${r}_rival_specimen.png; done
echo "## R4 本體中位色 CIEDE2000／色相差（遮罩：84-rim k0_r1_specimen.png）"
python3 antcol.py rival=pr_r1_rival_specimen.png copper=pr_copper_specimen.png black=pr_black_specimen.png sage=pr_sage_specimen.png blue=pr_blue_specimen.png gold=pr_gold_specimen.png beetle=pr_copper_specimen_beetle.png gnd=pr_r1_rival_specimen.png
echo "## R5 夜間（--mask 同 build 正午 k0；亮度比同 build 夜 k0）"
for r in r1 r2; do echo "# $r"
  python3 $K/contour.py k0_rival_specimen-night.png --mask k0_rival_specimen.png --body pr_${r}_rival_specimen-night.png
  python3 $N/night.py k0_rival_specimen.png k0_rival_specimen-night.png pr_${r}_rival_specimen-night.png
  python3 n4d.py k0_rival_specimen.png k0_rival_specimen-night.png pr_${r}_rival_specimen-night.png
  python3 $N/rim.py $K/pr_r1_specimen.png pr_${r}_rival_specimen-night.png
done
echo "# 夜 k0 參考"; python3 $N/rim.py $K/pr_r1_specimen.png k0_rival_specimen-night.png
echo "# 夜間本體中位色 對 Copper（只記錄）：Copper 夜圖取 86-copper/pr_r1_copper_specimen-night.png（#86 同 rim 值）"
python3 antcol.py rival=pr_r1_rival_specimen-night.png copper=$R/86-copper/pr_r1_copper_specimen-night.png | tail -2
