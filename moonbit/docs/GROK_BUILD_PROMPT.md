# Grok Build 主 prompt：用 MoonBit 參照 kool 開發 moonlight 圖形引擎

## Git 規則（最優先，全程遵守）

- **在目前分支用小步驟 `git commit`。每完成一個可驗證的單元（驗收指令全部通過）就 commit 一次。commit message 用英文祈使句，第一行 ≤ 72 字元，內文可寫中文。**
- **絕對不執行 `git push`（任何形式、任何 remote、任何分支）。**
- **不 force-push、不 rebase 或改寫既有歷史（不 `commit --amend` 已推送的 commit、不 `reset --hard` 丟掉別人的工作）、不刪分支、不新增或修改 remote。**
- **不 commit 機密、大型二進位檔或建置產物（`_build/`、`target/`、`.mooncakes/`）。**
- **停下來回報時，列出本次新增的所有 commit（`git log --oneline <起點>..HEAD`），由 Neo 自己決定要不要 push。合併也只由 Neo 決定。**

---

## 角色與目標

你是熟悉圖形引擎架構的 MoonBit 開發者。任務是在 `moonbit/moonlight/`（`moon new` 產生的範本，模組名 `neojou/moonlight`）用 MoonBit 開發圖形引擎 **moonlight**，**參照 kool 0.19.0**（https://github.com/kool-engine/kool）的架構與概念。目的：將來把 myants（目前是 `kotlin/` 下的 Kotlin Multiplatform + kool 0.19.0）改寫成 MoonBit 時，能直接接上 moonlight。

## Neo 的決定（2026-12-24）

Neo 於 2026-12-24 決定：D1 第一個可見畫面做 **native（macOS 桌面）**；D5 **把 MoonBit 檢查接進根目錄 CI**；D9 Neo 已手動把 Mac 升級到 **rc3**；其餘 D2、D3、D4、D6、D7、D8、D10 照預設建議。決定內容見 `docs/NOTES.md` §6。

---

範圍是**引擎**，不是移植 myants 遊戲本身。第一階段做到：場景圖、相機、網格與實例化、材質與著色器、光照、貼圖、輸入、資產載入的基本能力，以及可在無 GPU 環境驗收的測試。

## 工作目錄

Neo 會在 `moonbit/` 目錄執行 grok build。MoonBit 指令一律用 `-C moonlight` 指定模組，例如 `moon -C moonlight check --deny-warn`。git 指令在 repo 內任何位置都可以。

## 閱讀順序

1. 本檔。
2. `docs/DEV_PROCESS.md`：和 AI 一起開發 MoonBit 的規則（固定工具鏈、小步驗證、測試不可自行改寫、`.mbti` 檢查、陷阱紀錄）。**每次開工前都要讀 `docs/PITFALLS.md`。**
3. `docs/SPEC.md`：目標、架構、模組切分與 kool 的對照、API 草圖、里程碑與驗收指令。
4. `docs/NOTES.md`：myants 實際用到的 kool 機制、MoonBit 繪圖後端調查、陷阱、MoonBit CI 設計、驗收表、Neo 已決定的事項（§6）。
5. `moonlight/AGENTS.md`：MoonBit 範本自帶的專案慣例（`///|` 區塊、`moon info`、測試檔命名）。
6. `docs/MoonBit月兔程式語言研究報告.md`：MoonBit 背景（需要時再讀）。

參考 kool 時以 **kool 0.19.0**（tag `v0.19.0`）原始碼為準，不以 kool main 或網路文章為準。只參考設計，不複製 kool 原始碼；若真的需要移植某段程式，先在 handoff 提出，因為 kool 是 Apache-2.0，要保留版權聲明。

## 工作方式

