#!/usr/bin/env python3
"""#136 A 修訂：H4／H5 緊排量測。用法：python3 tight136.py <資料夾> [檔名前綴，預設全部]

沿用 measure136.py 的卡片外框、文字列、字形段、標籤／數值分界（亮像素 max(R,G,B) > 110，headless 1×，px＝dp）。
空白 px ＝ 左緣 − 右緣 − 1。數字串：相鄰字形段間隔 <= 3px 併為一個數字串（數字內部筆畫不算分隔）。
族群列（第 2 列）數值段：第一個數字串＝總數；其後第一個段為「(」；最後一段為「)」。
兩殖民地：「(」後的數字串＝A；「)」前的數字串＝B；A 與 B 之間的段＝分隔詞（對／vs／対／gegen）。
單一殖民地：「(」後依序為 工、:、w、兵、:、s；取最後一個數字串的右緣到「)」。
蟻后年齡列（最後一列）：第一個數字串＝分鐘；其後第一段＝分單位；秒為兩位數字串；最後一段＝秒單位。
半形空格寬：Fira Sans 15pt 空白前進量 0.265 × 15 ＝ 3.98dp；門檻 ＝ 3.98 + 2 ＝ 5.97dp（無條件進位為 6dp 亦可，此處用 5.98）。
"""
import sys, os, glob
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from measure136 import measure

SPACE = 0.265 * 15
LIMIT = SPACE + 2

def gap(r, l):
    return l - r - 1

def group_digits(segs, start, end):
    """group segments[start:end] into runs where consecutive segments are <=3px apart"""
    out = []
    for l, r in segs[start:end]:
        if out and l - out[-1][1] - 1 <= 3:
            out[-1][1] = r
        else:
            out.append([l, r])
    return [tuple(t) for t in out]

def report(path):
    m = measure(path)
    name = os.path.basename(path)
    cx0, cx1, cy0, cy1 = m['card']
    o = [f"== {name}", f"card x {cx0}-{cx1} (w {cx1-cx0+1}); lines {m['nlines']}; value left per line {list(map(int, m['value_left']))}"]
    pop = m['lines'][1]
    # total number
    i = 0
    tot_r = pop[0][1]
    while i + 1 < len(pop) and pop[i + 1][0] - pop[i][1] - 1 <= 3 and pop[i + 1][1] - pop[i + 1][0] + 1 > 4:
        i += 1; tot_r = pop[i][1]
    op = pop[i + 1]; cl = pop[-1]
    o.append(f"  pop: total ends {tot_r}; '(' {op[0]}-{op[1]}; ')' {cl[0]}-{cl[1]}; 總數->'(' 空白 {gap(tot_r, op[0])}")
    inside = pop[i + 2:-1]
    if '1col' in name:
        last_digit_r = inside[-1][1]
        o.append(f"  pop single: inside " + ' '.join(f'{l}-{r}' for l, r in inside) + f"; 最後數字->')' 空白 {gap(last_digit_r, cl[0])}; '('->下一字形 {gap(op[1], inside[0][0])}")
    else:
        # A digits: from start until a gap > 3
        j = 0; a_r = inside[0][1]
        while j + 1 < len(inside) and inside[j + 1][0] - inside[j][1] - 1 <= 3:
            j += 1; a_r = inside[j][1]
        # B digits: from end backwards
        k = len(inside) - 1; b_l = inside[-1][0]
        while k - 1 >= 0 and inside[k][0] - inside[k - 1][1] - 1 <= 3:
            k -= 1; b_l = inside[k][0]
        sep = inside[j + 1:k]
        sep_l, sep_r = sep[0][0], sep[-1][1]
        before, after = gap(a_r, sep_l), gap(sep_r, b_l)
        o.append(f"  pop split: A ends {a_r}; sep {sep_l}-{sep_r}; B starts {b_l}; '('->A {gap(op[1], inside[0][0])}; A->分隔詞 {before}; 分隔詞->B {after}; 前後差 {abs(before-after)}; B->')' {gap(inside[-1][1], cl[0])}")
    q = m['lines'][-1]
    # 分鐘數字：只併入寬 <= 8px 且間隔 <= 3px 的段（數字）；單位字「m」「分」「min」較寬，不併入。
    i = 0; min_r = q[0][1]
    while i + 1 < len(q) and q[i + 1][0] - q[i][1] - 1 <= 3 and q[i + 1][1] - q[i + 1][0] + 1 <= 8:
        i += 1; min_r = q[i][1]
    unit = q[i + 1]
    o.append("  queen: " + ' '.join(f'{l}-{r}' for l, r in q) + f"; 分鐘->分單位 空白 {gap(min_r, unit[0])}; 秒->秒單位 空白 {gap(q[-2][1], q[-1][0])}")
    return '\n'.join(o)

if __name__ == '__main__':
    d = sys.argv[1]; pre = sys.argv[2] if len(sys.argv) > 2 else ''
    print(f"半形空格寬 {SPACE:.2f}dp；H5 緊排門檻 <= {LIMIT:.2f}dp")
    for p in sorted(glob.glob(os.path.join(d, pre + '*.png'))):
        try:
            print(report(p))
        except Exception as e:
            print(f"== {os.path.basename(p)}: 無法量測（{e}）")
