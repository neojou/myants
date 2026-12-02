# test_night.py — #112 Δ(B−R)／B/R；#107 thinGain 改逐像素增益中位數，並加 N4 判定與 B/R 邊界
# 用法：python3 docs/screenshots/91-night-rim/test_night.py
import re, subprocess, sys, tempfile, unittest
from pathlib import Path

import numpy as np
from PIL import Image
from scipy.ndimage import binary_opening, binary_erosion

HERE = Path(__file__).resolve().parent
COPPER = HERE.parent / "86-copper"
NIGHT = HERE / "night.py"
MASK = COPPER / "k0_r1_copper_specimen.png"
K0 = COPPER / "k0_r1_copper_specimen-night.png"
IMG = COPPER / "pr_r1_copper_specimen-night.png"

ANT_BOX = (slice(420, 470), slice(505, 600))
GROUND = (slice(470, 500), slice(700, 740))


def run_night(mask, k0, img, beetle=False):
    cmd = [sys.executable, str(NIGHT), str(mask), str(k0)]
    if beetle:
        cmd.append("--beetle")
    cmd.append(str(img))
    return subprocess.check_output(cmd, text=True)


def lin(c):
    c = np.asarray(c, float) / 255.
    return np.where(c <= .04045, c / 12.92, ((c + .055) / 1.055) ** 2.4)


def L(c):
    return lin(c) @ [.2126, .7152, .0722]


def body_band(mask_img):
    gm = np.median(L(mask_img[GROUND]))
    m = L(mask_img[ANT_BOX]) < 0.5 * gm
    body = binary_opening(m, iterations=2, border_value=0)
    return body & ~binary_erosion(body, iterations=2, border_value=1)


class NightN4DeltaTests(unittest.TestCase):
    def test_copper_night_prints_delta_br_and_added_linear_br(self):
        out = run_night(MASK, K0, IMG)
        self.assertIn("litBand[n=130]", out)
        self.assertRegex(out, r"B-R=-10\.0")
        self.assertRegex(out, r"bandTop15 .*B-R=\+2\.0")
        self.assertRegex(
            out,
            r"Δ\(B[-−]R\)=\+9\.0",
            msg=f"missing Δ(B-R)=+9.0 in: {out}",
        )
        self.assertRegex(
            out,
            r"B/R=1\.13\d*",
            msg=f"missing B/R≈1.13 in: {out}",
        )
        self.assertRegex(out, r"N4 pass\s*$", msg=f"Copper night should end with N4 pass: {out}")


class NightThinGainTests(unittest.TestCase):
    def test_committed_night_ant_and_beetle_thingain_is_per_pixel_median(self):
        ant = run_night(
            HERE / "k0_r1_specimen.png",
            HERE / "k0_r1_specimen-night.png",
            HERE / "pr_r1_specimen-night.png",
        )
        self.assertRegex(
            ant,
            r"thinGain\(box\)=1\.000 \[n=109\] thinGainOld\(box\)=1\.000 thinLifted>1\.05=15/109 "
            r"thinGain\(wide\)=1\.000 \[n=111\] thinGainOld\(wide\)=1\.000 thinLifted>1\.05=15/111",
            msg=ant,
        )
        beetle = run_night(
            HERE / "k0_r1_specimen_beetle.png",
            HERE / "k0_r1_specimen-night_beetle.png",
            HERE / "pr_r1_specimen-night_beetle.png",
            beetle=True,
        )
        self.assertRegex(
            beetle,
            r"thinGain\(box\)=1\.000 \[n=41\] thinGainOld\(box\)=1\.000 thinLifted>1\.05=3/41 "
            r"thinGain\(wide\)=1\.000 \[n=167\] thinGainOld\(wide\)=1\.000 thinLifted>1\.05=3/167",
            msg=beetle,
        )

    def test_copper_night_thingain_is_per_pixel_median_not_ratio_of_medians(self):
        # #110 Copper 夜圖：新舊算法不同，可抓到 night.py 把 thinGain 改回舊比值。
        out = run_night(MASK, K0, IMG)
        self.assertRegex(
            out,
            r"thinGain\(box\)=1\.000 \[n=109\] thinGainOld\(box\)=1\.009 thinLifted>1\.05=14/109 "
            r"thinGain\(wide\)=1\.000 \[n=111\] thinGainOld\(wide\)=1\.011 thinLifted>1\.05=14/111",
            msg=out,
        )

    def test_partial_thin_lift_keeps_median_but_counts_lifted(self):
        # Artist #120：不到一半細結構被抬亮時 thinGain 仍 1.000，要靠 thinLifted 才看得到。
        mask = np.asarray(Image.open(HERE / "k0_r1_specimen.png").convert("RGB")).astype(float)
        k0 = np.asarray(Image.open(HERE / "k0_r1_specimen-night.png").convert("RGB")).astype(float)
        img = k0.copy()
        gm = np.median(L(mask[GROUND]))
        m = L(mask[ANT_BOX]) < 0.5 * gm
        body = binary_opening(m, iterations=2, border_value=0)
        thin = m & ~body
        ys, xs = np.where(thin)
        ys = ys + ANT_BOX[0].start
        xs = xs + ANT_BOX[1].start
        n = int(thin.sum())
        k = int(0.40 * n)
        img[ys[:k], xs[:k]] = np.minimum(255, img[ys[:k], xs[:k]] * 3)
        with tempfile.TemporaryDirectory() as td:
            tmp = Path(td) / "img.png"
            Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).save(tmp)
            out = run_night(HERE / "k0_r1_specimen.png", HERE / "k0_r1_specimen-night.png", tmp)
        self.assertRegex(out, r"thinGain\(box\)=1\.000", msg=out)
        self.assertRegex(out, rf"thinLifted>1\.05={k}/{n}\b", msg=out)