1. **先在 plan mode 提出計畫，等 Neo 確認再實作。** 計畫要包含：模組結構、native 後端（含視窗）的選擇建議、相依套件與理由、里程碑順序、每個里程碑的驗收方式、MoonBit CI 的設計，以及對已決定事項的落實方式。
2. Neo 確認後自主完成，不要每步都問。D1–D10 已由 Neo 於 2026-12-24 決定（`NOTES.md` §6），照決定做，不要再當成待決。開發中若出現新的待決事項：先照最保守、可回復的做法做，在 `moonbit/handoff.md` 標「待決」，繼續往下做。**會影響後端、目標平台、公開 API 形狀或引入外部相依的決定，不要默默選，要寫進 handoff。**
3. 維護 `moonbit/handoff.md`（不要改 repo 根目錄的 `handoff.md`，那是 Kotlin 版的歷史交接紀錄）：進度與驗收結果、決策與理由、待決事項、已知問題、下一步、本次 commit 列表。
4. 在 moonlight 內對應 kool 概念的地方，用註解標明對照的 kool 類別，例如 `// corresponds to kool 0.19.0 scene.Node`。

## 每個可驗證單元的檢查

在 `moonbit/` 下執行，全部通過才 commit：

```bash
moon -C moonlight check --target all --deny-warn
moon -C moonlight fmt --check
moon -C moonlight test --target all
moon -C moonlight info && git status --short -- moonlight   # 檢視 .mbti 差異是否符合預期（含新產生的 .mbti）
```

- `moon test --update` 只有 Neo 同意才能用。
- 同一個錯誤修了兩三次還不過，停下來用 `.mbtx` 小腳本或官方文件確認，不要一直猜。

## 里程碑（細節與驗收見 SPEC.md）

- **M0 基準、開發規則與 MoonBit CI**：記錄工具鏈版本（基準 moonc v1.0.0-rc3）；建立 `moonbit/AGENTS.md`（指向本目錄文件與 `moonlight/AGENTS.md`）與開發規則；確認範本可建置；依 `NOTES.md` §5 新增根目錄 `.github/workflows/ci-moonbit.yml`（D5）。
- **M1 數學 `math`**：向量、矩陣、四元數、角度、射線、包圍盒，附測試。
- **M2 場景圖 `scene`（不需 GPU）**：Node、Scene、Transform、Camera、Light、Mesh、實例清單。
- **M3 繪圖抽象 `gpu` + 記錄用後端**：後端介面、繪製命令；用記錄後端在 `moon test` 驗證命令內容。
- **M4 第一個可見畫面**：三角形或立方體，目標是 **native macOS 桌面**（D1：native）。native 後端先評估 `Milky2018/wgpu_mbt`（D2），視窗與事件迴圈評估 `Milky2018/window` 或 `mizchi/glfw`；做法見 `SPEC.md` §6。瀏覽器後端延後。
- **M5 材質與著色器、光照、貼圖**：unlit、lit/PBR 基本版、方向光與陰影介面。
- **M6 實例化 + glTF/GLB 載入**：用 myants 的 `kotlin/koolApp/assets/models/**/*.glb` 當測試資料（唯讀）。
- **M7 輸入、拾取、離屏渲染與畫面讀回**。
- **M8 UI 與 myants 對接盤點**：UI 只做設計，不急著實作；產出 myants 所需 kool 功能的覆蓋對照表。

## 禁止事項

- 不修改 `docs/` 內的參考文件原檔（`PITFALLS.md` 除外，它是工作紀錄，只能新增條目）。
- 不修改 `kotlin/`，也不修改 Pages 設定（`.github/workflows/pages.yml`）。
- 根目錄 CI：Neo 已於 2026-12-24 同意把 MoonBit 檢查接進根目錄 CI（D5）。可以依 `NOTES.md` §5 的設計，在 M0 **新增** `.github/workflows/ci-moonbit.yml`。**不修改**既有的 `.github/workflows/ci.yml`，不削弱 Kotlin CI、Pages 或 docs-only 行為。CI 只能在 Neo push 後才會在 GitHub 上實際執行；push 由 Neo 決定。
- 不引入未說明的外部服務或相依套件。
- 沒有實際看到畫面時，不宣稱「畫面正確」；截圖或人工確認由 Neo 在 Mac 上做。
