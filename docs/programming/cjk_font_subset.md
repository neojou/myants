# CJK 介面字型子集：重產與補字步驟

繁體中文與日文介面用的 MSDF 圖集是 `kotlin/koolApp/src/commonMain/resources/fonts/noto-sans-cjk.json` 與 `noto-sans-cjk.png`，只收介面實際會畫的字（授權見 `THIRD_PARTY_NOTICES.md`）。完整字型檔不放進 repo。

#67 補上「鍬」（U+936C）時採用**追加**：只把新字貼到圖集的空白處，既有 glyph 的 `adv`、`pB`、`aB` 與像素都不變。下面兩種做法都可以照著重跑；除非確定要換掉整份圖集，否則補字請用追加。

## 來源與工具

| 項目 | 值 |
|---|---|
| 來源字型 | Noto Sans CJK TC Regular，Version 2.004（`hotconv 1.0.118; makeotfexe 2.5.65603`），`NotoSansCJKtc-Regular` |
| 取得方式 | Debian／Ubuntu 套件 `fonts-noto-cjk`（本步驟用 `1:20240730+repack1-1`）的 `/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc`，第 4 個 face（index 3）是 TC |
| 產生器 | kool 0.19.0 desktop 的 `de.fabmax.kool.util.MsdfFontGenerator.writeMsdfFont` |
| 參數 | `msdfGenSize = 32`、`pxRange = 6.0`、`atlasDim = 2048`、`type = MsdfType.MTSDF`（與現有圖集 `atlas` 欄位 mtsdf／size 32／distanceRange 6 一致） |
| 其他 | Python 3 ＋ Pillow（追加與比對用）、fontTools（從 TTC 取出 TC face） |

## 1. 準備來源字型（放在 repo 外）

```bash
mkdir -p /tmp/cjkfont && cd /tmp/cjkfont
python3 - <<'PY'
from fontTools.ttLib import TTCollection
c = TTCollection("/usr/share/fonts/opentype/noto/NotoSansCJK-Regular.ttc")
for i, f in enumerate(c.fonts):
    print(i, f["name"].getDebugName(1), f["name"].getDebugName(5))
f = c.fonts[3]
assert f["name"].getDebugName(1) == "Noto Sans CJK TC"
f.save("NotoSansCJKtc-Regular.otf")
PY
```

## 2. 準備產生器

先在 `kotlin/` 下建置一次 desktop，讓 Gradle 下載 kool 0.19.0 與相依 jar：

```bash
(cd kotlin && JAVA_HOME=/path/to/jdk25 ./gradlew :koolApp:compileKotlinDesktop)
```

在 `/tmp/cjkfont` 寫 `Gen.kt`：

```kotlin
import de.fabmax.kool.util.GeneratorGlyphSet
import de.fabmax.kool.util.MsdfFontGenerator
import de.fabmax.kool.util.MsdfType
import kotlinx.coroutines.runBlocking
import java.io.File

// usage: Gen <font.otf> <outBase> <charsetFile>
fun main(args: Array<String>) = runBlocking {
    MsdfFontGenerator.writeMsdfFont(
        inputTtfPath = args[0],
        outputMsdfPath = args[1],
        fontName = "Noto Sans CJK TC",
        glyphsToGenerate = GeneratorGlyphSet.FromString(File(args[2]).readText()),
        msdfGenSize = 32,
        pxRange = 6.0,
        atlasDim = 2048,
        type = MsdfType.MTSDF,
    )
}
```

編譯與執行（jar 路徑依本機 Gradle 快取而定）：

