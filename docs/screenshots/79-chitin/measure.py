# measure.py — #79 D1（蟻／地面）與 D2（瓢蟲殼／黑點）對比
# 用法：python3 measure.py [--soldier] IMG.png ...
#   --soldier（#127 兵蟻）：D1 框換兵蟻框 x485–599、y420–465（numpy [420:466, 485:600]）；
#   D2 框由 x590–680 換 x605–680（y395–480 不變），避開兵蟻觸角的紅像素。不加 --soldier 時行為不變。
#   --soldier 與 --beetle 同時出現時報錯（stderr，離開碼 2）。
import sys,numpy as np
from PIL import Image
def L(c):
  c=np.asarray(c)/255.;c=np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4);return c@[.2126,.7152,.0722]
def cr(a,b):a,b=max(a,b),min(a,b);return (a+.05)/(b+.05)
_a=sys.argv[1:];soldier='--soldier' in _a
if soldier and '--beetle' in _a:
  print('measure.py: --soldier 與 --beetle 不能同時使用',file=sys.stderr);sys.exit(2)
_a=[x for x in _a if x!='--soldier']
A=(slice(420,466),slice(485,600)) if soldier else (slice(420,470),slice(505,600))
D2X=slice(605,680) if soldier else slice(590,680)
for f in _a:
  im=np.asarray(Image.open(f).convert('RGB')).astype(float)
  a=im[A].reshape(-1,3);la=L(a)
  ant=np.median(a[la<=np.percentile(la,10)],0);gnd=np.median(a[la>=np.percentile(la,60)],0)
  b=im[395:480,D2X].reshape(-1,3);red=(b[:,0]>1.8*b[:,1])&(b[:,0]>120)
  sh=np.median(b[red],0);nr=b[~red];ln=L(nr);sp=np.median(nr[ln<=np.percentile(ln,10)],0)
  print(f,'ant',ant.astype(int),'gnd',gnd.astype(int),'D1=%.2f'%cr(L(ant),L(gnd)),'shell',sh.astype(int),'spot',sp.astype(int),'D2=%.2f'%cr(L(sh),L(sp)))
