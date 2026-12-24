# moonbit — Agent Guide

MoonBit 版的開發規則。Kotlin 小隊流程在 repo 根目錄的 `AGENTS.md`，不要混用。

## 開工前必讀

1. `docs/GROK_BUILD_PROMPT.md`
2. `docs/DEV_PROCESS.md`
3. `docs/PITFALLS.md`
4. `docs/SPEC.md` 與 `docs/NOTES.md`（做到哪一節再讀哪一節的細節）

MoonBit 專案慣例（`///|` 區塊、`moon fmt`、`moon info` 與 `.mbti`、測試檔命名）見 `moonlight/AGENTS.md`。不要改寫那個範本檔；規則補在這裡。

## 工具鏈

基準是 moonc `v1.0.0-rc3`。2026-12-24 在這台 Mac 上查到的是：

- moon `0.1.20261218 (6ec65ea 2026-12-18)`
- moonc `v1.0.0-rc3+59b6157b9 (2026-12-22)`
- moonrun `0.1.20261218 (6ec65ea 2026-12-18)`

`moon version --all` 與基準不同時，先停下來寫進 `handoff.md`，不要自行升級或降級。

## 指令

在 `moonbit/` 下執行：

```bash
moon -C moonlight check --target all --deny-warn
moon -C moonlight fmt --check
moon -C moonlight test --target all
moon -C moonlight info && git status --short -- moonlight
```

四項都通過才 commit。不要使用 `moon test --update`，除非 Neo 同意。進度寫在 `handoff.md`。