```bash
C=~/.gradle/caches/modules-2/files-2.1
J() { find "$C/$1" -name "$2" | grep -v sources | head -1; }
CP="$(J de.fabmax.kool/kool-core-desktop 'kool-core-desktop-0.19.0.jar')"
for a in org.lwjgl/lwjgl:lwjgl-3.3.6 org.lwjgl/lwjgl-stb:lwjgl-stb-3.3.6 org.lwjgl/lwjgl-msdfgen:lwjgl-msdfgen-3.3.6; do
  CP="$CP:$(J "${a%%:*}" "${a##*:}.jar"):$(J "${a%%:*}" "${a##*:}-natives-linux.jar")"
done
for a in org.jetbrains.kotlinx/kotlinx-coroutines-core-jvm:kotlinx-coroutines-core-jvm-1.10.2.jar \
         org.jetbrains.kotlinx/kotlinx-serialization-json-jvm:kotlinx-serialization-json-jvm-1.9.0.jar \
         org.jetbrains.kotlinx/kotlinx-serialization-core-jvm:kotlinx-serialization-core-jvm-1.9.0.jar \
         org.jetbrains.kotlin/kotlin-stdlib:kotlin-stdlib-2.3.0.jar; do
  CP="$CP:$(J "${a%%:*}" "${a##*:}")"
done
KC="$(J org.jetbrains.kotlin/kotlin-compiler-embeddable 'kotlin-compiler-embeddable-2.3.0.jar')"
REFL=$(ls ~/.gradle/wrapper/dists/gradle-9.3.0-bin/*/gradle-9.3.0/lib/kotlin-reflect-*.jar | head -1)
ANN=$(J org.jetbrains/annotations 'annotations-23.0.0.jar')
java -cp "$KC:$REFL:$ANN:$CP" org.jetbrains.kotlin.cli.jvm.K2JVMCompiler -cp "$CP" -d out Gen.kt

gen() { java -cp "out:$CP" GenKt NotoSansCJKtc-Regular.otf "$1" "$2"; }   # gen <輸出檔名不含副檔名> <字集檔>
```

## 3. 取得字集

- 介面會畫的字由 `kotlin/koolApp/src/commonMain/kotlin/com/neojou/myants/ui/UiFonts.kt` 的 `interfaceGlyphs()` 決定（四語 `UiText`、`InspectCopy.glyphChars()`、蟻色名稱、語言自稱、ASCII 等）。`CjkFontTest.atlasCoversEveryInterfaceGlyph` 會檢查這些字都在圖集裡。
- 補字時最簡單的字集是「現有圖集的所有 `cd`」再加上新字：

```bash
python3 - <<'PY'
import json
g = json.load(open("<repo>/kotlin/koolApp/src/commonMain/resources/fonts/noto-sans-cjk.json"))["compactGlyphs"]
s = "".join(chr(e["cd"]) for e in g)
open("chars_current.txt", "w").write(s)
open("chars_new.txt", "w").write("鍬")      # 要補的字
PY
```

## 4. 追加新字（建議）

圖集座標：JSON 的 `atlas.yOrigin` 是 `bottom`，`aB = [left, bottom, right, top]`。換成 PNG 像素（左上原點）是 `x = left .. right`、`y = H - 1 - top .. H - 1 - bottom`。

kool 0.19.0 產生器寫出的像素，和 repo 內圖集的編碼相反：同一個字單獨產生後逐通道取 `255 - v`，其 `median(R,G,B)` 與 alpha 才和圖集裡的同字幾乎相同（#67 以「形」「蟲」「険」比對過）。所以追加時貼上**反相**的像素。

1. 只產生新字：`mkdir -p glyph && gen glyph/noto-sans-cjk chars_new.txt`。
2. 找空白位置。#67 時 PNG 頂端第 0–35 列、x 395–2047 是空的，「鍬」37×36 放在 x=395、y=0。之後補字請重新檢查空白處，例如：

```bash
python3 - <<'PY'
import numpy as np
from PIL import Image
a = np.array(Image.open("<repo>/kotlin/koolApp/src/commonMain/resources/fonts/noto-sans-cjk.png").convert("RGBA"))
print("top rows 0..35, columns whose pixels are all zero:", np.where(~(a[0:36] != 0).any(axis=(0, 2)))[0][:10], "...")
PY
```

   目標區域必須全為 0，且不可蓋到任何既有 glyph 的矩形（下面的腳本會檢查目標區域是空的）。若頂端沒有空位，就在 PNG 頂端加上新的列：既有像素整體往下移，既有 `aB` 以底部為原點所以不必改，`atlas.height` 改成新高度（3795db1 補 10 字時就是這樣做）。
