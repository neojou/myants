#!/usr/bin/env python3
"""#136 HUD 排版量測。用法：python3 measure136.py [資料夾]（預設本目錄），讀 *.png，印出每張的 HUD 量測。

量法（座標皆為原圖 px；headless 1600x900 為 1x，1px = 1dp）：
- 亮度：RGB 三通道最大值。亮像素門檻：日景 >150？不，本腳本一律用 >110（規格：headless 1x 用 >110）。
- HUD 卡片：左上角 250x700 區域內，與 surface #0D0B11 每通道差和 <=6 的像素，從 (60,15)  flood fill 得到的連通區外框。
- 文字列：卡片內縮 2px 後，逐 y 看是否有亮像素；連續有亮像素的 y 範圍為一列。
- 字形段：一列內亮像素的 x 投影，相鄰亮欄合併（中間只要有 1px 空白就切開）。
- 標籤／數值分界：把各列的亮 x 聯集，列出所有寬 >=4px 且右側還有亮像素的空白帶；取空白帶右側第一個亮 x 恰好是最多列的字形段起點者（同分取最右）。
  不能只取第一段空白：日文「フレームレート」長音符與冒號之間本身就有 >4px 空白。
  空白帶：
  空白帶左邊最後一個亮 x ＝ 最長標籤（含冒號）的右緣；空白帶右邊第一個亮 x ＝ 數值欄左緣（取各列）。
- 標籤左緣：該列第一個亮 x。
- 族群列括號：分界之後，族群列的字形段中，第一個窄段（寬 <=4px）為「(」，最後一段（在最右）為「)」；
  「(」之後第一個段為 A 的第一個數字；兩殖民地時，「對／vs／対／gegen」為 A 之後、B 之前的段（取 A 最後數字右緣與 B 第一數字左緣之間的段）。
- 蟻后年齡列：分界之後依序為 分、單位、秒（兩位）、單位；「分」右緣到單位左緣、「秒」右緣到單位左緣為單位前空白。
- 距離：右緣到左緣的空白 px ＝ 左緣 − 右緣 − 1。
"""
import sys, os, glob
from collections import deque
import numpy as np
from PIL import Image

THR = 110

def card_box(im):
    bg = np.array([13, 11, 17])
    m = (np.abs(im[:250, :700] - bg).sum(2) <= 6)
    seen = np.zeros_like(m)
    q = deque([(15, 60)]); seen[15, 60] = True
    while q:
        y, x = q.popleft()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = y + dy, x + dx
            if 0 <= ny < m.shape[0] and 0 <= nx < m.shape[1] and m[ny, nx] and not seen[ny, nx]:
                seen[ny, nx] = True; q.append((ny, nx))
    ys, xs = np.nonzero(seen)
    return xs.min(), xs.max(), ys.min(), ys.max()

def runs_of(cols):
    out = []; x = 0; n = len(cols)
    while x < n:
        if cols[x]:
            s = x
            while x < n and cols[x]: x += 1
            out.append((s, x - 1))
        else:
            x += 1
    return out

def measure(path):
    im = np.asarray(Image.open(path).convert('RGB')).astype(int)
    cx0, cx1, cy0, cy1 = card_box(im)
    L = im.max(2)
    ox, oy = cx0 + 2, cy0 + 2
    inner = L[oy:cy1 - 1, ox:cx1 - 1] > THR
    rows = inner.sum(1) > 0
    lines = []; y = 0
    while y < len(rows):
        if rows[y]:
            s = y
            while y < len(rows) and rows[y]: y += 1
            lines.append((s, y - 1))
        else:
            y += 1
    lineruns = []
    for a, b in lines:
        lineruns.append([(l + ox, r + ox) for l, r in runs_of(inner[a:b + 1].any(0))])
    # label/value split
    allcols = inner.any(0)
    # 候選空白帶：寬 >=4 且右側還有亮像素；取「右側第一個亮 x 在最多列中是該列的段起點」者（同分取最右邊）。
    # 日文「フレームレート」的長音符與冒號之間有 >4px 空白，所以不能只取第一段空白。
    cands = []; x = 40
    while x < len(allcols):
        if not allcols[x]:
            s0 = x
            while x < len(allcols) and not allcols[x]: x += 1
            if x - s0 >= 4 and x < len(allcols):
                cands.append((s0, x - 1))
        else:
            x += 1
    best = None
    for s0, e0 in cands:
        nx = e0 + 1 + ox
        score = sum(1 for rr in lineruns if any(l == nx for l, r in rr))
        if best is None or score >= best[0]:
            best = (score, (s0, e0))
    gap = best[1]
    label_right = gap[0] - 1 + ox
    split = gap[1] + 1 + ox  # first x that may hold a value
    res = dict(file=os.path.basename(path), card=(cx0, cx1, cy0, cy1), nlines=len(lines), label_right=label_right)
    res['label_left'] = [r[0][0] for r in lineruns]
    res['value_left'] = [min([l for l, r in rr if l >= split], default=None) for rr in lineruns]
    res['lines'] = [[t for t in rr if t[0] >= split] for rr in lineruns]
    res['labels'] = [[t for t in rr if t[1] <= label_right] for rr in lineruns]
    # queen line = last line
    q = [t for t in lineruns[-1] if t[0] >= split]
    res['queen'] = q
    # '|' check: nothing to detect directly; report line count
    return res

def fmt(res):
    cx0, cx1, cy0, cy1 = res['card']
    out = [f"== {res['file']}",
           f"card x {cx0}-{cx1} (w {cx1-cx0+1}) y {cy0}-{cy1} (h {cy1-cy0+1}); lines {res['nlines']}",
           f"label left per line: {res['label_left']}  (max-min {max(res['label_left'])-min(res['label_left'])})",
           f"longest label right edge (colon): {res['label_right']}",
           f"value left per line: {res['value_left']}  (max-min {max(v for v in res['value_left'] if v is not None)-min(v for v in res['value_left'] if v is not None)})",
           f"gap longest-colon -> value: {[None if v is None else int(v - res['label_right'] - 1) for v in res['value_left']]}"]
    for i, rr in enumerate(res['lines']):
        out.append(f"  L{i+1} label segments: " + ' '.join(f'{l}-{r}' for l, r in res['labels'][i]) + " | value segments: " + ' '.join(f'{l}-{r}' for l, r in rr))
    return '\n'.join(out)

if __name__ == '__main__':
    d = sys.argv[1] if len(sys.argv) > 1 else os.path.dirname(os.path.abspath(__file__))
    for p in sorted(glob.glob(os.path.join(d, '*.png'))):
        try:
            print(fmt(measure(p)))
        except Exception as e:
            print(f'== {os.path.basename(p)}: 無法自動分界（{e}）')
