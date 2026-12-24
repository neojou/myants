---
title: "MoonBit（月兔）是為 WebAssembly 與 AI 代理時代重新設計的現代語言，相對 Kotlin 在錯誤可見性、模式匹配與編譯速度上有改進，但生態與成熟度仍遠不及 Kotlin"
aliases: [MoonBit 研究報告, 月兔程式語言, MoonBit vs Kotlin]
tags: [evergreen, 程式語言, MoonBit, Kotlin, WebAssembly, 研究報告]
status: 🌿 budding
created: 2026-12-24
updated: 2026-12-24
review: 2027-01-23
sources:
  - https://www.moonbitlang.com/about-us/
  - https://www.moonbitlang.com/blog/moonbit-1-0-rc
  - https://docs.moonbitlang.com/en/latest/
  - https://docs.moonbitlang.com/en/latest/language/error-handling.html
  - https://docs.moonbitlang.com/en/latest/language/ffi.html
  - https://kotlinlang.org/docs/home.html
  - https://blog.jetbrains.com/kotlin/2026/12/kotlin-2-5-0-released/
---

# MoonBit（月兔）是為 WebAssembly 與 AI 代理時代重新設計的現代語言，相對 Kotlin 在錯誤可見性、模式匹配與編譯速度上有改進，但生態與成熟度仍遠不及 Kotlin

> [!summary] 核心主張
> MoonBit 把函數式語言的型別安全（代數資料型別、模式匹配、trait）、自動記憶體管理、以 WebAssembly 為優先的多後端編譯、極快的編譯速度，以及為 AI 代理設計的工具（腳本、沙箱、語意查詢、實驗性形式驗證）整合在同一套工具鏈裡，因此可以說是「現代編程思想」的產物。和 Kotlin 相比，兩者都是靜態型別、有型別推論、自動記憶體管理的多平台語言；MoonBit 的改進主要在：錯誤是否會拋出寫在函式簽名裡、模式匹配更完整、沒有 null 參照、原生編譯不需要 VM、編譯與產物較輕，並內建測試與形式驗證工具。Kotlin 則在生態、函式庫、IDE、Java/Android/iOS 互通、多執行緒與成熟度上明顯領先。

## 閱讀說明：如何區分事實與評價

- **【事實】**：可在所列來源直接查到的內容，附來源連結。
- **【官方說法】**：MoonBit 或 JetBrains 自己的主張（例如效能倍數）。這是來源的說法，本研究沒有重現量測。
- **【評價／推測】**：本研究根據事實做出的分析或判斷，不一定成立。

資料查核日期：2026-12-24（台北時間）。

---

## 1. MoonBit 介紹

### 1.1 來源與開發團隊【事實】