class NightAddedBrAndVerdictTests(unittest.TestCase):
    def _synth(self, tweak):
        mask = np.asarray(Image.open(HERE / "k0_r1_specimen.png").convert("RGB")).astype(float)
        k0 = np.asarray(Image.open(HERE / "k0_r1_specimen-night.png").convert("RGB")).astype(float)
        img = k0.copy()
        band = body_band(mask)
        ys, xs = np.where(band)
        # 映射回全圖座標
        ys = ys + ANT_BOX[0].start
        xs = xs + ANT_BOX[1].start
        tweak(img, ys, xs)
        with tempfile.TemporaryDirectory() as td:
            p = Path(td) / "img.png"
            Image.fromarray(np.clip(img, 0, 255).astype(np.uint8)).save(p)
            return run_night(HERE / "k0_r1_specimen.png", HERE / "k0_r1_specimen-night.png", p)

    def test_only_blue_added_prints_br_inf_and_n4_pass(self):
        def add_blue(img, ys, xs):
            img[ys, xs, 2] = np.minimum(255, img[ys, xs, 2] + 40)

        out = self._synth(add_blue)
        self.assertRegex(out, r"B/R=inf", msg=out)
        self.assertRegex(out, r"N4 pass\s*$", msg=out)

    def test_only_red_added_prints_br_zero_and_n4_fail(self):
        def add_red(img, ys, xs):
            img[ys, xs, 0] = np.minimum(255, img[ys, xs, 0] + 40)

        out = self._synth(add_red)
        self.assertRegex(out, r"B/R=0\.00", msg=out)
        self.assertRegex(out, r"N4 FAIL\s*$", msg=out)

    def test_negative_added_channel_is_marked_and_n4_fail(self):
        def subtract_red_add_blue(img, ys, xs):
            # 減紅會降低亮度；加綠／藍讓增益仍 >1.2，才能進入 litBand 看 B/R。
            img[ys, xs, 0] = np.maximum(0, img[ys, xs, 0] - 20)
            img[ys, xs, 1] = np.minimum(255, img[ys, xs, 1] + 40)
            img[ys, xs, 2] = np.minimum(255, img[ys, xs, 2] + 40)

        out = self._synth(subtract_red_add_blue)
        self.assertRegex(out, r"B/R=nan\(neg\)", msg=out)
        self.assertRegex(out, r"N4 FAIL\s*$", msg=out)

    def test_img_equals_k0_is_n4_fail(self):
        out = run_night(
            HERE / "k0_r1_specimen.png",
            HERE / "k0_r1_specimen-night.png",
            HERE / "k0_r1_specimen-night.png",
        )
        self.assertIn("litBand[n=0]", out)
        self.assertRegex(out, r"N4 FAIL\s*$", msg=out)


if __name__ == "__main__":
    unittest.main()
