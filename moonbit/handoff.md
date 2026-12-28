# moonlight handoff

## 進度與驗收

- 狀態：M6 已完成。視窗程式已從引擎搬到 `moonlight-demo`。`cmd/hello` 與新的 `cmd/clear`、`cmd/glb` 像素仍未由 Neo 驗收。三角形與立方體是搬過去的同一份程式。下一個是 M7。尚未 push。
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
- M4b 立方體（Neo 2026-12-28 終端機驗收通過，原話「符合預期」）：
  - `moon -C moonlight check --target all --deny-warn`、`fmt --check`、`info` 通過。沒有新的 `.mbti`。
  - `moon -C moonlight test --target all`：wasm / wasm-gc / js 各 17 個測試，native 21 個。新的三個測試不建立 device、不開視窗。它們鎖住 Y 列變號、64 byte 小端欄主序，以及六個面的顏色字串。
  - `moon -C moonlight build --target native` 成功。產物多了 `moonlight/_build/native/debug/build/cmd/cube/cube.exe`。
  - 視窗標題 `moonlight cube`，約 800×632。終端印出 `present returned`。Neo 看過像素，說符合預期：上方黃、右方紅、朝相機的面藍。背景 RGB(0.15, 0.16, 0.18)。深度 `depth24plus`，清除值 1。
  - 相機在 `(1.6, 1.2, 2.2)` 看原點，上為 +Y，垂直視野 45°，近 0.1、遠 20。
  - `create_render_pipeline_color_format_entries(..., depth=true)` 沒有 vertex buffer，頂點位置與面色寫在 WGSL 裡，用 `vertex_index` 取 36 個點。MVP 是 `@group(0) @binding(0)` 的 `mat4x4`，pipeline layout 用 helper 的 null layout，再從 pipeline 取出 bind group layout。上傳前呼叫 `flip_clip_y`。`math` 與其測試沒有改。
  - 啟動：在 `moonbit/` 執行 `moon -C moonlight run cmd/cube --target native`。

- M5a 驗收（2026-12-28，本機）：
  - `moon -C moonlight check --target all --deny-warn`、`fmt --check`、`info` 通過。
  - `moon -C moonlight test --target all`：wasm / wasm-gc / js 各 20 個測試，native 24 個。沒有新的 GPU 視窗。
  - 新 package `shader`：`Unlit`（base color）、`Lit`（base color、roughness、metallic、emissive）。`pipeline_key` 只看種類，分別是 `"unlit"` 與 `"lit"`。WGSL 是字串常數。記錄後端的測試不斷言著色器原文。
  - `Mesh::new` 多了可省略的 `material`。沒有材質時，繪製鍵仍是 `"opaque"`／`"transparent"`。
  - `collect` 在 `Begin` 之後、繪製之前，依場景順序寫入環境光與方向光。點光留在場景上，不進命令。
  - `.mbti`：`gpu.Command` 多了 `Directional`、`Ambient` 與對應建構子；`scene.Mesh` 多了 `material`；新增 `shader/pkg.generated.mbti`。

- M5b 驗收（2026-12-28，本機）：
  - `moon -C moonlight check --target all --deny-warn`、`fmt --check`、`info` 通過。
  - `moon -C moonlight test --target all`：wasm / wasm-gc / js 各 25 個測試，native 29 個。不起真實 GPU，不開視窗。
  - `render/texture`：`Texture2d::rgba8` 收下緊排的 RGBA8 位元組。空名稱、非正尺寸、長度不是 `width * height * 4` 會失敗。命令只記名稱、尺寸、`rgba8`、min/mag filter 與 address，不記像素。
  - `render/shadow`：`ShadowMap::simple` 是 2048。`shadow_commands` 只看第一盞方向光。沒有方向光就沒有命令。命令是 `Begin("shadow")`、該盞方向光、一張 `depth24plus` 的 `shadow` 貼圖、可見且 `casts_shadow` 的繪製（鍵 `"shadow"`）、`End`。隱藏節點略過，其子節點仍會拜訪。點光與環境光不開這張 pass。顏色收集的命令順序沒有改。
  - `.mbti`：`gpu.Command` 多了 `CreateTexture`；新增 `render/texture/pkg.generated.mbti` 與 `render/shadow/pkg.generated.mbti`。`Mesh::casts_shadow`。

