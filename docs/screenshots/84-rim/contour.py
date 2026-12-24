# contour.py — #84 輪廓對比（MEASURE.md §4）：同構圖、同 seed 的 k=0 圖與開啟可讀性層的圖逐框比較。
# 用法：python3 contour.py K0.png [--beetle | --soldier] [--redhead] [--r N] [--mask MASK.png] [--body] IMG.png ...
#   --mask（#91 夜間用）：遮罩與輪廓帶改由 MASK.png（同構圖的正午 k=0 圖）決定，亮度仍比 K0 與 IMG。
#   夜間地面太暗（L≈0.012），「L < 0.5×地面」在夜圖上選不到蟲體像素（遮罩為空），所以夜間要借正午 k=0 的幾何。
#   構圖凍結（#83：specimen 與 specimen-night 相機、蟲位、姿勢相同），兩張的剪影像素位置一致。不加 --mask 時行為不變。
#   --body（#91 Artist §5、#102 夜間正式帶）：遮罩先 binary_opening 2 次去掉 ≤4px 細結構（腳、觸角、大顎、框角他物），
#   輪廓帶＝本體 − 本體侵蝕 r px，內部＝本體侵蝕 r px（同 Artist nband.py）。另印細結構（遮罩 − 本體）的逐像素增益中位數 thinGain（L_IMG/L_K0 的中位）、舊的「中位數比值」thinGainOld，以及 thinLifted>1.05=N/n（逐像素增益 >1.05 的像素數／總數；中位數對少於一半被抬亮不敏感，#107 Artist）。
#   不加 --body 時行為不變。
#   specimen 圖量蟻（框 x505–600、y420–470）；--beetle 圖量甲蟲（框 x615–695、y422–462）。
#   --soldier（#127 兵蟻）：框換兵蟻框 x485–599、y420–465（numpy [420:466, 485:600]），其餘算法不變；標籤印 soldier。
#   --redhead（#127，獨立旗標）：遮罩另外併入紅色頭殼（同 rim.py 瓢蟲殼判法：遮罩圖框內 R>1.8G 且 R>120），
#   之後的 opening／侵蝕照舊。--soldier 不自動併入紅頭（Artist #125 的 night.py、rim.py 數字是標準遮罩）。
#   --soldier 與 --beetle 同時出現時報錯（stderr，離開碼 2）。不加這些選項時行為不變。
# 遮罩：k=0 圖固定框內 L < 0.5 × k=0 地面中位 L（地面框 x700–740、y470–500）。只由 k=0 圖決定，兩張圖用同一組像素。
# 輪廓帶 edge = 遮罩 − 遮罩侵蝕 r px（預設 r=2；框邊視為遮罩內，不算輪廓）；本體內部 interior = 侵蝕後的遮罩。
# L = WCAG 相對亮度（sRGB→線性，0.2126R+0.7152G+0.0722B），與 79-chitin/measure.py 相同。
# edgeGain     = median(L_IMG[edge])     / median(L_K0[edge])      — k=0 時 ≈1.000，加強時應單調上升
# interiorGain = median(L_IMG[interior]) / median(L_K0[interior])  — 須 ≤1.01、期望 1.000（見 ART_DIRECTION §6.8 附註，#110）
# 另印 mean 增益，以及 |ΔL|>0.002 的像素落在輪廓帶的比例（changedInEdge%），供 Artist 校準參考。
import sys
import numpy as np
from PIL import Image
from scipy.ndimage import binary_erosion, binary_opening

ANT = (slice(420, 470), slice(505, 600))
BEETLE = (slice(422, 462), slice(615, 695))
SOLDIER = (slice(420, 466), slice(485, 600))
GROUND = (slice(470, 500), slice(700, 740))


def thin_gains(li, lb, thin):
    # thinGain = 逐像素 L_IMG/L_K0 的中位數；thinGainOld = 中位數的比值（#107 前）。
    if not np.any(thin):
        return float('nan'), float('nan')
    old = float(np.median(li[thin]) / np.median(lb[thin]))
    ok = thin & (lb > 0)
    new = float(np.median(li[ok] / lb[ok])) if np.any(ok) else float('nan')
    return new, old


