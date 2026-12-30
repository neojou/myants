# Changelog

本檔記錄 myants 的重要變更。格式依 [Keep a Changelog](https://keepachangelog.com/zh-TW/1.1.0/)，版號採 [SemVer](https://semver.org/lang/zh-TW/) 1.x（見 `docs/adr/0003-versioning-and-release.md`）。

## [Unreleased]

## [1.0.0] - 2026-12-31

本版以 glTF 完成 M5 的蟻后、卵、幼蟲、蛹、蟻巢入口與動態剖面，並調整室外光照、材質與 HUD；同時加入 GitHub Pages 部署自動化、將目錄重組，並更新 M5 收尾文件與第三方 notices。

### 新增
- 蟻巢入口與動態剖面 glTF（#149）：新增純 Python 產生器 `kotlin/tools/make_nest_glb.py`，確定性產生室外巢口土丘 `nature/nest_entrance.glb`（≤ 400 面，僅套用我方 `colonies[0]`，隨日夜地表調色同步變暗並包覆入口溢出圓盤）與右側剖面動態模組 `nest/chamber_rim.glb`（≤ 96 面，沿用 #148 §6 左上主光）、`nest/chamber_floor.glb`（≤ 72 面）及 `nest/tunnel_seg.glb`（≤ 36 面），並登記至 `glb_palette.py`（無樹根）。`PropsRenderer` 與 `NestCutaway`／`NestLitModels` 經 `loadGlbOrFallback`／`parseGlbOrFallback` 各自退回且寫一行 WARN，支援 `Nest.growStage()` 動態挖掘至 27 間滿巢不閃爍。新增 `NestGlbFallbackTest` 並擴充 `GlbFallbackTest`（Closes #149）
- 蟻后與卵／幼蟲／蛹 glTF（#148，PR #151）：新增純 Python 產生器 `kotlin/tools/make_queen_brood_glb.py`，產生 `ants/queen.glb`、`brood/egg.glb`、`brood/larva.glb`、`brood/pupa.glb` 並登記到 `glb_palette.py`。右側巢穴剖面在原本的獨立 present 場景中，把載入成功的模型畫成獨立 instanced lit mesh（固定主光、補光與環境光）；每個資產各自經 `parseGlbOrFallback`，缺檔、檔頭損壞或截斷時退回原本的壓扁球體並寫一行 WARN。新增 `QueenBroodGlbFallbackTest`（Closes #148）
- MoonBit 研究報告（#143 PR 3，PR #145）：把 MoonBit 研究報告原樣放入 `moonbit/docs/MoonBit月兔程式語言研究報告.md`，保留原中文檔名與 frontmatter，內容一字不改；根 `README.md` 的 MoonBit 項目與 `moonbit/README.md` 各加一個連到報告的連結（Refs #143）
- GitHub Pages 部署自動化與 web 煙霧檢查（#51）：新增 `.github/workflows/pages.yml`，只在推 tag `v*.*.*` 或手動 `workflow_dispatch` 時執行（PR 與分支 push 不觸發）。流程為建置 `jsBrowserDistribution`、用 `scripts/pages-stamp-version.sh` 在產物 `index.html` 加 `<meta name="myants-version">` 與 `<meta name="myants-commit">` 並在產物根目錄寫 `version.json`（version、commit、ref、builtAt）、上傳並以 `actions/deploy-pages` 部署，最後用 `scripts/pages-smoke.sh` 檢查線上首頁、`koolApp.js`、`worker_black.glb`、`noto-sans-cjk.png` 與 `version.json` 的 commit，最多重試約 5 分鐘，仍不符則 job 失敗。tag 去掉 `v` 後與 `app.version` 不同時建置失敗。不改 `ci.yml`、repo 內 `index.html` 與任何版本；本 PR 不部署、不推 tag（Closes #51）
- 量測腳本兵蟻選項（#127）：`docs/screenshots/84-rim/contour.py`、`91-night-rim/night.py`、`84-rim/rim.py`、`91-night-rim/rim.py`、`79-chitin/measure.py` 加 `--soldier`（兵蟻框 x485–599、y420–465；`night.py` 寬框 x480–600、y418–465、夜間頭前區 x583–598、y428–458；`measure.py` D1 換兵蟻框、D2 換 x605–680），`contour.py`、`night.py`、`rim.py` 另加獨立旗標 `--redhead`（遮罩併入紅色頭殼，R>1.8G 且 R>120）。`--soldier` 與 `--beetle` 同時出現時報錯（離開碼 2）。不帶選項時輸出與 main 相同。Artist 兵蟻 k0 圖提交在 `docs/screenshots/103-soldier/`，測試 `103-soldier/test_soldier.py`（Closes #127）
- `specimenCaste=soldier` 與 `specimenRival=1` 同時指定時組合使用（#128）：蟻位放 colony 1 的第一隻兵蟻（caste 決定兵蟻型、rival 決定陣營），兵蟻保留自己的 sizeVar，步態取自 colony 0 的 specimen 蟻。只帶其中一個參數、或不帶參數時行為不變。瀏覽器 query 與桌面 CLI 兩條路徑各有測試（Closes #128）
- 兵蟻 specimen 截圖構圖（#103 第一步，PR #125）：`shot=specimen`／`specimen-night` 加 `specimenCaste=soldier`（桌面 `--specimen-caste=soldier`），把蟻位上的工蟻換成 colony 0 的第一隻兵蟻（同位置、同朝向、同相機、同步態姿勢，兵蟻自己的 `sizeVar`，不改任何外觀）。不帶參數（或 `worker`）時畫面與 main 逐像素相同。構圖與重跑法寫在 `docs/screenshots/MEASURE.md` §11（含建置／serve、`shot_lock.py` 傳參、每次只拍一張與空白檢查、`cmpfps.py` 呼叫與預期輸出；兵蟻框 x485–599、y420–465 與夜間頭前區 x583–598、y428–458 依 Artist 定案寫入，合格帶見 ART_DIRECTION §6.8），headless 截圖與比對在 `docs/screenshots/103-soldier/`。`AppSession` 把 `specimenCaste` 接到 `ShotPose` 的路徑有單元測試。合格帶不變，等 Artist 量測後再定（Refs #103）

### 修正
- #52 搬移後修正與補測（PR #147）：`docs/perf/52-fps.md` 的 Neo 本機重現步驟第 1 步改為 `git checkout main`，第 2 步改為 `(cd kotlin && MYANTS_FRAME_LOG=/tmp/myants-frames.txt MYANTS_LOCK_QUALITY=1 ./gradlew :koolApp:runDesktop --args="quality=medium seed=12345")`，修正環境變數後直接接 `(cd ...)` 造成的 bash 語法錯誤；`FrameLog` 路徑補上 `kotlin/`。四個 glb loader 呼叫點改經新的 `loadGlbOrFallback`（讀檔後交給 `parseGlbOrFallback`），loader 直接拋例外時也退回程序網格並寫一行 WARN；新增 `GlbLoaderFallbackTest` 5 個，在 loader 層級檢查缺檔、壞檔不拋例外、保留程序網格並寫一行 WARN（Refs #52）
- HUD SVG 圖示偶發退回文字（#92）：`HudIcons.loadAll` 原本對每個 SVG 各開一個非同步載入就返回，HUD 先畫出來，還沒載完的圖示（載入佇列最後的敵人、下雨、語言鈕）會先畫文字 fallback，畫面若在此時被截就看到「Aa」「E」「Rain」。現在 `loadAll` 會等所有圖示載入或失敗（最多 20 秒）後才返回，`myantsApp` 等它完成後才建立 UI，因此 HUD 第一次出現時圖示已就緒；載入失敗的圖示仍畫文字並寫一行 WARN，行為不變。sim 行為不變（Closes #92）
- #92 補修正：世界滑鼠輸入（`addAntSimInput`）改在 `HudIcons.loadAll()` 之前加入，圖示載入期間的世界點擊、拖曳、滾輪和 main 一樣可用；UI 建立後把輸入場景移回 UI 場景之後，HUD 按鈕上的操作不會同時作用到世界。`loadAll` 最多等 20 秒（正常載入 headless web 約 7–8 秒、desktop 約 1.3–1.5 秒），逾時後照樣建立 UI，還沒載完的圖示先顯示文字；逾時不會取消載入，之後載完會換成圖示，逾時後才失敗的圖示仍寫一行 WARN。啟動順序抽成 `startHudAndInput` 並有測試。（Refs #92）

### 變更
- docs：`docs/programming/THIRD_PARTY_NOTICES.md` 補上 M5 蟻后、幼體、巢口與巢穴剖面共 8 個 glTF 資產、產生器與授權，並更新巢穴剖面與程式退路的敘述（Closes #156，PR #157）。
- docs：M5 收尾文件更新（#154，PR #155）：`docs/PLAN.md` 與 `docs/programming/myants_antsim_deviations.md` 更新為 M5 完成後的 glTF 現況，`docs/perf/52-fps.md` 新增 2026-12-30 Neo macOS 實測結果（Closes #154）。
- 文件整理：`AGENTS.md` 改為研究報告已放在 `moonbit/docs/MoonBit月兔程式語言研究報告.md`。`docs/PLAN.md` 的 Status 與下一步改為 2026-12-28 的現況：#143 已完成，仍開的 Kotlin 項目是 M5（#13、#52）與待命的 #93，M6 暫緩；已關閉項目不再寫成未合併。現行文件中仍缺 `kotlin/` 前綴的 Gradle／Yarn 檔名補上前綴。歷史文件、`handoff.md`、CHANGELOG 舊條目與 ADR 0003 原文不改。
- 文件路徑（#143 PR 2，PR #146）：現行文件中指向根目錄舊位置的 `koolApp/`、`scripts/`、`tools/`、`./gradlew`、`./configure.sh` 改為 `kotlin/` 下的位置，指令改為在 `kotlin/` 下執行（例如 `cd kotlin && ./gradlew ...`）。新增 `docs/adr/0004-repo-layout.md` 記錄 #143 的目錄邊界；`docs/adr/0003-versioning-and-release.md` 原文不改，只在末尾加路徑變更說明。歷史文件、`handoff.md`、CHANGELOG 舊條目不改。只改文件，不改規則、數字或量測定義（Refs #143）
- 目錄重組（#143 PR 1，PR #144）：Kotlin 版的 Gradle 專案（`build.gradle.kts`、`settings.gradle.kts`、`gradle/`、`gradle.properties`、`gradlew`、`gradlew.bat`、`configure.sh`、`koolApp/`、`kotlin-js-store/`、`scripts/`、`tools/`）與原 `README.md` 用 `git mv` 搬進 `kotlin/`，搬移的檔案內容不變，只有 `kotlin/README.md` 的 `docs/` 連結改成 `../docs/`。根目錄新建英文 `README.md` 介紹 Kotlin 版與 MoonBit 版；新建 `moonbit/README.md`（MoonBit 版尚未開始）。`ci.yml`、`pages.yml` 的路徑改到 `kotlin/`，docs-only 判斷加上 `moonbit/docs/**`；Dependabot 的 gradle 目錄改 `/kotlin`；`.gitignore` 放寬根目錄錨定規則並預留 MoonBit 產物；`AGENTS.md` 註明指令在 `kotlin/` 下執行。不改 Kotlin 行為與版本（Refs #143）
- 文件整理（#53）：`docs/programming/README.md` 新增「開發筆記（docs/AI）」一節，連到 `docs/AI/` 兩篇工作筆記（不是 ADR）。範圍內舊文件的「甲蟲」統一改為「鍬形蟲」，只改名稱，門檻數字與量測定義不變；`CHANGELOG.md`、上游說明書譯文 `docs/programming/AntSim_V2/antsim_manual/`、程式碼與量測腳本不改。dead code 檢查沒有可確認移除的項目。遠端分支只在 #53 列清單，沒有刪除任何分支（Closes #53）
- 玩家可見變更（#67）：Inspect 卡片的鍬形蟲繁中名稱由「甲蟲」改為「鍬形蟲」；日文「甲虫」、德文「Käfer」、英文「Beetle」不變。CJK 介面字型子集（`noto-sans-cjk.json`／`.png`，Noto Sans CJK TC）以追加方式補上「鍬」（U+936C）：新字貼在 PNG 頂端空白處，原 656 個 glyph 的 `adv`、`pB`、`aB` 與像素不變，圖集仍是 2048×415。重產與補字步驟寫在 `docs/programming/cjk_font_subset.md`，截圖在 `docs/screenshots/67-kuwagata/`（Closes #67）
- 玩家可見變更（#133）：Graphics 的 ComboBox 下拉清單中，目前選取的項目左側加一條 3×16dp `primaryContainer`（`#EADDFF`）色條（距項目左緣 3dp、垂直置中），選取項的底色與文字同一般項；hover 外觀不變，選取項被 hover 時色條保留。所有項目的文字位置與下拉尺寸不變。新純函式 `comboItemVisual(selected, hovered)`。sim 行為不變（Closes #133）
- 玩家可見變更（#136，依 Neo 決定）：左上角 HUD 改為「標籤欄＋數值欄」兩欄，左欄寬＝該語言各列「標籤:」最寬者（執行期以標籤字型量，四種語言各自計算），標籤靠左，欄間 6dp（`gapGroup`）；每列第一個數字靠左，緊貼標籤欄；幀率、蛋白質、糖維持固定寬欄位靠左；族群列（兩群、單群）與蟻后年齡列在第一個數字之後改為自然緊排（如「36 (18 對 18)」「18 (工:17 兵:1)」「0分 09秒」），整段放在等於原保留位數總寬的固定寬容器內靠左，卡片寬度不變，多出的空白落在「)」或最後單位字之後（Neo 決定方案 A，依 Artist 緊排修法）；蛋白質與糖拆成兩列，HUD 共 5 行，不再有「 | 」；蟻后年齡秒數固定顯示兩位（如「1分 05秒」），四種語言相同。`HudState` 的舊句子字串與 sim 行為不變。量測與截圖在 `docs/screenshots/136-hud-layout/`（Closes #136）
- 玩家可見變更（#122）：整個 UI 的預設文字色由 kool 預設 `#DCF7FF`（帶青色）改為 MyantsTheme `onSurface`（`#EEEEEE`），含 Analysis 面板內文、HUD、工具列標籤（Speed、Zoom、Rival colony）、面板標題、About、Restart 與 tooltip。做法：每個 `UiSurface` 都會呼叫的 `applyControlRadius()` 把 surface 的 `colors.onBackground` 設為 `onSurface`（純函式 `myantsSurfaceColors`，其他 kool 色不動）；原本沒套用的語言選單遮罩（無文字）也一併套用。文字對工具列底 12.21、對面板底日 12.26／夜 14.41。#121 的 ComboBox／Slider／ScrollArea token 不動，sim 行為不變
- 玩家可見變更（#121）：Graphics 的兩個 ComboBox（Quality、Renderer）、Params 與 Analysis 的 ScrollArea 與捲軸改用 MyantsTheme 色票，不再是 kool 預設青色（`#286474`、`#219EBC`、`#143D52`）。新 `MyantsComboBox`／`MyantsScrollArea` 與純函式 `comboBoxVisual`／`scrollVisual`（不新增基礎 token）：欄位底 `surfaceVariant`、hover 疊 `primaryHover`、字與箭頭 `onSurface`、外包 1dp `outlineStrong`；下拉底為 `surfaceRaised` 的不透明色，下拉項 hover 底 `primary`、字 `primaryContainer`，下拉框 `outlineStrong`；ScrollArea 底透明（面板 `surfaceRaised` 透出）；捲軸 bar `#78777C`、hover `onSurfaceVar`、track 透明、trackHover `outline`。因 ScrollArea 不再是 `#143D52`，Params 滑桿未填軌道對實際背景由 2.60 升到日 3.20／夜 3.86（X4）。兩個 ComboBox 因外框各多 2dp 高。sim 行為不變（Closes #121）
- ART_DIRECTION §6.8：依 #103 Artist 定案另定兵蟻輪廓合格帶。正午本體帶 edgeGain 1.08–1.17、內部中位數 ≤1.01、內部平均 ≤1.01（實測值(headless) 1.112／1.000／1.003）；夜間 edgeGain 2.50–4.00、內部中位數 ≤1.60、內部平均 ≤1.30、core/gnd ≤1.5（實測值(headless) 3.257／1.419／1.209／1.04）。夜間 N4 最亮 15% 絕對 B−R 對兵蟻只記錄，改看 Δ(B−R) 中位與 B/R（理由同 #110 Copper）。`RIM_DAY`／`RIM_NIGHT`、工蟻帶、甲蟲帶不改。量測前提見 §6.8，構圖見 MEASURE.md §11（Closes #103）
- Inspect 蟻卡片的 `colonyId()` 不再 catch `UninitializedPropertyAccessException`（commonMain 會以 error 級編譯失敗）；改在 `Ant` 新增唯讀 `hasColony`（`::colony.isInitialized`），未設 colony 時行為不變（不加「群」列）。CI 建置步驟加入 `compileCommonMainKotlinMetadata`，補抓 common 編譯錯誤（Closes #129）
- 玩家可見變更（#115）：工具列 Rival colony 與 Graphics 面板的 8 個 Checkbox、Graphics 與 Params 面板的 27 條 Slider 改用 MyantsTheme 色票，不再是 kool 預設橙／青。新 `MyantsCheckbox`／`MyantsSlider` 與純函式 `checkboxVisual`／`sliderVisual`（不新增基礎 token，派生色用 `MyantsTheme.over`）：Checkbox on 為 `primary` 底、`onPrimary` 勾、1dp `primaryContainer` 外框，off 為 `surfaceVariant` 底加 `outlineStrong` 框線，hover／pressed 疊 `primaryHover`／`primaryPressed`；Bloom 不可用時以 disabled 外觀（無底、`outline` 框、標籤 `onSurfaceDisabled`）。Slider 已填 `primary`、未填 `outlineStrong` 疊 `surfaceVariant`、拇指 `primaryContainer`，hover 拇指變白、拖曳時已填軌道疊 `primaryHover`。標籤字、ComboBox、捲軸不動（#122、#121）；全域 surface `Colors` 不動。sim 行為不變（Closes #115）
- ART_DIRECTION §2、§3、§4：寫入 #115 Artist 規格。工具列／面板 Checkbox 與 Slider 用 MyantsTheme `primary`（不新增基礎 token）。Checkbox on＝方框底 `primary`、勾 `onPrimary`、外框 1dp `primaryContainer`，off＝`surfaceVariant`＋`outlineStrong`；Slider 已填 `primary`、未填 `#78777C`、拇指 `primaryContainer`。Checkbox hover 必做、Slider hover 選做。ComboBox／ScrollArea／捲軸見 #121，全域 `onBackground`→`onSurface` 見 #122。依 #123 Artist 建議，§3 補量法與 G2，Checkbox 表標籤欄標「本張不改」（Refs #115）
- 3D 室外敵群（colony 1）蟻殼（#109，依 Artist 規格）：`WorldPalette.rivalChitin` 由暗褐 (0.20, 0.11, 0.07)（Y 0.126，正午 D1 約 2.47 計算值，低於 §6.8 地板 3.0）改為 Gold `#d9bf52` 走自選色管線（×0.52、`CHITIN_Y_MAX` 鉗制）的字面值 (0.0857, 0.0644, 0.0104)（Y 0.065），與敵群在 2D、巢穴剖面與 UI 標籤的金色一致；仍不理會玩家 antColor。`rivalEye`、`rivalJaw`、兵蟻紅頭、2D、巢穴剖面不動。`RivalChitinTest` 鎖住字面值、與 `outdoorChitin(#d9bf52)` 每 channel 差 ≤0.0005、不理會 antColor。Inspect 點螞蟻時卡片多一列「群」（四語）：玩家群顯示 `1`，敵群顯示 `rivalColonyLabel`（例如「敵群 2 · 金 #d9bf52」），作為 3D 鉗制後 Copper 與敵群在 protan／deutan 下分不開時的非顏色提示（ART_DIRECTION §4）。量測與前後截圖在 `docs/screenshots/109-rival/`（Closes #109）
- `contour.py --body` 與 `night.py` 的 thinGain 改為逐像素增益（L_IMG / L_K0）中位數，舊的中位數比值另印 thinGainOld，並在旁加印 thinLifted>1.05=N/n（逐像素增益 >1.05 的像素數／總數；中位數對少於一半被抬亮不敏感）。91-night-rim 已提交圖：正午甲蟲 thinGain 1.000（舊 1.084，thinLifted 3/41）、夜間蟻／甲蟲仍 1.000（thinLifted 15/109、3/41）。不加 --body 時 contour.py 輸出不變。night.py 加光紅分量為 0 且藍 >0 印 B/R=inf，負加光印 B/R=nan(neg)，行尾加 N4 pass/FAIL（Closes #107；#119／#120 Artist、QE 非阻擋建議）
- `91-night-rim/night.py` 加印本體帶抬亮像素的逐像素 Δ(B−R) 中位與加上的線性光總和 B/R（N4 新條文）；保留最亮 15% 與抬亮像素的絕對 B−R。`86-copper/verify.sh` §3 加 Black 對 main 同色票 `main_black_specimen.png` 的 cmpfps。#110 Copper 夜圖實跑 Δ(B−R)=+9.0、B/R=1.13（Closes #112）
- ART_DIRECTION §6.8 補 #109 R6 不變視圖；`docs/screenshots/MEASURE.md` 寫入 `specimenRival=1` 構圖與 R2–R5 量法（Refs #109）
- ART_DIRECTION §4、§6.7、§6.8：寫入 #109 Artist 規格。3D 室外敵蟻 `rivalChitin` 改為 Gold `#d9bf52` 走自選色管線的字面值 (0.0857, 0.0644, 0.0104)，Y 0.065；正午 D1 ≥3.0、hot% ≤2%（期望 3.58／0.0，實測值(headless)）；正午對 Copper／Black／Sage／Blue ΔE ≥10、對甲蟲 ≥6、對地面 ≥25；夜間只驗可讀性，ΔE 只記錄。protan／deutan 下對 Copper 分不開，非顏色提示為 Inspect 所屬群列（Refs #109）
- 3D 室外自選蟻色（#86，依 Artist 規格）：預設 Copper 改顯示真銅色 `WorldPalette.copperChitin` (0.165, 0.040, 0.002)（線性，Y 0.0638），不再借用黑殼；Black `#222222` 改用 #94／#95 調好的 `antChitin`（取代 `#222222×0.52`）；其他色票與設定檔任意 hex 仍是 `toLinear() × CHITIN_ALBEDO_SCALE`，線性亮度 Y 超過 `CHITIN_Y_MAX` 0.065 時 RGB 等比縮小（色相、alpha 保留，不設下限）。Copper 的 hex、名稱、2D、巢穴剖面與設定檔不動；`CHITIN_ALBEDO_SCALE`、roughness、`RIM_*`、rimColor 不動。`ChitinLuminanceCapTest`、`AntColorSettingsChitinTest` 鎖規則；量測與前後截圖在 `docs/screenshots/86-copper/`（Closes #86）
- 玩家可見變更（#87）：文字按鈕（Graphics／Params／Stats／Analysis／About、Restart、Restart 與 About 對話框、Analysis 建議、Params Reset、側面板 x、語言選單、Inspect Follow）全部改用 MyantsTheme 的新 `TextButton`（`textButtonVisual` 純函式，新 token `outlineStrong`），不再有 kool 預設青色與點擊白色擴散圈；面板開著時，對應的 Graphics／Params／Stats／Analysis／About 按鈕顯示 selected。費洛蒙「回家」色由 `#0000FF` 改為 `#0088D9`（3D 室外、巢穴剖面與 Classic 2D 共用 `PheromoneColor.pack`，無 home 的像素逐位元不變）。Checkbox／Slider 不在本次（#115）。sim 行為不變。ART_DIRECTION 寫入 §2、§3 `outlineStrong` 與文字按鈕狀態表、§4 加註、新 §6.9；§6.9 P5 量法依 #116 Artist 裁決改為位移向量色相與上半群 ΔE，headless 對照用 `pheromoneIntensity=0.0001`（Closes #87）
- ART_DIRECTION §6.8 與 MEASURE.md：依 #110 Artist 裁決，mid 改為不高於同 build、同色票 k0 的 1.10 倍（色票 albedo 沒變的 PR 也可對照 main 同色票）；色票本身亮度由 CHITIN_Y_MAX 0.065、D1、hot% 管（Refs #110、#86）
- ART_DIRECTION §6.8、MEASURE.md：依 #110 Artist 裁決，正午內部中位數改 ≤1.01（期望 1.000）、夜間 N4 改看 rim 加上的光、#86 Black 驗收分室外／巢穴兩區（Refs #86）
- ART_DIRECTION §4、§6.7、§6.8：寫入 #86 Artist 規格。3D 室外 Copper 改用真銅色 `copperChitin` (0.165, 0.040, 0.002)，名稱與 hex 不變；Black 改用 `antChitin`；自選色線性亮度上限 `CHITIN_Y_MAX` 0.065（等比縮小、色相不變）；每個色票正午 D1 ≥3.0、hot% ≤2%（Refs #86）
- ART_DIRECTION §6.8 與 `docs/screenshots/MEASURE.md`：依 #105 Artist 復審改寫可讀性合格帶。正午量準改為 `contour.py --body` 本體帶（工蟻 1.15–1.35、甲蟲 1.07–1.16），預設 2px 帶只記錄；寫入夜間合格帶（本體帶工蟻 1.75–2.55、甲蟲 2.10–3.25）與夜間必過項。`91-night-rim/night.py` 的甲蟲頭前區改為 x590–616，不含頭殼前緣（Refs #91、#105）
- ART_DIRECTION §6.8：角色可讀性改採方案 C。材質維持 #95 正午基準；正午 D1／D3 本體填色門檻改為 ≥3.0，D2 維持 ≥3.3；rim 或描邊改用輪廓對比與灰階檢查。量測說明見 `docs/screenshots/MEASURE.md`（研究 #96）。
- ART_DIRECTION §6.8 與 `docs/screenshots/MEASURE.md`：寫入 #98 Artist 定案的正午輪廓合格帶（工蟻 edgeGain 1.15–1.35、甲蟲 1.10–1.22；內部中位數 1.000；內部平均蟻 ≤1.01、甲蟲 ≤1.03）。夜間門檻仍待 #91。
- 色彩 token 收斂第二輪：`Critter.kt` 的甲蟲／瓢蟲殼、眼、腳與甲蟲斑紋色移到 `WorldPalette`（數值不變），`GrafikPanel` 的色票改用 `MyantsTheme.Data.AntColorChoice.color`。WorldRenderer、Critter、GrafikPanel、NestCutaway、GltfMerged 不再有 `Color(` 字面值或 hex 色碼，由 `ColorTokenTest` 檢查（Closes #48）

### 新增
- 量測用構圖 `specimenRival=1`（瀏覽器 `?shot=specimen&specimenRival=1`、桌面 `--specimen-rival=1`，`specimen-night` 也適用）：specimen 那隻蟻改成敵群（colony 1）第一隻工蟻，位置、朝向、體型（sizeVar）、步態（forageSeed、上一步位移）、相機、光與 critter 相同，84-rim 遮罩與量框可直接套用；帶這個參數時強制兩群。不帶參數的 specimen 與 main 逐像素相同（#109）
- 夜間月光 rim（#91）：同一套 `RimShader`／`OutdoorLighting` 補夜間參數，公式與白天相同（無側面基底 `rimColor × k × pow(1 − saturate(N·V), p)`）。夜間 `rimColor`＝`moonColor` (0.62, 0.66, 0.78)、`RIM_NIGHT` 0.45、`RIM_EXP_NIGHT` 2.5（Artist 起點值）；晨昏以 `ambientStrength` 的 t 線性內插到白天 `RIM_DAY` 0.10／`RIM_EXP` 4.0（正午值與 #98 位元相同）。瓢蟲紅殼（含黑點與前胸）改用夜間限定 profile：0.6×`RIM_NIGHT`，正午為 0，所以正午瓢蟲不變。地面、環境光、月光強度不動。`RimLightTest` 鎖住日夜參數、過渡與套用部位；夜間 contour／gray 實測與圖在 `docs/screenshots/91-night-rim/`。依 Artist 審查（#105）修正套用部位：工蟻／兵蟻觸角（`Antenna*`，含 `Scape*`、`Funiculus*`）原本掛在頭部批次、甲蟲觸角與大顎原本掛在身體批次，夜間在 N·V≈0 打到 rim 峰值，成為斷續亮點；改進新的不套 rim 批次（蟻 `antenna`：頭部顏色與 roughness；甲蟲 `appendage`：身體顏色與 roughness），`RimBatchGlbTest` 用原始 glb 節點樹檢查有 rim 的批次不含觸角／大顎三角形。`RIM_NIGHT`、p、`rimColor` 未改。`84-rim/contour.py` 加 `--body`（遮罩 opening 2 次去掉細結構後取本體帶，夜間正式量法；不加時輸出不變），`91-night-rim/night.py` 量細結構增益、頭前 ≥3:1 像素與 N4（Closes #91；Refs #101、#102）
- 蟻與甲蟲甲殼共用的白天 rim／fresnel 邊光（方案 C，作法 A：在 deferred PBR 材質的 emission 加 `rimColor × k × pow(1 − saturate(N·V), p)`，**無側面基底**，正面為 0、本體內部不變亮）。白天 `rimColor`＝太陽暖色、`RIM_DAY` 0.10、`RIM_EXP` 4.0；套用在工蟻／兵蟻的頭、胸、腹與甲蟲身體，腳、觸角、顎和瓢蟲不套用；夜間強度先為 0（#91）。輪廓量測腳本 `docs/screenshots/84-rim/contour.py`（2px 邊帶增益：蟻 1.235、甲蟲 1.148，內部中位 1.000）與灰階圖腳本 `gray.py`；headless 兩輪 D1 4.51、D2 3.31、D3 3.22（實測值）。`RimLightTest` 檢查參數、無側面基底與套用部位（Closes #84）
- 夜間固定構圖截圖 `shot=specimen-night`：與 `shot=specimen` 共用構圖（相機 420,300、zoom 6、蟻與 `specimenCritter`、無雨、開場暫停），只把 timeOfDay 換成 `shot=night` 的 0.92。供 QE 量夜間三花 ΔE 與蟻／甲蟲對地面對比（Closes #83）
- `specimenCritter=beetle`（瀏覽器 `?shot=specimen&specimenCritter=beetle`、桌面 `--specimen-critter=beetle`）：specimen 構圖改擺甲蟲取代瓢蟲，位置、光、相機相同；預設仍是瓢蟲（#81）
- glb 載入失敗時一律退回程序網格並寫一行 WARN log（`RENDER`）：缺檔、檔頭壞掉、截斷、模型被拒（如腳數不符）都不會丟例外，同時涵蓋工蟻、兵蟻、蚜蟲、瓢蟲、蜘蛛與 sugar／pebble／clover 等合併 glb，`GlbFallbackTest` 檢查（Refs #52）
- 桌面版可選的逐格時間記錄：環境變數 `MYANTS_FRAME_LOG` 指定檔案時，每格寫一個 `System.nanoTime()`；預設關閉。web 量測腳本、frame log 換算腳本與 #52 fps 結果在 `docs/perf/`（Refs #52）
- 量測用的畫質鎖定：桌面 `MYANTS_LOCK_QUALITY=1`、瀏覽器 `?lockQuality=1`（或啟動參數 `--lock-quality=1`）時停用 `monitorFps` 的自動降級，整段量測維持指定畫質。預設關閉、行為不變，由 `LockQualityTest` 檢查（Refs #52）
- headless 固定構圖截圖模式 `shot=specimen`（瀏覽器 `?shot=specimen`、桌面 `--shot=specimen`）：正午光、zoom 6、相機固定在世界 (420, 300)，把一隻工蟻和一隻瓢蟲擺在畫面中央，模擬開場就暫停、自動運鏡關閉（只在記憶體，不寫入設定）。同 seed 連拍兩次瓢蟲像素完全相同，供 #68 D1、D2、E2 量測。只在 `shot=specimen` 時生效，一般執行的模擬行為不變（Closes #76）

### 修正
- 工蟻／兵蟻甲殼法線朝外，並在正確法線下把預設 `antChitin` 調成 `(0.036, 0.036, 0.039)`（計算值）、非預設 `outdoorChitin` 乘 `CHITIN_ALBEDO_SCALE` 0.52；`worker_black.glb`／`soldier.glb` 只翻正 13 個甲殼 NORMAL（位置／索引不變，材質與 palette 同步為新 albedo）。根因：`2aabef9` 修正產生器球體 winding 後未重產蟻 glb，之後 `glb_materials.py` 只改 JSON。不以 faceforward 掩蓋。`BlackAntGlbTest`／`check_ant_shell_normals.py`／`AntChitinAlbedoTest` 防回歸；寫進 ART_DIRECTION §6.7。headless 兩輪 D1=4.62／4.62、D2=3.31、D3=3.28（實測值）；計算值未改（Closes #94）
- `shot=specimen*` 截圖畫面不再隨真實時間變動：蟲腳擺動、草擺動、雨滴原本讀 kool 的 `Time.gameTime`（真實時間），`shot_lock` 截圖前 resume 時鐘後取樣幀因此逐次不同。renderer 改讀單一時間來源 `RenderState.animTime`（`SimClock.animTime`）：平常（含一般暫停）跟真實時間一樣照走，只有 `shot=specimen`／`specimen-night` 會凍結，從開場到截圖 `world.age`、timeOfDay、動畫時鐘都不變（`SpecimenClockLockTest`）。一般暫停時動畫照常，與先前相同（Closes #83）
- `shot=specimen*` 剩下的畫面差異：凍結時 render 拿到的 `frameDt` 為 0，也不依實際 fps 調整畫質（`watchFps`、`monitorFps`）；kool SSAO 的 4×4 旋轉雜訊原本每次載入都用沒有種子的 shuffle，改成固定種子（`AoNoise`），同 seed 每次載入的像素一致。使用者取消暫停時會解除 `animFrozen`。排除 FPS 區塊後，兩次截圖的差異像素為 0（Closes #83）
- 甲蟲身體與斑紋改霧面（身體 roughness 0.55→1.0、斑紋 0.22→1.0、beetle.glb chitin 0.35→1.0），殼色不變；甲蟲鞘翅斑紋 `beetleMark` 改成紅棕 (0.13,0.07,0.045)→(0.17,0.06,0.02)，亮度不變、和身體分得開；俯視正午高光不再把甲蟲洗淡，身體對地面 2.90→3.28:1（Closes #81）
- 設定裡的蟻色（antColor）對室外 glTF 蟻沒有作用（#82）：colony 0 的甲殼改由 `WorldPalette.outdoorChitin(antColor)` 決定。預設的銅色仍是黑甲殼（預設畫面與 D1 不變），其他色票改用 sRGB→linear 後的值；兵蟻頭維持紅色標記，對手蟻群不受影響（Closes #82）
- 三葉草花與葉、地面材質改成 #75 美術目標值：花 rose (0.95,0.22,0.42)、gold (1.00,0.70,0.06)、lilac (0.40,0.46,1.00)，花瓣 roughness 0.85；葉 simGrass (0.11,0.32,0.15)、scatterGrass 同色系（亮度 ±0.04），草葉 roughness 0.70；莖 (0.22,0.38,0.14)；地面 `soil(n)` = (0.34+0.10n, 0.25+0.08n, 0.16+0.06n)。已確認 kool 的 instance 色與地面貼圖（gamma 1）都不做 sRGB→linear 轉換，數值直接當 linear albedo；美術的校正是以舊數值的同一種寫法算的，所以沿用同一種寫法。執行時的顏色只由 `WorldPalette` 提供，三葉草 glb 的 baseColor／roughness 用 `tools/glb_palette.py` 同步（Closes #75）
- 室外工蟻／兵蟻渲染成淺灰（#79 D1）：根因是材質，不是顏色。俯視相機與正午太陽都接近垂直，每個朝上的面都在 GGX 高光峰上；甲殼 roughness 0.42 時峰值等於約 0.32 的灰色反照率，蓋過 0.07 的黑甲殼（把甲殼改成紅色，畫面仍是淺灰，就是這個原因）。蟻身、頭、顎、腳與瓢蟲黑點、其他昆蟲的腳改用 `WorldPalette.CHITIN_ROUGHNESS` 1.0、metallic 0，峰值降到約 0.01（0.80 實測仍只有 2.2:1）。瓢蟲黑點（#79 D2）光靠環境光就被抬到約 2.6:1，與 roughness 無關，改用 `WorldPalette.ladybugSpot` (0.012,0.008,0.008)，specimen 實測 D2 3.31。工蟻、兵蟻與瓢蟲 glb 的材質用 `tools/glb_palette.py` 同步（Closes #79）
- 戶外光照照 #68 美術目標值修正：太陽色 (1, 0.93, 0.82)、強度隨高度 1.0–3.2、仰角 10°–58°；月光 (0.62, 0.66, 0.78)×0.7；拿掉 SkyCube 動態 IBL（藍天把石頭與數字洗成藍白），改成去藍的固定漸層環境光，ambient 日 0.40／夜 0.22，夜間環境光帶冷色（依夜空漸層 (0.34, 0.38, 0.48) 換算的色調，B/R 約 1.5），天亮時漸變回中性；bloom 0.35／門檻 1.2／半徑 2；時鐘石數字改成 unlit（forward pass，不受日月與天光影響，畫面上就是 #E9C46A）。參數集中在 `render3d/OutdoorLighting.kt`，有單元測試（Closes #68）
- 室外 glb 的材質不再沿用螞蟻的 chitin／eye／mandible：sugar、protein、pebble、leaf、clock_stone、clover_tuft、clover_flower、prey、predator、spider、ladybug 改成跟 runtime 顏色一致的 PBR baseColor 和 roughness，鍬形蟲（beetle.glb）補上材質。只改 JSON，幾何不變。對照表在 `tools/glb_palette.py`，用 `tools/glb_materials.py --check` 驗證（Refs #62）
- 三葉草 glb 重做：小葉改成有深缺口的心形，三片以 120° 排列；花從平滑球改成低多邊面的小花冠（46 面），草叢 144 面。材質沿用 `tools/glb_palette.py`（Refs #69、#68）
- 3D 時鐘石改成暖灰（0.50, 0.45, 0.38），數字改用 `#E9C46A`；三葉草的花不再是一律白色，每個位置固定取 petalRose、petalGold、petalLilac 其中一色（Refs #62）

### 變更
- Inspect 改成浮動卡：跟著被選物的螢幕位置移動，靠右放，碰到視窗邊緣就翻到左側。底色 `surfaceRaised`，左側 3px 色條一律用 `onSurfaceVar`（資料色在深色卡上對比不到 2:1）。標題 14、標籤 12 `onSurfaceVar`、數值 12 靠右。標籤改成翻譯後的文字（英文不再出現 `e=`、`r=`、`EGG` 這類鍵名）。最多 6 列，費洛蒙只列非 0 的通道（Refs #61）
- 選取圈改成雙環：外環 #EADDFF、內環 #6750A4。左側世界和右側巢穴剖面都改（Refs #61）
- Follow 按鈕改用 IconButton 的狀態色：平常 `surfaceVariant`，滑過 `primaryHover`，跟隨中 `primary` 加 1dp 外框（Refs #61）

### 重構
- `WorldRenderer` 拆成 `SubRenderer` 子渲染器：`TerrainRenderer`（地面、費洛蒙、太陽／IBL）、`PropsRenderer`（草、石、葉、花、雨）、`ActorsRenderer`（螞蟻、蚜蟲、昆蟲、食物、粒子、時鐘石）、`OverlayRenderer`（選取圈、時鐘數字）；`WorldRenderer` 只留管線、陰影、bloom、fps 降階與調度（213 行）。只搬欄位不改邏輯（Refs #47）
- `WorldRenderer.kt`（1216 行）依職責拆成 `WorldRendererBuild`／`WorldRendererProps`／`WorldRendererActors`／`WorldRendererShapes`，純搬移不改行為（Refs #46）
- `AntStates.kt`（991 行）依狀態拆成巢內（`AntStates`）、防禦（`AntStatesDefense`）、覓食（`AntStatesFood`）三檔，只搬移不改邏輯（Refs #46）
- `AppSession.kt`（428 行）降到 269 行：使用者動作移到 `AppSessionActions.kt`（`AppSession` 的擴充函式，呼叫端只多 import），`SimTool`／`AnalyseLine`／`GraphSample` 移到 `SessionTypes.kt`，行為不變（Closes #46）
- 新增 `scripts/check-layers.sh` 與 `RenderLayerGuardTest`：render3d 依賴 session／ui／input 的檔案只能在允許清單內，清單只能縮小；移除兩處沒用到的 `AppSession` import（PR #60，Refs #47）
- `InspectTarget` 轉選取圈的分派從 render3d 移到 `session/InspectRingMapping.kt`（`toRing()`），render3d 只留圈的型別與尺寸規則，行為不變（PR #63，Refs #47）
- render3d 改透過 `RenderState`／`ViewFlags`／`CameraView` 讀狀態、透過 `RenderHost` 寫回，`session/SessionRenderBridge` 委派給 `AppSession`；render3d 不再引用 session，check-layers 允許清單清空，行為不變（Refs #47）

## [0.18.0] - 2026-10-26

### 文件
- AGENTS.md 新增「pstack 流程」：規定各角色必跑的 skill，PR 說明須列出已跑的 skill。

### 新增
- 新增 `docs/ART_DIRECTION.md`：Artist 美學原則、已定案 Theme token、無障礙與圖示規則、審查清單；AGENTS.md 與設計文件索引加上連結（PR #42）
- 室外工蟻 glTF 重製剪影：腹節更大、腰更細、中胸更高。兵蟻改為獨立的 `soldier.glb`，頭用紅色，身體仍跟群色。缺檔退回方塊蟻。右側巢穴與 Classic 2D 不變（Refs #13）
- 室外獵物、捕食者、蜘蛛、甲蟲與瓢蟲改為自製 glTF。蜘蛛八隻腳，瓢蟲另有深色斑。缺檔仍畫原本的方塊。蚜蟲模型不變（Refs #13）
- 室外甲蟲的 glTF 改為鍬形蟲剪影：頭與大顎近黑，鞘翅栗色。模擬、檢視名稱與 Classic 2D 的單色不變（Refs #13）
- 室外鍬形蟲的鞘翅改成一塊深栗褐的橢圓盾：肩寬、中線一條細縫、尾端收圓。頭與大顎仍是近黑（Refs #13）
- 地面的糖與蛋白，以及螞蟻嘴上搬的同一類食物，改為自製 glTF。屍體仍是發光球。缺檔時糖和蛋白也退回那個球。粒子與花莖仍用方塊（Refs #13）
- 小石、障礙石、落葉與時鐘石體改為自製 glTF。缺檔退回方塊或圓球。時鐘石顯示本地的時與分，冒號每秒交替明暗，七段數字平貼在石面上。Classic 2D 的冒號不閃。草與花不變（Refs #13）

### 變更
- 左側 3D 瓢蟲的圓背法線改朝外，正午打到飽和紅的背，黑點仍在。Classic 2D 不變（Refs #13）
- 左側 3D 瓢蟲的背改成飽和紅，俯視在光照之後仍是猩紅。Classic 2D 仍用調色盤的紅點（Refs #13）
- 左側 3D 的瓢蟲改成圓背，紅底上有七個黑點，頭和前胸是黑的。Classic 2D 仍是紅點（Refs #13）
- 圖形面板的草密度和相機傾角滑桿，拖動時黃點和旁邊的數字會跟著走。
- 左側 3D 的草改成貼地的三葉草叢，約五叢有兩叢帶一朵白花。花長在草上，不再是散落的彩球。Classic 2D 的草仍是綠色橢圓。缺檔退回方柱和球（Refs #13）
- 左上角 HUD 不再顯示版號。版號仍在 About、視窗標題與 macOS 系統 About。
- 右側巢穴剖面改成深暖褐的土壤，下半再深一階。房間多一圈較亮的切邊，地板更暗，通道圓縮小。巢內蟻分成腹、胸、頭，兵蟻頭是紅的。卵是圓的，幼蟲是短膠囊，蛹是較大的橢圓，蟻后的肚子更大。Classic 2D 與點選半徑不變（Refs #13）
- 時鐘冒號改到時與分的正中間，暗掉時位子不變。七段直畫改成上下各一格，1 與 7 的直畫連成兩格。Classic 2D 用同一組比例，冒號仍不閃（Refs #13）
- 室外工蟻與兵蟻的形體改得更接近火蟻：頭和胸分開、腰收細、肚子改成一顆橢圓，腿變細。兵蟻仍是較大的頭和顎。顏色、群色與兵蟻紅頭不變（Refs #13）

## [0.17.0] - 2026-10-22

涵蓋 M4 Inspect 的產品行為（Refs #12）。左側世界的螞蟻、食物、昆蟲、石頭（含時鐘石）、模擬草地、裝飾落葉，以及空白地面的室外費洛蒙，都可以點選。HUD 顯示類型與狀態，約每模擬秒更新。巢穴的螞蟻、蟻后、沒被搬走的卵、幼蟲、蛹，以及房室也一樣。世界選取用地面圈，巢穴選取用同色的畫面圈，Classic 2D 不畫圈。有世界座標的選取可從 HUD 跟隨。Inspect 不寫回模擬。HeadlessInvariantsTest 黃金值沒有改。

2026-10-22 再查 GitHub：milestone [M4 Tool - Inspect](https://github.com/neojou/myants/milestone/4) 仍是 Open，完成度 0%，沒有到期日，說明是「點選螞蟻/食物/巢/地形顯示類型與狀態」。裡面只有 [#12](https://github.com/neojou/myants/issues/12)，也仍是 Open。驗收還要求 CI 綠、[QE] PASS、[Artist] PASS。這三項還沒有，所以這版保持 #12 與 milestone 開啟。tag `v0.17.0` 與 GitHub Release 已在 GitHub（2026-10-26 以 `git ls-remote --tags` 與 `gh release list` 確認）。

### 新增
- Inspect 點到世界螞蟻、食物、昆蟲、巢內螞蟻或蟻后後，HUD 顯示類型與狀態，約每模擬秒重讀。物件離開原本的清單就清空。不寫回模擬。英文一行仍留給測試（Refs #12）
- 巢穴裡沒被搬走的卵、幼蟲、蛹可以點選，命中半徑小於螞蟻。沒點到螞蟻、蟻后或幼體時，點在房室半徑內會顯示用途與半徑。幼蟲多一列飢餓，蛹多一列預定階級。圖集補上蛹，以及後面地形與跟隨會用的石、葉、危險、跟隨、追従（Refs #12）
- 左側世界點到石頭（含中央時鐘石）、模擬草地或裝飾落葉時，HUD 顯示類型。空白地面顯示該點各群的室外費洛蒙，約每模擬秒重讀。再點一次空白地面取消選取；點在地圖外清空。石頭先於草地，草地先於落葉，落葉先於費洛蒙；螞蟻、食物與昆蟲仍先於地形。不寫回模擬（Refs #12）
- 選到有世界座標的物件時，HUD 顯示跟隨按鈕。相機每幀以 0.12 的比例移向該點。物件離開、世界螞蟻死亡、再點空白、點到地圖外、點到巢穴或拖曳畫面都會停止。巢內選取不顯示按鈕，也不移動左側相機（Refs #12）
- 介面語言加上日本語。工具列第一列最右是地球圖示（Material Symbols Rounded `language`，缺檔退回 `Aa`）。選單為 English、繁體中文、日本語、Deutsch，預設 English。寫入既有的 `language=`。Grafik 不再另有一排語言按鈕。切換不重建世界

### 變更
- 左側世界的食物與昆蟲在 Inspect 時也畫選取圈，圈比物件輪廓再大一點。世界螞蟻的圈大小不變。巢內螞蟻與蟻后這次不畫圈（Refs #12）
- 石頭、草地、落葉與費洛蒙也畫左側地面圈。圈貼著石頭半徑、草地大小與落葉；費洛蒙用固定小圈。巢內螞蟻、蟻后、幼體與房室在右側巢畫同色的畫面圈。Classic 2D 仍不畫圈。設計稿的雙環呼吸高亮沒有做（Refs #12）
- 工具列擋住指標時，點擊不再送進巢穴檢查。暫停、繼續與速度加減不會清掉 Inspect 選取（Refs #12）
- 下雨從世界列搬到工具列，放在骷髏頭右邊，中間用 `gapGroup`。它仍是天氣開關
- 敵群核取方塊、Params 滑桿名稱、品質選項、分析建議與 Inspect 文字跟所選語言走。分析套用按鈕仍是 `path` 與數字。About 的 MIT 授權行維持英文。`3D` 與 `SSAO` 不翻譯
- 繁體中文與日本語使用 Noto Sans CJK 的 MSDF 圖集（只含介面用字，OFL）。英文、德文與 HUD 數字欄位仍用 Fira。語言選單的自稱在英文介面也用這份圖集。Stats 點陣字仍沒有中日文，線尾在繁中與日文時畫英文短名

## [0.16.0] - 2026-10-22

涵蓋 M3（UI/UX 與架構整理）。tag `v0.16.0` 已在 origin。

### 新增
- 文件：Grok Build 單人開發方式，寫入 `handoff.md` 第 0 節與 `docs/AI/How-To-Grok-build-one-AI-developing-approach.md`。session 只在本機 commit，不 push
- Dependabot 每週檢查 github-actions 與 gradle。ignore 同時包含 `gradle` 與 `gradle-wrapper`，並排除 Kotlin（`org.jetbrains.kotlin*`）與 kool（`de.fabmax.kool*`）。不升級 Gradle（仍 9.3.0）（#22）

### 變更
- 編譯加上 `-Xexpect-actual-classes`，CI 的 Gradle 指令加上 `--warning-mode all`（#22）。Kotlin Gradle Plugin 自帶的 `url.parse()`／`punycode` 與 archives configuration 棄用警告不靠升級消除，只記錄
- 重構：`AppSession` 的時序（暫停、速度、60 Hz 累加器）拆到 `session/SimClock`，相機拆到 `session/CameraState`；行為不變（#7 第 1 步）
- 重構：工具、放置與 Inspect 判定拆到 `session/ToolController`；行為不變（#7 第 2 步）
- 重構：面板與偏好設定（含設定檔格式）拆到 `session/ViewState`，HUD 字串與圖表歷史拆到 `session/HudState`，電影鏡頭與跟隨拆到 `session/CinemaDirector`，另拆出 `ShotPose`、`TunerOverrides`、`FpsCounter`；`AppSession` 降到 296 行，行為不變（#7 第 3 步，Closes #7）
- 重構：`AntSimUi.kt` 拆成 `ui/HudPanel`、`Toolbar`、`AboutDialog` 與 `ui/panels/*`（共用 `PanelFrame`）；面板改用 `Panel` enum，移除 `openPanel("...")` 字串；行為不變（#37，Closes #8）
- 重構：指標輸入改由 `input/PointerRouter` 單一入口處理（左側世界 2D/3D 座標換算與工具分派、右側巢穴 Inspect），`CameraState` 新增 `worldToScreen`；行為不變，附單元測試（#10）
- 重構：Classic 2D 場景與巢穴 overlay 從 `AntSimScene.kt` 搬到 `classic2d/ClassicScene.kt`。指標輸入留在 `addAntSimInput`。行為不變（#36）
- 重構：2D shader、費洛蒙貼圖與圓形貼圖抽到 `classic2d/ClassicShaders.kt`。行為不變（Closes #36）
- 重構：工具列改訂閱暫停、速度、工具、下雨、群落數；HUD 的 inspect 在表面訂閱。About 不再訂閱全域 revision。側邊面板仍共用 revision，Grafik／Params／Stats／Analyse 才會跟著刷新（Refs #9）
- 變更：HUD 的 FPS、族群、食物、蟻后字串約每 0.25 秒寫一次；暫停單步立即寫。`revision.use()` 從 4 處降到 1 處（只剩側邊面板）。暫停、速度、下雨、切工具不再增加 `revision`，所以只改速度時 Stats 與 About 的重組觸發次數不變；改費洛蒙仍會加 1。`HudState.syncPublishes` 在 0.25 秒內多次 sync 只加 1。沒有量 fps（Closes #9）
- 重構：場景材質色收進 `render3d/WorldPalette`。2D 與 3D 原本不同的顏色各自保留，數值不變。蟻色預設改引用同一處。UI 色仍在 `MyantsTheme`（Refs #18）
- 變更：HUD、工具列、About、側邊面板改用 `radius.lg` 圓角與 `outline` 邊。Button／ComboBox 的圓角改跟選取外框一樣用 `radius.md`（6dp）。對比 6.63:1 是次文字疊在 surfaceRaised 上，7.44:1 是同一段文字疊在 surface 且 α 用 0.86；兩者都超過 4.5，色值不變（Refs #18）
- 變更：暫停圖示改為實心 `pause_fill.svg`（Material Symbols Rounded FILL 1，路徑填 `#FFFFFF`）。`pause.svg` 仍留在 assets。Grafik 蟻色改成色塊，名稱在色塊下方，tooltip 含名稱與色碼；色值不變。敵群寫出色號與名稱，不只靠顏色。德文是「Rivalenkolonie 2 · Gold #d9bf52」（Closes #18）
- 變更：圖示按鈕按下時內容縮到 0.96，放開回到 1，不彈跳。點擊範圍維持 28dp，版面不位移。停用的按鈕不縮（Refs #17）
- 變更：HUD 的 FPS、族群、食物、蟻后數字放在固定寬度欄位並靠右。字型仍是 Fira。位數變多時標籤不左右移動（Closes #17）
- 變更：Stats 四條線顏色不變，改為實線、虛線、點線、點劃線。標籤太近時會錯開（Closes #19）
- 新增：介面語言 English／繁體中文／Deutsch，預設 English。工具列、面板標題、OK、Reset 走字串表。Grafik 可切換，寫入設定檔 `language`。舊檔沒有這個鍵時維持 English。模擬句子、Rivalenkolonie 核取方塊、MIT 授權行不翻譯（Refs #24）
- 變更：Grafik 其餘標籤、HUD、About 的 Version、圖示 tooltip、蟻色名稱與敵群行改走字串表。Stats 圖下標籤跟著語言；英文糖線是 Sugar，德文仍是 Zucker。圖上的點陣字沒有中文，繁中時線尾改畫英文。Fira 仍沒有中文字（Closes #24）
- 變更：右上工具列分成播放、相機、工具、世界（雨／Restart）、面板五組。組與組用 `gapGroup`，組內用 `gapInGroup`。About 改走 `openPanel(Panel.ABOUT)`，會暫停電影相機（Refs #11）
- 變更：Restart 按鈕用 danger 色。按下先問，確認才重建世界；取消則世界不變。敵群勾選仍會立刻重開（Refs #11）
- 新增：快捷鍵空白鍵暫停、`.` 單步（僅暫停）、`+`／`-` 改速度、`1`–`4` 選工具，並寫進 tooltip。`=` 放大、`_` 縮小。`[`、`]` 原作沒有，不加。3D 與 Classic 2D 共用同一組（Closes #11）

### 修正
- 移除 `World.kt` 中被 Kotlin 內建成員遮蔽、實際不會被呼叫的 `Double.inc`／`Double.dec` 擴充函式，消除編譯警告；模擬行為不變（#31）
- 測試：3D 拖曳經 `sessionTarget` 會呼叫 `noteDrag`（清掉 `userFollow`）；2D 拖曳不會（#39）

## [0.15.0] - 2026-10-21

涵蓋 M1（試跑流程）與 M2（HUD 圖示）。

### 新增
- CI 工作流程：JDK 25、Gradle 快取、產出 JS 成品（#2）
- M1–M5 roadmap 與角色流程：`docs/PLAN.md`、ADR 0001（#14）
- `Theme.kt` 設計 token，並收斂 `AntSimUi` 的樣式（#16，Closes #4）
- ADR 0002：HUD 圖示實作方式（#21）
- HUD Speed／Zoom／Tool 三列改為 Material Symbols 圖示按鈕，附 EN/DE tooltip（#23，Closes #6）

### 變更
- GitHub Actions 升級到 Node 24 版本（#20）