- `cmd/hello` 探針（2026-12-28，本機，插在 M6 之前）：
  - 對照 https://github.com/neojou/kool_hello_world 的 Hello World 立方體。軌道相機、PBR 高光、About 面板這三項尚未對等，沒有做進視窗。
  - `moon -C moonlight check --target all --deny-warn`、`fmt --check`、`info` 通過。
  - `moon -C moonlight test --target all`：wasm / wasm-gc / js 各 28 個測試，native 33 個。新測試不建立 device、不開視窗。
  - `moon -C moonlight build --target native` 成功。產物多了 `moonlight/_build/native/debug/build/cmd/hello/hello.exe`。
  - 場景一個立方體：位置、法線、頂點色。六面是 kool 0.19.0 `colored()` 的線性 Material 色：+Y 紅、−Y 琥珀、−X 靛、+X 青、+Z 紫、−Z 綠。材質 `Lit`，roughness 0.25、metallic 0。一盞方向光 `(−1,−1,−1)`，白，強度 5。`on_update` 每秒繞 +X 轉 45°。`update(1)` 之後世界矩陣就是這個旋轉。`collect` 是 `Begin("color")`、這盞方向光、`Draw("lit", 1, false)`、`End`。
  - `Scene::update` 先跑回呼，再算世界矩陣，所以同一幀看得到回呼改的變換。
  - 相機固定在 yaw 20°、pitch −30°、距離 4、看原點、up 為 +Y。垂直視野 45°，近 0.1、遠 100。Y 翻轉仍只在 `gpu/native` 上傳時做。
  - 視窗用頂點緩衝、深度與 Lambert。強度 5 當成最亮，暗面留一點環境色。不是 Cook-Torrance。`cmd/cube` 的 `vertex_index` 路徑還在。
  - 視窗標題 `moonlight hello`，邏輯大小 1280×800。這次程序有印出 `present returned`，系統視窗約 1280×832。`screencapture` 無法抓圖。像素還沒有 Neo 看過，不寫成已驗收。朝向這台相機的三面應是上方紅、右方青、前方紫，並且繞 X 軸轉。
  - `.mbti`：`Vertex` 多了 `color`；`Mesh` 多了 `vertex`、`vertex_count`、`index`、`index_count`；新增 `hello/pkg.generated.mbti`。
  - 新陷阱：P-007（`cmd/hello` 的套件別名已經是 `@hello`，再匯入 `hello` 套件要另外取別名）。
  - 啟動：在 `moonbit/` 執行 `moon -C moonlight run cmd/hello --target native`。

- M6 驗收（2026-12-28，本機）：
  - 工具鏈再查一次，仍是 moon `0.1.20261218`、moonc `v1.0.0-rc3+59b6157b9`。
  - 先在 moonlight 之外評估 `moonbitstack/moongltf@0.2.0`。它讀完 15 個唯讀 GLB，頂點數、索引數、節點數與一份獨立的 Python 統計相同，而且 wasm、wasm-gc、js、native 都能編譯。因此把這個版本寫進 `moon.mod`。沒有改用更新的 0.2.1 或 0.2.2。
  - 獨立統計讀的是 GLB 的 JSON chunk：節點數是 `nodes` 的長度，頂點數是每個 primitive 的 `POSITION` accessor count 合計，索引數是 index accessor count 合計。這 15 個檔沒有共用 mesh，所以這個頂點數和「不焊接、每個節點用一次」的合併結果相同。moonlight 沒有把節點變換烘進頂點，節點的平移、旋轉、縮放留在文件上。
  - `moon -C moonlight check --target all --deny-warn`、`fmt --check`、`info` 通過。
  - `moon -C moonlight test --target all`：wasm / wasm-gc / js 各 31 個測試，native 38 個。沒有新的 GPU 視窗。15 個檔的測試只在 native 跑，從工作目錄找 `kotlin/koolApp/assets/models`。
  - `parse_glb` 把 GLB 解析成節點、primitive 與 PBR 材質。壞的位元組回傳 `AssetError`。沒有 `NORMAL` 時法線補 `(0, 0, 1)`，頂點色是白。`instanced_mesh` 做出一個 `scene.Mesh`，實例是單位矩陣與白色，材質是 `Lit`。`collect` 記成 `Draw("lit", 實例數, false)`。只有三角形 primitive 可以這樣畫。`double_sided` 有留下，但還沒有改剔除狀態。
  - 另抽查 `nature/leaf.glb` 的第一個頂點、法線、索引，以及 `ants/soldier.glb` 根節點的名稱、平移和縮放。
  - `.mbti`：新增 `assets/pkg.generated.mbti`。`Document`、`Loader`、`Memory`、`parse_glb`。native-only 的 `assets/corpus` 沒有介面檔。
  - 新陷阱：P-008（沒有出現在公開簽名裡的結構要標 `priv`；`priv` 型別不能再放進 `pub struct` 的欄位）。