def thin_lifted(li, lb, thin, thresh=1.05):
    # 逐像素增益 > thresh 的像素數／細結構總數（L_K0=0 的像素不計入分子）。
    n = int(np.sum(thin))
    ok = thin & (lb > 0)
    lifted = int(np.sum((li[ok] / lb[ok]) > thresh)) if np.any(ok) else 0
    return lifted, n


def lum(c):
    c = np.asarray(c, float) / 255.0
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    return c @ [0.2126, 0.7152, 0.0722]


def load(f):
    return np.asarray(Image.open(f).convert('RGB')).astype(float)


def red_head(rgb):
    # 紅色頭殼（同 rim.py 瓢蟲殼判法）。
    return (rgb[..., 0] > 1.8 * rgb[..., 1]) & (rgb[..., 0] > 120)


def bands(k0, box, r, ref=None, body=False, redhead=False):
    lb = lum(k0[box])
    ref = k0 if ref is None else ref
    mask = lum(ref[box]) < 0.5 * np.median(lum(ref[GROUND]))
    if redhead:
        mask = mask | red_head(ref[box])
    if not body:
        inner = binary_erosion(mask, iterations=r, border_value=1)
        return lb, mask & ~inner, inner, None
    core = binary_opening(mask, iterations=2, border_value=0)
    inner = binary_erosion(core, iterations=r, border_value=1)
    return lb, core & ~inner, inner, mask & ~core


def gains(k0, img, box, r, ref=None, body=False, redhead=False):
    lb, edge, inner, thin = bands(k0, box, r, ref, body, redhead)
    li = lum(img[box])
    changed = np.abs(li - lb) > 0.002
    extra = {}
    if thin is not None:
        new, old = thin_gains(li, lb, thin)
        lifted, nthin = thin_lifted(li, lb, thin)
        extra = dict(thinPx=int(thin.sum()), thinGain=new, thinGainOld=old, thinLifted=lifted, thinN=nthin)
    return extra | dict(
        edgePx=int(edge.sum()), innerPx=int(inner.sum()),
        edgeGain=np.median(li[edge]) / np.median(lb[edge]),
        interiorGain=np.median(li[inner]) / np.median(lb[inner]),
        edgeMeanGain=li[edge].mean() / lb[edge].mean(),
        interiorMeanGain=li[inner].mean() / lb[inner].mean(),
        changedInEdge=(changed & edge).sum() / max(changed.sum(), 1) * 100,
    )


def main(argv):
    beetle = '--beetle' in argv
    soldier = '--soldier' in argv
    redhead = '--redhead' in argv
    if soldier and beetle:
        print('contour.py: --soldier 與 --beetle 不能同時使用', file=sys.stderr)
        sys.exit(2)
    argv = [a for a in argv if a not in ('--beetle', '--soldier', '--redhead')]
    r = 2
    if '--r' in argv:
        i = argv.index('--r')
        r = int(argv[i + 1])
        del argv[i:i + 2]
    ref = None
    if '--mask' in argv:
        i = argv.index('--mask')
        ref = load(argv[i + 1])
        del argv[i:i + 2]
    body = '--body' in argv
    argv = [a for a in argv if a != '--body']
    k0 = load(argv[0])
    box = SOLDIER if soldier else (BEETLE if beetle else ANT)
    label = 'soldier' if soldier else ('beetle' if beetle else 'ant')
    for f in argv[1:]:
        g = gains(k0, load(f), box, r, ref, body, redhead)
        tag = (f" body thinPx={g['thinPx']} thinGain={g['thinGain']:.3f} thinGainOld={g['thinGainOld']:.3f} "
               f"thinLifted>1.05={g['thinLifted']}/{g['thinN']}") if body else ''
        print(f"{f}: {label} r={r}{tag} edgePx={g['edgePx']} innerPx={g['innerPx']} "
              f"edgeGain={g['edgeGain']:.3f} interiorGain={g['interiorGain']:.3f} "
              f"edgeMeanGain={g['edgeMeanGain']:.3f} interiorMeanGain={g['interiorMeanGain']:.3f} "
              f"changedInEdge%={g['changedInEdge']:.1f}")


if __name__ == '__main__':
    main(sys.argv[1:])
