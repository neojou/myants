# SPEC：moonlight — 用 MoonBit 參照 kool 0.19.0 的圖形引擎

狀態：設計草案，供 Grok Build plan mode 使用。標記方式：**【已查證】**＝看過原始碼、官方資料或本機實際執行；**【推測／建議】**＝設計判斷；**【已決定】**＝Neo 已決定（日期另註）。

Neo 的決定（2026-12-24）：D1 第一個可見畫面做 **native（macOS 桌面）**；D5 **把 MoonBit 檢查接進根目錄 CI**；D9 Neo 已手動把 Mac 升級到 **rc3**；其餘照預設建議。詳見 NOTES.md §6。

基準：myants `main` @ `97582b5`（2026-12-24 17:06 台北時間，加入 moonlight）；kool tag `v0.19.0`；MoonBit 工具鏈 moonc `v1.0.0-rc3`（Neo 的 Mac 與官方最新相同）。

---

## 1. 目標與非目標

### 目標
1. 用 MoonBit 做出圖形引擎 moonlight，架構與概念參照 kool 0.19.0，讓將來 MoonBit 版 myants 能以相近的概念接上。
2. 引擎 API 至少涵蓋 myants 目前實際用到的 kool 功能（見 §4 與 NOTES.md §2）。
3. 核心層（數學、場景圖、繪製命令）不依賴 GPU 或視窗，能在 `moon test` 中完整測試。
4. 開發過程遵守 `DEV_PROCESS.md`，讓 AI 的錯誤能被編譯器與測試抓到，並累積到 `PITFALLS.md`。

### 非目標（第一階段）
- 不移植 myants 的遊戲邏輯、模擬或 HUD。
- 不修改 `kotlin/`。
- 不追求與 kool 原始碼逐行對應，也不追求一開始就有效能最佳化。
- 物理引擎、編輯器、音效不在範圍內（kool 也把它們放在獨立模組）。

---

## 2. 現況【已查證】

| 項目 | 現況 |
|---|---|
| `moonbit/moonlight/moon.mod` | `name = "neojou/moonlight"`、`version = "0.1.0"`、`preferred_target = "wasm"`、`license = "Apache-2.0"`、沒有相依套件 |
| 原始碼 | `moonlight.mbt` 只有註解；`cmd/main/main.mbt` 印出 `Hello`；測試檔是空的 |
| 本機驗證（Linux，moonc v1.0.0-rc3） | `moon check --target all --deny-warn`、`moon fmt --check` 通過；`moon test --target all` 顯示 0 個測試；`moon run cmd/main` 在 wasm／js／native 都印出 `Hello` |
| `moonlight/AGENTS.md` | 範本自帶：`///|` 區塊、`moon fmt`、`moon info` 與 `.mbti`、`moon test`、snapshot 與 `--update` |
| `moonlight/.githooks/pre-commit` | 只跑 `moon check`；要設定 `core.hooksPath` 才生效，而且 hook 路徑相對於 repo 根目錄，放在子目錄時不會直接生效 |
| `moonlight/.github/workflows/stable_check.yml` | 範本 CI；GitHub 只執行 repo 根目錄的 `.github/workflows/`，所以不會跑 |
| 根目錄 CI | 只建置 `kotlin/`；docs-only 判斷排除 `moonbit/docs/**` |
| Neo 的 Mac 工具鏈 | moonc `v1.0.0-rc3+59b6157b9 (2026-12-22)`、moon `0.1.20261218 (6ec65ea 2026-12-18)`。Neo 於 2026-12-24 手動升級到 rc3（D9），與官方最新相同 |

---

## 3. 架構

### 3.1 分層【建議】

```
app / examples（cmd/*）        視窗（第一階段：macOS 桌面）、主迴圈、範例場景；瀏覽器 canvas 之後再做
        │
engine（應用層）              KoolApplication / KoolContext 對應：場景清單、每幀更新、輸入分派、資產
        │
scene                         Node 樹、Scene、Transform、Camera、Light、Mesh、實例
        │
render                        從場景收集繪製命令、排序、管線設定、材質 → 著色器
        │
gpu（後端抽象）               裝置、緩衝區、貼圖、管線、命令編碼；trait 或介面
   ├── gpu/record             記錄用後端：把命令記成文字，供 moon test 驗證（所有目標可跑）
   ├── gpu/native             桌面後端（native 目標）：第一個可見畫面用（D1）；先評估 Milky2018/wgpu_mbt（D2）
   └── gpu/web                瀏覽器後端（js 目標）：WebGPU；延後到桌面之後
platform                      視窗、canvas 尺寸、時間、輸入事件、檔案讀取（各目標不同實作）
math / util                   數學、顏色、緩衝區
assets                        讀檔抽象、glTF/GLB、影像解碼
ui                            之後再做（對應 kool ui2）
```

