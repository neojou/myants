#!/usr/bin/env bash
# GitHub Pages 部署後的煙霧檢查（#51）。
#
# 用法：scripts/pages-smoke.sh <base-url> <expected-commit>
#   base-url         例如 https://neojou.github.io/myants/
#   expected-commit  這次部署的 commit sha（workflow 傳 github.sha）；也可用環境變數 EXPECTED_COMMIT
#
# 檢查項目（全部通過才算成功）：
#   1. 首頁 HTTP 200，內容含 koolApp.js
#   2. koolApp.js HTTP 200
#   3. assets/models/ants/worker_black.glb HTTP 200，且內容不是 HTML
#   4. assets/fonts/noto-sans-cjk.png HTTP 200，且 Content-Type 是 image
#   5. version.json HTTP 200，其中 commit 等於 expected-commit
#
# Pages 更新有延遲，所以整組檢查會重試：預設最多 PAGES_SMOKE_ATTEMPTS=31 次、每次間隔
# PAGES_SMOKE_INTERVAL=10 秒（約 5 分鐘）。最後一次仍不符就以非 0 結束。
# 每個請求都加上避免快取的 query（_smoke=<時間>-<亂數>）。
set -uo pipefail

usage() { echo "用法: $0 <base-url> <expected-commit>" >&2; }

BASE=${1:-}
EXPECTED=${2:-${EXPECTED_COMMIT:-}}
if [ -z "$BASE" ]; then usage; exit 2; fi
if [ -z "$EXPECTED" ]; then echo "錯誤：沒有給預期的 commit sha" >&2; usage; exit 2; fi
case "$BASE" in */) ;; *) BASE="$BASE/" ;; esac

ATTEMPTS=${PAGES_SMOKE_ATTEMPTS:-31}
INTERVAL=${PAGES_SMOKE_INTERVAL:-10}
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# fetch <path> -> 設 STATUS、CTYPE、BODY 檔 $TMP/body；curl 失敗時 STATUS=000
fetch() {
  local path=$1 sep='?'
  case "$path" in *\?*) sep='&' ;; esac
  local url="${BASE}${path}${sep}_smoke=$(date +%s)-$RANDOM$RANDOM"
  STATUS=$(curl -sS -L --max-time 30 -o "$TMP/body" -D "$TMP/headers" -w '%{http_code}' "$url" 2>"$TMP/curlerr") || STATUS=000
  CTYPE=$(tr -d '\r' < "$TMP/headers" | awk -F': *' 'tolower($1)=="content-type"{v=$2} END{print tolower(v)}')
}

is_html() { # 內容看起來是 HTML（忽略開頭空白與 BOM）
  local head
  head=$(head -c 512 "$TMP/body" | tr -d '\000' | sed '1s/^\xEF\xBB\xBF//' | tr -d '[:space:]' | tr 'A-Z' 'a-z')
  case "$head" in '<!doctypehtml'*|'<html'*) return 0 ;; esac
  case "$CTYPE" in text/html*) return 0 ;; esac
  return 1
}

# 一次完整檢查；失敗原因寫到 ERRORS
check_once() {
  ERRORS=""
  err() { ERRORS="${ERRORS}  - $*"$'\n'; }

  fetch ""
  if [ "$STATUS" != 200 ]; then err "首頁 HTTP $STATUS（預期 200）"
  elif ! grep -q 'koolApp.js' "$TMP/body"; then err "首頁內容不含 koolApp.js"; fi

  fetch "koolApp.js"
  if [ "$STATUS" != 200 ]; then err "koolApp.js HTTP $STATUS（預期 200）"; fi

  fetch "assets/models/ants/worker_black.glb"
  if [ "$STATUS" != 200 ]; then err "assets/models/ants/worker_black.glb HTTP $STATUS（預期 200）"
  elif is_html; then err "assets/models/ants/worker_black.glb 內容是 HTML（Content-Type: ${CTYPE:-無}）"; fi

  fetch "assets/fonts/noto-sans-cjk.png"
  if [ "$STATUS" != 200 ]; then err "assets/fonts/noto-sans-cjk.png HTTP $STATUS（預期 200）"
  else case "$CTYPE" in image/*) ;; *) err "assets/fonts/noto-sans-cjk.png Content-Type 是 '${CTYPE:-無}'，不是 image" ;; esac
  fi

  fetch "version.json"
  if [ "$STATUS" != 200 ]; then err "version.json HTTP $STATUS（預期 200）"
  elif is_html; then err "version.json 內容是 HTML"
  else
    local commit
    commit=$(jq -r '.commit // empty' "$TMP/body" 2>/dev/null)
    if [ -z "$commit" ]; then err "version.json 沒有 commit 欄位或不是 JSON"
    elif [ "$commit" != "$EXPECTED" ]; then err "version.json commit=$commit，預期 $EXPECTED"; fi
  fi

  [ -z "$ERRORS" ]
}

echo "煙霧檢查 $BASE（預期 commit $EXPECTED，最多 $ATTEMPTS 次、間隔 $INTERVAL 秒）"
for i in $(seq 1 "$ATTEMPTS"); do
  if check_once; then
    echo "第 $i 次：全部通過"
    exit 0
  fi
  echo "第 $i 次：未通過"
  printf '%s' "$ERRORS"
  if [ "$i" -lt "$ATTEMPTS" ]; then sleep "$INTERVAL"; fi
done
echo "煙霧檢查失敗：重試 $ATTEMPTS 次後仍不符" >&2
exit 1
