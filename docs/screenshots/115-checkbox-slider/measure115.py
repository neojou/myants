# 用法：
#   python3 measure115.py pr  IMG.png            # 量 PR 圖（C1–C3、S1–S3）
#   python3 measure115.py main IMG.png           # 量 main 圖的幾何（kool 預設色）
#   python3 measure115.py g PR.png MAIN.png      # G1（預設色殘留）與 G2（版面與其他區域差異）
# 量法：同一個 build、1600×900、seed=12345。色塊以距目標色 ≤2/通道的連通區找；容差見各項。
import sys, numpy as np
from PIL import Image
from scipy import ndimage
from skimage.color import rgb2lab, deltaE_ciede2000

def lin(c):
    c=np.asarray(c,float)/255.0
    return np.where(c<=0.03928,c/12.92,((c+0.055)/1.055)**2.4)
def lum(c): l=lin(c); return 0.2126*l[...,0]+0.7152*l[...,1]+0.0722*l[...,2]
def contrast(a,b):
    la,lb=float(lum(a)),float(lum(b)); hi,lo=max(la,lb),min(la,lb); return (hi+0.05)/(lo+0.05)
def load(p): return np.array(Image.open(p).convert('RGB')).astype(int)
def hexs(c): return '#%02X%02X%02X'%tuple(int(round(v)) for v in c)

def comps(im,color,tol=2,minarea=20):
    m=(np.abs(im-np.array(color)).max(axis=2)<=tol)
    lab,n=ndimage.label(m)
    out=[]
    for i,sl in enumerate(ndimage.find_objects(lab),1):
        h=sl[0].stop-sl[0].start; w=sl[1].stop-sl[1].start
        a=int((lab[sl]==i).sum())
        if a>=minarea: out.append(dict(x=sl[1].start,y=sl[0].start,w=w,h=h,area=a,mask=(lab[sl]==i),sl=sl))
    return out

PAL={'pr':dict(on=(103,80,164),off=(42,39,48),unf=(120,119,124),knob=(234,221,255)),
     'main':dict(on=(255,183,3),unf=(33,158,188),fill=(142,202,230))}
DEFAULTS=[(255,183,3),(251,133,0),(142,202,230),(33,158,188),(94,122,138)]

def in_scope(c):  # 工具列 Rival colony 一列、或左下面板的方框欄（x<45）
    return c['x']<45 or (c['x']>1200 and 100<c['y']<160)
def square(c,lo=12,hi=18): return lo<=c['w']<=hi and lo<=c['h']<=hi and abs(c['w']-c['h'])<=1
def thin(c): return 4<=c['h']<=8 and c['w']>=20

def find_pr(im):
    P=PAL['pr']
    on=[c for c in comps(im,P['on']) if in_scope(c) and square(c)]
    off=[c for c in comps(im,P['off']) if in_scope(c) and square(c,10,18)]
    filled=[c for c in comps(im,P['on']) if c['x']<420 and thin(c)]
    unf=[c for c in comps(im,P['unf']) if c['x']<420 and thin(c)]
    knob=[c for c in comps(im,P['knob']) if c['x']<420 and 13<=c['w']<=18 and 13<=c['h']<=18]
    return on,off,filled,unf,knob

def sliders_from(filled,unf):
    """以 y 配對已填與未填軌道 → 每條滑桿的 (x0,y,x1,h)。"""
    out=[]
    for f in sorted(filled,key=lambda c:c['y']):
        u=[c for c in unf if abs(c['y']-f['y'])<=1]
        x1=max([c['x']+c['w'] for c in u]+[f['x']+f['w']])
        out.append((f['x'],f['y'],x1,f['h']))
    # 滑桿全滿或全空時可能只剩一種
    for u in unf:
        if not any(abs(u['y']-o[1])<=1 for o in out): out.append((u['x'],u['y'],u['x']+u['w'],u['h']))
    return sorted(out,key=lambda t:t[1])

def med(im,c):
    return np.median(im[c['sl']][c['mask']],axis=0)

