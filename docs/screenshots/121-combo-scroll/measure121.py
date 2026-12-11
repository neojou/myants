# 用法：python3 measure121.py graphics|params IMG.png [MAIN.png]
# 量法：同一個 build、1600×900、seed=12345、shot=day／night，Graphics 或 Params 面板開著。色塊容差 ±2／通道。
# X1–X3：面板區（x<420、y>200）無 #286474／#219EBC／#143D52；ComboBox 欄位底、框線、字的對比。
# X4：Params 未填軌道（#78777C 的細長色塊）對「實際背景」（軌道上緣上方 6px 的中位數）的 WCAG 對比。
import sys, numpy as np
from PIL import Image
from scipy import ndimage

def lin(c):
    c=np.asarray(c,float)/255.0
    return np.where(c<=0.03928,c/12.92,((c+0.055)/1.055)**2.4)
def lum(c): l=lin(c); return float(0.2126*l[...,0]+0.7152*l[...,1]+0.0722*l[...,2])
def contrast(a,b):
    la,lb=lum(a),lum(b); return (max(la,lb)+0.05)/(min(la,lb)+0.05)
def hexs(c): return '#%02X%02X%02X'%tuple(int(round(v)) for v in c)
def load(p): return np.array(Image.open(p).convert('RGB')).astype(int)
def mask(im,color,tol=2): return np.abs(im-np.array(color)).max(axis=2)<=tol
def comps(im,color,tol=2,minarea=20):
    lab,n=ndimage.label(mask(im,color,tol)); out=[]
    for i,sl in enumerate(ndimage.find_objects(lab),1):
        a=int((lab[sl]==i).sum())
        if a>=minarea: out.append(dict(x=sl[1].start,y=sl[0].start,w=sl[1].stop-sl[1].start,h=sl[0].stop-sl[0].start,area=a))
    return out

DEF={'#286474':(40,100,116),'#219EBC':(33,158,188),'#143D52':(20,61,82)}
mode,img=sys.argv[1],sys.argv[2]
im=load(img)
roi=im[200:, :420]   # 左下面板
print(f'== {img}')
for n,c in DEF.items():
    print(f'  預設色 {n} 面板區像素數 = {int(mask(roi,c).sum())}')
if mode=='graphics':
    field=(42,39,48)
    fs=[c for c in comps(im[:, :420],field,minarea=2000) if c['w']>250 and 15<c['h']<40]
    fs=sorted(fs,key=lambda c:c['y'])
    print(f'  ComboBox 欄位（#2A2730，w>250）數量 = {len(fs)}')
    for c in fs:
        x,y,w,h=c['x'],c['y'],c['w'],c['h']
        mid=x+w//2
        frame=im[y-1,mid]; panel=im[y-5,mid]
        txt=im[y:y+h,x:x+w]; tm=(np.abs(txt-np.array((238,238,238))).max(axis=2)<=2)
        print(f'  欄位 x{x} y{y} {w}×{h}：底 {hexs(im[y+h//2,x+w-60])}；框線像素 {hexs(frame)} 對面板底 {hexs(panel)} = {contrast(frame,panel):.2f}；'
              f'字／箭頭 #EEEEEE 像素 {int(tm.sum())} 個，對欄位底 {contrast((238,238,238),field):.2f}')
else:
    unf=[c for c in comps(im[:, :420],(120,119,124),minarea=20) if 4<=c['h']<=8 and c['w']>=20 and c['y']>200]
    print(f'  未填軌道（#78777C，高 4–8、寬≥20）數量 = {len(unf)}')
    vals=[]
    for c in unf:
        y0=max(0,c['y']-6)
        bg=np.median(im[y0:c['y']-1, c['x']+2:c['x']+c['w']-2].reshape(-1,3),axis=0)
        vals.append((contrast((120,119,124),bg),hexs(bg),c))
    if vals:
        cs=[v[0] for v in vals]
        print(f'  X4 對實際背景：最小 {min(cs):.2f}、中位 {float(np.median(cs)):.2f}、最大 {max(cs):.2f}（背景中位 {sorted(set(v[1] for v in vals))[:4]}）')
    # 捲軸：面板右緣 #78777C 的高色塊
    bars=[c for c in comps(im[:, :420],(120,119,124),minarea=60) if c['h']>=40 and c['w']<=14]
    print(f'  捲軸 bar（#78777C，高≥40、寬≤14）= {[(b["x"],b["y"],b["w"],b["h"]) for b in bars]}')
if len(sys.argv)>3:
    m=load(sys.argv[3]); roi2=m[200:, :420]
    print('  main 同圖：' + '、'.join(f'{n} {int(mask(roi2,c).sum())}' for n,c in DEF.items()))
