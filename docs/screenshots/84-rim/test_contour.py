# test_contour.py — #107：--body 的 thinGain 改為逐像素增益中位數；不加 --body 時輸出不變
# 用法：python3 docs/screenshots/84-rim/test_contour.py
import subprocess
import sys
import unittest
from pathlib import Path

HERE = Path(__file__).resolve().parent
NIGHT = HERE.parent / "91-night-rim"
CONTOUR = HERE / "contour.py"

# 不加 --body 時的金色輸出（#107 改動前、origin/main 0f6b8d8 實跑）。
# 只比冒號後的欄位，避免路徑前綴差異。
NO_BODY_GOLDEN = {
    "84-ant-r1": "ant r=2 edgePx=277 innerPx=125 edgeGain=1.235 interiorGain=1.000 edgeMeanGain=1.166 interiorMeanGain=1.001 changedInEdge%=100.0",
    "84-ant-r2": "ant r=2 edgePx=277 innerPx=125 edgeGain=1.235 interiorGain=1.000 edgeMeanGain=1.166 interiorMeanGain=1.001 changedInEdge%=100.0",
    "84-beetle-r1": "beetle r=2 edgePx=310 innerPx=1882 edgeGain=1.148 interiorGain=1.000 edgeMeanGain=1.135 interiorMeanGain=1.018 changedInEdge%=43.3",
    "84-ant-r3": "ant r=3 edgePx=344 innerPx=58 edgeGain=1.137 interiorGain=1.000 edgeMeanGain=1.136 interiorMeanGain=1.000 changedInEdge%=100.0",
    "91-noon-ant": "ant r=2 edgePx=277 innerPx=125 edgeGain=1.132 interiorGain=1.000 edgeMeanGain=1.115 interiorMeanGain=1.001 changedInEdge%=100.0",
    "91-noon-beetle": "beetle r=2 edgePx=310 innerPx=1882 edgeGain=1.135 interiorGain=1.000 edgeMeanGain=1.122 interiorMeanGain=1.018 changedInEdge%=41.7",
    "91-night-ant-r1": "ant r=2 edgePx=277 innerPx=125 edgeGain=1.697 interiorGain=1.061 edgeMeanGain=2.159 interiorMeanGain=1.070 changedInEdge%=90.6",
    "91-night-ant-r2": "ant r=2 edgePx=277 innerPx=125 edgeGain=1.697 interiorGain=1.061 edgeMeanGain=2.159 interiorMeanGain=1.070 changedInEdge%=90.6",
    "91-night-beetle": "beetle r=2 edgePx=310 innerPx=1882 edgeGain=1.987 interiorGain=1.115 edgeMeanGain=3.973 interiorMeanGain=1.574 changedInEdge%=20.3",
}


def run(args):
    return subprocess.check_output(
        [sys.executable, str(CONTOUR), *args],
        text=True,
    )


def fields(line):
    return line.split(": ", 1)[1].rstrip("\n")


