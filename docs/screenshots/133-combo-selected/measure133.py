# 用法：python3 measure133.py   （在 docs/screenshots/133-combo-selected/ 內執行，只讀本目錄圖）
# #133 量法：1600×900 headless、seed=12345、shot=day／night，Graphics 開著、Quality 下拉打開（選取 Medium）。
# 幾何（#132 pr4_day_popup 實測）：下拉外框 x21–362、y429–586；項目底色左緣 x25、右緣 x358；
#   五項各高 30px：Ultra Low y433–462、Low y463–492、Medium y493–522、High y523–552、Ultra y553–582。
# 色塊以距目標色 ≤2／通道判定。色條：項目左側 x25–34 內 #EADDFF（±2）像素的外框。
import sys, numpy as np
from PIL import Image

def lin(c):
    c = np.asarray(c, float) / 255.0
    return np.where(c <= 0.03928, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
def lum(c):
    l = lin(c); return 0.2126 * l[..., 0] + 0.7152 * l[..., 1] + 0.0722 * l[..., 2]
def contrast(a, b):
    la, lb = float(lum(np.asarray(a, float))), float(lum(np.asarray(b, float)))
    return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
def gray_contrast(a, b):
    # 去飽和：以 sRGB 亮度（0.2126R+0.7152G+0.0722B，線性光）當灰階值，再算 WCAG 對比
    la, lb = float(lum(np.asarray(a, float))), float(lum(np.asarray(b, float)))
    return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
def hexs(c): return '#%02X%02X%02X' % tuple(int(round(v)) for v in c)
def load(p): return np.array(Image.open(p).convert('RGB')).astype(int)
def near(im, color, tol=2): return np.abs(im - np.array(color)).max(axis=-1) <= tol
def med(px): return np.median(np.asarray(px).reshape(-1, 3), axis=0)

BAR = (234, 221, 255)   # #EADDFF primaryContainer
POP = (28, 24, 34)      # #1C1822
HOV = (103, 80, 164)   # #6750A4
TXT = (238, 238, 238)  # #EEEEEE
HOVTXT = BAR
FRAME = (112, 110, 116)
ITEMS = ['Ultra Low', 'Low', 'Medium', 'High', 'Ultra']
def band(i): return 433 + 30 * i, 433 + 30 * i + 29
SEL = 2

def text_color(im, i):
    # 文字色＝項目文字區 x35–120 內，等於 #EEEEEE 或 #EADDFF（±2／通道）的核心像素之中位色；
    # 兩者皆無時取最亮 30% 前景像素中位色。回傳 (色, #EEEEEE 核心數, #EADDFF 核心數)
    y0, y1 = band(i)
    reg = im[y0:y1 + 1, 35:120]
    a, b = near(reg, TXT), near(reg, HOVTXT)
    if a.sum() or b.sum():
        core = reg[a | b]
        return med(core), int(a.sum()), int(b.sum())
    bg = bg_color(im, i)
    fg = reg.reshape(-1, 3)
    fg = fg[np.abs(fg - bg).max(axis=1) > 60]
    L = lum(fg)
    return med(fg[L >= np.quantile(L, 0.70)]), 0, 0

def bg_color(im, i):
    y0, y1 = band(i)
    return med(im[y0 + 3:y1 - 2, 250:350])

def text_left(im, i):
    y0, y1 = band(i)
    # 文字左緣：x31–120（x≤30 是色條位置，不算文字） 內第一個有「與底色差 >60／通道」像素的欄
    reg = im[y0:y1 + 1, 31:120]
    bg = bg_color(im, i)
    xs = np.where((np.abs(reg - bg).max(axis=2) > 60).any(axis=0))[0] + 11
    return int(xs.min() + 20) if len(xs) else None

def bar_box(im, i):
    y0, y1 = band(i)
    reg = im[y0:y1 + 1, 25:35]
    m = near(reg, BAR)
    if not m.any(): return None
    ys, xs = np.where(m)
    return dict(x0=int(xs.min() + 25), x1=int(xs.max() + 25), y0=int(ys.min() + y0), y1=int(ys.max() + y0), n=int(m.sum()))

def left_pad_bar_pixels(im, i):
    y0, y1 = band(i)
    return int(near(im[y0:y1 + 1, 25:35], BAR).sum())

def frame_box(im):
    # 外框 #706E74：只看下拉外框所在的範圍（上方欄位框不計）
    m = near(im[429:587, 21:363], FRAME)
    ys, xs = np.where(m)
    ys = ys + 0
    return xs.min() + 21, xs.max() + 21, ys.min() + 429, ys.max() + 429

def report(path, hover=None):
    im = load(path)
    print(f'== {path}  hover={hover}')
    fb = frame_box(im)
    print(f'  下拉外框 x{fb[0]}–{fb[1]} y{fb[2]}–{fb[3]}  {fb[1]-fb[0]+1}×{fb[3]-fb[2]+1}px（#132：x21–362 y429–586，342×158）')
    for i, name in enumerate(ITEMS):
        bg, (tx, na, nb), tl, bb = bg_color(im, i), text_color(im, i), text_left(im, i), bar_box(im, i)
        s = f'  {name:9s} 底 {hexs(bg)} 字 {hexs(tx)}（核心 #EEEEEE {na}／#EADDFF {nb}）字對底 {contrast(tx, bg):5.2f} 文字左緣 x{tl} 左側內距 #EADDFF 像素 {left_pad_bar_pixels(im, i)}'
        if bb:
            top = bb['y0'] - band(i)[0]; bot = band(i)[1] - bb['y1']
            barc = med(im[bb['y0'] + 2:bb['y1'] - 1, bb['x0']:bb['x1'] + 1])
            s += (f"\n      色條 x{bb['x0']}–{bb['x1']}（寬 {bb['x1']-bb['x0']+1}）y{bb['y0']}–{bb['y1']}（高 {bb['y1']-bb['y0']+1}）"
                  f" 左緣距項目左緣 {bb['x0']-25}px 上空隙 {top} 下空隙 {bot} 差 {abs(top-bot)}"
                  f" 色條色 {hexs(barc)} 對底 {contrast(barc, bg):.2f} 灰階對底 {gray_contrast(barc, bg):.2f}")
        print(s)
    reg = im[429:587, 21:363]
    print('  下拉區 kool 預設色 #286474／#219EBC／#143D52（±2）像素：' + '／'.join(str(int(near(reg, c).sum())) for c in [(0x28,0x64,0x74),(0x21,0x9E,0xBC),(0x14,0x3D,0x52)]))
    print('  全畫面 #DCF7FF（±2）像素：', int(near(im, (0xDC,0xF7,0xFF)).sum()))

if __name__ == '__main__':
    for a in sys.argv[1:]:
        h = 'sel_hover' if 'sel_hover' in a else ('other_hover' if 'other_hover' in a else None)
        report(a, h)
