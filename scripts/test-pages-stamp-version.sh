#!/usr/bin/env bash
# scripts/pages-stamp-version.sh 的本機測試（#51）。
set -uo pipefail
cd "$(dirname "$0")/.."
STAMP=scripts/pages-stamp-version.sh
SHA=0123456789abcdef0123456789abcdef01234567
APPVER=$(sed -n 's/^app.version=//p' gradle.properties | tr -d '[:space:]')
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT
SRC_SUM=$(sha256sum koolApp/src/jsMain/resources/index.html)

fresh() { rm -rf "$WORK/dist"; mkdir -p "$WORK/dist"; cp koolApp/src/jsMain/resources/index.html "$WORK/dist/index.html"; }

pass=0; fail=0
ok()  { pass=$((pass+1)); echo "PASS  $1"; }
bad() { fail=$((fail+1)); echo "FAIL  $1"; }
expect_rc() { local name=$1 want=$2 got=$3; if { [ "$want" = 0 ] && [ "$got" -eq 0 ]; } || { [ "$want" != 0 ] && [ "$got" -ne 0 ]; }; then ok "$name (rc=$got)"; else bad "$name：預期 rc $want，實際 $got"; fi; }
expect_eq() { if [ "$2" = "$3" ]; then ok "$1"; else bad "$1：預期 [$2]，實際 [$3]"; fi; }

# 1. 分支 ref：寫入 meta 與 version.json
fresh
out=$("$STAMP" "$WORK/dist" "$SHA" refs/heads/main 2>&1); rc=$?
expect_rc "分支 ref 寫入成功" 0 $rc
expect_eq "meta myants-version" "<meta name=\"myants-version\" content=\"$APPVER\">" "$(grep -o '<meta name="myants-version"[^>]*>' "$WORK/dist/index.html")"
expect_eq "meta myants-commit" "<meta name=\"myants-commit\" content=\"$SHA\">" "$(grep -o '<meta name="myants-commit"[^>]*>' "$WORK/dist/index.html")"
expect_eq "meta 在 </head> 之前" "yes" "$(awk '/myants-commit/{m=NR} /<\/head>/{h=NR} END{print (m && h && m<h) ? "yes" : "no"}' "$WORK/dist/index.html")"
expect_eq "原本的 koolApp.js script 仍在" "1" "$(grep -c '<script src="koolApp.js"></script>' "$WORK/dist/index.html")"
expect_eq "version.json version" "$APPVER" "$(jq -r .version "$WORK/dist/version.json" 2>/dev/null)"
expect_eq "version.json commit" "$SHA" "$(jq -r .commit "$WORK/dist/version.json" 2>/dev/null)"
expect_eq "version.json ref" "refs/heads/main" "$(jq -r .ref "$WORK/dist/version.json" 2>/dev/null)"
expect_eq "version.json builtAt 是 UTC ISO 時間" "yes" "$(jq -r .builtAt "$WORK/dist/version.json" 2>/dev/null | grep -Eq '^[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z$' && echo yes || echo no)"

# 2. 重複執行不會重複插入 meta
"$STAMP" "$WORK/dist" "$SHA" refs/heads/main >/dev/null 2>&1
expect_eq "重複執行 meta 只有一份" "1 1" "$(grep -c 'myants-version' "$WORK/dist/index.html") $(grep -c 'myants-commit' "$WORK/dist/index.html")"

# 3. tag 與 app.version 相同
fresh
"$STAMP" "$WORK/dist" "$SHA" "refs/tags/v$APPVER" >/dev/null 2>&1; rc=$?
expect_rc "tag v$APPVER 與 app.version 相同" 0 $rc
expect_eq "tag 時 version.json ref" "refs/tags/v$APPVER" "$(jq -r .ref "$WORK/dist/version.json" 2>/dev/null)"

# 4. tag 與 app.version 不同 → 失敗，且不寫入
fresh
"$STAMP" "$WORK/dist" "$SHA" refs/tags/v9.9.9 >/dev/null 2>&1; rc=$?
expect_rc "tag v9.9.9 與 app.version 不同時失敗" fail $rc
expect_eq "tag 不符時不寫 version.json" "no" "$([ -e "$WORK/dist/version.json" ] && echo yes || echo no)"
expect_eq "tag 不符時不改 index.html" "0" "$(grep -c 'myants-' "$WORK/dist/index.html")"

# 5. 錯誤輸入
fresh
"$STAMP" "$WORK/dist" >/dev/null 2>&1; rc=$?
expect_rc "參數不足" fail $rc
"$STAMP" "$WORK/nodist" "$SHA" refs/heads/main >/dev/null 2>&1; rc=$?
expect_rc "產物目錄不存在" fail $rc

# 6. repo 內的 index.html 不變
expect_eq "repo 內 koolApp/src/jsMain/resources/index.html 不變" "$SRC_SUM" "$(sha256sum koolApp/src/jsMain/resources/index.html)"

echo "結果：PASS=$pass FAIL=$fail"
[ $fail -eq 0 ]
