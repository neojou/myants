#!/usr/bin/env python3
"""#136 括號內（H5）、蟻后年齡單位、H4 固定位置。用法：python3 paren136.py <shots 資料夾>
沿用 measure136.py 的卡片、文字列、字形段與標籤／數值分界（空白 px ＝ 左緣 − 右緣 − 1）。
族群列（第 2 列）數值段：總數… 之後第一個寬 <=4px 的段是「(」，最後一段是「)」。
兩殖民地：「(」後面接 A 的數字（相鄰數字段間隔 <=3px 併為一個數字串），接著是分隔詞（對／vs／対／gegen，可有多段），再接 B 的數字，最後「)」。
單一殖民地：「(」後為 工:w 兵:s。
"""
import sys, os, glob
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from measure136 import measure

def group(segs):
    out = []
    for l, r in segs:
        if out and l - out[-1][1] - 1 <= 3:
            out[-1][1] = r
        else:
            out.append([l, r])
    return [tuple(t) for t in out]

def gap(a_right, b_left):
    return b_left - a_right - 1

def report(path):
    m = measure(path)
    name = os.path.basename(path)
    pop = m['lines'][1]
    i_open = next(i for i, (l, r) in enumerate(pop) if r - l + 1 <= 4 and i > 0)
    op = pop[i_open]; cl = pop[-1]
    inside = pop[i_open + 1:-1]
    s = [f"== {name}: card w {m['card'][1]-m['card'][0]+1}; total {pop[0][0]}-{pop[i_open-1][1]}; '(' {op[0]}-{op[1]}; ')' {cl[0]}-{cl[1]}"]
    s.append(f"   '(' -> next glyph: {gap(op[1], inside[0][0])} px; last glyph -> ')': {gap(inside[-1][1], cl[0])} px")
    if '1col' not in name:
        # A digits: segments right after '(' until a gap > 3
        g = group(inside)
        # g: [A, sep..., B] but separator glyphs may merge; print grouped
        s.append("   grouped inside: " + ' '.join(f'{l}-{r}' for l, r in g))
        A = g[0]; B = g[-1]; sep_l = g[1][0]; sep_r = g[-2][1]
        before = gap(A[1], sep_l); after = gap(sep_r, B[0])
        s.append(f"   A {A}; sep {sep_l}-{sep_r}; B {B}; sep 前空白 {before} px, 後空白 {after} px, 差 {abs(before-after)}")
        s.append(f"   digit advance check: '(' width {op[1]-op[0]+1}")
    else:
        s.append("   inside: " + ' '.join(f'{l}-{r}' for l, r in inside))
    q = m['lines'][-1]
    s.append("   queen value segments: " + ' '.join(f'{l}-{r}' for l, r in q))
    return '\n'.join(s)

if __name__ == '__main__':
    d = sys.argv[1]
    for p in sorted(glob.glob(os.path.join(d, 'pr_*.png'))):
        print(report(p))
