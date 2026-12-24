# NOTES：kool 機制、MoonBit 繪圖後端、陷阱、驗收與決定事項

標記：**【已查證】**＝看過原始碼、官方資料或本機實際執行（2026-12-24 台北時間）；**【推測／建議】**＝分析或判斷；**【已決定】**＝Neo 已決定。

Neo 的決定（2026-12-24）：D1 第一個可見畫面做 **native（macOS 桌面）**；D5 **把 MoonBit 檢查接進根目錄 CI**；D9 Neo 已手動把 Mac 升級到 **rc3**；其餘照預設建議。詳見 §6。

路徑縮寫：
- `K/` ＝ kool 0.19.0 的 `kool-core/src/commonMain/kotlin/de/fabmax/kool/`
- `A/` ＝ myants 的 `kotlin/koolApp/src/commonMain/kotlin/com/neojou/myants/`

---

## 1. kool 版本【已查證】

- myants 依賴 kool **0.19.0**：`kotlin/gradle/libs.versions.toml` 寫 `kool = "0.19.0"`，`kotlin/koolApp/build.gradle.kts` 使用 `libs.kool.core`。
- kool 最新 tag 仍是 `v0.19.0`；`origin/main` 為 `d3d12cd4`（2026-12-19），`git describe` 為 `v0.18.0-288-g…`，比 v0.19.0 多 170 個 commit。
- main 與 v0.19.0 的差異包含：新的 `pipeline/deferred2/`、`kool-compose-ui` 模組、視窗系統模組化（PR #151）、非同步 frame 更新（PR #150）、KSL 與 ui2 的修改。`kool-core` commonMain 有 147 個檔案變動。
- 結論【建議】：moonlight 以 **0.19.0** 為參照，因為 myants 用的是這一版。若日後 myants 升級 kool，再重新比對。

kool 0.19.0 平台與後端（README）：桌面 JVM 用 Vulkan、OpenGL，WebGPU（wgpu4k）大多可用；瀏覽器用 WebGPU、WebGL 2；Android 用 OpenGL ES 3。

---

## 2. myants 實際用到的 kool 機制【已查證：搜尋 `kotlin/koolApp/src`】

myants 共 197 個 `.kt` 檔，約 22,649 行。匯入次數最多的 kool 套件依序是 `scene`（104）、`pipeline`（85）、`util`（68）、`math`（64）、`modules`（48）、`input`（5）。

