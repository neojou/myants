# 量 pr4_day_popup.png 的欄位與下拉寬度。邊界＝框線像素（欄位框 #7C787A、下拉框 #706E74，容差 ±6／通道）。
# 欄位在 y=395–428，取中線 y=412；下拉取 y=436 與 y=505。寬度＝右邊界 − 左邊界 + 1，兩邊都含 1px 框線。
import numpy as np
from PIL import Image
a = np.array(Image.open('pr4_day_popup.png').convert('RGB')).astype(int)
def hx(c): return '#%02X%02X%02X' % tuple(int(v) for v in c)
def edges(y, border):
    hit = [x for x in range(0, 420) if np.abs(a[y, x] - np.array(border)).max() <= 6]
    return hit[0], hit[-1]
for name, y, border in [('Quality 欄位', 412, (124, 120, 122)), ('下拉', 436, (112, 110, 116)), ('下拉', 505, (112, 110, 116))]:
    l, r = edges(y, border)
    print(f'{name} y={y}：左框 x{l} {hx(a[y,l])}、右框 x{r} {hx(a[y,r])}，含框寬 {r - l + 1}px；不含框（內部）x{l+1}–{r-1} = {r - l - 1}px')
