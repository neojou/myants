#!/usr/bin/env bash
# 在 Pages 部署產物寫入版號（#51）。只改建置產物，不改 repo 內的原始碼。
#
# 用法：scripts/pages-stamp-version.sh <dist-dir> <commit-sha> <ref>
#   dist-dir  例如 koolApp/build/dist/js/productionExecutable
#   ref       例如 refs/tags/v0.18.0、refs/heads/main
#
# - 版號讀 repo 根目錄 gradle.properties 的 app.version。
# - <dist-dir>/index.html 的 </head> 前插入
#     <meta name="myants-version" content="<app.version>">
#     <meta name="myants-commit" content="<commit-sha>">
#   （重複執行會先移除舊的，不會重複插入。）
# - <dist-dir>/version.json 寫入 version、commit、ref、builtAt（UTC）。
# - ref 是 tag（refs/tags/...）時，tag 去掉 v 後若和 app.version 不同，以非 0 結束且不寫入任何檔案。
set -euo pipefail
cd "$(dirname "$0")/.."
ROOT=$(pwd)

die() { echo "錯誤：$*" >&2; exit 1; }

[ $# -eq 3 ] || { echo "用法: $0 <dist-dir> <commit-sha> <ref>" >&2; exit 2; }
DIST=$1; COMMIT=$2; REF=$3
[ -d "$DIST" ] || die "產物目錄不存在：$DIST"
[ -f "$DIST/index.html" ] || die "找不到 $DIST/index.html"
[ -n "$COMMIT" ] || die "commit sha 是空的"
[ -n "$REF" ] || die "ref 是空的"

VERSION=$(sed -n 's/^app\.version=//p' "$ROOT/gradle.properties" | tr -d '[:space:]')
[ -n "$VERSION" ] || die "gradle.properties 沒有 app.version"

case "$REF" in
  refs/tags/*)
    TAG=${REF#refs/tags/}
    if [ "${TAG#v}" != "$VERSION" ]; then
      die "tag $TAG 去掉 v 後是 '${TAG#v}'，和 app.version=$VERSION 不同"
    fi
    ;;
esac

grep -q '</head>' "$DIST/index.html" || die "$DIST/index.html 沒有 </head>"

TMP=$(mktemp)
trap 'rm -f "$TMP"' EXIT
# 先移除先前寫入的 meta，再在 </head> 前插入
grep -v -E '<meta name="myants-(version|commit)"' "$DIST/index.html" \
  | awk -v v="$VERSION" -v c="$COMMIT" '
      !done && /<\/head>/ {
        print "    <meta name=\"myants-version\" content=\"" v "\">"
        print "    <meta name=\"myants-commit\" content=\"" c "\">"
        done = 1
      }
      { print }' > "$TMP"
cat "$TMP" > "$DIST/index.html"

jq -n --arg version "$VERSION" --arg commit "$COMMIT" --arg ref "$REF" \
  --arg builtAt "$(date -u +%Y-%m-%dT%H:%M:%SZ)" \
  '{version: $version, commit: $commit, ref: $ref, builtAt: $builtAt}' > "$DIST/version.json"

echo "已寫入版號：version=$VERSION commit=$COMMIT ref=$REF"