| 領域 | myants 用到的 kool 型別／功能 | 位置或說明 | moonlight 對應 |
|---|---|---|---|
| 應用程式與場景 | `KoolApplication`、`addScene`、`addUiScene`、`KoolContext`、`KoolSystem`、`KoolConfigJvm`、`KoolConfigJs` | `A/MyantsApp.kt`、`A/render3d/WorldRenderer.kt`、`A/classic2d/ClassicScene.kt` | `platform`、`engine` |
| 場景圖 | `Scene`、`Node`、`Mesh`、`addMesh`、`TrsTransformF`、`scene.onUpdate` | 世界場景分成 `world-opaque` 與 `world-forward` 兩個節點 | `scene` |
| 實例化 | `MeshInstanceList`、`InstanceLayouts.ModelMatColor`、`VertexLayouts.PositionNormal` 等 | `A/render3d/SubRenderer.kt`：螞蟻、道具等大量物件用批次實例繪製 | `scene` 實例清單 |
| 相機 | `OrthographicCamera`；自訂 left/right/bottom/top；`isKeepAspectRatio = false`；`clipNear = 1`、`clipFar = 8000` | `A/render3d/camera/TopDownCamera.kt`；相機模式 TOP_DOWN、CINEMA、FOLLOW、ANT_POV | `scene` 相機 |
| 拾取 | 註解明寫不用 `Camera.computePickRay`（正交＋反向深度時會得到 NaN 射線），自行做螢幕轉地面 | `A/render3d/camera/OrthoGround.kt`、`TopDownCamera.kt` | `scene`／`input`：提供可控的座標轉換 |
| 延遲渲染 | `DeferredPipeline`、`DeferredPipelineConfig`、`deferredKslPbrShader`、`DeferredKslPbrShader` | `A/render3d/WorldRenderer.kt`：deferred 為主，透明物件在 output quad 之後 forward 疊加 | 後期里程碑；先保留介面 |
| 自訂著色器 | 繼承 `DeferredKslPbrShader` 的 `RimShader`，用 KSL 加 rim 發光 | `A/render3d/RimShader.kt` | `shader`：需要能擴充材質著色 |
| Unlit | `KslUnlitShader`（2D 經典畫面、雨、疊加數字、選取圈） | `A/classic2d/ClassicShaders.kt`、`A/render3d/PropsRenderer.kt` | `shader` Unlit |
| 光照與陰影 | `Light.Directional`、`SimpleShadowMap`（2048） | `WorldRenderer.kt` | `scene` 光源、`render/shadow` |
| 環境光 | `EnvironmentMap.fromGradientColor`、`SkyCubeIblSystem` | `A/render3d/WorldRendererShapes.kt` | 後期 |
| 貼圖 | `Texture2d`、`BufferedImageData2d`、`TexFormat`、`SamplerSettings`、`MipMapping`、`loadTexture2d` | 動態產生的貼圖（費洛蒙、圓形 sprite）、HUD 圖示 | `render/texture` |
| 離屏與讀回 | `OffscreenPass2d`、`FrameCopy`、`AttachmentConfig` | `A/MyantsApp.kt`、`A/render3d/Screenshot.kt` | `render/offscreen` |
| 管線狀態 | `BlendMode`、`CullMethod`、`DepthCompareOp`、`ClearColorFill`、`ClearColorLoad` | 多處 | `render` |
| 後端能力 | `ctx.backend.features.computeShaders`、後端類別名稱；桌面預設 Vulkan，可用 `--backend=gl` 改用 GL | `A/render3d/RenderFlags.kt`、`kotlin/koolApp/src/desktopMain/.../Main.kt` | `gpu` 能力查詢 |
| 輸入 | `PointerInput`、`Pointer`、`KeyboardInput`、`UniversalKeyCode`、`InputStack` | `A/input/PointerRouter.kt`、`A/input/Shortcuts.kt` | `input` |
| 資產 | `Assets.defaultLoader.loadBlob`（讀 GLB）、`loadTexture2d` | `A/render3d/ActorsRenderer.kt`、`A/ui/IconButton.kt` | `assets` |
| glTF/GLB | **myants 自己解析 GLB**（不使用 kool 的 `modules/gltf`），把所有 primitive 合併成一個網格 | `A/render3d/actors/GltfMerged.kt` 等，約 983 行；資產在 `kotlin/koolApp/assets/models/`，共 15 個 `.glb` | `assets` GLB 載入 |
| UI | `modules.ui2`（`UiSurface`、`mutableStateOf`、`Dp`、`Colors`、`Sizes`）、`MsdfFont`（含 CJK 字型） | `A/ui/*`、`A/AntSimUi.kt` | `ui`（M8 只做設計） |
| 數學 | `Vec2f`、`Vec3f`、`MutableVec3f`、`MutableMat4f`、`QuatF`、`Easing`、`BoundingBoxF`、`rad` | 多處 | `math` |

對 kool 既有設計文件（可在 repo 內閱讀）：`docs/programming/rendering_pipeline_kool.md`、`docs/programming/kool_rendering_mapping_ref.md`。

### kool 核心結構（供對照）【已查證】
- `KoolContext`（抽象）→ `KoolApplication`；`KoolWindow` 介面。
- `scene.Node` 是所有場景物件的基底；`Scene`、`Mesh`、`Camera`、`Light`、`Model` 都繼承或屬於這棵樹。`Node.onUpdate` 註冊每幀回呼。
- `Transform` 介面有 `TrsTransformF`（位移、四元數旋轉、縮放）。
- `pipeline`：`GpuPass`、`RenderPass`、`DrawShader`、`DrawPipeline`、`PipelineConfig`、`Texture2d` 等；後端介面 `RenderBackend`。
- 著色器：KSL（`modules/ksl`）以 Kotlin DSL 描述，再由各後端產生 GLSL、WGSL 或 SPIR-V。

---

## 3. MoonBit 繪圖後端調查