原則【建議】：
- 上層不知道下層用哪個 GPU API。kool 也是這樣：`RenderBackend` 介面把 `deviceCoordinates`（NDC 深度範圍與 Y 方向）交給上層，讓 GL、Vulkan、WebGPU 的座標差異被隔離（kool `pipeline/backend/RenderBackend.kt`）。
- 平台相關程式放在各自 package，用 `moon.pkg` 的 `supported_targets` 或 `targets` 限定檔案屬於哪個目標。
- 核心層避免 `extern "C"`，否則無法在 wasm 目標編譯（見 PITFALLS K-002）。

### 3.2 座標與深度【已查證 kool；建議 moonlight】
- kool 的矩陣以 column-major 儲存（`math/Mat4.kt` 註解）。
- kool 的後端座標不同：OpenGL 深度範圍 `-1..1`、Y 向上；WebGPU 與 Vulkan 深度範圍 `0..1`、Y 向下（`RenderBackend.kt` 的 `DeviceCoordinates`）。
- 建議：moonlight 內部統一採 WebGPU 慣例（右手座標、深度 `0..1`），由後端負責轉換；在 SPEC 或程式註解寫明，並用測試鎖住投影矩陣。

---

## 4. 模組切分與 kool 對照

| moonlight package（建議） | kool 0.19.0 對應 | 第一階段責任 | myants 是否用到 |
|---|---|---|---|
| `math` | `math`（Vec2/3/4、Mat2/3/4、Quat、Angle、Ray、spatial/BoundingBox、Easing） | 向量、矩陣、四元數、角度、射線、AABB、插值 | 是（Vec2f、Vec3f、MutableMat4f、QuatF、Easing、BoundingBoxF） |
| `util` | `util`（Color、Buffer、Time、MsdfFont） | Color、時間步進資料、位元組緩衝區 | 是（Color、Time、Uint8Buffer、ColorGradient、MsdfFont） |
| `scene` | `scene`（Node、Scene、Transform/TrsTransform、Camera、Light、Mesh、MeshInstanceList、VertexLayouts、InstanceLayouts、Model） | 場景圖、更新回呼、相機、光源、網格、實例 | 是（Scene、Node、Mesh、addMesh、MeshInstanceList、OrthographicCamera、Light、TrsTransformF） |
| `scene/geometry` | `scene/geometry`（MeshBuilder 等） | 立方體、球、平面、quad、圓柱等產生器 | 間接（形狀由 myants 自行組合或來自 GLB） |
| `render` | `pipeline`（RenderPass、DrawPipeline、PipelineConfig、BlendMode、CullMethod、DepthCompareOp） | 繪製清單、管線狀態、排序、透明 | 是（BlendMode、CullMethod、DepthCompareOp） |
| `render/texture` | `pipeline/Texture`、`BufferedImageData2d`、`SamplerSettings`、`TexFormat` | 2D 貼圖、取樣設定、格式、由 CPU 資料建立貼圖 | 是 |
| `render/offscreen` | `OffscreenPass2d`、`FrameCopy` | 渲染到貼圖、畫面讀回 | 是（巢穴顯示、截圖） |
| `render/shadow` | `util/SimpleShadowMap`、CascadedShadowMap | 陰影貼圖介面；先做單張 | 是（SimpleShadowMap 2048） |
| `shader` | `modules/ksl`（KslUnlitShader、KslPbrShader）、`pipeline/deferred` | 材質描述與著色器來源；第一階段直接寫 WGSL 或目標語言，之後再考慮 KSL 式的著色器 DSL | 是（KslUnlitShader、deferredKslPbrShader、自訂 RimShader） |
| `gpu` | `pipeline/backend/RenderBackend` | 後端介面與能力查詢（例如是否支援 compute） | 是（`ctx.backend.features.computeShaders`、後端名稱） |
| `platform` | `KoolContext`、`KoolWindow`、`KoolApplication` | 視窗／canvas、尺寸、主迴圈、時間 | 是（KoolApplication、addScene、addUiScene） |
| `input` | `input`（PointerInput、KeyboardInput、InputStack） | 指標、鍵盤、滾輪、拖曳、事件消耗 | 是 |
| `assets` | `Assets`、`AssetLoader`、`modules/gltf` | 讀取位元組、影像、glTF/GLB | 是（loadBlob、loadTexture2d；GLB 由 myants 自行解析） |
| `ui` | `modules/ui2` | 只做設計與介面盤點 | 是（HUD、面板、MsdfFont） |

---

## 5. API 草圖（模組與責任層級，不是最終簽名）

以下只描述責任與大致形狀，命名與簽名由 Grok Build 在計畫中提出，並以 `moon info` 產生的 `.mbti` 為準。

