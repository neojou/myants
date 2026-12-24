# moonlight handoff

## 進度與驗收

- 狀態：M3 完成。下一單元是 M4a（評估 `wgpu_mbt` 與 `window`，清畫面）。
- 分支：`main`。起點 `97582b5`。不 push。
- 工具鏈（2026-12-24，`moon version --all`，與基準 moonc `v1.0.0-rc3` 相同）：

```
moon 0.1.20261218 (6ec65ea 2026-12-18) ~/.moon/bin/moon
moonc v1.0.0-rc3+59b6157b9 (2026-12-22) ~/.moon/bin/moonc
moonrun 0.1.20261218 (6ec65ea 2026-12-18) ~/.moon/bin/moonrun
```

- `moon info` 新增兩個介面檔，內容是空的公開 API：`moonlight/pkg.generated.mbti`、`moonlight/cmd/main/pkg.generated.mbti`。符合 PITFALLS K-003。
- M0 驗收（2026-12-24，本機）：`moon -C moonlight check --target all --deny-warn`、`fmt --check`、`test --target all`（四個目標皆 0 測試）、`info` 皆通過。`moon -C moonlight run cmd/main` 在預設 wasm、js、native 都印出 `Hello`。
- CI 檔是 `.github/workflows/ci-moonbit.yml`。本機已用與 workflow 相同的 `moon -C moonbit/moonlight ...` 跑過 check、fmt、test、info 與 `git diff --exit-code`。GitHub 上的結果等 push 後才算數。
- `ci.yml`、`pages.yml`、`kotlin/` 沒有改動。

## 決策與理由

- D1–D10 照 `docs/NOTES.md` §6 與已核准計畫。`preferred_target` 維持 `wasm`。
- M0–M3 不加入 mooncakes 相依。
- 視窗預定 `Milky2018/window@0.6.2`，繪圖預定 `Milky2018/wgpu_mbt@0.16.2`。實際加入留到 M4，評估失敗就停。
- 不改根目錄 `CHANGELOG.md`、`ci.yml`、`pages.yml`、`kotlin/`。

## 待決事項

無。M4 若 native 建置失敗，再把後端選擇標成待決並停止。

## 已知問題

無。

- M1 驗收（2026-12-24）：`moon -C moonlight test --target all` 為 11 個測試、四個目標全過。`.mbti` 新增 `math` 的 Vec2/3/4、Mat4、Quat、Ray、Aabb。投影是深度 0..1、NDC Y 由上到下。
- 新陷阱：P-001（未標註的 `1.0` 是 Double）、P-002（`assert_eq` 的輔助函式要 `raise`）。

- M2 驗收：`moon test --target all` 為 15 個測試、四個目標全過。場景圖用整數 id。正交相機可關掉 keep-aspect，投影與 `math` 的正交矩陣一致。

- M3 驗收：`moon test --target all` 為 17 個測試、四個目標全過。記錄後端的座標是 Y 由上到下、深度 0..1。`collect` 略過隱藏節點、保留它的可見子節點，透明物體依世界 Z 由遠到近。

## 下一步

M4a：在這台 Mac 上評估 `Milky2018/wgpu_mbt@0.16.2` 與 `Milky2018/window@0.6.2`。目標是 `moon build --target native` 能做出視窗、surface、清畫面。失敗則不提交相依，停下來報告。

## 本次 commit 列表

起點 `97582b5`。

- `291fb77` Add MoonBit baseline docs and empty package interfaces
- `d2639a7` Add MoonBit CI workflow for moonlight
- `4bd9d84` Add column-major vectors, matrices, and projections
- `42bbb70` Add quaternions, rays, and axis-aligned bounds
- `3ebd2e3` Add a scene graph with parent-child world matrices
- `f96f388` Add cameras, lights, and instanced meshes
- `f75e0e9` Add a GPU backend trait and a recording backend
- M3b 的繪製命令收集與此 handoff 更新在同一個 commit。

## 本次 commit 列表

起點 `97582b5`。

- `291fb77` Add MoonBit baseline docs and empty package interfaces
- `d2639a7` Add MoonBit CI workflow for moonlight
- `4bd9d84` Add column-major vectors, matrices, and projections
- `42bbb70` Add quaternions, rays, and axis-aligned bounds
- `3ebd2e3` Add a scene graph with parent-child world matrices
- M2b 的相機、光源、網格與此 handoff 更新在同一個 commit。

## 本次 commit 列表

起點 `97582b5`。

- `291fb77` Add MoonBit baseline docs and empty package interfaces
- `d2639a7` Add MoonBit CI workflow for moonlight
- `4bd9d84` Add column-major vectors, matrices, and projections
- M1b 的四元數、射線、AABB 與此 handoff 更新在同一個 commit。
