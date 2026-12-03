# graygrid.py — #109 R8 灰階表（含敵蟻）：x480–740、y370–500 的 3× 局部，上列彩色、下列灰階（WCAG 相對亮度），並排敵蟻、工蟻(Copper)、甲蟲構圖。
# 用法：python3 graygrid.py（讀同目錄已提交的圖）→ gray_grid_3x.png（正午）、gray_grid_night_3x.png（夜間）。Artist 審查項，不自動判定。
import os,sys,numpy as np
from PIL import Image,ImageDraw
here=os.path.dirname(os.path.abspath(__file__));sys.path.insert(0,os.path.join(here,'..','84-rim'))
from contour import lum
def gray(a):
    y=lum(a);s=np.where(y<=0.0031308,y*12.92,1.055*y**(1/2.4)-0.055)
    return Image.fromarray((np.clip(s,0,1)*255+0.5).astype(np.uint8),'L').convert('RGB')
def grid(items,out):
    cw,ch=260*3,130*3;W=Image.new('RGB',(cw*len(items),ch*2+30),(255,255,255));d=ImageDraw.Draw(W)
    for i,(name,f) in enumerate(items):
        im=Image.open(os.path.join(here,f)).convert('RGB');c=im.crop((480,370,740,500))
        col=c.resize((cw,ch),Image.NEAREST);g=gray(np.asarray(c)).resize((cw,ch),Image.NEAREST)
        W.paste(col,(i*cw,30));W.paste(g,(i*cw,30+ch));d.text((i*cw+6,8),name,fill=(0,0,0))
    W.save(os.path.join(here,out))
grid([('rival (colony 1) noon','pr_r1_rival_specimen.png'),('colony 0 Copper noon','pr_copper_specimen.png'),('Copper + beetle noon','pr_copper_specimen_beetle.png')],'gray_grid_3x.png')
grid([('rival (colony 1) night','pr_r2_rival_specimen-night.png'),('colony 0 Copper night (#86)','../86-copper/pr_r1_copper_specimen-night.png')],'gray_grid_night_3x.png')
