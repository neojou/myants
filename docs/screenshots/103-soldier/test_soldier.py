# test_soldier.py — #127：contour.py、night.py、rim.py、measure.py 的 --soldier／--redhead 選項
# 用法：python3 docs/screenshots/103-soldier/test_soldier.py
# 數字為 Artist 對 #125 的實測值(headless)（https://github.com/neojou/myants/pull/125#pullrequestreview-6154048526），
# 圖檔：本目錄 pr_r1_soldier_specimen*.png 與 k0_soldier_specimen*.png（Artist k0，來源見 README）。
import re
import subprocess
import sys
import tempfile
import unittest
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
SHOTS = HERE.parent
CONTOUR = SHOTS / "84-rim" / "contour.py"
RIM84 = SHOTS / "84-rim" / "rim.py"
NIGHT = SHOTS / "91-night-rim" / "night.py"
RIM91 = SHOTS / "91-night-rim" / "rim.py"
MEASURE = SHOTS / "79-chitin" / "measure.py"
RIM84_DIR = SHOTS / "84-rim"
NIGHT_DIR = SHOTS / "91-night-rim"

K0 = HERE / "k0_soldier_specimen.png"
K0N = HERE / "k0_soldier_specimen-night.png"
DAY = HERE / "pr_r1_soldier_specimen.png"
NIGHTIMG = HERE / "pr_r1_soldier_specimen-night.png"


def run(script, *args):
    p = subprocess.run([sys.executable, str(script), *map(str, args)], capture_output=True, text=True)
    return p


def ok(tc, script, *args):
    p = run(script, *args)
    tc.assertEqual(p.returncode, 0, msg=p.stdout + p.stderr)
    return p.stdout


def nums(pattern, out):
    m = re.search(pattern, out)
    return m.groups() if m else None


class SoldierContourTests(unittest.TestCase):
    def test_noon_soldier_body_uses_soldier_box_standard_mask(self):
        out = ok(self, CONTOUR, K0, "--soldier", "--body", DAY)
        self.assertEqual(
            nums(r"thinPx=(\d+) thinGain=([\d.]+).*edgePx=(\d+) innerPx=(\d+) edgeGain=([\d.]+) interiorGain=([\d.]+).*interiorMeanGain=([\d.]+)", out),
            ("211", "1.000", "276", "355", "1.188", "1.000", "1.007"), msg=out)

    def test_noon_soldier_body_redhead_merges_red_head(self):
        out = ok(self, CONTOUR, K0, "--soldier", "--body", "--redhead", DAY)
        self.assertEqual(
            nums(r"thinPx=(\d+) thinGain=([\d.]+).*edgePx=(\d+) innerPx=(\d+) edgeGain=([\d.]+) interiorGain=([\d.]+).*interiorMeanGain=([\d.]+)", out),
            ("180", "1.000", "324", "555", "1.112", "1.000", "1.003"), msg=out)

    def test_night_soldier_body_standard_mask(self):
        out = ok(self, CONTOUR, K0N, "--soldier", "--mask", K0, "--body", NIGHTIMG)
        self.assertEqual(
            nums(r"thinGainOld=([\d.]+).*edgeGain=([\d.]+) interiorGain=([\d.]+).*interiorMeanGain=([\d.]+)", out),
            ("1.003", "2.554", "1.145", "1.375"), msg=out)

    def test_night_soldier_body_redhead(self):
        out = ok(self, CONTOUR, K0N, "--soldier", "--mask", K0, "--body", "--redhead", NIGHTIMG)
        self.assertEqual(
            nums(r"thinGainOld=([\d.]+).*edgeGain=([\d.]+) interiorGain=([\d.]+).*interiorMeanGain=([\d.]+)", out),
            ("1.009", "3.257", "1.419", "1.209"), msg=out)

    def test_redhead_flag_order_does_not_matter(self):
        a = ok(self, CONTOUR, "--redhead", K0, "--body", "--soldier", DAY)
        b = ok(self, CONTOUR, K0, "--soldier", "--body", "--redhead", DAY)
        self.assertEqual(a, b)


