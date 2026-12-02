# diffbox.py — 兩張同構圖截圖：印差異像素的外框與數量（排除左上 FPS 區 y0–59、x0–199）。
# 用來證明「兵蟻構圖」和「工蟻構圖」只在蟻位附近不同，相機、地面、瓢蟲、HUD 都沒動。
# 用法：python3 diffbox.py A.png B.png
import sys,numpy as np
from PIL import Image
a=np.asarray(Image.open(sys.argv[1]).convert('RGB')).astype(int);b=np.asarray(Image.open(sys.argv[2]).convert('RGB')).astype(int)
d=np.abs(a-b).max(2); d[0:60,0:200]=0
ys,xs=np.nonzero(d)
if len(ys)==0: print(sys.argv[1],'vs',sys.argv[2],'diffpx=0')
else: print(sys.argv[1],'vs',sys.argv[2],'diffpx=%d bbox x%d-%d y%d-%d'%(len(ys),xs.min(),xs.max(),ys.min(),ys.max()))
