# night.py — #91 夜間合格帶的附加項（Artist 審查 #105 §5；實作同 Artist /workspace/m105 的 thin.py、n4.py）
# 用法：python3 night.py MASK_NOON_K0.png NIGHT_K0.png [--beetle | --soldier] [--redhead] IMG.png ...
#   MASK＝同構圖、同 build 的正午 k=0 圖（幾何）；亮度比夜 k=0 與 IMG。
# 本體 body＝遮罩 binary_opening 2 次（去掉 ≤4px 細結構）；本體帶＝body − body 侵蝕 2px；細結構 thin＝遮罩 − body。
# 印：
#   thin  細結構逐像素增益中位數 thinGain（L_IMG/L_K0 的中位）與舊「中位數比值」thinGainOld（#107）：
#         另印 thinLifted>1.05=N/n（逐像素增益 >1.05 的像素數／總數；中位數對少於一半被抬亮不敏感）
#         contour 框（同 contour.py --body）與寬框（蟻 x500–600,y418–472；甲蟲 x590–700,y415–470，含觸角前端／大顎）
#   zone  頭前區域內對地 ≥3:1 的像素數（區域內全部像素，不限遮罩）：蟻 x571–581、y430–461（含兩端；numpy [430:462, 571:582]）；甲蟲 x590–616、y428–457（含兩端；numpy [428:458, 590:617]），不含頭殼前緣（#105 Artist 復審修正）；與夜 k0 比
#   N4    本體帶上增益 >1.2 的像素 RGB 中位數 B−R（絕對值，保留）；同像素「IMG − 同 build 夜 k0」的逐像素 Δ(B−R) 中位；加上的線性光總和 B/R（#112）；本體帶最亮 15% 的 RGB 中位數 B−R
#         加光紅分量＝0 且藍＞0 印 B/R=inf；任一 channel 加光為負印 B/R=nan(neg)（#119 Artist）。行尾印 N4 pass／N4 FAIL
#         （Δ(B−R) 中位 ≥0、B/R ≥1 或 inf、最亮 15% 絕對 B−R ≥0；n=0 或 nan 不過）。
#   --soldier（#127 兵蟻）：框換兵蟻框 x485–599、y420–465（numpy [420:466, 485:600]）；寬框 x480–600、y418–465
#   （numpy [418:466, 480:601]）；頭前區 x583–598、y428–458（numpy [428:459, 583:599]）。標籤印 soldier。
#   --redhead（#127，獨立旗標）：遮罩另外併入紅色頭殼（MASK 圖框內 R>1.8G 且 R>120，同 rim.py 瓢蟲殼判法）。
#   --soldier 不自動併入紅頭。--soldier 與 --beetle 同時出現時報錯（stderr，離開碼 2）。不加這些選項時行為不變。
import sys, numpy as np
from PIL import Image
from scipy.ndimage import binary_opening, binary_erosion

G = (slice(470, 500), slice(700, 740))


def lin(c):
    c = np.asarray(c, float) / 255.
    return np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)


def L(c):
    return lin(c) @ [.2126, .7152, .0722]


def ld(f):
    return np.asarray(Image.open(f).convert('RGB')).astype(float)


def thin_gains(li, lb, thin):
    if not np.any(thin):
        return float('nan'), float('nan')
    old = float(np.median(li[thin]) / np.median(lb[thin]))
    ok = thin & (lb > 0)
    new = float(np.median(li[ok] / lb[ok])) if np.any(ok) else float('nan')
    return new, old


def thin_lifted(li, lb, thin, thresh=1.05):
    n = int(np.sum(thin))
    ok = thin & (lb > 0)
    lifted = int(np.sum((li[ok] / lb[ok]) > thresh)) if np.any(ok) else 0
    return lifted, n


def format_added_br(s):
    # s：抬亮像素上「IMG − k0」線性光總和 (R, G, B)。回傳 (列印字串, 是否過 B/R≥1)。
    if s[0] < 0 or s[1] < 0 or s[2] < 0:
        return 'nan(neg)', False
    if s[0] == 0:
        if s[2] > 0:
            return 'inf', True
        return 'nan', False
    ratio = float(s[2] / s[0])
    return f"{ratio:.2f}", ratio >= 1