- `math`：`Vec2`、`Vec3`、`Vec4`、`Mat4`、`Quat`、`Ray`、`Aabb`。提供 `look_at`、`perspective`、`orthographic`、TRS 組合、反矩陣、矩陣乘向量。浮點預設 `Float`（32 位元），與 kool 的 `*f` 型別對應。
- `scene`：
  - `Node`：名稱、父節點、子節點、區域變換、可見性、每幀更新回呼（對應 `Node.onUpdate`）。
  - `Scene`：根節點，加上相機、光照、清除顏色、主 render pass（對應 `Scene.camera`、`Scene.lighting`、`Scene.clearColor`）。
  - `Transform`：TRS（位移、旋轉四元數、縮放）。
  - `Camera`：透視與正交；正交相機要支援自訂 left/right/bottom/top（myants 俯視相機這樣用），以及 near/far。
  - `Mesh`：頂點資料、索引、頂點佈局、材質、實例清單、是否投影。
  - `InstanceList`：每個實例的模型矩陣與顏色（對應 `InstanceLayouts.ModelMatColor`）。
  - `Light`：方向光、點光；環境光。
- `render`：把 Scene 轉成 `DrawCommand` 清單（網格、管線、綁定資料、實例數）；管線設定包含混合、剔除、深度比較、深度寫入。
- `gpu`：後端介面：建立緩衝區、貼圖、管線；開始／結束 render pass；繪製；讀回。能力查詢：後端名稱、是否支援 compute。
- `shader`：材質型別（Unlit、Lit／PBR 參數：base color、roughness、metallic、emissive），以及材質到管線的對應。
- `platform`：`App`：建立場景、加入場景、每幀呼叫更新與繪製；時間（delta、frame 編號）。
- `input`：指標位置、按鍵狀態、滾輪、拖曳距離；鍵盤事件；可消耗事件（對應 `Pointer.consume`）。
- `assets`：`Loader` trait：依路徑讀位元組；GLB 解析成網格與材質。

---

## 6. 繪圖後端（D1、D2、D3 已由 Neo 於 2026-12-24 決定）

調查結果見 NOTES.md §3。摘要【已查證】：
- `Milky2018/wgpu_mbt@0.16.2`：wgpu-native 的 C API 綁定，只支援 native；macOS 列為 supported，Linux／Windows 為 experimental。
- `moonbitstack/moonwgpu@0.2.0`：WebGPU API 的 MoonBit 實作；memory 後端可在所有目標測試；Vulkan 與 GLES 後端存在；**瀏覽器（`navigator.gpu`）、Metal、D3D12 後端目前是拒絕所有呼叫的 stub**。
- `mizchi/kagura@0.8.0`：遊戲引擎，瀏覽器用 js 目標 + WebGPU，桌面用 wgpu-native + GLFW。
- `moonbit-community/three@0.2.1`：three.js r187 的 MoonBit 移植，只在 JS 後端。

做法：
1. 先定義自己的 `gpu` 後端介面，並實作**記錄用後端**，讓 M1–M3 完全不依賴 GPU。【建議】
2. **第一個可見畫面做 native macOS 桌面**（D1，Neo 2026-12-24 決定）。瀏覽器後端（js 目標 + WebGPU）延後；瀏覽器 WebGL2 退路第一階段不做（D3）。
3. native 後端做法（D2 照預設：先評估 `Milky2018/wgpu_mbt`）：
   - `Milky2018/wgpu_mbt@0.16.2` 是 wgpu-native C API 的綁定，只支援 native；README 把 macOS 列為 supported（在它自己的 CI 驗證 Metal 執行與 host-backed surface 測試），Linux／Windows 為 experimental。【已查證 README】
   - native 函式庫：預設 **static** 連結模式，prebuild hook（`build.js`，需要 Node.js）會自動下載並連結固定版本的 wgpu-native `v29.0.1.1`；dynamic 模式要另外解壓上游 release。可用 `MBT_WGPU_NATIVE_ROOT`、`MBT_WGPU_NATIVE_CACHE_DIR` 重用已下載的檔案。【已查證 README、build.js】
   - 視窗：`wgpu_mbt` 本身不建立視窗；它的相依 `Milky2018/windowing` 只定義視窗 handle 介面。候選：`Milky2018/window@0.6.2`（winit 風格，README 寫支援 native macOS AppKit），或 `mizchi/glfw@0.2.4`（需要系統安裝 GLFW，macOS 用 `brew install glfw`）。【已查證 mooncakes 頁面】
   - 評估方式：在 M3 結束前或 M4 開始時，用一個最小的 native 範例確認「建立視窗 → 建立 surface → 清除畫面」能在 Neo 的 Mac 上跑起來，並記錄下載量、連結方式與工具鏈相容性。評估結果與選擇理由寫進 `moonbit/handoff.md`；若 `wgpu_mbt` 不可用，先回報，不自行改用其他後端。
   - 仍不確定的地方：`wgpu_mbt` 與 moonc rc3 的相容性尚未實測；它在 Linux box 上的一個 native 測試曾中止（見 NOTES.md §3.2），macOS 上是否正常要在 Mac 上確認；視窗套件選哪一個尚未比較。
