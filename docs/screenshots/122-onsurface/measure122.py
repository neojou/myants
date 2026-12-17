# 用法：python3 measure122.py IMG.png [MAIN_IMG.png]
# #122 量法：同一個 build、Playwright + Chrome headless、1600×900、seed=12345、shot=day／night（同 #115 §8）。
# 1) 全畫面找 kool 預設文字色 #DCF7FF 的像素數（容差 ±2、±3、±6／通道）。
# 2) 文字區塊：把 #EEEEEE 或 #DCF7FF（±2）的核心像素以 8px 膨脹後連通，取核心 ≥8 px 的區塊。
#    每個區塊外擴 4px 的框內：
#      文字色 = 框內核心像素（#EEEEEE 或 #DCF7FF ±2）的中位色；
#      底色   = 框內亮度最低 40% 像素的中位色（字旁的工具列／面板底）；
#      對比   = 兩者的 WCAG 對比（用實測像素算）。
#    區塊依位置分成 HUD（x<420、y<200）、工具列（x≥420、y<200）、側面板（x<420、y>200）。
# 3) token 計算值：onSurface #EEEEEE 對 Artist #115 §2 實測底色（工具列 #31292B、面板日 #2F292D、夜 #211C24）。
import sys, numpy as np
from PIL import Image
from scipy import ndimage

def lin(c):
    c = np.asarray(c, float) / 255.0
    return np.where(c <= 0.03928, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
def lum(c):
    l = lin(c); return 0.2126 * l[..., 0] + 0.7152 * l[..., 1] + 0.0722 * l[..., 2]
def contrast(a, b):
    la, lb = float(lum(np.asarray(a, float))), float(lum(np.asarray(b, float)))
    return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
def hexs(c): return '#%02X%02X%02X' % tuple(int(round(v)) for v in c)
def load(p): return np.array(Image.open(p).convert('RGB')).astype(int)
def near(im, color, tol): return np.abs(im - np.array(color)).max(axis=2) <= tol

CYAN = (220, 247, 255)   # #DCF7FF
ONSURF = (238, 238, 238) # #EEEEEE

def where(x, y):
    if y < 200: return 'HUD' if x < 420 else '工具列'
    return '側面板' if x < 420 else '其他'

def report(path):
    im = load(path); h, w = im.shape[:2]
    print(f'== {path}  {w}×{h}')
    for tol in (2, 3, 6):
        print(f'  全畫面 #DCF7FF（±{tol}／通道）像素數 = {int(near(im, CYAN, tol).sum())}')
    print(f'  全畫面 #EEEEEE（±2／通道）像素數 = {int(near(im, ONSURF, 2).sum())}')
    core = near(im, ONSURF, 2) | near(im, CYAN, 2)
    lab, n = ndimage.label(ndimage.binary_dilation(core, iterations=8))
    groups = {}
    for sl in ndimage.find_objects(lab):
        if int(core[sl].sum()) < 8: continue
        y0, y1 = max(0, sl[0].start - 4), min(h, sl[0].stop + 4)
        x0, x1 = max(0, sl[1].start - 4), min(w, sl[1].stop + 4)
        box = im[y0:y1, x0:x1].reshape(-1, 3).astype(float)
        L = lum(box)
        sub = im[y0:y1, x0:x1]
        cores = sub[core[y0:y1, x0:x1]].astype(float)
        text = np.median(cores, axis=0) if len(cores) else np.median(box[L >= np.quantile(L, 0.85)], axis=0)
        bg = np.median(box[L <= np.quantile(L, 0.40)], axis=0)
        groups.setdefault(where(x0, y0), []).append((x0, y0, x1 - x0, y1 - y0, text, bg, contrast(text, bg),
                                                     int(near(im[y0:y1, x0:x1], CYAN, 3).sum())))
    for g in ('HUD', '工具列', '側面板', '其他'):
        items = groups.get(g, [])
        if not items:
            print(f'  {g}: 無文字區塊'); continue
        cs = [it[6] for it in items]
        print(f'  {g}: 文字區塊 {len(items)} 個；對比 最小 {min(cs):.2f}、中位 {float(np.median(cs)):.2f}；'
              f'#DCF7FF ±3 像素合計 {sum(it[7] for it in items)}')
        for x0, y0, bw, bh, text, bg, c, cy in sorted(items, key=lambda t: (t[1], t[0])):
            print(f'    x{x0} y{y0} {bw}×{bh}: 文字 {hexs(text)} 底 {hexs(bg)} 對比 {c:.2f}')

report(sys.argv[1])
print('  token 計算值：onSurface #EEEEEE 對工具列底 #31292B = %.2f、對面板底日 #2F292D = %.2f、夜 #211C24 = %.2f' % (
    contrast(ONSURF, (49, 41, 43)), contrast(ONSURF, (47, 41, 45)), contrast(ONSURF, (33, 28, 36))))
if len(sys.argv) > 2:
    report(sys.argv[2])