### 3.1 語言層面【已查證】
- MoonBit 目標：wasm、wasm-gc、js、native（研究報告 §1.4）。
- js 後端可用 `extern "js"` 內嵌 JavaScript 呼叫宿主 API（[FFI 文件](https://docs.moonbitlang.com/en/latest/language/ffi.html)）；native 可用 `extern "C"` 與 C stub。
- `extern "C"` 在 wasm 後端不支援（本機錯誤訊息：`extern "C" is unsupported in wasm backend.`）。

### 3.2 套件（mooncakes，2026-12-24 查詢）

| 套件 | 版本／發布 | 內容 | 目標與限制 | 依據 |
|---|---|---|---|---|
| `Milky2018/wgpu_mbt` | 0.16.2，2026-09-07 | wgpu-native C API 綁定（上游 v29.0.1.1） | **只支援 native**；README：macOS supported，Linux／Windows experimental。原始碼以 `targets` 限定 native | README、`src/moon.pkg`；本機 `moon test --target wasm` 出現 `extern "C" is unsupported` |
| `moonbitstack/moonwgpu` | 0.2.0，2026-12-23 | WebGPU API 的 MoonBit 實作，後端可替換 | memory 後端可在各目標測試；Vulkan、GLES 後端存在；**web（`navigator.gpu`）、Metal、D3D12 是拒絕呼叫的 stub** | README、`src/web/backend.mbt`、`src/hal/metal/backend.mbt` |
| `moonbitstack/moon3d` | 0.2.0，2026-12-23 | 場景圖、相機、PBR／Toon、光照、後製、glTF 組裝，建在 moonwgpu 上 | 本機在 wasm、wasm-gc、js、native 測試通過（25–26 個）；GPU 路徑為離屏渲染後讀回 | README；本機執行 |
| `mizchi/gfx` | 0.1.1 | 與後端無關的 GPU 命令與 driver 介面，從 kagura 拆出 | 可搭配 null driver 測試 | README |
| `mizchi/kagura` | 0.8.0，2026-12-23 | 遊戲引擎 | 瀏覽器 js + WebGPU；桌面 native wgpu-native + GLFW | README |
| `Milky2018/selene` | 0.39.1 | ECS 遊戲引擎 | README：瀏覽器 WebGPU；native WebGPU 規劃中 | README |
| `emadurandal/rhodonite` | 0.1.8，2026-05-20 | WebGPU 3D runtime | 瀏覽器 WebGPU 與 native SDL3／WebGPU | README |
| `moonbit-community/three` | 0.2.1，2026-12-23 | three.js r187 移植 | 只在 JS 後端 | README |
| `moonbitstack/moongltf` | 0.2.0，2026-12-23 | glTF 2.0／GLB 讀取與編碼 | — | README |
| `moonbitstack/moonmath` | 0.5.0，2026-12-23 | 數學 | 本機四個目標 check 通過 | 本機執行 |
| `mizchi/glfw` | 0.2.4 | GLFW 綁定（native） | native | mooncakes 描述 |

本機測試補充【已查證】：在 Linux box 上跑 `Milky2018/wgpu_mbt` 自己的 native 測試時，有一個測試發生驗證錯誤並使測試程式中止（`wgpu texture view formats (sRGB view)`）。原因未查明；可能與 box 沒有合適 GPU 有關【推測】。這不代表它在 macOS 上有問題。

### 3.3 對 moonlight 的意義【推測／建議】
- 目前沒有一個 MoonBit 套件同時成熟支援「瀏覽器 WebGPU」和「macOS native」，而且 API 風格接近 kool。
- 因此建議 moonlight 自己定義 `gpu` 後端介面，後端實作可以替換；先做記錄用後端。
- 瀏覽器後端可以直接用 js 目標 + `extern "js"` 呼叫 WebGPU；也可以參考 kagura 的做法。
- 桌面後端可評估 `Milky2018/wgpu_mbt`。
- Neo 於 2026-12-24 決定 D1 為 native，所以第一個可見畫面用桌面 native 後端，並在 M4 之前評估 `Milky2018/wgpu_mbt`（D2）。做法見 SPEC.md §6。

---

## 4. MoonBit 開發陷阱

1. **舊語法**：derive 已改為 `#derive(...)` 屬性；`Int`／`UInt` 改名 `Int32`／`UInt32`（Updates 2026-11-05）【已查證】。
2. **工具鏈版本**：Neo 已於 2026-12-24 把 Mac 升級到 rc3，與官方最新相同，基準為 moonc `v1.0.0-rc3`（D9）【已查證】。之後工具鏈再升級時，同一段程式的警告可能不同【推測】，升級後要重跑檢查並回頭看 PITFALLS。
3. **目標限制**：C FFI 只能在 native；瀏覽器 API 只能在 js（或經由宿主匯入）【已查證／部分推測】。
4. **`preferred_target = "wasm"`**：`moon info` 預設依模組的 preferred_target 產生 `.mbti`。若之後改成 js 或 native 為主，要留意介面差異【已查證 moon info 說明；影響為推測】。
5. **snapshot 更新**：`moon test --update` 會改寫預期輸出，可能把錯誤變成「通過」。
6. **浮點**：圖形計算用 32 位元浮點時，測試要有容差；本機實測 `Float` 是 32 位元：把 `16777217.0` 存成 `Float` 會變成 `16777216`（moonc rc3）【已查證】。

---

## 5. CI 現況與 MoonBit CI 設計【D5 已決定】

現況【已查證】：

- `moonlight/.github/workflows/stable_check.yml` 位於子目錄，GitHub Actions 只執行 repo 根目錄 `.github/workflows/` 下的 workflow，所以它不會執行。
- 根目錄 `.github/workflows/ci.yml` 只建置 `kotlin/`；docs-only 判斷（dorny/paths-filter）排除 `**/*.md`、`docs/**`、`moonbit/docs/**`。
- ADR 0004 已寫：MoonBit 開始寫程式時，拆成 `ci-kotlin.yml` 與 `ci-moonbit.yml`，或在同一 workflow 用 paths-filter 分成兩個 job。
- Neo 於 2026-12-24 決定（D5）：**把 MoonBit 檢查接進根目錄 CI**。

設計【建議，依 D5】：

1. **新增獨立檔案** `.github/workflows/ci-moonbit.yml`，**不修改**既有 `ci.yml` 與 `pages.yml`。這樣 Kotlin CI 的 docs-only 判斷、Pages 的觸發條件都不會被動到，也符合 ADR 0004 的「拆成兩個 workflow」做法。
2. 里程碑：**M0**。越早接上，M1 之後的每個 commit 在 push 後都能被 CI 檢查。
3. 觸發：`pull_request` 與 `push` 到 `main`，和 `ci.yml` 相同。可以用 `paths` 只在 `moonbit/**` 或 workflow 本身變動時執行；若用 `paths`，只改 `moonbit/docs/**` 的 PR 不必跑 MoonBit 檢查。
4. 步驟（在 `moonbit/moonlight` 下執行，或用 `-C moonbit/moonlight`）：
   - 安裝 MoonBit。
   - `moon version --all`，並檢查輸出包含 `moonc v1.0.0-rc3` 與 `moon 0.1.20261218`，不符就失敗。
   - `moon update`（有相依套件後才需要）。
   - `moon check --target all --deny-warn`。
   - `moon fmt --check`（或 `moon fmt` 後 `git diff --exit-code`，範本用後者）。
   - `moon test --target all`。
   - `moon info` 後 `git diff --exit-code`，確認 `.mbti` 已提交且沒有差異。注意：若範本產生的 `pkg.generated.mbti` 尚未提交，這一步會失敗，所以 M0 要先把它們納入 commit（見 PITFALLS K-003）。
5. **工具鏈固定**【已查證 setup-moonbit README 與 action.yml，2026-12-24】：`moonbit-community/setup-moonbit` 的 `version` 輸入只接受 `latest`、`nightly`、`pre-release`（別名 `stable`→`latest`、`bleeding`→`nightly`），**不能指定 moonc rc3 這種確切版本**。目前官方 `latest` 就是 moonc `v1.0.0-rc3+59b6157b9`、moon `0.1.20261218`。所以固定方式是：
   - action 本身固定到 commit：`moonbit-community/setup-moonbit@04293a8a813bfd4b6c2fce22701b52ae1050d100`（2026-12-24 的 `main`；該 repo 沒有 release tag，README 也建議固定 commit）。
   - `version: latest`，再加一步版本檢查；官方 `latest` 日後前進時 CI 會失敗，提醒升級基準，而不是默默換版本。
   - 若將來要鎖住舊版本，才考慮改用官方安裝腳本下載指定版本；目前不需要。
6. Runner：用 `ubuntu-24.04`，和 `ci.yml` 相同。`--target all` 會編譯 native，但 M1–M3 不執行需要 GPU 或視窗的 native 程式。M4 之後若有 native 執行測試需要 macOS runner，再另外提出。
7. 權限：`permissions: contents: read`。
8. 驗收：本機逐條執行上述指令通過；`git diff` 確認 `ci.yml`、`pages.yml`、`kotlin/` 沒有變動。GitHub 上的實際執行結果要等 Neo push 後才看得到，不由 Grok Build 宣稱已通過。

---

## 6. 決定事項（Neo 於 2026-12-24 決定）

Neo 的原話：「D1: native／D5: moonbit 檢查接到根目錄 CI／D9: 已手動upgrade 到 rc3／其他照預設建議」。

| 編號 | 問題 | 決定（2026-12-24，Neo） | 依據 |
|---|---|---|---|
| D1 | 第一個可見畫面的目標：瀏覽器（js + WebGPU）或桌面 native（macOS） | **native**：第一個可見畫面做 macOS 桌面；瀏覽器後端延後 | Neo 指定 |
| D2 | 桌面後端是否使用 `Milky2018/wgpu_mbt` | 照預設「先評估」。原本預設把評估延到「桌面里程碑」，D1 改為 native 優先後，桌面就是第一個可見畫面，所以評估提前到 **M4 之前**（M3 結束前或 M4 開始時）。評估內容見 SPEC.md §6 | 預設，時間點依 D1 調整 |
| D3 | 瀏覽器是否需要 WebGL2 退路 | 第一階段不做；退路之後再評估。D1 選 native 後，這項在第一階段更不會用到 | 預設 |
| D4 | GLB 載入自行解析或使用 `moonbitstack/moongltf` | 先評估 moongltf 能否讀 myants 的 15 個 GLB；不行再自行解析 | 預設 |
| D5 | 是否把 MoonBit 檢查接進根目錄 CI | **接進根目錄 CI**：在 M0 新增 `.github/workflows/ci-moonbit.yml`，不修改既有 `ci.yml`、`pages.yml`。設計見 §5 | Neo 指定 |
| D6 | 著色器：直接寫目標著色語言，或做 kool KSL 式的 DSL | 第一階段直接寫目標著色語言；native 的 wgpu 使用 WGSL。DSL 之後再評估 | 預設 |
| D7 | 延遲渲染（deferred）是否納入第一階段 | 不納入；先做 forward，保留管線抽象 | 預設 |
| D8 | `moonlight` 的 `preferred_target` 是否從 wasm 改成其他目標 | 暫不改，維持 `wasm` | 預設 |
| D9 | Neo Mac 的 MoonBit 是否升級到 rc3 | **已升級**：Neo 於 2026-12-24 手動升級到 rc3。基準為 moonc `v1.0.0-rc3` | Neo 指定 |
| D10 | UI（對應 kool ui2）何時開始 | M8 只做設計 | 預設 |

D8 與 native 優先是否衝突【分析】：不衝突，維持 `wasm`。
- `preferred_target` 不限制能編譯哪些目標；檢查指令都明確指定 `--target`。`moon info` 預設依模組的 preferred_target 產生 `.mbti`（見 §4 第 4 點）【影響程度為推測】。
- 本文件的檢查與 CI 都明確寫 `--target all`，所以預設目標不會影響驗收。
- 保留 `wasm` 也讓核心層持續在 wasm 目標通過檢查，確保核心不依賴 native C FFI（PITFALLS K-002），將來做瀏覽器版時比較容易。
- native 範例要明確寫 `moon -C moonlight run <範例> --target native` 或 `build --target native`，不要依賴預設目標。
- 若之後發現 `.mbti` 因目標不同而有差異，再重新討論 D8。

---

## 7. 驗收表

| 項目 | 指令（在 `moonbit/`） | 預期 |
|---|---|---|
| 型別與警告 | `moon -C moonlight check --target all --deny-warn` | 成功，0 警告 |
| 格式 | `moon -C moonlight fmt --check` | 結束碼 0 |
| 測試 | `moon -C moonlight test --target all` | 全部通過；測試數隨里程碑增加 |
| 公開介面 | `moon -C moonlight info` 後 `git diff -- moonlight` | 只出現預期的 `.mbti` 變動 |
| 範例執行 | `moon -C moonlight run cmd/main` | 正常結束 |
| 數學 | `moon -C moonlight test math --target all`（package 建立後） | 與已知值相符，容差 1e-5 |
| GLB | 以 myants 的 15 個 GLB 測試 | 全部可解析，統計數字與獨立工具一致 |
| 畫面 | 由 Neo 在 Mac 上以 native 視窗開啟（D1） | 不由 AI 自行宣稱 |
| MoonBit CI | 新增的 `.github/workflows/ci-moonbit.yml` 中各步驟在本機執行（D5） | 全部通過；GitHub 上的結果等 Neo push 後確認 |

範本基準（Linux，moonc rc3，2026-12-24）：前四項中 check、fmt 通過；test 為 0 個測試；`moon info` 產生兩個未追蹤的 `pkg.generated.mbti`。