class SoldierNightTests(unittest.TestCase):
    def test_night_soldier_box_zone_and_n4(self):
        out = ok(self, NIGHT, K0, K0N, "--soldier", NIGHTIMG)
        # Artist 的 night_soldier.py 是 #107 之前的版本，印的是「中位數比值」；現行 night.py 把它印在 thinGainOld。
        self.assertRegex(out, r"thinGain\(box\)=[\d.]+ \[n=211\] thinGainOld\(box\)=1\.003", msg=out)
        self.assertRegex(out, r"thinGain\(wide\)=[\d.]+ \[n=211\] thinGainOld\(wide\)=1\.003", msg=out)
        self.assertRegex(out, r"zone>=3:1 0 \(k0 0\)", msg=out)
        self.assertRegex(out, r"Δ\(B-R\)=\+12\.5 B/R=1\.13", msg=out)
        self.assertRegex(out, r"bandTop15 .*B-R=-2\.0", msg=out)

    def test_night_soldier_wide_box_excludes_rows_below_465(self):
        # 兵蟻寬框 y418–465；工蟻寬框 y418–472。把 y468 的一個孤立像素塗暗：
        # 孤立點會被 opening 去掉而算細結構，落在工蟻寬框內、兵蟻寬框外。
        base = ok(self, NIGHT, K0, K0N, "--soldier", NIGHTIMG)
        n0 = int(re.search(r"thinGain\(wide\)=[\d.]+ \[n=(\d+)\]", base).group(1))
        k0 = np.asarray(Image.open(K0).convert("RGB")).copy()
        k0[468, 550] = [0, 0, 0]
        with tempfile.TemporaryDirectory() as td:
            p = Path(td) / "k0.png"
            Image.fromarray(k0).save(p)
            soldier = ok(self, NIGHT, p, K0N, "--soldier", NIGHTIMG)
            worker = ok(self, NIGHT, p, K0N, NIGHTIMG)
        ns = int(re.search(r"thinGain\(wide\)=[\d.]+ \[n=(\d+)\]", soldier).group(1))
        nw = int(re.search(r"thinGain\(wide\)=[\d.]+ \[n=(\d+)\]", worker).group(1))
        self.assertEqual(ns, n0, msg=soldier)
        self.assertGreater(nw, 0)
        base_w = ok(self, NIGHT, K0, K0N, NIGHTIMG)
        nw0 = int(re.search(r"thinGain\(wide\)=[\d.]+ \[n=(\d+)\]", base_w).group(1))
        self.assertEqual(nw, nw0 + 1, msg=worker)

    def test_night_soldier_wide_box_includes_x480_to_484(self):
        # 兵蟻寬框 x480–600；工蟻寬框 x500–600。在 x482、y440 塗一個孤立暗點，兵蟻寬框細結構數 +1。
        base = ok(self, NIGHT, K0, K0N, "--soldier", NIGHTIMG)
        n0 = int(re.search(r"thinGain\(wide\)=[\d.]+ \[n=(\d+)\]", base).group(1))
        k0 = np.asarray(Image.open(K0).convert("RGB")).copy()
        k0[440, 482] = [0, 0, 0]
        with tempfile.TemporaryDirectory() as td:
            p = Path(td) / "k0.png"
            Image.fromarray(k0).save(p)
            soldier = ok(self, NIGHT, p, K0N, "--soldier", NIGHTIMG)
        ns = int(re.search(r"thinGain\(wide\)=[\d.]+ \[n=(\d+)\]", soldier).group(1))
        self.assertEqual(ns, n0 + 1, msg=soldier)

    def test_night_soldier_zone_is_x583_598_y428_458(self):
        # 在兵蟻頭前區內（x590,y440）把夜圖塗白：對地 ≥3:1 應 +1；塗在工蟻頭前區（x575,y440，兵蟻頭殼內）不應增加。
        img = np.asarray(Image.open(NIGHTIMG).convert("RGB")).copy()
        inside = img.copy(); inside[440, 590] = [255, 255, 255]
        outside = img.copy(); outside[440, 575] = [255, 255, 255]
        with tempfile.TemporaryDirectory() as td:
            pi, po = Path(td) / "in.png", Path(td) / "out.png"
            Image.fromarray(inside).save(pi)
            Image.fromarray(outside).save(po)
            oi = ok(self, NIGHT, K0, K0N, "--soldier", pi)
            oo = ok(self, NIGHT, K0, K0N, "--soldier", po)
        self.assertRegex(oi, r"zone>=3:1 1 \(k0 0\)", msg=oi)
        self.assertRegex(oo, r"zone>=3:1 0 \(k0 0\)", msg=oo)

    def test_night_soldier_redhead_merges_red_head(self):
        out = ok(self, NIGHT, K0, K0N, "--soldier", "--redhead", NIGHTIMG)
        self.assertRegex(out, r"thinGain\(box\)=[\d.]+ \[n=180\] thinGainOld\(box\)=1\.009", msg=out)