class ContourNoBodyUnchangedTests(unittest.TestCase):
    def test_without_body_output_is_character_identical(self):
        cases = [
            ("84-ant-r1", [str(HERE / "k0_r1_specimen.png"), str(HERE / "pr_r1_specimen.png")]),
            ("84-ant-r2", [str(HERE / "k0_r1_specimen.png"), str(HERE / "pr_r2_specimen.png")]),
            ("84-beetle-r1", [str(HERE / "k0_r1_specimen_beetle.png"), "--beetle", str(HERE / "pr_r1_specimen_beetle.png")]),
            ("84-ant-r3", [str(HERE / "k0_r1_specimen.png"), "--r", "3", str(HERE / "pr_r1_specimen.png")]),
            ("91-noon-ant", [str(NIGHT / "k0_r1_specimen.png"), str(NIGHT / "pr_r1_specimen.png")]),
            ("91-noon-beetle", [str(NIGHT / "k0_r1_specimen_beetle.png"), "--beetle", str(NIGHT / "pr_r1_specimen_beetle.png")]),
            (
                "91-night-ant-r1",
                [
                    str(NIGHT / "k0_r1_specimen-night.png"),
                    "--mask",
                    str(NIGHT / "k0_r1_specimen.png"),
                    str(NIGHT / "pr_r1_specimen-night.png"),
                ],
            ),
            (
                "91-night-ant-r2",
                [
                    str(NIGHT / "k0_r1_specimen-night.png"),
                    "--mask",
                    str(NIGHT / "k0_r1_specimen.png"),
                    str(NIGHT / "pr_r2_specimen-night.png"),
                ],
            ),
            (
                "91-night-beetle",
                [
                    str(NIGHT / "k0_r1_specimen-night_beetle.png"),
                    "--beetle",
                    "--mask",
                    str(NIGHT / "k0_r1_specimen_beetle.png"),
                    str(NIGHT / "pr_r1_specimen-night_beetle.png"),
                ],
            ),
        ]
        diffs = []
        for name, args in cases:
            out = run(args)
            self.assertEqual(out.count("\n"), 1, msg=f"{name} should print one line: {out!r}")
            got = fields(out)
            want = NO_BODY_GOLDEN[name]
            if got != want:
                diffs.append(f"{name}\n  want: {want}\n  got:  {got}")
            self.assertNotIn("thinGain", got, msg=f"--body was not requested: {got}")
            self.assertNotIn("thinLifted", got, msg=f"--body was not requested: {got}")
        self.assertFalse(diffs, msg="不加 --body 時輸出必須逐字不變:\n" + "\n".join(diffs))


class ContourBodyThinGainTests(unittest.TestCase):
    def test_noon_beetle_thingain_is_per_pixel_median(self):
        out = run([
            str(NIGHT / "k0_r1_specimen_beetle.png"),
            "--beetle",
            "--body",
            str(NIGHT / "pr_r1_specimen_beetle.png"),
        ])
        self.assertRegex(
            out,
            r"thinPx=41 thinGain=1\.000 thinGainOld=1\.084 thinLifted>1\.05=3/41\b",
            msg=f"noon beetle thinGain should be per-pixel median 1.000, old 1.084; got: {out}",
        )
        # 其他欄位與改前相同（只插入 thinGain 定義與舊欄）
        self.assertRegex(
            out,
            r"beetle r=2 body thinPx=41 thinGain=1\.000 thinGainOld=1\.084 thinLifted>1\.05=3/41 "
            r"edgePx=273 innerPx=1878 edgeGain=1\.105 interiorGain=1\.000 "
            r"edgeMeanGain=1\.125 interiorMeanGain=1\.018 changedInEdge%=40\.9",
        )

    def test_noon_ant_and_night_body_thingain_1000(self):
        cases = [
            (
                [str(NIGHT / "k0_r1_specimen.png"), "--body", str(NIGHT / "pr_r1_specimen.png")],
                r"thinPx=109 thinGain=1\.000 thinGainOld=1\.000 thinLifted>1\.05=6/109\b",
            ),
            (
                [
                    str(NIGHT / "k0_r1_specimen-night.png"),
                    "--mask",
                    str(NIGHT / "k0_r1_specimen.png"),
                    "--body",
                    str(NIGHT / "pr_r1_specimen-night.png"),
                ],
                r"thinPx=109 thinGain=1\.000 thinGainOld=1\.000 thinLifted>1\.05=15/109\b",
            ),
            (
                [
                    str(NIGHT / "k0_r1_specimen-night_beetle.png"),
                    "--beetle",
                    "--mask",
                    str(NIGHT / "k0_r1_specimen_beetle.png"),
                    "--body",
                    str(NIGHT / "pr_r1_specimen-night_beetle.png"),
                ],
                r"thinPx=41 thinGain=1\.000 thinGainOld=1\.000 thinLifted>1\.05=3/41\b",
            ),
        ]
        # 夜間甲蟲與正午蟻的舊算法也已是 1.000。
        for args, pat in cases:
            out = run(args)
            self.assertRegex(out, pat, msg=out)
            self.assertIn("thinGainOld=", out)


if __name__ == "__main__":
    unittest.main()
