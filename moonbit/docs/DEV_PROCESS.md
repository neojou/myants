# MoonBit 開發流程規則（給 Grok Build）

目的：MoonBit 不是主流語言，AI 容易把舊版語法或其他語言的寫法混進來。這些規則讓**編譯器和測試判斷對錯**，讓紀錄檔負責**同一個錯不再犯第二次**。Neo 在 2026-12-24 要求參考文件朝這個方向設計。

## 1. 固定依據：工具鏈版本與語法來源

- 開工第一步執行 `moon version --all`，把結果寫進 `moonbit/handoff.md`。
- 已知版本（2026-12-24 查證）：
  - 官方最新：moonc `v1.0.0-rc3+59b6157b9 (2026-12-22)`、moon `0.1.20261218`（https://cli.moonbitlang.com/version.json）。
  - **基準：moonc `v1.0.0-rc3`。** Neo 已於 2026-12-24 手動把 Mac 升級到 rc3（D9）。2026-12-24 在 Mac 上查到的是 moonc `v1.0.0-rc3+59b6157b9 (2026-12-22)`、moon `0.1.20261218 (6ec65ea 2026-12-18)`、moonrun `0.1.20261218`，與官方最新相同。
  - 若 `moon version --all` 的輸出與基準不同，先停下來寫進 `moonbit/handoff.md`，不要自行升級或降級。
- MoonBit 語法與 API 以**本機編譯器的錯誤訊息**、`moon explain` 和官方文件（https://docs.moonbitlang.com/）為準，不以 AI 的記憶為準。
- 2026 年有過語法遷移：derive 從型別定義後面的 `derive(...)` 改成型別上方的屬性 `#derive(...)`；`Int`／`UInt` 改名為 `Int32`／`UInt32`（[Updates 2026-11-05](https://www.moonbitlang.com/updates)）。網路上或訓練資料裡的舊寫法可能已經失效。`moon fmt` 可以轉換部分舊寫法。
- 編譯器給出建議或棄用警告時，照編譯器的建議改，並在 `PITFALLS.md` 記一條。

## 2. 小步做，每一步都實際跑

1. 先在 plan mode 確認計畫。
2. 一次只做一件事，改動保持小。
3. 每一步在 `moonbit/` 下執行：

```bash
moon -C moonlight check --target all --deny-warn
moon -C moonlight fmt --check
moon -C moonlight test --target all
```

4. 三項都通過才 commit。有警告就算沒通過（`--deny-warn`）。
5. Neo 已同意把 MoonBit 檢查接進根目錄 CI（D5），由 Grok Build 在 M0 新增 `.github/workflows/ci-moonbit.yml`（見 NOTES.md §5）。在這個 workflow 經 Neo push、合併並在 GitHub 上實際跑過之前，本機這三項仍是唯一的自動檢查；之後本機檢查也不能省略，因為 CI 只在 push 後才跑。

## 3. 測試規則

- **不得為了讓測試通過而修改測試的預期值或刪除測試。** `moon test --update` 會重寫 snapshot，只有 Neo 同意時才能用。
- 測試要檢查行為（例如：父節點移動後，子節點的世界矩陣是否正確），不要只把目前輸出存成 snapshot。
- snapshot 適合結構化的除錯輸出；數值、矩陣、命令序列這類有明確正確答案的結果，用 `assert_eq` 或明確斷言。
- 浮點比較要寫明容差（建議矩陣與向量用 1e-5，除非另有說明）。
- 公開行為用黑箱測試（`_test.mbt`），內部不變量用白箱測試（`_wbtest.mbt`）。

## 4. 用 `.mbti` 檢查公開 API

- 每個單元結束時執行 `moon -C moonlight info`，檢視各 package 的 `pkg.generated.mbti` 差異。
- 差異若出現非預期的公開項目變動，先修正或在 handoff 說明。
- `.mbti` 沒變代表對外 API 沒變，可以視為安全的重構。
- `pkg.generated.mbti` 要納入 commit。

## 5. 卡住時停下來查證

- 同一個錯誤修了兩三次仍然不過：停止猜測。
- 寫一個最小的 `.mbtx` 腳本單獨驗證語法或 API，或查官方文件、套件的 `pkg.generated.mbti`。
- 把查到的結論和驗證方式記到 `PITFALLS.md`。

## 6. 陷阱紀錄 `docs/PITFALLS.md`

- 位置選在 `moonbit/docs/PITFALLS.md`，理由：Neo 在 `moonbit/` 執行 grok build，`docs/` 就是參考文件所在處；將來 `moonbit/` 下若有 moonlight 以外的 MoonBit 模組，也能共用同一份紀錄。
- 每條寫四件事：錯誤訊息或症狀、AI 原本寫錯的地方、正確寫法、怎麼驗證過的（附工具鏈版本）。格式見該檔範本。
- 只記**已經用編譯或測試確認過**的內容；推測另外標「推測」。
- 每次開工前先讀 `PITFALLS.md`。
- 同一個錯出現第二次：把對應規則寫進 `moonbit/AGENTS.md`，或改成測試、檢查腳本來擋。
- 工具鏈升級後回頭檢查一次，刪掉或標記已經不適用的條目。
- 「心得」如果只是感想，不寫進去；只記可以重現、可以驗證的錯誤和修正。

## 7. Agent 指引檔的位置

- 建議新增 `moonbit/AGENTS.md`（目前不存在），內容簡短：開工前讀 `docs/GROK_BUILD_PROMPT.md`、`docs/DEV_PROCESS.md`、`docs/PITFALLS.md`；MoonBit 專案慣例見 `moonlight/AGENTS.md`；寫明 Neo Mac 上的工具鏈版本。
- **不要直接改寫 `moonlight/AGENTS.md`**（範本自帶）。若要補充，在 `moonbit/AGENTS.md` 補充，或另開檔案並在其中連結。
- 建立 `moonbit/AGENTS.md` 屬於 M0，由 Grok Build 在 Neo 確認計畫後執行。

## 8. 回報

每個里程碑結束時更新 `moonbit/handoff.md`：完成項目、驗收指令與結果、`.mbti` 變動摘要、新增的 PITFALLS 條目、待決事項、下一步、本次 commit 列表。沒有實際看到的畫面，不寫成已確認。