class SoldierRimTests(unittest.TestCase):
    def test_rim_soldier_noon(self):
        for rim in (RIM84, RIM91):
            out = ok(self, rim, K0, "--soldier", DAY)
            self.assertRegex(out, r"px=842 ", msg=out)
            self.assertRegex(out, r"core/gnd=4\.98 ", msg=out)
            self.assertRegex(out, r"hot%=0\.0 ", msg=out)
            self.assertRegex(out, r"shell/gnd=1\.62 ", msg=out)

    def test_rim_soldier_night(self):
        for rim in (RIM84, RIM91):
            out = ok(self, rim, K0, "--soldier", NIGHTIMG)
            self.assertRegex(out, r"px=842 ", msg=out)
            self.assertRegex(out, r"core/gnd=1\.04 ", msg=out)
            self.assertRegex(out, r"hot%=76\.4 ", msg=out)


class SoldierMeasureTests(unittest.TestCase):
    def test_measure_soldier_d1_and_d2(self):
        for r in ("r1", "r2"):
            out = ok(self, MEASURE, "--soldier", HERE / f"pr_{r}_soldier_specimen.png")
            self.assertRegex(out, r"D1=4\.46 .*D2=3\.36", msg=out)


class SoldierBeetleConflictTests(unittest.TestCase):
    def test_soldier_and_beetle_is_an_error(self):
        cases = [
            (CONTOUR, [K0, "--soldier", "--beetle", "--body", DAY]),
            (CONTOUR, [K0, "--beetle", "--soldier", DAY]),
            (NIGHT, [K0, K0N, "--soldier", "--beetle", NIGHTIMG]),
            (RIM84, [K0, "--soldier", "--beetle", DAY]),
            (RIM91, [K0, "--beetle", "--soldier", DAY]),
            (MEASURE, ["--soldier", "--beetle", DAY]),
        ]
        for script, args in cases:
            p = run(script, *args)
            self.assertNotEqual(p.returncode, 0, msg=f"{script.name} {args}: {p.stdout}")
            self.assertEqual(p.stdout, "", msg=f"{script.name} should not print measurements")
            self.assertIn("--soldier", p.stderr, msg=p.stderr)
            self.assertIn("--beetle", p.stderr, msg=p.stderr)


