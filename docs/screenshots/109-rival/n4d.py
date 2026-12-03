# n4d.py — N4 加上的光（#110 裁決條文）：用法 python3 n4d.py MASK_NOON_K0.png NIGHT_K0.png IMG_NIGHT.png。複製自 Artist 工作機 /workspace/m110/n4d.py（未改內容），#112 前 night.py 不印 Δ(B−R)。
import sys,numpy as np
sys.argv=['x']+sys.argv[1:]
from PIL import Image
from scipy.ndimage import binary_opening,binary_erosion
def L(c):
  c=np.asarray(c,float)/255.;c=np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4);return c@[.2126,.7152,.0722]
def lin(c):
  c=np.asarray(c,float)/255.;return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
def ld(f):return np.asarray(Image.open(f).convert('RGB')).astype(float)
box=(slice(420,470),slice(505,600));G=(slice(470,500),slice(700,740))
M,K,P=[ld(f) for f in sys.argv[1:4]]
mask=L(M[box])<0.5*np.median(L(M[G]));body=binary_opening(mask,iterations=2,border_value=0)
band=body&~binary_erosion(body,iterations=2,border_value=1)
p,k=P[box],K[box];lp,lk=L(p),L(k)
up=band&(lp>1.2*lk)
print('n',up.sum())
print('PR median RGB',np.median(p[up],0),'B-R %+.1f'%(np.median(p[up],0)[2]-np.median(p[up],0)[0]))
print('k0 median RGB same px',np.median(k[up],0),'B-R %+.1f'%(np.median(k[up],0)[2]-np.median(k[up],0)[0]))
d=p[up]-k[up]
print('per-px sRGB delta median',np.median(d,0),' delta(B-R) per-px median %+.1f, frac >=0: %.2f'%(np.median(d[:,2]-d[:,0]),((d[:,2]-d[:,0])>=0).mean()))
dl=lin(p[up])-lin(k[up])
s=dl.sum(0); print('added linear light sum RGB',s.round(3),'B/R %.2f'%(s[2]/s[0]))
pb=(p[up][:,2]-p[up][:,0]); kb=(k[up][:,2]-k[up][:,0])
print('per-px B-R: k0 median %+.1f PR median %+.1f ; frac px where PR B-R >= k0 B-R: %.2f'%(np.median(kb),np.median(pb),(pb>=kb).mean()))
v=lp[band];t=v>=np.percentile(v,85)
print('top15 PR',np.median(p[band][t],0),'k0 same px',np.median(k[band][t],0))
