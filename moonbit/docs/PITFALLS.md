# PITFALLS：MoonBit 開發陷阱紀錄

> 開工前先讀。只記已經用編譯或測試確認過的內容；推測要標「推測」。每條寫：症狀、原本寫錯的地方、正確寫法、驗證方式（附工具鏈版本）。
> 同一個錯出現第二次時，把規則寫進 `moonbit/AGENTS.md` 或改成測試。工具鏈升級後重新檢查本檔。

## 條目格式

```markdown
### P-00N 簡短標題
- 日期：YYYY-MM-DD
- 工具鏈：moonc vX.Y.Z（moon version --all 的輸出）／目標後端：wasm | wasm-gc | js | native
- 症狀或錯誤訊息：（原文照貼）
- 原本寫錯的地方：（AI 寫的程式片段或做法）
- 正確寫法：
- 驗證方式：（執行的指令與結果，或 .mbtx 腳本）
- 是否已升級為規則：（否／已寫入 moonbit/AGENTS.md／已加測試：檔名）
```

## 已知、開工前要注意的事項（來自調查，非實際踩坑）

### K-001 舊版 derive 與 Int 寫法
- 症狀：編譯錯誤或棄用警告，提到 `derive` 或 `Int`。
- 說明：2026-11-05 的 v0.10.19 把 `derive(...)` 改成屬性 `#derive(...)`，`Int`／`UInt` 改名 `Int32`／`UInt32`（[Updates 2026-11-05](https://www.moonbitlang.com/updates)）。
- 正確寫法：以本機編譯器訊息為準；可先試 `moon fmt`。

### K-002 `extern "C"` 不能用在 wasm 後端
- 症狀（本機實測，moonc v1.0.0-rc3，Linux）：`extern "C" is unsupported in wasm backend.`
- 說明：`Milky2018/wgpu_mbt` 的原始碼限定 native，在 `moon test --target wasm` 會出現上述錯誤。
- 影響：依賴 C FFI 的繪圖套件只能在 native 使用；跨目標的核心層不能直接依賴它們。

### K-003 `moon info` 會產生新檔
- 症狀：在乾淨的 moonlight 範本執行 `moon info` 後，`git status` 出現未追蹤的 `pkg.generated.mbti`、`cmd/main/pkg.generated.mbti`（本機實測）。
- 做法：確認差異後把它們納入 commit。

## 實際踩坑紀錄

### P-001 沒有標型別的 `1.0` 是 Double
- 日期：2026-12-24
- 工具鏈：moonc v1.0.0-rc3+59b6157b9／目標後端：wasm（`moon check --target wasm --deny-warn`）
- 症狀或錯誤訊息：`Expr Type Mismatch has type : Float wanted : Double`，出現在 `1.0 / some_float`。
- 原本寫錯的地方：`let f = 1.0 / @stdmath.tanf(fovy_rad / 2.0)`。回傳型別已經是 `Float` 的函式呼叫，除數卻被沒標註的 `1.0` 拉成 `Double`。
- 正確寫法：先寫 `let one : Float = 1.0`，再用 `one` 做運算。預期型別已經是 `Float` 的參數位置（例如結構欄位、`Vec3::scale` 的參數）可以直接寫 `1.0`。
- 驗證方式：改寫 `moonlight/math/project.mbt` 後，`moon -C moonlight check --target all --deny-warn` 通過。
- 是否已升級為規則：否

### P-002 測試輔助函式呼叫 `assert_eq` 要宣告 `raise`
- 日期：2026-12-24
- 工具鏈：moonc v1.0.0-rc3+59b6157b9／目標後端：wasm
- 症狀或錯誤訊息：`Function with error can only be used inside a function with error types in its signature.`
- 原本寫錯的地方：`fn expect_vec3(...) -> Unit { assert_eq(...) }`。`test` 區塊可以呼叫會丟錯誤的 `assert_eq`，普通函式不行。
- 正確寫法：`fn expect_vec3(...) -> Unit raise { assert_eq(...) }`
- 驗證方式：改 `moonlight/math/math_test.mbt` 後，`moon -C moonlight test --target all` 通過（9 個測試 × 4 個目標）。
- 是否已升級為規則：否

### P-003 `Int32::to_uint` 在 `--deny-warn` 下會失敗
- 日期：2026-12-24
- 工具鏈：moonc v1.0.0-rc3+59b6157b9／目標後端：native
- 症狀或錯誤訊息：`Error Warning (deprecated): Use reinterpret_as_uint instead`（警告 0020）。`--deny-warn` 把這則警告當成錯誤。
- 原本寫錯的地方：正數 `Int32` 用 `value.to_uint()` 轉成 `UInt`。
- 正確寫法：先排除 `<= 0`，再寫 `value.reinterpret_as_uint()`。`moon fmt` 會把欄位上的 `UInt` 改成 `UInt32`。
- 驗證方式：改 `moonlight/gpu/native/session.mbt` 後，`moon -C moonlight check --target native --deny-warn` 通過。
- 是否已升級為規則：否

### P-004 自己的 `suberror` 不能直接插進字串
- 日期：2026-12-24
- 工具鏈：moonc v1.0.0-rc3+59b6157b9／目標後端：native
- 症狀或錯誤訊息：`Type ...NativeError does not implement trait Show: no impl is defined`（錯誤 4018），出現在 `"\{err}"`。
- 原本寫錯的地方：`println("... \{err}")`，`err` 是自己宣告的 `suberror NativeError`。
- 正確寫法：提供 `NativeError::message`，呼叫 `err.message()`。依賴套件丟出的錯誤若已實作 `Show`，`"\{err}"` 仍然可以用。
- 驗證方式：改 `moonlight/cmd/triangle/main.mbt` 後，`moon -C moonlight check --target native --deny-warn` 通過。
- 是否已升級為規則：否

### P-005 多行字串不能直接當函式的回傳值
- 日期：2026-12-24
- 工具鏈：moonc v1.0.0-rc3+59b6157b9／目標後端：native
- 症狀或錯誤訊息：`Using a multiline string directly, except in let bindings, FFI, or parentheses, is deprecated`（警告 0027）。`--deny-warn` 把這則警告當成錯誤。
- 原本寫錯的地方：`pub fn triangle_shader() -> String { #|... }`，`#|` 直接當函式本體。
- 正確寫法：先 `let source = #|...`，再 `source`。
- 驗證方式：改 `moonlight/gpu/native/triangle.mbt` 後，`moon -C moonlight check --target native --deny-warn` 通過。
- 是否已升級為規則：否

### P-006 `Double` 沒有 `to_float`
- 日期：2026-12-28
- 工具鏈：moonc v1.0.0-rc3+59b6157b9／目標後端：native
- 症狀或錯誤訊息：`Type Double has no method to_float.`（錯誤 4015）。
- 原本寫錯的地方：`let w : Float = width.to_double().to_float()`，想把 `UInt32` 視窗寬度變成 `Float` 長寬比。
- 正確寫法：`Float::from_double(width.to_double())`。
- 驗證方式：改 `moonlight/gpu/native/session.mbt` 後，`moon -C moonlight check --target native --deny-warn` 通過。
- 是否已升級為規則：否

### P-007 `cmd` 目錄名會佔掉套件別名
- 日期：2026-12-28
- 工具鏈：moonc v1.0.0-rc3+59b6157b9／目標後端：native（`moon check --target all --deny-warn`）
- 症狀或錯誤訊息：`Blackbox tests implicitly import neojou/moonlight/cmd/hello as @hello. Give neojou/moonlight/hello a different alias.`（警告 0029）。
- 原本寫錯的地方：`cmd/hello/moon.pkg` 匯入 `"neojou/moonlight/hello"`，沒有取別名。`cmd/hello` 自己的別名已經是 `@hello`。
- 正確寫法：匯入時另外取別名，例如 `"neojou/moonlight/hello" @demo`。
- 驗證方式：改別名後，`moon -C moonlight check --target all --deny-warn` 通過。
- 是否已升級為規則：否

### P-008 未出現在公開簽名的結構要標 `priv`
- 日期：2026-12-28
- 工具鏈：moonc v1.0.0-rc3+59b6157b9／目標後端：wasm（`moon check --target all --deny-warn`）
- 症狀或錯誤訊息：`The type 'GltfPrim' does not occur in public signature of current package, consider marking it as priv.`（警告，編號在這次是 missing_priv）。`--deny-warn` 把這則警告當成錯誤。接著若把 `pub struct` 的欄位型別也標成 `priv`，會變成 `A public definition cannot depend on private type`（錯誤 4046）。
- 原本寫錯的地方：`struct GltfPrim` 只被另一個未公開的結構拿來當欄位，沒有直接出現在 `pub struct Document` 的欄位上。
- 正確寫法：這種結構寫成 `priv struct`。已經是 `pub struct` 欄位的型別維持一般 `struct`，不要標 `priv`。公開結構的欄位可以引用那種未標 `priv` 的內部結構，介面檔會把它收成沒有欄位的 `type`。
- 驗證方式：`assets/glb.mbt` 只把 `GltfPrim` 標成 `priv` 後，`moon -C moonlight check --target all --deny-warn` 通過。
- 是否已升級為規則：否