class NoOptionUnchangedTests(unittest.TestCase):
    # origin/main 2e7733d 實跑的完整輸出（不帶 --soldier／--redhead）。
    def fields(self, out):
        return out.split(": ", 1)[1] if ": " in out else out.split(" ", 1)[1]

    def test_worker_and_beetle_outputs_unchanged(self):
        cases = [
            (CONTOUR, [RIM84_DIR / "k0_r1_specimen.png", "--body", RIM84_DIR / "pr_r1_specimen.png"],
             "ant r=2 body thinPx=109 thinGain=1.000 thinGainOld=1.000 thinLifted>1.05=10/109 edgePx=172 innerPx=121 edgeGain=1.237 interiorGain=1.000 edgeMeanGain=1.243 interiorMeanGain=1.001 changedInEdge%=87.0\n"),
            (CONTOUR, [RIM84_DIR / "k0_r1_specimen_beetle.png", "--beetle", "--body", RIM84_DIR / "pr_r1_specimen_beetle.png"],
             "beetle r=2 body thinPx=41 thinGain=1.000 thinGainOld=1.084 thinLifted>1.05=7/41 edgePx=273 innerPx=1878 edgeGain=1.105 interiorGain=1.000 edgeMeanGain=1.136 interiorMeanGain=1.018 changedInEdge%=41.4\n"),
            (NIGHT, [NIGHT_DIR / "k0_r1_specimen.png", NIGHT_DIR / "k0_r1_specimen-night.png", NIGHT_DIR / "pr_r1_specimen-night.png"],
             "ant thinGain(box)=1.000 [n=109] thinGainOld(box)=1.000 thinLifted>1.05=15/109 thinGain(wide)=1.000 [n=111] thinGainOld(wide)=1.000 thinLifted>1.05=15/111 | zone>=3:1 1 (k0 1) | N4 litBand[n=135] RGB=[47. 48. 53.] B-R=+6.0 Δ(B-R)=+5.0 B/R=1.31; bandTop15 RGB=[ 99.  101.5 110.5] B-R=+11.5 N4 pass\n"),
            (NIGHT, [NIGHT_DIR / "k0_r1_specimen_beetle.png", NIGHT_DIR / "k0_r1_specimen-night_beetle.png", "--beetle",
                     NIGHT_DIR / "pr_r1_specimen-night_beetle.png"],
             "beetle thinGain(box)=1.000 [n=41] thinGainOld(box)=1.000 thinLifted>1.05=3/41 thinGain(wide)=1.000 [n=167] thinGainOld(wide)=1.000 thinLifted>1.05=3/167 | zone>=3:1 0 (k0 0) | N4 litBand[n=161] RGB=[82. 80. 84.] B-R=+2.0 Δ(B-R)=+13.0 B/R=1.22; bandTop15 RGB=[118. 114. 120.] B-R=+2.0 N4 pass\n"),
            (MEASURE, [HERE / "pr_r1_soldier_specimen.png"],
             "ant [71 41 26] gnd [169 148 116] D1=4.48 shell [207  49  47] spot [33 29 28] D2=3.29\n"),
            (MEASURE, [RIM84_DIR / "pr_r1_specimen.png"],
             "ant [50 49 48] gnd [171 149 117] D1=4.51 shell [208  49  47] spot [33 29 28] D2=3.31\n"),
        ]
        for script, args, want in cases:
            out = ok(self, script, *args)
            self.assertEqual(self.fields(out), want, msg=f"{script.name}: {out}")

    def test_rim_worker_and_beetle_outputs_unchanged(self):
        cases = [
            (RIM84, [RIM84_DIR / "pr_r1_specimen.png", RIM84_DIR / "pr_r1_specimen.png"],
             "px=402 gndRGB=[165 142 109] B/R=0.661 gndL=0.2845 core=0.0129 mid=0.0214 rim=0.1006 | core/gnd=5.32 rim/gnd=2.22 S=7.78 hot%=0.0 edge3%=0.0 | shell/gnd=1.62 shellrim/gnd=1.26\n"),
            (RIM91, [RIM84_DIR / "pr_r1_specimen.png", RIM84_DIR / "pr_r1_specimen.png"],
             "px=402 gndRGB=[165 142 109] B/R=0.661 gndL=0.2845 core=0.0129 mid=0.0214 rim=0.1006 | core/gnd=5.32 rim/gnd=2.22 S=7.78 hot%=0.0 edge3%=0.0 | top15RGB=[92. 89. 83.] B>=R=False | shell/gnd=1.62 shellrim/gnd=1.26\n"),
            (RIM84, [RIM84_DIR / "k0_r1_specimen_beetle.png", "--beetle", NIGHT_DIR / "pr_r1_specimen_beetle.png"],
             "px=2192 gndRGB=[165 142 109] B/R=0.661 gndL=0.2845 core=0.0204 mid=0.0419 rim=0.0991 | core/gnd=4.75 rim/gnd=2.24 S=4.87 hot%=0.0 edge3%=0.0\n"),
            (RIM84, [K0, DAY], None),
        ]
        for script, args, want in cases:
            out = ok(self, script, *args)
            if want is None:
                self.assertIn("px=757 ", out)
            else:
                self.assertEqual(out.split(": ", 1)[1], want, msg=out)


if __name__ == "__main__":
    unittest.main()
