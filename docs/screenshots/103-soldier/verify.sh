#!/bin/bash
# verify.sh — 用本目錄已提交的圖重跑 #103 的比對，不需要重拍（量法：docs/screenshots/MEASURE.md §11）。
# main_*：origin/main 0f6b8d8 的 build；pr_*：PR build（見 README 的 sha）；r1／r2_soldier_*：兩輪 headless。
cd "$(dirname "$0")"; C=../86-copper/cmpfps.py
echo "## 不帶參數：main 對 PR 逐像素（排除 FPS 區 y0–59,x0–199；world x<1180、panel/nest x≥1180）"
python3 $C main_specimen.png pr_specimen.png
python3 $C main_specimen-night.png pr_specimen-night.png
echo "## 兵蟻兩輪逐像素"
python3 $C pr_r1_soldier_specimen.png pr_r2_soldier_specimen.png
python3 $C pr_r1_soldier_specimen-night.png pr_r2_soldier_specimen-night.png
echo "## 兵蟻構圖對工蟻構圖：3D 世界的差異只在蟻位附近（相機、地面、瓢蟲不動）；右側巢穴剖面因兵蟻離巢、工蟻留巢而有少數像素不同"
python3 diffbox.py pr_specimen.png pr_r1_soldier_specimen.png
python3 diffbox.py pr_specimen-night.png pr_r1_soldier_specimen-night.png
echo "## 圖檔大小（>200KB 才算拍成功）"
stat -c '%s %n' *.png
