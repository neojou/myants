# moonlight handoff

## 進度與驗收

- 狀態：停在 M4b 三角形。Neo 於 2026-12-25 看過並接受（顏色與尖端朝上）。下一個是 `cmd/cube`。尚未 push。
- 分支：`main`。起點 `97582b5`。不 push。
- 工具鏈（2026-12-24，`moon version --all`，與基準 moonc `v1.0.0-rc3` 相同）：

```
moon 0.1.20261218 (6ec65ea 2026-12-18) ~/.moon/bin/moon
moonc v1.0.0-rc3+59b6157b9 (2026-12-22) ~/.moon/bin/moonc
moonrun 0.1.20261218 (6ec65ea 2026-12-18) ~/.moon/bin/moonrun
```

- M0 驗收（2026-12-24，本機）：`moon -C moonlight check --target all --deny-warn`、`fmt --check`、`test --target all`（四個目標皆 0 測試）、`info` 皆通過。`moon -C moonlight run cmd/main` 在預設 wasm、js、native 都印出 `Hello`。
- CI 檔是 `.github/workflows/ci-moonbit.yml`。M4a 起多了 Node.js 22 與 `moon -C moonbit/moonlight update`，給 wgpu prebuild 用。本機已跑過 check、fmt、test、info。GitHub 上的結果等 push 後才算數。CI 不啟動視窗。
- `ci.yml`、`pages.yml`、`kotlin/` 沒有改動。

- M1 驗收：`moon test --target all` 為 11 個測試、四個目標全過。`.mbti` 新增 `math` 的 Vec2/3/4、Mat4、Quat、Ray、Aabb。投影是深度 0..1、NDC Y 由上到下。
- 新陷阱：P-001（未標註的 `1.0` 是 Double）、P-002（`assert_eq` 的輔助函式要 `raise`）。

- M2 驗收：`moon test --target all` 為 15 個測試、四個目標全過。場景圖用整數 id。正交相機可關掉 keep-aspect，投影與 `math` 的正交矩陣一致。

- M3 驗收：`moon test --target all` 為 17 個測試、四個目標全過。記錄後端的座標是 Y 由上到下、深度 0..1。`collect` 略過隱藏節點、保留它的可見子節點，透明物體依世界 Z 由遠到近。

- M4a 驗收（2026-12-24，這台 Mac，aarch64）：
  - `moon -C moonlight check --target all --deny-warn` 通過。
  - `moon -C moonlight fmt --check` 通過。
  - `moon -C moonlight test --target all`：wasm / wasm-gc / js 各 17 個測試，native 18 個（多一個不建立 device、不開視窗的後端測試）。
  - `moon -C moonlight info` 沒有新的 `.mbti`。`preferred_target` 仍是 wasm，native-only 的 `gpu/native` 與 `cmd/triangle` 不產生介面檔。
  - `moon -C moonlight build --target native` 成功。產物：`moonlight/_build/native/debug/build/cmd/triangle/triangle.exe`。`_build/` 與 `.mooncakes/` 沒有進 git。
  - prebuild 下載 wgpu-native `v29.0.1.1` 的 macOS aarch64 release，約 40MB，在 `~/Library/Caches/wgpu_mbt/`。靜態連結，這次 build 有產出執行檔。
  - 視窗有建立：程序 `triangle.exe` 留在畫面上，視窗約 800×632。失敗路徑會在 60 次重畫後自己結束；這個程序一直停在事件迴圈，符合清畫面成功後等待關閉的路徑。標準輸出被管線緩衝，沒有看到 `present returned` 那一行。
- M4b 三角形（Neo 2026-12-25 終端機驗收通過）：`cmd/triangle` 清成海綠色 RGB(0.18, 0.62, 0.45)，再畫沒有 vertex buffer 的橘色三角形 RGB(1, 0.55, 0.15)。第一次尖端朝下。這條 Metal color pipeline 上，clip Y 正值在視窗上方。尖端改到 `0.55`、底邊 `-0.45` 之後，Neo 說可以了。啟動：在 `moonbit/` 執行 `moon -C moonlight run cmd/triangle --target native`（必須加 `--target native`）。

