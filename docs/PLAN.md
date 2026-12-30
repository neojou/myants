# myants

換手時只更新這份。設計長文在 `docs/programming/`，索引見 `docs/programming/README.md`。

## 目標

初步目標是復刻 [AntSim_V2](https://github.com/nilsgollub/AntSim_V2)（nilsgollub，MIT）。實作用 Kotlin Multiplatform 與 kool 0.19.0：desktop JVM 是主要目標，js 要能編譯、能跑基本版。模擬行為、操作與英／德 UI 文案跟來源；刻意差異只記在 `docs/programming/myants_antsim_deviations.md`。

左側世界視窗要做成高品質的 3D 環境，畫面力求最好。角色與物品以 glTF 2.0 設計。缺檔或載入失敗時仍要有程序幾何退路，沒有任何 `.glb` 也要能跑。

將來可能做第一人稱：玩家化身一隻螞蟻，直接進入左側 3D 場景，去搬糖、搬蛋白質或作戰。相機可以自由旋轉的只有這個模式。玩家意圖以後才交給模擬，相機與渲染不寫 sim。設計預留在 `docs/programming/camera_modes_and_ant_pov.md`（該文件的 P6）。`CameraMode.ANT_POV` 目前只留介面，`CameraDirector` 拒絕切過去。沒有寫進下面的 Next 之前，不要實作第一人稱，也不要新增會改模擬結果的玩家操作。

## Status

- 日期：2026-12-31
- Agent：Grok Bot Coder
- 版本：0.18.0（tag `v0.18.0` 與 GitHub Release 已建立；#45 已關閉）
- SHA：f3e542f1a81c0e61d08374d76dded9c59a01d471（origin/main，2026-12-31）
- 目錄重組 #143 已完成：PR #144、#145、#146 均已合併，#143 已關閉。Kotlin 專案與 Gradle 指令現在都在 `kotlin/` 下；MoonBit 在 `moonbit/`，研究報告在 `moonbit/docs/MoonBit月兔程式語言研究報告.md`。
- M5 完成：#148（PR #151，`3d595ed`，蟻后、卵、幼蟲、蛹 glTF）與 #149（PR #152，`f3e542f`，蟻巢入口與動態剖面 glTF）已合併；#13 與 #52 已關閉。右側巢穴改為 glTF 模組（`nest/chamber_rim`、`tunnel_seg`、`chamber_floor`），室外巢口使用 `nature/nest_entrance.glb`，缺檔退回程序繪製。蟻后、卵、幼蟲、蛹也使用 glTF，缺檔退回程序繪製。Medium 300 蟻 fps 已量，見 [docs/perf/52-fps.md](perf/52-fps.md#2026-12-30-neo-macos-實測)。
- 目前仍開的 Kotlin 項目：
  - #93：升級 kool 前的檢查清單，待命。
- M6（Ant POV／第一人稱）依 Neo 決定暫緩。沒有寫進 Next 之前，不要實作第一人稱。
- 以下各條是當時的進度紀錄。原本寫成未合併、或 PR 仍待審查的項目，後來都已合併或關閉，不再是待辦。

- 內容：M1、M2 在 v0.15.0。M3 在 v0.16.0（642f082）。0.17.0 涵蓋其後的介面語言，以及 M4 Inspect。M5 的左側室外這段在 0.18.0：工蟻與兵蟻（頭和胸分開、腰收細、肚子是一顆橢圓；兵蟻頭仍較大）、獵物、捕食者、蜘蛛、鍬形蟲（鍬形蟲剪影，頭近黑，鞘翅是深栗褐的整片盾）、瓢蟲（圓背法線朝外，俯視的背被正午打成飽和紅，黑點，頭和前胸是黑的）、糖、蛋白、小石、落葉、時鐘石。時鐘石的數字平貼在石面，顯示本地時與分。冒號在時與分正中，每秒明暗。直畫是上下兩格，1 與 7 連成兩格。右側巢穴改為 glTF 模組（`nest/chamber_rim`、`tunnel_seg`、`chamber_floor`），室外巢口使用 `nature/nest_entrance.glb`，缺檔退回程序繪製。右側巢穴是深暖褐土壤，房間有切邊，巢內蟻分得開頭與身體。左側 3D 的草和花是三葉草 glTF，有的叢開白花。Classic 2D 的草仍是程序繪製。左上角 HUD 不印版號，版號在 About。圖形面板的草密度和相機傾角滑桿在拖動時重畫黃點和數字。Inspect 不寫回模擬。模擬沒有為這隻鍬形蟲改數值。
- #62：12 個室外 glb 的材質改成跟 runtime 顏色一致（只改 tools 和資產），當時在分支 `feat/62-glb-materials`。後來已合併，#62 已關閉。時鐘石暖灰、數字 #E9C46A、三葉草花三色已由 #66 完成。
- #62 上色：時鐘石暖灰、數字 #E9C46A、三葉草花三色，當時在分支 `feat/62-clock-clover-colors`，後來已合併；glb 材質在 #65。
- #68 戶外光照：太陽／月光／環境光／bloom／數字自發光改成美術目標值，SkyCube IBL 改成固定去藍漸層，當時在分支 `feat/68-outdoor-lighting`，後來已合併，#68 已關閉；對照圖在 `docs/screenshots/68-lighting/`。
- #61（M4 Inspect 美術必改 4 項）：浮動卡、雙環選取圈、Follow 狀態色、文字層級；色條一律用 onSurfaceVar，當時在分支 `feat/61-inspect-art`，後來已合併，#61 已關閉。實機截圖還沒拍。
- #75 三葉草花／葉／地面材質改成美術目標值：已合併（PR #78）；量測在 `docs/screenshots/75-clover/`。
- #76 固定構圖截圖模式 `shot=specimen`：已合併（PR #77）；截圖與重現性數據在 `docs/screenshots/76-specimen/`。
- #79 蟻身淡灰（甲殼 roughness 太低，俯視正午高光蓋過黑色）與瓢蟲黑點對比：已合併（PR #80）；量測在 `docs/screenshots/79-chitin/`。
- #48 theme token 第二輪與 #82 antColor 接上 glTF 蟻：已在 PR #85 合併。
- #52 glb 退回測試與 Medium 300 蟻 fps：PR #88 已合併（當時在分支 `feat/52-gltf-fallback-fps`）。web 在 headless SwiftShader（無 GPU，鎖定 Medium）約 1.6 fps，僅供參考，桌面因 kool 在 Linux 強制 Wayland、box 沒有 compositor 而量不到；結果與 Neo 本機重現步驟見 `docs/perf/52-fps.md`；#52 等 Neo 的 desktop 數據再關。（2026-12-31 更新：2026-12-30 Neo macOS 實測，Desktop JVM 平均 59.98 fps、1% low 54.98 fps；Web Chrome 平均 60.0 fps、1% low 59.52 fps。兩邊被 60 Hz 垂直同步鎖住，Medium 300 蟻 ≥ 60 fps 達標；量測早於 PR #152 合併，已含 #148。#52 已關閉。）
- #81 鍬形蟲霧面與 `specimenCritter=beetle`：已合併（PR #89）；量測在 `docs/screenshots/81-beetle/`。
- #83 `shot=specimen-night` 與暫停畫面鎖時鐘（動畫改用 `RenderState.animTime`）：已合併（PR #90）；量測在 `docs/screenshots/83-specimen-night/`。
- #94 工蟻／兵蟻甲殼法線朝外＋正確法線下 `antChitin` (0.036,0.036,0.039)、`CHITIN_ALBEDO_SCALE` 0.52：已合併（PR #95）；量測在 `docs/screenshots/94-ant-normals/`。
- #84 共用白天甲殼 rim（方案 C：無側面基底 `rimColor × k × pow(1 − N·V, p)`，`RIM_DAY` 0.10、`RIM_EXP` 4.0，暖色；蟻頭胸腹與鍬形蟲身體，瓢蟲不套用）：已合併（PR #98，main `2eaa03b`）。正午輪廓合格帶以 ART_DIRECTION §6.8 為準：#105 後改用 `contour.py --body` 本體帶（工蟻 1.15–1.35、鍬形蟲 1.07–1.16；內部中位數 1.000）。夜間參數見 #91；量測腳本在 `docs/screenshots/84-rim/`。
- #91 夜間月光 rim（同一套 `RimShader`：夜間 `moonColor`、`RIM_NIGHT` 0.45、`RIM_EXP_NIGHT` 2.5；瓢蟲殼夜間 0.6×、正午 0；白天 #98 行為不變）：已合併（PR #105，main `b405ae4`）。Artist 首審 FAIL（觸角、鍬形蟲大顎被套 rim）已修：觸角與大顎移到不套 rim 的批次；夜間合格帶（本體帶，`contour.py --body`）由 Artist 在 #105 定案，兩輪重量與圖在 `docs/screenshots/91-night-rim/`。正午工蟻 2px edgeGain 因觸角不再亮降到 1.132；Artist 裁決改用本體帶判定（1.237），2px 只記錄。夜間合格帶（工蟻 1.75–2.55、鍬形蟲 2.10–3.25）寫進 §6.8（PR #106）。
- #86 3D 自選蟻色（Grok Bot Coder，2026-11-12，分支 `feat/86-copper-chitin`，當時 PR 待 QE／Artist）：Copper（預設）室外改真銅色 `copperChitin`，Black 改用 `antChitin`，其他色票／自訂 hex 鉗到線性 Y ≤0.065。量測與圖在 `docs/screenshots/86-copper/`；ART_DIRECTION 條文歸 #108。後來已合併，#86 已關閉。
- #87 文字按鈕 `TextButton` 與費洛蒙回家色（Grok Bot Coder，2026-11-25，分支 `feat/87-button-selected`，當時 PR 待 QE／Artist）：工具列、對話框、面板、語言選單、Inspect Follow 改用同一個 `TextButton`（selected 時面板按鈕變紫）；`PheromoneColor.pack` 成為 3D 與 Classic 2D 的唯一費洛蒙色函式，home 改 `#0088D9`。量測與前後截圖在 `docs/screenshots/87-buttons/`；ART_DIRECTION 條文在 PR #114。Checkbox／Slider 是 #115。後來已合併，#87 已關閉。
- #115 Checkbox／Slider 改用 MyantsTheme（Grok Bot Coder，2026-12-02，分支 `feat/115-checkbox-slider`，當時 PR 待 QE／Artist）：新 `MyantsCheckbox`／`MyantsSlider` 與純函式 `checkboxVisual`／`sliderVisual` 取代 kool 預設橙／青（8 個 Checkbox、27 條 Slider）；on 用 `primary`，Checkbox hover／pressed 必做，Slider hover／拖曳也做。量測與前後截圖在 `docs/screenshots/115-checkbox-slider/`；ART_DIRECTION 條文由 PM 另開文件 PR；標籤字（#122）、ComboBox／捲軸（#121）不在本張。後來已合併，#115 已關閉。
- #109 敵群蟻殼 `rivalChitin` 與 Inspect 所屬群（Grok Bot Coder，2026-11-26，分支 `feat/109-rival-chitin`，當時 PR 待 QE／Artist）：敵群室外蟻殼改為 Gold 鉗制字面值 (0.0857, 0.0644, 0.0104)；新增 `specimenRival=1` 構圖；Inspect 蟻卡片加「群」一列（四語）。量測與圖在 `docs/screenshots/109-rival/`；ART_DIRECTION 條文由 PM 另開文件 PR。R9 桌機實拍待 Neo。後來已合併，#109 已關閉。
- #112 `night.py` 加印 N4 的 Δ(B−R) 中位與加上的線性光 B/R（Grok Bot Coder，2026-12-02，分支 `feat/112-night-delta-br`）：本體帶抬亮像素印「IMG − 同 build 夜 k0」逐像素 Δ(B−R) 中位與線性加光 B/R；`86-copper/verify.sh` §3 加 Black 對 main 同色票的 cmpfps。ART_DIRECTION 條文已在 #111，本 PR 不改。#110 Copper 夜圖實跑 Δ(B−R)=+9.0、B/R=1.13。
- #103 兵蟻 specimen 構圖 `specimenCaste=soldier`（Grok Bot Coder，2026-12-02，分支 `feat/103-specimen-soldier`，當時 PR 待 QE／Artist）：只做第一步的截圖流程，把 `shot=specimen*` 蟻位換成 colony 0 的兵蟻；不帶參數與 main 逐像素相同。兵蟻輪廓合格帶已由 Artist 定案、寫進 ART_DIRECTION §6.8（PR #126）：正午本體帶 edgeGain 1.08–1.17、內部中位數 ≤1.01、內部平均 ≤1.01；夜間 edgeGain 2.50–4.00、內部中位數 ≤1.60、內部平均 ≤1.30、core/gnd ≤1.5。夜間 N4 最亮 15% 絕對 B−R 對兵蟻只記錄，改看 Δ(B−R) 中位與 B/R（理由同 #110 Copper）。`RIM_DAY`／`RIM_NIGHT`、工蟻帶、鍬形蟲帶不改。本 PR 不改 `contour.py`、工蟻合格帶、sim。構圖說明見 MEASURE.md §11，圖在 `docs/screenshots/103-soldier/`。後來已由 PR #125 合併，#103 已關閉。
- #107 thinGain 改逐像素增益中位數（Grok Bot Coder，2026-12-02，分支 `feat/107-thingain-median`）：`contour.py --body` 與 `night.py` 的 thinGain 改為 L_IMG/L_K0 逐像素中位數，舊值另印 thinGainOld；night.py 依 #119 Artist 建議，加光紅分量為 0 且藍 >0 印 B/R=inf、負加光印 B/R=nan(neg)，行尾加 N4 pass/FAIL。不加 --body 時 contour.py 輸出不變。ART_DIRECTION 不改。91-night-rim 已提交圖正午鍬形蟲 thinGain 1.000、夜間蟻／鍬形蟲 1.000。
- #129 hotfix：`Ant.hasColony` 取代 InspectCopy 對 `UninitializedPropertyAccessException` 的 catch，CI 加入 `compileCommonMainKotlinMetadata`（Grok Bot Coder，2026-12-03，分支 `fix/129-has-colony-metadata`）。未設 colony 時蟻卡片仍不加「群」列；sim 行為不變。ART_DIRECTION 不改。
- #121 ComboBox／ScrollArea／捲軸改用 MyantsTheme（Grok Bot Coder，2026-12-10，分支 `feat/121-combobox-scroll-theme`，當時 PR 待 QE／Artist）：新 `MyantsComboBox`／`MyantsScrollArea` 與純函式 `comboBoxVisual`／`scrollVisual` 取代 Graphics 兩個 ComboBox、Params／Analysis 的 ScrollArea 與捲軸的 kool 預設青色（`#286474`、`#219EBC`、`#143D52`）；ScrollArea 底透明，X4 Params 滑桿未填軌道對實際背景日 3.20／夜 3.86（原 2.60）。量測與前後截圖在 `docs/screenshots/121-combo-scroll/`；規格 Artist #115 §6；ART_DIRECTION 不動。接著 #122（全域標籤 `onBackground`→`onSurface`）。後來已合併，#121 已關閉。
- #122 全域 UI 文字改 `onSurface`（Grok Bot Coder，2026-12-17，分支 `feat/122-onsurface-text`，當時 PR 待 QE／Artist）：`applyControlRadius()` 把每個 `UiSurface` 的 kool `onBackground`（預設 `#DCF7FF`）換成 MyantsTheme `onSurface`（`#EEEEEE`），Analysis 內文、HUD、工具列標籤、面板標題、對話框與 tooltip 一起改；畫面中 `#DCF7FF` 為 0，文字對工具列底 12.21、面板底日 12.26／夜 14.41。量測與前後截圖在 `docs/screenshots/122-onsurface/`；ART_DIRECTION 不動。接著 #133（ComboBox 選取項，依 Artist 規格）。後來已合併，#122 已關閉。
- #136 左上角 HUD 排版（Grok Bot Coder，2026-12-23，分支 `feat/136-hud-layout`，當時 PR 待 QE／Artist）：依 Neo 決定改為標籤欄＋數值欄（左欄寬各語言執行期量）、每列第一個數字靠左（幀率、蛋白質、糖維持固定寬欄位靠左），族群列與蟻后年齡列後面的括號、分隔詞和單位字緊排，整段放在等於原保留位數總寬的固定寬容器內靠左（Neo 決定方案 A，依 Artist 緊排修法）、蛋白質與糖拆成兩列（HUD 5 行）、蟻后年齡秒數固定兩位，四種語言一起改；ART_DIRECTION §2 補一句「HUD 為標籤欄＋數值欄兩欄，數值欄內數字靠左」。量測與截圖在 `docs/screenshots/136-hud-layout/`。後來已合併，#136 已關閉。
- #67 CJK 字型子集補「鍬」、Inspect 繁中改「鍬形蟲」（Grok Bot Coder，2026-12-23，分支 `feat/67-cjk-kuwagata`，當時 PR 待 QE／Artist）：只在圖集空白處追加 U+936C，原 656 個 glyph 不變；日文、德文、英文名稱不變；重產步驟見 `docs/programming/cjk_font_subset.md`，截圖在 `docs/screenshots/67-kuwagata/`。後來已由 PR #138 合併，#67 已關閉。
- #92 HUD SVG 圖示偶發退回文字（Grok Bot Coder，2026-12-23，分支 `feat/92-hud-icon-load`，當時 PR 待 QE）：根因是 HUD 在圖示非同步載入完成前就畫出，不是載入失敗；改為等所有圖示載入或失敗後才建立 UI。後來已由 PR #139 合併，#92 已關閉。
- #127 量測腳本加兵蟻選項（Grok Bot Coder，2026-12-24，分支 `feat/127-soldier-measure-options`，當時 PR 待 Artist／QE）：`contour.py`、`night.py`、兩份 `rim.py`、`measure.py` 加 `--soldier`，前三者另加獨立 `--redhead`；不帶選項時輸出與 main 相同。只改 `docs/screenshots/` 下的腳本與說明，不改渲染與 sim。後來已合併，#127 已關閉。
- #51 GitHub Pages 部署自動化與 web 煙霧檢查（Grok Bot Coder，2026-12-24，分支 `ci/51-pages-deploy`，當時 PR 待 CI／QE）：新增 `pages.yml`（只在 tag `v*.*.*` 與 `workflow_dispatch` 觸發）、版號寫入腳本 `scripts/pages-stamp-version.sh` 與煙霧檢查 `scripts/pages-smoke.sh`，各附本機測試。PR 階段不部署、不推 tag；合併後由 Neo 決定何時觸發，若 Pages 來源不是「GitHub Actions」需先在 Settings → Pages 修改。後來已由 PR #141 合併，#51 已關閉。
- #53 清理過期遠端分支與文件整理（Grok Bot Coder，2026-12-24，分支 `chore/53-cleanup`）：遠端分支清單只貼在 #53 給 Neo 決定，沒有刪除任何分支；dead code 檢查沒有可確認移除的項目；`docs/programming/README.md` 加「開發筆記（docs/AI）」索引；範圍內舊文件的蟲名統一為「鍬形蟲」，只改名稱。後來已由 PR #142 合併，#53 已關閉。
- 下一步（2026-12-31）：M5 完成，#148 蟻后、卵、幼蟲、蛹 glTF（PR #151，`3d595ed`）與 #149 蟻巢入口與動態剖面 glTF（PR #152，`f3e542f`）已合併。右側巢穴改為 glTF 模組（`nest/chamber_rim`、`tunnel_seg`、`chamber_floor`），室外巢口使用 `nature/nest_entrance.glb`，缺檔退回程序繪製。下一階段（M6 或 LOD／行走動畫）等 Neo 決定，目前不開新 milestone；#93 待命。M6（Ant POV／第一人稱）依 Neo 決定暫緩。Kotlin 專案與 Gradle 指令都在 `kotlin/` 下。不 push main、不關 issue、不改版號。
- 工作方式：`handoff.md` 第 0 節，以及 `docs/AI/How-To-Grok-build-one-AI-developing-approach.md`。

已完成、仍有效的結構：

- `AppSession` 是組合根，加上 `session/` 底下的 SimClock、CameraState、ToolController、ViewState、HudState、CinemaDirector、ShotPose、TunerOverrides、FpsCounter。
- `AntSimUi.kt` 只留組合。HUD、工具列、About、各面板在 `ui/` 與 `ui/panels/`。面板用 `session/Panel` enum。
- 指標事件走 `input/PointerRouter`。3D 地面拾取用 `TopDownCamera.screenToGround`（OrthoGround，不用 unProjectScreen）。

已落地：

- 左側 3D 俯視世界；Grafik 可切 Classic 2D，不必重啟。
- 室外工蟻 `worker_black.glb`、兵蟻 `soldier.glb`（頭和胸分開、腰收細、肚子是一顆橢圓，腿較細；顏色仍跟群，兵蟻頭仍是紅的）、蚜蟲，以及獵物、捕食者、蜘蛛、鍬形蟲（鍬形蟲剪影，鞘翅是深栗褐的整片盾）、瓢蟲（圓背法線朝外，俯視的背被正午打成飽和紅，黑點，頭和前胸是黑的）。糖與蛋白、小石、落葉、時鐘石體也是 glTF。載入失敗退回程序網格。右側巢穴改為 glTF 模組（`nest/chamber_rim`、`tunnel_seg`、`chamber_floor`），室外巢口使用 `nature/nest_entrance.glb`，缺檔退回程序繪製。Classic 2D 仍是程序繪製。
- 時鐘石上的數字平貼在石面，是本地時與分。冒號在時與分正中，每秒明暗。直畫是上下兩格。Classic 2D 用同一組比例，冒號不閃。左側 3D 的草是貼地的三葉草叢，約五叢有兩叢開白花。Classic 2D 的草、屍體仍是程序幾何。3D 的蟻后與卵、幼蟲、蛹使用 glTF（#148，PR #151），缺檔退回程序繪製。
- 右側 3D 巢穴直接畫在 present 場景，不走會變黑的離屏貼圖。土壤是深暖褐，下半更深。房間有較亮的切邊和較暗的地板，通道較窄。巢內蟻分成腹、胸、頭，兵蟻頭是紅的。右側巢穴改為 glTF 模組（`nest/chamber_rim`、`tunnel_seg`、`chamber_floor`），室外巢口使用 `nature/nest_entrance.glb`，缺檔退回程序繪製。
- 第一人稱未做。

已量：Medium、雙群約 300 蟻 ≥ 60 fps（2026-12-30 Neo macOS 實測，Desktop JVM 平均 59.98 fps、1% low 54.98 fps；Web Chrome 平均 60.0 fps、1% low 59.52 fps。兩邊被 60 Hz 垂直同步鎖住，Medium 300 蟻 ≥ 60 fps 達標；量測早於 PR #152 合併，已含 #148；見 [docs/perf/52-fps.md](perf/52-fps.md#2026-12-30-neo-macos-實測)）。

未達標／未量（沿用 deviations，其餘項目維持原狀）：Ultra 1200 蟻是否 ≥ 30 fps；GL 3.3 context；費洛蒙貼圖上下與螞蟻朝向是否與移動一致（靜態圖看不出）。

## Now

M3 已在 origin 的 v0.16.0（642f082）。順序與範圍在 `handoff.md` 第 3 節。

| 順序 | Issue | 狀態 |
|---|---|---|
| 1 | #22 建置維護（不升級 Gradle） | 本機已做 |
| 2 | #39 `noteDrag` 測試 | 本機已做 |
| 3 | #36 Classic 2D 拆到 `classic2d/` | 本機已做 |
| 4 | #9 細粒度 state | 本機已做 |
| 5 | #18 色值與 token | 本機已做 |
| 6 | #17 按下縮放與數字欄寬 | 本機已做 |
| 7 | #19 Stats 線型 | 本機已做 |
| 8 | #24 English／繁體中文／Deutsch，預設 English | 本機已做 |
| 9 | #11 工具列分組、Restart 確認、快捷鍵 | 本機已做 |

## Next

M5 完成：#148 蟻后、卵、幼蟲、蛹 glTF（PR #151，`3d595ed`）與 #149 蟻巢入口與動態剖面 glTF（PR #152，`f3e542f`）已合併。右側巢穴改為 glTF 模組（`nest/chamber_rim`、`tunnel_seg`、`chamber_floor`），室外巢口使用 `nature/nest_entrance.glb`，缺檔退回程序繪製。下一階段（M6 或 LOD／行走動畫）等 Neo 決定，目前不開新 milestone；#93 待命。

（擁有者 Neo 於 2026-10-21 指定 M1–M5 roadmap，由 [PM] 建立；細節見 GitHub milestones 與 issues。）

| 順序 | Milestone | Issues | 完成條件 |
|---|---|---|---|
| 1 | M1 試跑流程 | #1（CI，PR #2）、#3 Theme token 規格、#4 Theme.kt 實作 | CI 綠；Theme token 落地；完整走過一次 issue→PR→QE/Artist PASS→Neo 合併 |
| 2 | M2 UI 元件圖示化 | #5 圖示規格、#6 圖示按鈕＋tooltip | `>|` 等文字按鈕換圖示，有 tooltip 與缺檔退路 |
| 3 | M3 UI/UX 與架構整理 | #7 拆 AppSession、#8 AntSimUi 拆檔、#9 細粒度 state、#10 PointerRouter、#11 工具列分組 | 行為不變、黃金值不變，檔案職責單一 |
| 4 | M4 Tool - Inspect | #12 Epic | M1–M3 大致完成才開始 |
| 5 | M5 glTF 單位模型美化 | #13 Epic | 有程序退路、效能達標 |

調整理由：
- 先 M1 驗證流程（CI + 角色審查），之後所有 PR 才有一致品質門檻。
- Theme token 先於圖示化，圖示狀態色才有來源。
- M3 架構整理放在 M4 之前：Inspect 需要乾淨的拾取（PointerRouter）與 AppSession 拆分，否則會繼續堆在 794 行的 AppSession。
- M5 主要是美術工作，可在 M3 之後與 M4 並行。
- 第一人稱仍不在 Next；M6（Ant POV／第一人稱）依 Neo 決定暫緩。Inspect 只讀 sim，不寫回。

### 流程

1. 一 issue 一分支一 PR：`feat/<issue#>-slug`（CI 用 `ci/`、文件用 `docs/`），PR 描述 `Closes #n`。
2. 完成條件：CI 綠 + issue/PR 上有 `[QE] PASS` 留言 + 畫面相關變更有 `[Artist] PASS` 留言。
3. 合併只由 Neo 執行；agent 不 push main、不 merge、不 force-push、不刪分支。
4. PM 留言、issue、PR 標題以 `[PM]` 開頭；其他角色用 `[CI]`/`[Coder]`/`[QE]`/`[Artist]`。
5. 決策紀錄見 `docs/adr/`。
6. 每個 PR 都要更新 `CHANGELOG.md` 的 `Unreleased` 區（附 PR 編號）。
7. 每個 milestone 的最後一個 PR 是 release PR：在 `kotlin/` 下執行 `./configure.sh version x.y.z`，標題 `chore(release): vX.Y.Z`。
8. Neo 合併 release PR 後，由 PM 在該 merge commit 建 tag `vX.Y.Z` 與 GitHub Release（內容取自 CHANGELOG；Neo 也可自己打）。版本規則見 ADR 0003（提議中）。

## 不要動

- `com.neojou.myants.sim` 的行為。`HeadlessInvariantsTest` 黃金值不變：種子 12345，1000 tick 為 pop 21、sugar 673、protein 238、queenEnergy 2201、extraChambers 2；2500 tick 為 pop 23、sugar 711、protein 204、queenEnergy 2242。
- kool 0.19.0、Kotlin、Gradle、JDK 的版本。不加 wasm、不加 Compose。
- 介面語言是設定：English／繁體中文／日本語／Deutsch，預設 English。舊檔沒有 `language` 時用 English。切換不重建世界。可見文字跟所選語言走；MIT 授權行保持英文。不要改回「只能英德混用」。
- 版本只透過在 `kotlin/` 下執行 `./configure.sh version` 改。
- 第一人稱與任何會寫回 sim 的玩家操作，直到出現在 Next。

## Traps

每條的出處在 `docs/programming/myants_antsim_deviations.md`，除非另註。

- 費洛蒙寫回用 `(arr[i].toDouble() * decay).toFloat()`，對齊 JS Float32 存回。不要寫 `arr[i] *= decay.toFloat()`。
- 正交地面拾取用 `OrthoGround`（`TopDownCamera.screenToGround`）。kool 0.19 的 `unProjectScreen` 在這台正交相機上會算出 NaN，寫進 `camX`/`camY` 後延遲光照會整片黑。
- 3D 巢穴不要改回 `OffscreenPass2d` 顏色貼圖。MoltenVK 上該貼圖取樣是黑；現在直接畫在 present 場景右側 26%。Unlit 要 `LinearToSrgb`。
- `classloaderAssetPath` 留空。設成 `assets` 會讓內建 Fira 字型路徑壞掉，桌面 UI 沒有字。模型放 `kotlin/koolApp/assets/`。
- Mac 預設 Vulkan。`--backend=gl` 不是預設。Bloom 只在 compute shaders 可用且後端是 Vulkan 或 WebGPU 時開。
- glTF 覆蓋室外工蟻、兵蟻、蚜蟲、其餘五種昆蟲、糖、蛋白、小石、落葉、時鐘石，以及左側的三葉草。缺檔要退回程序網格並寫 log，不能讓啟動失敗。
- 渲染不得呼叫 sim 的 `Rng`。裝飾用 `kotlin.random.Random`。

## Log

- 2026-10-20 Grok Build：建立本檔與 `docs/programming/README.md`，並把產品目標寫進 `AGENTS.md`。程式仍是 `2859ffe` / 0.14.0。Next 空白。
- 2026-10-22 Grok Build：改單人模式。接手點 `390d4b9`。工作方式寫進 `handoff.md` 與 `docs/AI/How-To-Grok-build-one-AI-developing-approach.md`。
- 2026-10-22 Grok Build：本機 0.17.0。M4 Inspect 的點選、狀態、選取圈與世界跟隨已落地。GitHub #12 與 milestone M4 仍開。CI、QE、Artist 還沒有。已在 origin（2026-10-26 確認）。
- 2026-10-22 Grok Build：M5 左側室外模型在本機 `134a4b0`。時鐘數字平貼石面，頂端朝畫面上方。蟻后、卵、幼蟲、蛹沒做。#13 仍開。fps 沒重測。已在 origin（2026-10-26 確認）。
- 2026-10-22 Grok Build：室外鍬形蟲 glTF 在本機 `4639420` 改為鍬形蟲剪影，頭近黑、鞘翅栗色。模擬沒改。#13 仍開。fps 沒重測。已在 origin（2026-10-26 確認）。
- 2026-10-22 Grok Build：室外鍬形蟲鞘翅在本機 `cc3ac3b` 改成深栗褐的整片盾，尾端收圓。模擬沒改。#13 仍開。fps 沒重測。已在 origin（2026-10-26 確認）。
- 2026-10-22 Grok Build：時鐘數字在本機 `10f4363` 把冒號放到時與分正中，1 與 7 的直畫改成兩格。模擬沒改。#13 仍開。fps 沒重測。已在 origin（2026-10-26 確認）。
- 2026-10-22 Grok Build：室外工蟻與兵蟻在本機 `360080d` 收成火蟻的比例，腰更細、肚子是橢圓。顏色沒改。#13 仍開。fps 沒重測。已在 origin（2026-10-26 確認）。
- 2026-10-22 Grok Build：右側巢穴剖面在本機 `848a16c` 改成深暖褐土壤、房間切邊、巢內蟻分腹胸頭。Classic 2D 與模擬沒改。#13 仍開。fps 沒重測。已在 origin（2026-10-26 確認）。
- 2026-10-22 Grok Build：左上角 HUD 在本機 `97b601a` 拿掉版號。版號仍在 About。模擬沒改。fps 沒重測。已在 origin（2026-10-26 確認）。
- 2026-10-22 Grok Build：左側草地在本機 `8a69d25` 改成貼地的三葉草，約五叢有兩叢開白花。Classic 2D 與模擬沒改。#13 仍開。fps 沒重測。已在 origin（2026-10-26 確認）。
- 2026-10-22 Grok Build：圖形面板的草密度和相機傾角在本機 `8bdd61e` 改成拖動時重畫黃點。模擬沒改。fps 沒重測。已在 origin（2026-10-26 確認）。
- 2026-10-22 Grok Build：室外瓢蟲在本機 `2e8c201` 改成圓背，紅底七個黑點，頭和前胸是黑的。模擬沒改。#13 仍開。fps 沒重測。已在 origin（2026-10-26 確認）。
- 2026-10-22 Grok Build：室外瓢蟲的背在本機 `ec5cac8` 改成飽和紅，俯視在光照後仍是紅的。Classic 2D 仍用調色盤。模擬沒改。#13 仍開。fps 沒重測。已在 origin（2026-10-26 確認）。
