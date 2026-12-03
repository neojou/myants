# antcol.py — #109 R4：蟻本體中位色（84-rim k0 遮罩同框規則，同 Artist m109/rcol.py、s86/antcol.py）兩兩 CIEDE2000、L*、色相。
# 用法：python3 antcol.py 名稱=圖.png ...；名稱以 beetle 開頭取甲蟲構圖本體，以 gnd 開頭取地面框。
import sys,os,numpy as np
from PIL import Image
from skimage.color import rgb2lab,deltaE_ciede2000
def lab(c):return rgb2lab(np.asarray(c,float).reshape(1,1,3)/255.)[0,0]
def de(a,b):return float(deltaE_ciede2000(lab(a),lab(b)))
def L(c):c=np.asarray(c,float)/255.;c=np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4);return c@[.2126,.7152,.0722]
D=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..')
base=np.asarray(Image.open(D+'/84-rim/k0_r1_specimen.png').convert('RGB')).astype(float)
G=(slice(470,500),slice(700,740));box=(slice(420,470),slice(505,600))
mask=L(base[box])<0.5*np.median(L(base[G]))
def img(f):return np.asarray(Image.open(f).convert('RGB')).astype(float)
def ant(f):return np.median(img(f)[box][mask],0)
def gnd(f):return np.median(img(f)[G].reshape(-1,3),0)
def beetle(f):
  bt=img(f);b=bt[422:462,615:695].reshape(-1,3);thr=np.median(L(bt[G].reshape(-1,3)))*0.5
  return np.median(b[L(b)<min(0.15,thr)],0)
items={}
for a in sys.argv[1:]:
  k,f=a.split('=',1)
  items[k]=beetle(f) if k.startswith('beetle') else gnd(f) if k.startswith('gnd') else ant(f)
def hue(v):l=lab(v);return np.degrees(np.arctan2(l[2],l[1]))%360
for k,v in items.items():
  l=lab(v);print(f"{k:10s} sRGB {v.astype(int)} L*={l[0]:.1f} C*={np.hypot(l[1],l[2]):.1f} h={hue(v):.0f}")
ks=list(items);a=ks[0]
print(f"ΔE00 {a} 對：",' '.join(f"{b}:{de(items[a],items[b]):.1f}" for b in ks[1:]))
print(f"色相差 {a} 對：",' '.join(f"{b}:{abs((hue(items[a])-hue(items[b])+180)%360-180):.0f}°" for b in ks[1:]))
