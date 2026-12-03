# 用法：python3 states.py [SHOTS_DIR]  讀 pr_hover_*／pr_down_*／pr_slider_*／pr_click_* 的探針像素，對照 Artist 表（容差 ±2／通道）。
import sys, os, numpy as np
from PIL import Image
d=sys.argv[1] if len(sys.argv)>1 else '.'
def px(f,x,y):
    p=os.path.join(d,f)
    if not os.path.exists(p): return None
    return np.array(Image.open(p).convert('RGB'))[y,x].astype(int)
def hexs(c): return '#%02X%02X%02X'%tuple(c)
def parse(h): return np.array([int(h[i:i+2],16) for i in (1,3,5)])
# (檔名, x, y, 預期, 說明)
CASES=[
 ('pr_hover_cinema.png',25,678,'#413D49','C4 off hover 方框底（Cinema camera，滑鼠在上）'),
 ('pr_hover_on.png',24,754,'#7761AF','C4 on hover 方框底（SSAO，滑鼠在上）'),
 ('pr_hover_on.png',24,728,'#6750A4','C2 on rest 方框底（Shadows，滑鼠不在）'),
 ('pr_down_cinema.png',25,678,'#504B59','C4 off pressed 方框底（按住）'),
 ('pr_slider_hover.png',246,522,'#FFFFFF','S4 hover 拇指'),
 ('pr_slider_hover.png',100,523,'#6750A4','S1 hover 時已填軌道不變'),
 ('pr_slider_drag.png',200,522,'#FFFFFF','S4 拖曳中拇指'),
 ('pr_slider_drag.png',60,523,'#7761AF','S4 拖曳中已填軌道'),
 ('pr_click_cinema.png',24,677,'#7761AF','點擊後 Cinema camera 變 on（滑鼠仍在上，on hover 色）'),
]
bad=0
for f,x,y,e,what in CASES:
    p=px(f,x,y)
    if p is None: print('MISSING',f); continue
    ok=np.abs(p-parse(e)).max()<=2
    bad+=0 if ok else 1
    print('%-4s %-22s (%d,%d) got %s want %s  %s'%('過' if ok else '不過',f,x,y,hexs(p),e,what))
sys.exit(1 if bad else 0)