- 引擎與 demo 拆開（2026-12-29，本機，M7 之前）：
  - 工具鏈再查一次，仍是 moon `0.1.20261218`、moonc `v1.0.0-rc3+59b6157b9`。
  - `moonbit/moon.work` 的成員是 `./moonlight` 與 `./moonlight-demo`。demo 的 `moon.mod` 寫 `neojou/moonlight@0.1.0`，workspace 用本地原始碼，不走 mooncakes。沒有發佈。
  - `moon -C moonlight check --target all --deny-warn` 只檢查引擎。demo 還編不過時，這條指令仍然通過。
  - 同一個 moon 上，`moon -C moonlight test` 與 `moon -C moonlight-demo test` 都會跑整個 workspace。`--outline` 看得到引擎測試加上 demo 的 3 個 `hello` 測試。wasm / wasm-gc / js 印出 31，native 印出 38。扣掉那 3 個之後，引擎是 28 與 35。這不是把引擎檢查放寬。
  - 引擎留下 `math`、`scene`、`shader`、`render`、`gpu`、`assets`，以及只印 `Hello` 的 `cmd/main`。`moon.mod` 拿掉 `window`。`wgpu_mbt` 與 `moongltf` 仍在。
  - `present_clear` 沒有改，它還是清畫面再畫三角形。新的 `present_color` 只清畫面。
  - `Document::merged_mesh` 把每個三角形 primitive 用 `parent.mul(local)` 烘進世界座標。頂點色是材質的 base color。法線用 w = 0 再正規化。沒有三角形就回傳 `AssetError`。文件本身不改。
  - 樣本三角形的合併測試在四個目標都過：3 個頂點、位置不變、顏色是 `(1, 0.5, 0.25, 1)`。native corpus 確認葉子合併後仍是 19 個頂點、45 個索引，士兵的合併數量與 accessor 合計相同。
  - demo 的視窗：
    - `cmd/clear`：只開視窗，海綠色，不畫三角形。
    - `cmd/triangle`：原程式。M4。
    - `cmd/cube`：原程式。M4。
    - `cmd/hello`：原程式，`hello` 套件一起搬走。M1 的相機數字、M2 的場景、M3 的 `collect`、M5 的光，測的是這 3 個測試。
    - `cmd/glb`：讀一個 GLB 並用 `present_hello` 畫合併後的網格。沒有路徑時找 `nature/leaf.glb`。模型矩陣是單位矩陣。相機用 hello 的視線方向，垂直視野 45°，依包圍盒取距。靜止。方向光與 hello 相同。
  - M1 的數學測試留在引擎。沒有只印矩陣的 cmd。
  - `moon -C moonlight-demo build --target native` 產出 `clear`、`triangle`、`cube`、`hello`、`glb` 五個執行檔。沒有打開視窗，所以不把像素寫成已驗收。缺檔的路徑會印 `cannot read` 並以退出碼 1 結束，這條有跑過。
  - `.mbti`：`Document::merged_mesh`。`hello` 的介面檔改到 `moonlight-demo/hello`，套件名是 `neojou/moonlight-demo/hello`。
  - demo 範本的 `.github/workflows/stable_check.yml` 已刪。根目錄 `ci-moonbit.yml` 加上 demo 的 check、fmt、test、info，不在 Ubuntu 上 `moon build` 視窗。