def pr_report(im):
    on,off,filled,unf,knob=find_pr(im)
    print('on boxes  :',[(c['x'],c['y'],c['w'],c['h']) for c in on])
    print('off boxes :',[(c['x'],c['y'],c['w'],c['h']) for c in off])
    print('filled trk:',[(c['x'],c['y'],c['w'],c['h']) for c in filled][:6],'…',len(filled))
    print('unfilled  :',[(c['x'],c['y'],c['w'],c['h']) for c in unf][:6],'…',len(unf))
    print('knobs     :',[(c['x'],c['y'],c['w'],c['h']) for c in knob])
    # C1 off box
    for c in off:
        yc=c['y']+c['h']//2; x0=c['x']
        ring=[im[yc,x0-k] for k in (1,2,3)]
        best=min(ring,key=lambda p:np.abs(p-np.array((120,119,124))).max())
        bg=im[yc,x0-7]
        print('C1 off box',(c['x'],c['y']),'fill',hexs(med(im,c)),'ring px',hexs(best),'bg px',hexs(bg),'ring/bg contrast %.2f'%contrast(best,bg),'ring/fill contrast %.2f'%contrast(best,med(im,c)))
    # C5 Bloom 不可用（headless 無 compute → 預設 disabled）：Cinema 下一列
    for c in off[:1]:
        bx,by=c['x'],c['y']+26
        interior=im[by+3:by+10,bx+3:bx+10].reshape(-1,3).astype(float)
        bgl=im[by+3:by+10,bx-8:bx-4].reshape(-1,3).astype(float)
        ib=np.median(interior,axis=0); bgm=np.median(bgl,axis=0)
        ring=im[by+6,bx-2].astype(float)       # 框線所在像素（外 2px 環）
        exp_ring=bgm*0.9+np.array((234,221,255))*0.1
        lab=im[by-3:by+16,bx+25:bx+120].reshape(-1,3).astype(float)
        pk=lab[np.argmax(lab.sum(axis=1))]
        exp_lab=bgm*0.62+np.array((238,238,238))*0.38
        print('C5 bloom disabled: interior',hexs(ib),'vs bg',hexs(bgm),'maxdiff',int(np.abs(ib-bgm).max()),
              '| ring px',hexs(ring),'expected≈',hexs(exp_ring),
              '| label peak',hexs(pk),'expected≈',hexs(exp_lab),'(onSurfaceDisabled α0.38 over bg)')
    # C2/C3 on box
    for c in on:
        yc=c['y']+c['h']//2; x0=c['x']; x1=c['x']+c['w']-1
        patch=im[c['y']:c['y']+c['h'],x0:x1+1]
        mark=patch[(patch.min(axis=2)>=235)]
        fill=med(im,c)
        ring=[im[yc,x0-k] for k in (1,2,3)]
        best=min(ring,key=lambda p:np.abs(p-np.array((234,221,255))).max())
        bg=im[yc,x0-7] if x0>20 else im[yc,max(x0-7,0)]
        mk=np.median(mark,axis=0) if len(mark) else None
        print('C2 on box',(c['x'],c['y']),'fill',hexs(fill),'mark px',len(mark),'mark',hexs(mk) if mk is not None else None,
              'mark/fill %.2f'%contrast(mk,fill) if mk is not None else '',
              'outline px',hexs(best),'outline/bg %.2f'%contrast(best,bg),'bg',hexs(bg))
    # S1/S2
    sl=sliders_from(filled,unf)
    for k in knob:
        yc=k['y']+k['h']//2; xc=k['x']+k['w']//2
        f=im[yc,k['x']-3]; u=im[yc,k['x']+k['w']+3]; kn=med(im,k)
        trk=[s for s in sl if abs(s[1]+s[3]//2-yc)<=3]
        up=im[k['y']-6,xc]
        print('S1/S2 knob',(k['x'],k['y']),'knob',hexs(kn),'filled px',hexs(f),'unfilled px',hexs(u),
              'knob/filled %.2f'%contrast(kn,f),'knob/unfilled %.2f'%contrast(kn,u),'knob/bg(above) %.2f'%contrast(kn,up))
    for c in unf[:8]:
        yc=c['y']+c['h']//2
        strip=im[yc-8,c['x']:c['x']+c['w']]
        bgm=np.median(strip,axis=0)
        print('S2 unfilled',(c['x'],c['y']),hexs(med(im,c)),'bg strip median',hexs(bgm),'contrast %.2f'%contrast(med(im,c),bgm))
    for c in filled[:3]: print('S1 filled',(c['x'],c['y']),hexs(med(im,c)))

def main_report(im):
    P=PAL['main']
    on=[c for c in comps(im,P['on']) if in_scope(c) and square(c)]
    filled=[c for c in comps(im,P['fill']) if c['x']<420 and thin(c)]
    unf=[c for c in comps(im,P['unf']) if c['x']<420 and thin(c)]
    knob=[c for c in comps(im,P['on']) if 45<c['x']<420 and 13<=c['w']<=18 and 13<=c['h']<=18]
    print('main on boxes:',[(c['x'],c['y'],c['w'],c['h']) for c in on])
    print('main filled  :',[(c['x'],c['y'],c['w'],c['h']) for c in filled][:6],len(filled))
    print('main unfilled:',[(c['x'],c['y'],c['w'],c['h']) for c in unf][:6],len(unf))
    print('main knobs   :',[(c['x'],c['y'],c['w'],c['h']) for c in knob])

def de_count(im,rect,targets,thr=5.0):
    x0,y0,x1,y1=rect
    reg=im[y0:y1,x0:x1].astype(np.uint8)
    lab=rgb2lab(reg/255.0)
    tot=0; per={}
    for tcol in targets:
        tl=rgb2lab(np.array(tcol,float).reshape(1,1,3)/255.0)
        d=deltaE_ciede2000(lab,np.broadcast_to(tl,lab.shape))
        n=int((d<thr).sum()); per[hexs(tcol)]=n; tot+=n
    return tot,per

def rois_from_pr(pim):
    on,off,filled,unf,knob=find_pr(pim)
    rois=[]
    for c in on+off:
        rois.append(('checkbox',(c['x']-4,c['y']-4,c['x']+c['w']+4,c['y']+c['h']+4)))
    for (x0,y,x1,h) in sliders_from(filled,unf):
        rois.append(('slider',(max(x0-12,0),y-9,x1+12,y+h+9)))
    return rois

def g_report(pim,mim):
    rois=rois_from_pr(pim)
    print('ROIs:',len(rois),'(checkbox %d, slider %d)'%(sum(r[0]=='checkbox' for r in rois),sum(r[0]=='slider' for r in rois)))
    for name,im in (('PR',pim),('main',mim)):
        tot=0; per={}
        for kind,r in rois:
            n,pp=de_count(im,r,DEFAULTS)
            tot+=n
            for k,v in pp.items(): per[k]=per.get(k,0)+v
        print('G1',name,'pixels within ΔE2000<5 of kool defaults',DEFAULTS and [hexs(c) for c in DEFAULTS],'→ total',tot,per)
    # G2 位置：PR 與 main 的 on 方框、滑桿軌道
    on,off,filled,unf,knob=find_pr(pim)
    mon=[c for c in comps(mim,PAL['main']['on']) if in_scope(c) and square(c)]
    mfill=[c for c in comps(mim,PAL['main']['fill']) if c['x']<420 and thin(c)]
    munf=[c for c in comps(mim,PAL['main']['unf']) if c['x']<420 and thin(c)]
    pos=lambda L:[(c['x'],c['y'],c['w'],c['h']) for c in L]
    print('G2 on boxes  PR  :',pos(on)); print('G2 on boxes  main:',pos(mon),'same' if pos(on)==pos(mon) else 'DIFF')
    ps=sliders_from(filled,unf); ms=sliders_from(mfill,munf)
    print('G2 sliders PR  :',ps); print('G2 sliders main:',ms,'same' if ps==ms else 'DIFF')
    # 其他區域：工具列（靜態巢穴畫面）整塊逐像素比；面板底下是會動的 3D 世界，改比「亮字像素遮罩」（標籤、標題、按鈕字）
    d=(np.abs(pim-mim).max(axis=2)>2)
    mask=np.zeros(d.shape,bool)
    for kind,(x0,y0,x1,y1) in rois: mask[y0:y1,x0:x1]=True   # 只遮 Checkbox 方框與滑桿軌道本身
    x0,y0,x1,y1=1223,12,1588,196
    sub=d[y0:y1,x0:x1]&~mask[y0:y1,x0:x1]
    print('G2 toolbar: differing px outside checkbox ROI',int(sub.sum()),'of',int((~mask[y0:y1,x0:x1]).sum()))
    def textmask(im): return (im.min(axis=2)>=200)
    x0,y0,x1,y1=0,330,380,890
    tm=textmask(pim)[y0:y1,x0:x1]; tn=textmask(mim)[y0:y1,x0:x1]
    keep=~mask[y0:y1,x0:x1]
    # 滑桿拇指與勾在 PR 是淺色，排除 ROI 後不影響
    print('G2 panel text-pixel mask: PR',int((tm&keep).sum()),'main',int((tn&keep).sum()),'XOR',int(((tm^tn)&keep).sum()))
    print('G2 panel bbox rows (first/last text row) PR',np.where((tm&keep).any(axis=1))[0][[0,-1]]+y0,'main',np.where((tn&keep).any(axis=1))[0][[0,-1]]+y0)

if __name__=='__main__':
    mode=sys.argv[1]
    if mode=='pr': pr_report(load(sys.argv[2]))
    elif mode=='main': main_report(load(sys.argv[2]))
    elif mode=='g': g_report(load(sys.argv[2]),load(sys.argv[3]))