4. 不建議直接把 `moon3d` 當成 moonlight 核心：它的 API 不是 kool 風格，且相依一整組 moonbitstack 套件；可作為參考。【建議】

---

## 7. 里程碑與驗收

所有指令在 `moonbit/` 下執行。每個里程碑結束都要通過「共同檢查」：

```bash
moon -C moonlight check --target all --deny-warn
moon -C moonlight fmt --check
moon -C moonlight test --target all
moon -C moonlight info
git status --short   # 確認 .mbti 變動符合預期，沒有多餘產物
```

| 里程碑 | 內容 | 驗收（除共同檢查外） |
|---|---|---|
| M0 基準、規則與 MoonBit CI | 記錄 `moon version --all`（基準 moonc v1.0.0-rc3）；建立 `moonbit/AGENTS.md` 與 `moonbit/handoff.md`；把範本 `cmd/main` 保留或改名為範例入口；依 NOTES.md §5 新增根目錄 `.github/workflows/ci-moonbit.yml`（D5） | `moon -C moonlight run cmd/main` 正常；`moonbit/AGENTS.md` 連到 docs 與 PITFALLS；handoff 記錄工具鏈版本；`git diff --stat` 顯示既有 `ci.yml`、`pages.yml`、`kotlin/` 沒有變動；CI 步驟在本機逐條執行通過；GitHub 上的實際結果等 Neo push 後確認 |
| M1 數學 | `math` package：向量、矩陣、四元數、角度、射線、AABB | 測試涵蓋：矩陣乘法順序、TRS 組合、look_at、透視與正交投影的已知值、四元數旋轉；與手算值比對，容差 1e-5 |
| M2 場景圖 | `scene`：Node 樹、世界矩陣、Scene、相機、光源、Mesh、實例清單、更新回呼 | 測試：父節點變換傳遞到子節點；正交相機投影；更新回呼每幀被呼叫一次；不需 GPU |
| M3 繪圖抽象 | `gpu` 介面 + 記錄用後端；`render` 從場景產生繪製命令 | 測試：固定場景 → 固定命令序列（以明確斷言比對，不用 `--update`）；透明物件排序；隱藏節點不產生命令 |
| M4 第一個畫面 | 目標為 **native macOS 桌面**（D1）。先完成 native 後端評估（D2，見 §6），再在 macOS 視窗畫出三角形，然後畫立方體 | `moon -C moonlight build --target native` 成功；提供在 Mac 上的啟動指令與預期畫面說明；實際畫面由 Neo 在 Mac 上確認。native 視窗程式不能在沒有畫面的環境驗收 |
| M5 材質、光照、貼圖 | Unlit、Lit／PBR 基本版；方向光與環境光；由 CPU 資料建立 2D 貼圖與取樣設定 | 記錄後端測試材質 → 管線對應；範例場景可執行 |
| M6 實例化與 glTF/GLB | 實例化繪製；GLB 載入（D4 已決定：先評估 `moonbitstack/moongltf` 能否讀 myants 的 15 個 GLB，不行再自行解析） | 用 myants 的 `kotlin/koolApp/assets/models/**/*.glb`（15 個，唯讀）測試：解析出的頂點數、索引數、節點數與獨立工具的結果一致；壞檔回傳錯誤而不是崩潰 |
| M7 輸入、拾取、離屏與讀回 | 指標／鍵盤事件、螢幕座標轉地面或射線拾取、OffscreenPass、畫面讀回 | 測試：座標轉換的已知值；離屏 pass 在記錄後端產生正確命令；讀回流程在可用後端驗證 |
| M8 UI 與對接盤點 | UI 層設計；產出「myants 用到的 kool 功能 ↔ moonlight 狀態」對照表 | 對照表寫入 `moonbit/handoff.md` 或 `moonbit/docs/` 新檔；未覆蓋項目列出原因 |

里程碑順序可以在計畫中調整，但 M1–M3 必須先於任何 GPU 後端工作，確保核心可在無 GPU 環境驗收。

---

## 8. 測試策略

- 數學與場景：明確數值斷言，容差 1e-5。
- 渲染：記錄用後端把命令輸出成結構化資料，測試逐項斷言。
- 畫面：只能由人或截圖比對確認；沒有 GPU 的環境不宣稱畫面正確。
- 跨目標：核心層每個測試都要在 `moon test --target all` 通過。平台專用 package 用 `supported_targets` 限定。