def n4_ok(n_up, dbr_med, br_ok, top15_br):
    if n_up == 0 or not np.isfinite(dbr_med) or not np.isfinite(top15_br):
        return False
    return dbr_med >= 0 and br_ok and top15_br >= 0


def main(argv):
    a = list(argv)
    beetle = '--beetle' in a
    soldier = '--soldier' in a
    redhead = '--redhead' in a
    if soldier and beetle:
        print('night.py: --soldier 與 --beetle 不能同時使用', file=sys.stderr)
        sys.exit(2)
    a = [x for x in a if x not in ('--beetle', '--soldier', '--redhead')]
    if soldier:
        box = (slice(420, 466), slice(485, 600))
        wide = (slice(418, 466), slice(480, 601))
        zone = (slice(428, 459), slice(583, 599))
    else:
        box = (slice(422, 462), slice(615, 695)) if beetle else (slice(420, 470), slice(505, 600))
        wide = (slice(415, 470), slice(590, 700)) if beetle else (slice(418, 472), slice(500, 600))
        zone = (slice(428, 458), slice(590, 617)) if beetle else (slice(430, 462), slice(571, 582))
    M, K = ld(a[0]), ld(a[1])
    gm = np.median(L(M[G]))

    def parts(b):
        mask = L(M[b]) < 0.5 * gm
        if redhead:
            rb = M[b]
            mask = mask | ((rb[..., 0] > 1.8 * rb[..., 1]) & (rb[..., 0] > 120))
        body = binary_opening(mask, iterations=2, border_value=0)
        return mask, body

    def ge3(img):
        g = np.median(L(img[G]))
        return int((((L(img[zone]) + .05) / (g + .05)) >= 3).sum())

    mask, body = parts(box)
    band = body & ~binary_erosion(body, iterations=2, border_value=1)
    wmask, wbody = parts(wide)
    wthin = wmask & ~wbody
    thin = mask & ~body
    lk, lkw = L(K[box]), L(K[wide])
    kr = K[box]
    for f in a[2:]:
        P = ld(f)
        lp, lpw, rgb = L(P[box]), L(P[wide]), P[box]
        up = band & (lp > 1.2 * lk)
        u = np.median(rgb[up], 0) if up.sum() else np.full(3, np.nan)
        if up.sum():
            d = rgb[up] - kr[up]
            dbr_med = float(np.median(d[:, 2] - d[:, 0]))
            s = (lin(rgb[up]) - lin(kr[up])).sum(0)
            br_txt, br_ok = format_added_br(s)
        else:
            dbr_med = float('nan')
            br_txt, br_ok = 'nan', False
        v = lp[band]
        t = np.median(rgb[band][v >= np.percentile(v, 85)], 0)
        top15_br = t[2] - t[0]
        tg, tgo = thin_gains(lp, lk, thin)
        tgw, tgow = thin_gains(lpw, lkw, wthin)
        lift, ln = thin_lifted(lp, lk, thin)
        liftw, lnw = thin_lifted(lpw, lkw, wthin)
        verdict = "N4 pass" if n4_ok(up.sum(), dbr_med, br_ok, top15_br) else "N4 FAIL"
        print(f"{f}: {'soldier' if soldier else ('beetle' if beetle else 'ant')} "
              f"thinGain(box)={tg:.3f} [n={thin.sum()}] thinGainOld(box)={tgo:.3f} thinLifted>1.05={lift}/{ln} "
              f"thinGain(wide)={tgw:.3f} [n={wthin.sum()}] thinGainOld(wide)={tgow:.3f} thinLifted>1.05={liftw}/{lnw} | "
              f"zone>=3:1 {ge3(P)} (k0 {ge3(K)}) | "
              f"N4 litBand[n={up.sum()}] RGB={u.round(1)} B-R={u[2] - u[0]:+.1f} "
              f"Δ(B-R)={dbr_med:+.1f} B/R={br_txt}; "
              f"bandTop15 RGB={t.round(1)} B-R={top15_br:+.1f} {verdict}")


if __name__ == '__main__':
    main(sys.argv[1:])