- MoonBit 是一套通用程式語言與工具鏈，由張宏波（Zhang Hongbo）帶領的團隊開發，開發公司為 MoonBit Technology Co., Ltd.。團隊成員曾參與 OCaml，並創造了 ReScript。（[About us](https://www.moonbitlang.com/about-us/)、[1.0 RC 公告](https://www.moonbitlang.com/blog/moonbit-1-0-rc)）
- 官方表示，MoonBit 最初在 2022 年 10 月是為了「快速、大規模的靜態分析」而設計；2024 年把重心轉向 agentic coding，目標是讓 AI 代理更快產出可靠、有效率的程式碼。（[1.0 RC 公告](https://www.moonbitlang.com/blog/moonbit-1-0-rc)）
- 創辦動機之一：張宏波認為 Java、Go、Rust 等既有語言沒有充分發揮 WebAssembly 的安全與速度優勢，尤其是在雲端與邊緣運算場景。（[About us](https://www.moonbitlang.com/about-us/)）
- 公司背景：MoonBit 官方 X 帳號的貼文提到，MoonBit Technology 於 9 月 28 日成立，12 月 18 日完成超過 1,000 萬美元的天使輪融資，由美團領投（[X 貼文](https://x.com/moonbitlang/status/2134960732567728472)）。這則貼文是在搜尋結果中看到的摘要，本研究沒有直接開啟原文，年份也未確認。

### 1.2 設計目標【事實】

- 設計原則是「fast, simple, and extensible」，支援函數式、平行、程序式與物件導向等風格。（[About us](https://www.moonbitlang.com/about-us/)）
- 語言靈感來自 OCaml、Rust、Swift、ReScript；語法類似 Rust，但有垃圾回收；理念上參考 Go 的簡潔哲學。（[1.0 RC 公告](https://www.moonbitlang.com/blog/moonbit-1-0-rc)、[About us](https://www.moonbitlang.com/about-us/)）
- 1.0 RC 公告把優勢歸納為四點：**Safe（安全）、Verifiable（可驗證）、Fast to compile（編譯快）、Fast to run（執行快）**。（[1.0 RC 公告](https://www.moonbitlang.com/blog/moonbit-1-0-rc)）
- 官方文件自稱「AI native programming language toolchain for cloud and edge computing」。（[Language 文件](https://docs.moonbitlang.com/en/latest/language/index.html)）

### 1.3 目前版本與成熟度（2026-12-24）【事實】

| 時間 | 事件 | 來源 |
| --- | --- | --- |
| 2023-08-18 | 首次公開預覽 | [About us](https://www.moonbitlang.com/about-us/) |
| 2024-12-18 | 編譯器原始碼公開，授權為修改版 SSPL（MoonBit Public Source License） | [Compiler opensource](https://www.moonbitlang.com/blog/compiler-opensource) |
| 2025-06-18 | 進入 beta | [About us](https://www.moonbitlang.com/about-us/) |
| 2026-11-24 | 在 IDE 大會上宣布 MoonBit 1.0 | [深圳特区报報導](https://m.dutenews.com/n/article/60138016) |
| 2026-11-26 | 官方部落格發布「MoonBit 1.0 release candidate」：編譯器已穩定，到正式版只修 bug；正式版（含穩定的核心函式庫）目標日期為 **2027-02-18** | [1.0 RC 公告](https://www.moonbitlang.com/blog/moonbit-1-0-rc) |
| 2026-12-22 | 目前最新編譯器版本 **moonc v1.0.0-rc3**；建置工具 moon 版本 0.1.20261218 | [官方版本資訊](https://cli.moonbitlang.com/version.json) |
| 2026-12-23 | 核心函式庫 moonbitlang/core 發布 1.0.0-rc3（GitHub 標記為 pre-release） | [core releases](https://github.com/moonbitlang/core/releases) |

需要注意的地方：

- 媒體報導說 11 月 24 日「1.0 正式發布」，但官方部落格和 About us 頁面都寫目前是 **1.0 RC**，正式穩定版預計 2027 年 2 月。本研究以官方說法為準：**截至 2026-12-24，MoonBit 處於 1.0 候選版（RC）階段，尚未到正式穩定版。**
- 官方文件的 Language 頁面仍寫著「MoonBit is currently in beta-preview」，看起來沒有隨 RC 更新。（[Language 文件](https://docs.moonbitlang.com/en/latest/language/index.html)）
- 核心函式庫大多已穩定，但新加入的 moonbitlang/core/async 和 moonbitlang/core/archive 仍可能有小幅 API 調整。（[1.0 RC 公告](https://www.moonbitlang.com/blog/moonbit-1-0-rc)）
- 1.0 之後的三個優先項目：文件與書籍、形式驗證工具、**多執行緒**（讓 CPU 密集工作能用多核心）。換句話說，多執行緒目前還不完整。（[1.0 RC 公告](https://www.moonbitlang.com/blog/moonbit-1-0-rc)）

### 1.4 編譯目標【事實】

- 官方文件首頁列出四個 target：wasm、wasm-gc、js、native，並支援在同一個 module 裡混合不同後端，例如原生後端與網頁前端共用同一個領域模型 package。（[文件首頁](https://docs.moonbitlang.com/en/latest/)）
- FFI 文件列出五個編譯器後端：Wasm、Wasm GC、JavaScript、C、LLVM（實驗性，不支援 FFI）。native target 的 debug 與 release 建置可能使用不同後端；在 v0.10.4 時，macOS Apple Silicon 的 debug 建置預設使用新的原生後端，release 建置則用 C 後端加最佳化。（[FFI 文件](https://docs.moonbitlang.com/en/latest/language/ffi.html)）
- native 後端可以把程式編成可被宿主程式連結的靜態函式庫（.a，Windows 為 .lib）。（[Updates 2026-11-05](https://www.moonbitlang.com/updates)）
- WebAssembly：支援 Component Model。（[Wasm 文件](https://docs.moonbitlang.com/en/latest/toolchain/wasm/index.html)）

### 1.5 工具鏈【事實】

- **moon**：建置系統與套件管理，以 n2 為基礎，支援平行與增量建置，並管理 mooncakes.io 上的第三方套件。（[Build system tutorial](https://docs.moonbitlang.com/en/latest/toolchain/moon/tutorial.html)、[Build system opensource](https://www.moonbitlang.com/blog/build-system-opensource)）moon 採 Apache-2.0 授權（GitHub API 查詢結果）。
- **moon run / moonx 與 .mbtx 腳本**：單一檔案、不需要專案設定就能執行，可在檔頭的 frontmatter 宣告相依套件。（[Script mode](https://docs.moonbitlang.com/en/latest/toolchain/moon/script-mode.html)）
- **moon ide**：給代理用的語意查詢 CLI，提供 peek-def、find-references、rename、hover、outline、doc 等指令。（[MoonBit Agent IDE](https://docs.moonbitlang.com/en/latest/toolchain/moonide/index.html)）
- **VS Code 擴充**：提供除錯、自動完成、提示。（[About us](https://www.moonbitlang.com/about-us/)）
- **測試**：語言內建 test 區塊；expect 測試（inspect／debug_inspect）不需外部相依。（[Introduction](https://docs.moonbitlang.com/en/latest/language/introduction.html)、[Expect testing](https://www.moonbitlang.com/blog/expect-testing)）另有覆蓋率工具。（[Coverage](https://docs.moonbitlang.com/en/latest/toolchain/moon/coverage.html)）
- **moon prove**：實驗性形式驗證，搭配 Why3 與 SMT solver，可寫前置條件、後置條件與迴圈不變式。（[Formal Verification](https://docs.moonbitlang.com/en/latest/language/verification.html)）
- **SeekMoon**：團隊開發的「ADE」（Agent Development Environment），核心以 MoonBit 實作，提供 Token Diff、語法樹 Diff 等審查工具。（[SeekMoon](https://www.moonbitlang.com/blog/seekmoon-from-ide-to-ade)）

### 1.6 套件生態【事實】

- 套件庫為 [mooncakes.io](https://mooncakes.io/)。2026-12-24 首頁顯示 **42,666 個 packages、4,737 個 modules、15,265,596 次下載**。
- 官方 11 月 26 日寫「近 36,000 個套件」；媒體報導說年初約 2,500 個。數量成長很快。（[1.0 RC 公告](https://www.moonbitlang.com/blog/moonbit-1-0-rc)、[報導](https://m.dutenews.com/n/article/60138016)）
- 【評價】套件數量不等於品質或採用程度。年輕的套件庫可能包含大量實驗性、AI 產生或重複的套件，本研究沒有逐一檢查品質。
- 授權：核心函式庫 Apache-2.0；編譯器為 MoonBit Public Source License（修改版 SSPL），不是 OSI 慣用意義下的開源授權，這一點在社群有討論。（[Compiler opensource](https://www.moonbitlang.com/blog/compiler-opensource)、[Hacker News 討論](https://news.ycombinator.com/item?id=42480092)）
- GitHub star 數（2026-12-24，gh API）：moonbitlang/moonbit-docs 約 2,619、moonbitlang/core 1,291、moonbitlang/moonbit-compiler 716。

### 1.7 典型用途【事實＋評價】

- 【事實】官方定位是雲端與邊緣運算，以及 AI 代理寫程式。（[文件首頁](https://docs.moonbitlang.com/en/latest/)）
- 【事實】官方示範過：Wasm／瀏覽器、嵌入式（ESP32-C3 上的 native）、MoonBit 版 typst 排版系統、AI 代理的「code mode」單檔腳本。（[ESP32](https://www.moonbitlang.com/blog/moonbit-esp32)、[Typesetting](https://www.moonbitlang.com/blog/moonbit-typesetting)、[1.0 RC 公告](https://www.moonbitlang.com/blog/moonbit-1-0-rc)）
- 【評價】適合的場景：需要小體積 Wasm 的外掛或邊緣程式、瀏覽器端邏輯、CLI 與資料處理腳本、願意嘗試新語言的 AI 代理工作流程。

---

## 2. 為何它是「現代編程思想」下的產物

這裡的「現代編程思想」指近二十年主流語言共同吸收的設計：靜態型別加上推論、代數資料型別與模式匹配、把錯誤與缺失值放進型別、以 trait／interface 做抽象、預設不可變、自動記憶體管理、安全的非同步模型，以及把建置、測試、文件、套件管理整合成一套工具鏈。以下逐點對應 MoonBit 的實際特性。

### 2.1 靜態型別與型別推論【事實】

- MoonBit 是強型別語言，具備靜態型別與型別推論。（[About us](https://www.moonbitlang.com/about-us/)）官方稱其型別系統 sound，不會有執行期型別錯誤。（[1.0 RC 公告](https://www.moonbitlang.com/blog/moonbit-1-0-rc)）
- 區域變數多用推論；頂層變數綁定需要明確型別標註（字面值除外）。（[Introduction](https://docs.moonbitlang.com/en/latest/language/introduction.html)）

~~~moonbit
fn foo() -> Int32 {
  let x = 1
  x + 1
}
~~~

### 2.2 代數資料型別與模式匹配【事實】

- enum 類似函數式語言的代數資料型別（tagged union）；struct 以欄位名稱索引。（[Fundamentals](https://docs.moonbitlang.com/en/latest/language/fundamentals.html)）
- 模式種類很多：陣列、bitstring（位元模式）、範圍、Map、**Json**、or-pattern、guard 條件，以及 regex／lexmatch／lexscan。（[Fundamentals](https://docs.moonbitlang.com/en/latest/language/fundamentals.html)、[Value type and bits pattern](https://www.moonbitlang.com/blog/moonbit-value-type)）
- match 漏掉情況時編譯器會發出警告。（[Fundamentals](https://docs.moonbitlang.com/en/latest/language/fundamentals.html)）
- guard ... is ... else ... 可以提早返回，減少巢狀。（同上）

~~~moonbit
fn opened_title(event : Json) -> String? {
  match event {
    { "action": "opened", "pull_request": { "title": String(title), .. }, .. } =>
      Some(title)
    _ => None
  }
}
~~~

（範例取自 [1.0 RC 公告](https://www.moonbitlang.com/blog/moonbit-1-0-rc)。）

【評價】把 JSON、二進位位元組和正規表示式都納入模式匹配，讓「解析外部資料」這類工作可以直接用型別檢查；這對 AI 代理處理資料特別有用，官方也以此為賣點。

### 2.3 缺失值：用 Option，而不是 null【事實】

- Option[T] 表示可能缺少的值，可縮寫為 T?；Result[T, E] 表示成功或錯誤。（[Fundamentals](https://docs.moonbitlang.com/en/latest/language/fundamentals.html)）
- 【評價】MoonBit 沒有「任何參照都可能是 null」的概念，缺失值必須是 Option，並透過模式匹配或 guard 取出，因此呼叫端在型別層面就被迫處理。

### 2.4 錯誤處理：錯誤寫在函式簽名裡【事實】

- 官方說錯誤處理一直是語言設計的核心。（[Error handling](https://docs.moonbitlang.com/en/latest/language/error-handling.html)）
- 以 suberror 定義錯誤型別；函式用 -> T raise E 宣告可能拋出的錯誤，用 noraise 宣告不會拋出；呼叫可能拋錯的函式時，預設會往上重拋，除非用 catch 處理。（同上）
- **錯誤多型** raise?：高階函式（例如 map）是否拋錯，取決於傳入的函式。（同上）
- 可以用 catch 把錯誤轉成 Result 值；也有 try! 直接 panic。（同上）
- defer／errdefer 用於資源清理。（[Fundamentals](https://docs.moonbitlang.com/en/latest/language/fundamentals.html)）

~~~moonbit
fn div(x : Int32, y : Int32) -> Int32 raise DivError {
  if y == 0 {
    raise DivError("division by zero")
  }
  x / y
}
~~~

【評價】這是「checked error」思想：錯誤是函式契約的一部分，讀簽名就知道要處理什麼。相較於例外完全不檢查的語言，對大型程式與 AI 產生的程式碼都比較容易審查。

### 2.5 trait 與泛型【事實】

- 泛型以方括號表示型別參數，例如 fn[S, T]；trait 用於特設多型（ad-hoc polymorphism），以 impl Trait for Type 實作，trait 可以繼承其他 trait。（[Fundamentals](https://docs.moonbitlang.com/en/latest/language/fundamentals.html)、[Method and Trait](https://docs.moonbitlang.com/en/latest/language/methods.html)）
- trait object（t as &I）提供執行期多型，但只有 object-safe 的 trait 可以建立物件。（[Method and Trait](https://docs.moonbitlang.com/en/latest/language/methods.html)）
- 內建 trait 有 Eq、Compare、Hash、Show、Default，可用 #derive 自動產生。（同上）

【評價】MoonBit 走的是「trait／typeclass」路線，而不是類別繼承。這和 Rust、Swift、Haskell 的現代抽象方式一致，也避免了深層繼承階層的複雜度。

### 2.6 不可變性與封裝【事實】

- 變數預設不可變（let），要改就寫 let mut；頂層綁定不能是可變的，需要可變狀態時用 Ref。（[Introduction](https://docs.moonbitlang.com/en/latest/language/introduction.html)）
- struct 欄位預設不可變，要可變需標 mut。（[Fundamentals](https://docs.moonbitlang.com/en/latest/language/fundamentals.html)）
- 型別有四種可見性：priv、抽象（預設）、唯讀（pub）、完全公開（pub(all)）。文件說預設為抽象型別，是為了鼓勵封裝。（[Packages](https://docs.moonbitlang.com/en/latest/language/packages.html)）
- cascade 運算子 .. 可以串接回傳 Unit 的可變操作，不必為了串接而讓方法回傳 self。（[Fundamentals](https://docs.moonbitlang.com/en/latest/language/fundamentals.html)）

【評價】「預設不可變、可變要明示」加上「預設抽象封裝」，是現代語言常見的安全預設值。

### 2.7 記憶體管理【事實】

- FFI 文件寫明：「MoonBit is a programming language with garbage collection。」各後端的做法不同：**Wasm 後端與 C 後端使用引用計數（reference counting）；Wasm GC 後端與 JavaScript 後端沿用執行環境本身的 GC。**（[FFI 文件](https://docs.moonbitlang.com/en/latest/language/ffi.html)）
- 有 #unsafe_cycle_free 屬性，用來告訴編譯器某型別不會形成參照循環；文件警告，若斷言錯誤，涉及該型別的循環可能不會被回收。（[Unsafe Cycle-Free](https://docs.moonbitlang.com/en/latest/language/attributes/unsafe_cycle_free.html)）
- 【官方說法】native 後端採用客製化記憶體管理，在 Perceus 論文的基準測試中，效能接近或優於 Java 的 tracing GC，並遠勝 Swift 的引用計數。（[Native backend](https://www.moonbitlang.com/blog/native)）
- 值型別：以 #valtype 標記 struct，避免堆積配置與 GC 負擔。（[Value type](https://www.moonbitlang.com/blog/moonbit-value-type)）

【評價】MoonBit 保留自動記憶體管理的開發體驗，同時在 native／Wasm 後端用引用計數換取較低、較可預測的記憶體用量；再加上值型別，嘗試在「像 Java 一樣方便」和「像 Rust／C 一樣有效率」之間取得平衡。官方沒有在上述文件中明說 native 後端是否也是引用計數，本研究不推定。

### 2.8 為 WebAssembly 原生設計【事實】

- 官方說 MoonBit 一開始就把 Wasm 當優先、打磨最多的後端，並支援 Component Model。（[Compiler opensource](https://www.moonbitlang.com/blog/compiler-opensource)）
- 【官方說法】文件列的第一個優點是「產生的 WASM 比現有方案明顯更小」；官方部落格提到 http-hello-world 範例縮到 27kB。（[Language 文件](https://docs.moonbitlang.com/en/latest/language/index.html)、[Compiler opensource](https://www.moonbitlang.com/blog/compiler-opensource)）
- 供應鏈安全：依賴套件的巨集在 WebAssembly 中執行，工具鏈可以限制巨集能存取的範圍。（[1.0 RC 公告](https://www.moonbitlang.com/blog/moonbit-1-0-rc)）

### 2.9 建置速度【事實＋官方說法】

- 【事實】moon 支援平行與增量建置。（[Build system tutorial](https://docs.moonbitlang.com/en/latest/toolchain/moon/tutorial.html)）
- 【官方說法】在 Apple M3 Max 上，typst-cli 的冷啟動 cargo check 需 45 秒，MoonBit 移植版的冷啟動 moon check 只需 6 秒；cargo build 後 target 目錄 8 GB，MoonBit 的 _build 為 1.9 GB，改用 wasm target 時為 631 MB。（[Typesetting](https://www.moonbitlang.com/blog/moonbit-typesetting)，2026-12-15）

【評價】編譯速度快，對「修改、編譯、測試」循環很重要，在 AI 代理反覆嘗試時更明顯。但上述數字來自 MoonBit 官方，而且是和 Rust 比，不是和 Kotlin 比。

### 2.10 AI 時代的開發體驗【事實】

- 官方自稱「為 AI 代理設計」；提供 .mbtx 單檔腳本，MoonBit code agent 可在限制存取的沙箱中執行這些腳本。（[1.0 RC 公告](https://www.moonbitlang.com/blog/moonbit-1-0-rc)、[Script mode](https://docs.moonbitlang.com/en/latest/toolchain/moon/script-mode.html)）
- moon ide 提供語意層級的程式碼導覽，讓代理不必只靠文字搜尋。（[MoonBit Agent IDE](https://docs.moonbitlang.com/en/latest/toolchain/moonide/index.html)）
- 實驗性 moon prove 可以證明程式性質，例如二元搜尋回傳的索引確實指向搜尋鍵。（[1.0 RC 公告](https://www.moonbitlang.com/blog/moonbit-1-0-rc)、[Formal Verification](https://docs.moonbitlang.com/en/latest/language/verification.html)）

【評價】MoonBit 的思路是：AI 產生大量程式碼後，需要型別、錯誤簽名、測試、沙箱與證明來「把關」。這是它和 Kotlin 這類較早的現代語言最不同的地方。

---

## 3. 優點與限制

### 3.1 優點

| 優點 | 依據 | 性質 |
| --- | --- | --- |
| 型別安全、無 null 參照、錯誤可見 | Option/Result、raise 簽名 | 【事實】＋【評價】 |
| 模式匹配能力強（JSON、bitstring、regex） | 語言文件 | 【事實】 |
| 一套程式碼可編到 wasm、wasm-gc、js、native | 官方文件 | 【事實】 |
| Wasm 產物小 | 官方說法 | 【官方說法】 |
| 編譯快、建置產物較小 | 官方 typst 案例 | 【官方說法】 |
| 自動記憶體管理，同時有值型別 | FFI 文件、Value type 部落格 | 【事實】 |
| 工具鏈整合：建置、套件、測試、覆蓋率、文件、語意查詢 | 官方文件 | 【事實】 |
| 內建實驗性形式驗證 | moon prove | 【事實】 |
| 非同步採結構化並行 | async 文件 | 【事實】 |

### 3.2 限制與缺點

- **尚未正式穩定**：目前是 1.0 RC，正式版預計 2027-02-18。（【事實】）
- **非同步仍實驗性**：moonbitlang/core/async 的 API 不穩定；native 後端支援最好，JS 後端有限，Wasm1 為實驗性，且在 Wasm1 上的 async IO 需要最新的 moonrun，不能移植到其他 Wasm 執行環境。（【事實】，[Async](https://docs.moonbitlang.com/en/latest/language/async-experimental.html)）
- **多執行緒**：列為 1.0 之後的優先項目。（【事實】）
- **形式驗證是實驗性**：證明以數學整數推理，目前不模擬執行期溢位。（【事實】，[Formal Verification](https://docs.moonbitlang.com/en/latest/language/verification.html)）
- **編譯器授權**不是慣用的開源授權。（【事實】）
- **生態與社群規模小**：GitHub star 數遠低於 Kotlin（見 1.6、4.1）；套件數量雖多，但品質與維護狀況未經驗證。（【事實】＋【評價】）
- **語言變動**：2026 年仍有語法遷移，例如 derive 改為屬性、Int 改名為 Int32。（【事實】，[Updates 2026-11-05](https://www.moonbitlang.com/updates)）【評價】對早期採用者仍有遷移成本，官方提供 moon fix／moon fmt 協助。
- **文件狀態落後**：文件仍標示 beta-preview。（【事實】）

---

## 4. 與 Kotlin 比較

### 4.1 Kotlin 簡介【事實】

- Kotlin 是 JetBrains 開發的開源靜態型別語言，目標平台包括 JVM、Android、JavaScript、Wasm、Native；專案始於 2010 年。（[Kotlin FAQ](https://kotlinlang.org/docs/faq.html)）
- 最新穩定版 **Kotlin 2.5.0**，2026-12-02 發布；此版 Kotlin/Wasm 轉為穩定。（[Kotlin 2.5.0 Released](https://blog.jetbrains.com/kotlin/2026/12/kotlin-2-5-0-released/)）
- Kotlin/Native 以 LLVM 為後端，支援 Linux、Windows、Android NDK、Apple 平台（macOS、iOS 等）。（[Kotlin/Native](https://kotlinlang.org/docs/native-overview.html)）
- GitHub star 數（2026-12-24，gh API）：JetBrains/kotlin 約 53,701。

### 4.2 比較表

| 面向 | MoonBit | Kotlin | 性質 |
| --- | --- | --- | --- |
| 型別系統 | 靜態、強型別、型別推論 | 靜態、型別推論 | 【事實】 |
| null／缺失值 | 沒有 null 參照；用 Option[T]（T?） | 型別分 nullable（T?）與 non-null（T）；有 ?.、?:、!! | 【事實】 |
| 代數資料型別 | enum、struct | sealed class／interface 加 data class 模擬 | 【事實】 |
| 模式匹配 | match，支援巢狀、Json、bitstring、regex；漏分支會警告 | when 加 is 型別判斷與解構；when 有 subject 時可用 guard 條件 | 【事實】 |
| 錯誤處理 | 錯誤寫在簽名：raise E、noraise、raise?；也有 Result | 例外全部 unchecked，呼叫端不必宣告或處理；另有標準庫 Result | 【事實】 |
| 泛型 | 方括號型別參數、trait 約束 | 角括號型別參數、宣告處變異（in／out）、where 約束 | 【事實】 |
| 抽象機制 | trait、trait object，不以類別繼承為主 | class、interface、繼承、擴充函式 | 【事實】 |
| 不可變性 | let 預設不可變，let mut 可變 | val 不可重新指定，var 可變 | 【事實】 |
| 記憶體管理 | 自動管理；Wasm 與 C 後端為引用計數，Wasm GC 與 JS 後端沿用環境 GC | JVM 上用 JVM GC；Native 有自己的記憶體管理 | MoonBit【事實】；Kotlin 的 Native 細節本研究未逐一查證 |
| 並發模型 | async 協程，文件說類似 Kotlin；結構化並行（task group）；多執行緒列為 1.0 後優先項目 | 協程由 kotlinx.coroutines 函式庫提供；結構化並行；JVM 上可用執行緒 | 【事實】 |
| 編譯目標 | wasm、wasm-gc、js、native（C／LLVM） | JVM、Android、JS、Wasm、Native（含 iOS） | 【事實】 |
| 互通性 | FFI 呼叫宿主（JS、C 等）；可輸出靜態函式庫 | 與 Java 雙向互通；Native 可與 C、Swift／Objective-C 互通 | 【事實】 |
| 工具鏈 | moon（建置、套件）、mooncakes.io、VS Code、moon ide、moon prove | Gradle／Maven、IntelliJ IDEA、Android Studio | 【事實】 |
| 生態與採用 | 新語言，套件 4 萬多個，但社群小 | 成熟，Android 官方語言，函式庫與人才多 | 【事實】＋【評價】 |
| 穩定度 | 1.0 RC | 2.5.0 穩定版 | 【事實】 |

### 4.3 並排程式碼範例

以下 MoonBit 片段取自或改寫自官方文件；Kotlin 片段為本研究依 Kotlin 官方文件語法撰寫的對應寫法，**未實際編譯**。

**（1）缺失值**

~~~moonbit
// MoonBit：Option[Int32] 可寫成 Int32?
fn guarded_get(array : Array[Int32], index : Int32) -> Int32? {
  guard index >= 0 && index < array.length() else { None }
  Some(array[index])
}
~~~

~~~kotlin
// Kotlin：用 nullable 型別 Int?
fun guardedGet(array: List<Int>, index: Int): Int? =
    if (index >= 0 && index < array.size) array[index] else null
~~~

差異：兩者都用 ? 表示「可能沒有值」，但 Kotlin 的 T? 是可為 null 的參照或值，並提供 ?.、?: 運算子；MoonBit 的 T? 是 Option，要靠模式匹配、guard is 取出。

**（2）錯誤處理**

~~~moonbit
// MoonBit：簽名寫明可能拋出 DivError
fn div(x : Int32, y : Int32) -> Int32 raise DivError {
  if y == 0 {
    raise DivError("division by zero")
  }
  x / y
}

fn main {
  try div(42, 0) catch {
    DivError(s) => println(s)
  } noraise {
    v => println(v)
  }
}
~~~

~~~kotlin
// Kotlin：例外 unchecked，簽名看不出會不會丟例外
fun div(x: Int, y: Int): Int {
    if (y == 0) throw IllegalArgumentException("division by zero")
    return x / y
}

fun main() {
    try {
        println(div(42, 0))
    } catch (e: IllegalArgumentException) {
        println(e.message)
    }
}
~~~

差異：Kotlin 的例外不需要宣告，寫起來簡潔，但呼叫端可能忘記處理；MoonBit 的編譯器會追蹤 raise，未處理的錯誤會反映在簽名上。

**（3）代數資料型別與分支**

~~~moonbit
// MoonBit
enum Resource {
  Folder(Array[String])
  PlainText(String)
  JsonConfig(Json)
}
~~~

~~~kotlin
// Kotlin：sealed interface
sealed interface Resource {
    data class Folder(val names: List<String>) : Resource
    data class PlainText(val text: String) : Resource
    data class JsonConfig(val json: String) : Resource
}
~~~

差異：概念相近。MoonBit 的 enum 是語言內建的代數資料型別；Kotlin 以 sealed 階層加上 data class 達成，和物件導向的類別體系整合較好。

### 4.4 MoonBit 相對 Kotlin 的改進之處【評價，依據前述事實】

1. **錯誤在簽名中可見**：Kotlin 例外全部 unchecked；MoonBit 以 raise E／noraise 把錯誤納入型別檢查，並有錯誤多型。
2. **沒有 null 參照**：Kotlin 的 null 安全很強，但和 Java 互通時的 platform type 仍可能造成 NPE（官方文件列出的 NPE 成因之一）；MoonBit 從設計上沒有 null。
3. **模式匹配更完整**：MoonBit 可直接對 JSON、位元組、位元欄位、正規表示式做模式匹配；Kotlin 的 when 主要是型別判斷、值比較與解構。
4. **原生執行不需 VM，產物較輕**：Kotlin 主要在 JVM 上執行（Native 除外）；MoonBit 以 Wasm 為優先，官方宣稱產物小、編譯快。
5. **值型別與資料佈局**：MoonBit 的 #valtype 可避免堆積配置；Kotlin 的 inline value class 目前限單一屬性，full value classes 在 2.5.0 仍是預穩定功能。
6. **為 AI 代理設計的工具**：.mbtx 腳本與沙箱、moon ide 語意查詢、moon prove、SeekMoon。Kotlin 也有 AI 工具生態，但這些不是 Kotlin 語言本身的設計重點。
7. **trait 路線、預設抽象封裝**：抽象不依賴繼承階層。

### 4.5 Kotlin 仍較強的地方【評價，依據前述事實】

1. **生態與函式庫**：Kotlin 有 Java 生態可直接使用，函式庫、框架與社群規模遠大於 MoonBit。
2. **互通性**：與 Java 雙向互通；Kotlin/Native 可與 Swift／Objective-C 互通，Kotlin Multiplatform 可在 Android 與 iOS 間共用程式碼。MoonBit 沒有對應的行動平台整合。
3. **IDE 與工具成熟度**：IntelliJ IDEA、Android Studio 深度整合。
4. **穩定度**：Kotlin 已是多年穩定的 2.x 版本；MoonBit 仍在 1.0 RC。
5. **並發與多執行緒**：Kotlin 協程函式庫成熟，JVM 上可使用多執行緒；MoonBit 的 async 仍實驗性，多執行緒列為後續工作。
6. **人才與文件**：學習資源、書籍、問答累積較多。

### 4.6 對 Neo 的參考【推測】

- 若關注的是 Android、跨平台行動應用，或需要大量既有函式庫，Kotlin 仍是較務實的選擇。
- 若關注的是 Wasm 外掛、邊緣運算、AI 代理產生程式碼的可靠性，或想研究新語言設計，MoonBit 值得在 2027 年 2 月正式版之後再評估。Neo 的 myants 專案使用 Kotlin Multiplatform 與 kool，目前沒有理由因為 MoonBit 而更換技術棧。

---

## 反例與限制

- 本研究沒有實際安裝 MoonBit 或 Kotlin 編譯並執行範例，也沒有重現任何效能或編譯速度數字；效能相關內容都是官方說法。
- MoonBit 語言仍在演進，RC 期間語法大致凍結，但正式版前仍可能修 bug。
- 套件數量來自主頁即時數字，會持續變動。

## 未能查證的地方

- MoonBit native 後端目前實際使用的記憶體管理方式（引用計數或 tracing），FFI 文件只明確寫了 Wasm、C、Wasm GC、JS 後端。
- MoonBit 官方 X 貼文中的公司成立日與融資細節，只看到搜尋摘要，沒有開啟原文。
- Kotlin/Native 的記憶體管理細節、Kotlin 與 MoonBit 之間的直接編譯速度比較，本研究沒有找到可靠資料。

## 連結

- 支持：[]
- 延伸：[]
- 相反：[]
- 所屬：[]

## 來源

**MoonBit**
- [MoonBit About us](https://www.moonbitlang.com/about-us/)
- [The MoonBit 1.0 Compiler Is Stable（2026-11-26）](https://www.moonbitlang.com/blog/moonbit-1-0-rc)
- [MoonBit Documentation](https://docs.moonbitlang.com/en/latest/)
- [Language 概覽](https://docs.moonbitlang.com/en/latest/language/index.html)
- [Introduction](https://docs.moonbitlang.com/en/latest/language/introduction.html)
- [Fundamentals](https://docs.moonbitlang.com/en/latest/language/fundamentals.html)
- [Error handling](https://docs.moonbitlang.com/en/latest/language/error-handling.html)
- [Method and Trait](https://docs.moonbitlang.com/en/latest/language/methods.html)
- [Packages 與可見性](https://docs.moonbitlang.com/en/latest/language/packages.html)
- [FFI 與記憶體管理](https://docs.moonbitlang.com/en/latest/language/ffi.html)
- [Async programming](https://docs.moonbitlang.com/en/latest/language/async-experimental.html)
- [Formal Verification](https://docs.moonbitlang.com/en/latest/language/verification.html)
- [MoonBit Agent IDE](https://docs.moonbitlang.com/en/latest/toolchain/moonide/index.html)
- [Script mode](https://docs.moonbitlang.com/en/latest/toolchain/moon/script-mode.html)
- [Build system tutorial](https://docs.moonbitlang.com/en/latest/toolchain/moon/tutorial.html)
- [Updates 2026-11-05](https://www.moonbitlang.com/updates)
- [Introduce MoonBit native（2024-10-17）](https://www.moonbitlang.com/blog/native)
- [Value type and bits pattern（2025-09-02）](https://www.moonbitlang.com/blog/moonbit-value-type)
- [Introducing Async Programming（2025-09-28）](https://www.moonbitlang.com/blog/moonbit-async)
- [Compiler opensource（2024-12-18）](https://www.moonbitlang.com/blog/compiler-opensource)
- [LLVM backend（2025-03-11）](https://www.moonbitlang.com/blog/llvm-backend)
- [Typesetting system（2026-12-15）](https://www.moonbitlang.com/blog/moonbit-typesetting)
- [SeekMoon（2026-09-01）](https://www.moonbitlang.com/blog/seekmoon-from-ide-to-ade)
- [Expect testing（2024-04-10）](https://www.moonbitlang.com/blog/expect-testing)
- [mooncakes.io](https://mooncakes.io/)
- [core releases](https://github.com/moonbitlang/core/releases)
- [深圳特区报：MoonBit 1.0 正式发布](https://m.dutenews.com/n/article/60138016)

**Kotlin**
- [Kotlin FAQ](https://kotlinlang.org/docs/faq.html)
- [Kotlin releases](https://kotlinlang.org/docs/releases.html)
- [Kotlin 2.5.0 Released](https://blog.jetbrains.com/kotlin/2026/12/kotlin-2-5-0-released/)
- [What's new in Kotlin 2.5.0](https://kotlinlang.org/docs/whatsnew25.html)
- [Null safety](https://kotlinlang.org/docs/null-safety.html)
- [Exception and error handling](https://kotlinlang.org/docs/exceptions.html)
- [Sealed classes and interfaces](https://kotlinlang.org/docs/sealed-classes.html)
- [Conditions and loops（when、guard）](https://kotlinlang.org/docs/control-flow.html)
- [Coroutines guide](https://kotlinlang.org/docs/coroutines-guide.html)
- [Kotlin Multiplatform](https://kotlinlang.org/docs/multiplatform.html)
- [Kotlin/Native](https://kotlinlang.org/docs/native-overview.html)
- [Inline value classes](https://kotlinlang.org/docs/inline-classes.html)
- [Java interoperability（checked exceptions）](https://kotlinlang.org/docs/java-interop.html)

## 修訂紀錄
- 2026-12-24 建立
