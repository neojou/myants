# diffbox.py — 兩張同構圖截圖：分左側 3D 室外世界（x<1180）與右側面板／巢穴剖面（x≥1180）印差異像素的數量與外框
# （排除左上 FPS 區 y0–59、x0–199）。用來證明「兵蟻構圖」和「工蟻構圖」在 3D 世界只在蟻位附近不同，相機、地面、瓢蟲都沒動；
# 右側巢穴剖面會多幾個像素：兵蟻離巢、工蟻留在巢內，剖面畫的是真的巢內蟻。
# 用法：python3 diffbox.py A.png B.png
import sys,numpy as np
from PIL import Image
a=np.asarray(Image.open(sys.argv[1]).convert('RGB')).astype(int);b=np.asarray(Image.open(sys.argv[2]).convert('RGB')).astype(int)
d=np.abs(a-b).max(2); d[0:60,0:200]=0
out=[sys.argv[1],'vs',sys.argv[2]]
for name,x0,x1 in (('world x<1180',0,1180),('panel/nest x>=1180',1180,1600)):
    ys,xs=np.nonzero(d[:,x0:x1])
    out.append('| %s: %d px'%(name,len(ys)) + (' bbox x%d-%d y%d-%d'%(xs.min()+x0,xs.max()+x0,ys.min(),ys.max()) if len(ys) else ''))
print(*out)