3. 追加：

```python
# append.py：usage: append.py <來源圖集目錄> <單字目錄> <輸出目錄> <x> <PNG 頂端列 y>
import json, os, sys
from PIL import Image

src, glyph, dst, x0, y0 = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4]), int(sys.argv[5])
meta = json.load(open(f"{src}/noto-sans-cjk.json"))
g = json.load(open(f"{glyph}/noto-sans-cjk.json"))["compactGlyphs"]
assert len(g) == 1, g
g = g[0]
assert all(e["cd"] != g["cd"] for e in meta["compactGlyphs"]), "already present"
atlas = Image.open(f"{src}/noto-sans-cjk.png").convert("RGBA")
gim = Image.open(f"{glyph}/noto-sans-cjk.png").convert("RGBA")
W, H = atlas.size
gw, gh = gim.size
assert x0 + gw <= W and y0 + gh <= H
assert atlas.crop((x0, y0, x0 + gw, y0 + gh)).getbbox() is None, "target region is not empty"
atlas.paste(Image.eval(gim, lambda v: 255 - v), (x0, y0))
g["aB"] = [x0, H - (y0 + gh), x0 + gw - 1, H - 1 - y0]
meta["compactGlyphs"].append(g)
os.makedirs(dst, exist_ok=True)
atlas.save(f"{dst}/noto-sans-cjk.png", optimize=True)
open(f"{dst}/noto-sans-cjk.json", "w").write(json.dumps(meta, separators=(",", ":"), ensure_ascii=False))
print("added", hex(g["cd"]), g)
```

```bash
mkdir -p base && cp <repo>/kotlin/koolApp/src/commonMain/resources/fonts/noto-sans-cjk.* base/
python3 append.py base glyph appended 395 0
cp appended/noto-sans-cjk.* <repo>/kotlin/koolApp/src/commonMain/resources/fonts/
```

   輸出的 JSON 沿用原本的緊湊格式，既有項目的文字原樣保留，新項目接在最後。PNG 重新編碼後檔案大小會變，但既有像素不變。

## 5. 整份重產（不建議，只在要換掉整份圖集時）

```bash
python3 -c "
import json
g = json.load(open('<repo>/kotlin/koolApp/src/commonMain/resources/fonts/noto-sans-cjk.json'))['compactGlyphs']
open('chars_all.txt', 'w').write(''.join(chr(e['cd']) for e in g))"
mkdir -p full && gen full/noto-sans-cjk chars_all.txt
```

#67 實測：以 kool 0.19.0 重產現有 656 字，得到 2048×386（repo 內是 2048×415），`metrics.lineHeight` 1.448（repo 內是 1.2），22 個 glyph 的 `pB` 不同，像素也和 repo 內圖集不同。所以整份重產會改變既有文字的行高與部分字形資料；若採用，必須比較前後差異並附截圖。

## 6. 驗證

```bash
cd <repo>
(cd kotlin && JAVA_HOME=/path/to/jdk25 ./gradlew compileCommonMainKotlinMetadata compileKotlinDesktop compileKotlinJs desktopTest --warning-mode all)
```

- `CjkFontTest.atlasCoversEveryInterfaceGlyph`：介面用到的字都在圖集裡。
- `KuwagataGlyphTest`（#67）：圖集含 U+936C、「鍬」的位置不是空白、原 656 個 code point 都在，且這 656 個 glyph 項目的原文 SHA-256 不變。
- 比對既有像素：把改前 PNG 和改後 PNG 解碼，確認新字矩形以外的像素完全相同。
- 實機：desktop 與 web 以 Inspect 點選鍬形蟲，繁中卡片標題應顯示「鍬形蟲」，「鍬」不是空白或方框。
