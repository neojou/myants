# moonlight handoff

## 進度與驗收

- 狀態：M0a 基準文件與 `.mbti`。M0b（根目錄 MoonBit CI）尚未開始。
- 分支：`main`。起點 `97582b5`。不 push。
- 工具鏈（2026-12-24，`moon version --all`，與基準 moonc `v1.0.0-rc3` 相同）：

```
moon 0.1.20261218 (6ec65ea 2026-12-18) ~/.moon/bin/moon
moonc v1.0.0-rc3+59b6157b9 (2026-12-22) ~/.moon/bin/moonc
moonrun 0.1.20261218 (6ec65ea 2026-12-18) ~/.moon/bin/moonrun
```

- `moon info` 新增兩個介面檔，內容是空的公開 API：`moonlight/pkg.generated.mbti`、`moonlight/cmd/main/pkg.generated.mbti`。符合 PITFALLS K-003。
- 驗收指令的結果寫在對應 commit 之前的本機執行；此檔先記錄預期，commit 前會再跑一次。

## 決策與理由

- D1–D10 照 `docs/NOTES.md` §6 與已核准計畫。`preferred_target` 維持 `wasm`。
- M0–M3 不加入 mooncakes 相依。
- 視窗預定 `Milky2018/window@0.6.2`，繪圖預定 `Milky2018/wgpu_mbt@0.16.2`。實際加入留到 M4，評估失敗就停。
- 不改根目錄 `CHANGELOG.md`、`ci.yml`、`pages.yml`、`kotlin/`。

## 待決事項

無。M4 若 native 建置失敗，再把後端選擇標成待決並停止。

## 已知問題

無。

## 下一步

M0b：新增 `.github/workflows/ci-moonbit.yml`，本機跑過其中的 moon 指令後 commit。

## 本次 commit 列表

M0a 的 SHA 在下一個 handoff 更新補上。起點是 `97582b5`。