## 決策與理由

- D1–D10 照 `docs/NOTES.md` §6 與已核准計畫。`preferred_target` 維持 `wasm`。
- M0–M3 不加入 mooncakes 相依。M4a 加入 `Milky2018/wgpu_mbt@0.16.2` 與 `Milky2018/window@0.6.2`。
- 選 `window` 而不是 `mizchi/glfw`：它和 wgpu 的 window handle 契約是同一組，README 寫 macOS AppKit 是支援目標。沒有改用別的繪圖後端。
- `gpu/native` 只 import `wgpu_mbt`。視窗迴圈在 `cmd/triangle`，由那裡拿 NSView 指標再交給 `SurfaceSession`。這樣預設測試不開視窗，也不把 AppKit 連進 `moon test`。
- `NativeBackend.supports_compute` 是 true，因為 wgpu-native 做得到 compute。moonlight 還沒有 compute API。
- 不改根目錄 `CHANGELOG.md`、`ci.yml`、`pages.yml`、`kotlin/`。

## 待決事項

無。若 GitHub 上的 ubuntu `moon test --target native` 在連結 wgpu-native 時失敗，再把後端標成待決並停止。本機這條測試沒有建立 device。

## 已知問題

- 清畫面程式的標準輸出在非終端機下會緩衝，背景執行時看不到 log。在終端機用下面的指令執行才看得到。
- `math` 投影的 NDC -1 在這扇視窗的下方。立方體若直接上傳該矩陣，世界的上方會出現在視窗下方。翻轉留在 native 繪製，不改 `math` 測試。
- 新陷阱：P-003（`Int32::to_uint` 在 `--deny-warn` 下要改成 `reinterpret_as_uint`）、P-004（自己的 `suberror` 沒有 `Show`，不能寫進 `"\{err}"`）、P-005（多行字串要先綁到 `let`，不能直接當函式本體）。

## 下次接著做

1. 讀本檔、`docs/PITFALLS.md`、`docs/DEV_PROCESS.md`。D1–D10 已決定，不要重問。
2. 做 `cmd/cube`。用 `math` 的透視矩陣與一個帶深度的 pipeline。世界 +Y 在 `math` 裡送到 NDC -1，而這扇視窗把負的 clip Y 畫在下方，所以在 `gpu/native` 上傳矩陣時翻 Y。不要改 `math` 的測試。
3. 每個可驗證單元跑完 gate 再 commit。不 push。畫面由 Neo 在 Mac 上用 `moon -C moonlight run … --target native` 看。
4. 工作目錄裡還有未提交的根目錄 `.gitignore`（多了 `mygrok/`）和 `moonbit/mygrok`。那不是 moonlight 的改動，不要順手 commit。

三角形已接受，不必為了驗收再跑一次。要重看：

```bash
moon -C moonlight run cmd/triangle --target native
```

## 本次 commit 列表

起點 `97582b5`。

- `291fb77` Add MoonBit baseline docs and empty package interfaces
- `d2639a7` Add MoonBit CI workflow for moonlight
- `4bd9d84` Add column-major vectors, matrices, and projections
- `42bbb70` Add quaternions, rays, and axis-aligned bounds
- `3ebd2e3` Add a scene graph with parent-child world matrices
- `f96f388` Add cameras, lights, and instanced meshes
- `f75e0e9` Add a GPU backend trait and a recording backend
- `2532ac3` Collect sorted draw commands from a scene
- `1e748d5` Add a native clear-color window
- `cc604d9` Draw an orange triangle in the native window
- `98407f2` Point the native triangle tip upward
- Neo 接受三角形與此 handoff 更新在同一個 commit。
