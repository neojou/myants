#!/usr/bin/env bash
# 重跑已提交圖上的 #115 量測。只讀本目錄的圖（缺的圖跳過）。需要 python3、numpy、Pillow、scipy、scikit-image。
cd "$(dirname "$0")"
for n in day_graphics night_graphics day_params night_params; do
  [[ -f pr_$n.png ]] || continue
  echo "======= PR $n ======="; python3 measure115.py pr pr_$n.png
  [[ -f main_$n.png ]] || continue
  echo "------- main $n (geometry) -------"; python3 measure115.py main main_$n.png
  echo "------- G1/G2 $n -------"; python3 measure115.py g pr_$n.png main_$n.png
done
echo '======= 互動狀態探針 ======='
python3 states.py .
