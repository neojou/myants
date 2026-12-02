# test_night.py — #112：night.py 對 #110 Copper 夜圖要印出 Δ(B−R)≈+9、B/R≈1.13
# 用法：python3 docs/screenshots/91-night-rim/test_night.py
import re, subprocess, sys, unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
COPPER = HERE.parent / "86-copper"
NIGHT = HERE / "night.py"
MASK = COPPER / "k0_r1_copper_specimen.png"
K0 = COPPER / "k0_r1_copper_specimen-night.png"
IMG = COPPER / "pr_r1_copper_specimen-night.png"


class NightN4DeltaTests(unittest.TestCase):
    def test_copper_night_prints_delta_br_and_added_linear_br(self):
        out = subprocess.check_output(
            [sys.executable, str(NIGHT), str(MASK), str(K0), str(IMG)],
            text=True,
        )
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


if __name__ == "__main__":
    unittest.main()