## 決策與理由

- D1–D10 照 `docs/NOTES.md` §6 與已核准計畫。`preferred_target` 維持 `wasm`。
- M0–M3 不加入 mooncakes 相依。M4a 加入 `Milky2018/wgpu_mbt@0.16.2` 與 `Milky2018/window@0.6.2`。M6 加入 `moonbitstack/moongltf@0.2.0`，因為 15 個 GLB 都讀得過。
- 選 `window` 而不是 `mizchi/glfw`：它和 wgpu 的 window handle 契約是同一組，README 寫 macOS AppKit 是支援目標。沒有改用別的繪圖後端。
- `gpu/native` import `wgpu_mbt` 與 `math`，不 import `window`。視窗迴圈在 `moonlight-demo` 的 cmd，由那裡拿 NSView 指標再交給 `SurfaceSession`。引擎的 `moon.mod` 不再依賴 `window`。預設測試不開視窗，也不把 AppKit 連進測試。
- `NativeBackend.supports_compute` 是 true，因為 wgpu-native 做得到 compute。moonlight 還沒有 compute API。
- 不改根目錄 `CHANGELOG.md`、`ci.yml`、`pages.yml`、`kotlin/`。

## 待決事項

無。若 GitHub 上的 ubuntu `moon test --target native` 在連結 wgpu-native 時失敗，再把後端標成待決並停止。本機這條測試沒有建立 device。

## 已知問題

- 清畫面程式的標準輸出在非終端機下會緩衝，背景執行時看不到 log。在終端機用下面的指令執行才看得到。
- `math` 投影的 NDC -1 在這扇視窗的下方。立方體若直接上傳該矩陣，世界的上方會出現在視窗下方。翻轉留在 native 繪製，不改 `math` 測試。
- 新陷阱：P-003（`Int32::to_uint` 在 `--deny-warn` 下要改成 `reinterpret_as_uint`）、P-004（自己的 `suberror` 沒有 `Show`，不能寫進 `"\{err}"`）、P-005（多行字串要先綁到 `let`，不能直接當函式本體）、P-006（`Double` 沒有 `to_float`，用 `Float::from_double`）。

## 下次接著做

1. 讀本檔、`docs/PITFALLS.md`、`docs/DEV_PROCESS.md`。D1–D10 已決定，不要重問。
2. 做 M7：指標與鍵盤、螢幕座標到地面或射線、離屏 pass、畫面讀回。M6 已完成，不要重做。引擎與 demo 的拆分已完成，不要搬回去。`cmd/hello`、`cmd/clear`、`cmd/glb` 的像素還沒有 Neo 驗收。尚未對等的是軌道相機、PBR 高光、About UI。
3. 每個可驗證單元跑完 gate 再 commit。不 push。`moon -C moonlight check` 只檢查引擎。`moon test` 在這個 workspace 會連 demo 一起跑。
4. 根目錄 `.gitignore` 的 `mygrok/` 已在 `5f12859`。不要再把 `moonbit/mygrok` 納入 moonlight 的 commit。

在 `moonbit/` 執行。像素除了三角形與立方體，都還沒有 Neo 看過。

```bash
moon -C moonlight-demo run cmd/clear --target native
moon -C moonlight-demo run cmd/triangle --target native
moon -C moonlight-demo run cmd/cube --target native
moon -C moonlight-demo run cmd/hello --target native
moon -C moonlight-demo run cmd/glb --target native
moon -C moonlight-demo run cmd/glb --target native -- path/to/file.glb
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
- `658380e` Record acceptance of the native triangle
- `5f12859` refine gitignore
- `bbcd4a6` Add a depth-tested colored cube window
- `cca909e` Record acceptance of the native cube
- `d2f35cd` Add unlit and lit materials with light commands
- `1f36986` Add CPU textures and one shadow pass
- `f9e8738` Add a scene-driven spinning hello cube
- `d717cf7` Load myants GLBs with moongltf 0.2.0
- 引擎與 demo 的拆分與此 handoff 更新在同一個 commit。
