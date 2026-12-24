#!/usr/bin/env bash
# scripts/pages-smoke.sh 的本機測試（#51）。
# 用本機靜態伺服器服務一份假的部署產物，逐一檢查煙霧腳本在正常情況成功、在各種異常情況以非 0 結束。
# 用法：scripts/test-pages-smoke.sh [起始 port]   （預設 18928，會用到起始 port 起連續 10 個；絕不用 8782）
set -uo pipefail
cd "$(dirname "$0")/.."
SMOKE=scripts/pages-smoke.sh
PORT=${1:-18928}
SHA=0123456789abcdef0123456789abcdef01234567
WORK=$(mktemp -d)
PIDS=()
cleanup() { for p in "${PIDS[@]}"; do kill "$p" 2>/dev/null; done; rm -rf "$WORK"; }
trap cleanup EXIT

# 假產物：結構同 koolApp/build/dist/js/productionExecutable
SITE=$WORK/site
mkdir -p "$SITE/assets/models/ants" "$SITE/assets/fonts"
printf '<!DOCTYPE html><html><head></head><body><script src="koolApp.js"></script></body></html>\n' > "$SITE/index.html"
printf 'console.log(1);\n' > "$SITE/koolApp.js"
printf 'glTF\002\000\000\000fake-glb-bytes' > "$SITE/assets/models/ants/worker_black.glb"
printf '\211PNG\r\n\032\n' > "$SITE/assets/fonts/noto-sans-cjk.png"
printf '{"version":"0.18.0","commit":"%s","ref":"refs/tags/v0.18.0","builtAt":"2026-12-24T00:00:00Z"}\n' "$SHA" > "$SITE/version.json"

# 各種異常站台
mk() { rm -rf "$WORK/$1"; cp -r "$SITE" "$WORK/$1"; }
mk noglb;   rm "$WORK/noglb/assets/models/ants/worker_black.glb"
mk nofont;  rm "$WORK/nofont/assets/fonts/noto-sans-cjk.png"
mk nover;   rm -rf "$WORK/nover/assets"; rm "$WORK/nover/version.json"
mk badsha;  sed -i "s/$SHA/ffffffffffffffffffffffffffffffffffffffff/" "$WORK/badsha/version.json"
mk nojs;    sed -i 's#<script src="koolApp.js"></script>##' "$WORK/nojs/index.html"
mk glbhtml; printf '<!DOCTYPE html><html><body>not found</body></html>' > "$WORK/glbhtml/assets/models/ants/worker_black.glb"
mk fonttxt; : # 字型以 text/plain 回應，由伺服器處理

serve() { # serve <dir> <port>
  local dir=$1 port=$2
  if curl -s -o /dev/null "http://127.0.0.1:$port/"; then echo "port $port 已被占用，請換起始 port" >&2; exit 2; fi
  python3 "$WORK/serve.py" "$dir" "$port" "$@" > "$WORK/server-$port.log" 2>&1 &
  PIDS+=($!)
  for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$port/" && return 0; sleep 0.1; done
  echo "伺服器 $port 沒起來" >&2; return 1
}

cat > "$WORK/serve.py" <<'PY'
import http.server, os, sys, functools
root, port = sys.argv[1], int(sys.argv[2])
opts = sys.argv[3:]
class H(http.server.SimpleHTTPRequestHandler):
    def guess_type(self, path):
        if "fonttxt" in root and path.endswith("noto-sans-cjk.png"):
            return "text/plain"
        if "glbhtml" in root and path.endswith("worker_black.glb"):
            return "text/html"
        return super().guess_type(path)
    def log_message(self, *a):
        pass
http.server.ThreadingHTTPServer(("127.0.0.1", port), functools.partial(H, directory=root)).serve_forever()
PY

pass=0; fail=0
check() { # check <name> <expected: ok|fail> <args...>
  local name=$1 want=$2; shift 2
  local out rc
  out=$(PAGES_SMOKE_ATTEMPTS=${ATT:-1} PAGES_SMOKE_INTERVAL=1 "$SMOKE" "$@" 2>&1); rc=$?
  local got=ok; [ $rc -ne 0 ] && got=fail
  if [ "$got" = "$want" ]; then pass=$((pass+1)); echo "PASS  $name (rc=$rc)"; else fail=$((fail+1)); echo "FAIL  $name：預期 $want，實際 rc=$rc"; echo "$out" | sed 's/^/      /'; fi
}

P=$PORT
serve "$SITE" $P
serve "$WORK/noglb" $((P+1))
serve "$WORK/glbhtml" $((P+2))
serve "$WORK/nofont" $((P+3))
serve "$WORK/fonttxt" $((P+4))
serve "$WORK/nover" $((P+5))
serve "$WORK/badsha" $((P+6))
serve "$WORK/nojs" $((P+7))

check "正常站台"                         ok   "http://127.0.0.1:$P/" "$SHA"
check "正常站台，base-url 無結尾斜線"     ok   "http://127.0.0.1:$P" "$SHA"
check "缺 .glb（404 回 HTML）"            fail "http://127.0.0.1:$((P+1))/" "$SHA"
check ".glb 以 200 回 HTML"               fail "http://127.0.0.1:$((P+2))/" "$SHA"
check "缺字型"                           fail "http://127.0.0.1:$((P+3))/" "$SHA"
check "字型 Content-Type 不是 image"      fail "http://127.0.0.1:$((P+4))/" "$SHA"
check "缺 version.json"                  fail "http://127.0.0.1:$((P+5))/" "$SHA"
check "version.json commit 不符"         fail "http://127.0.0.1:$((P+6))/" "$SHA"
check "首頁不含 koolApp.js"              fail "http://127.0.0.1:$((P+7))/" "$SHA"
check "伺服器不存在"                     fail "http://127.0.0.1:$((P+8))/" "$SHA"
check "沒給預期 commit"                  fail "http://127.0.0.1:$P/"

# 重試：伺服器前幾次對 version.json 回 404（模擬 Pages 尚未更新），之後才正常
cat > "$WORK/flaky.py" <<'PY'
import http.server, functools, sys
root, port = sys.argv[1], int(sys.argv[2])
state = {"n": 0}
class H(http.server.SimpleHTTPRequestHandler):
    def do_GET(self):
        if self.path.split("?")[0] == "/version.json":
            state["n"] += 1
            if state["n"] <= 2:
                self.send_error(404)
                return
        super().do_GET()
    def log_message(self, *a):
        pass
http.server.ThreadingHTTPServer(("127.0.0.1", port), functools.partial(H, directory=root)).serve_forever()
PY
python3 "$WORK/flaky.py" "$SITE" $((P+9)) > /dev/null 2>&1 &
PIDS+=($!)
for _ in $(seq 50); do curl -s -o /dev/null "http://127.0.0.1:$((P+9))/" && break; sleep 0.1; done
ATT=5 check "先失敗後成功（重試）"              ok   "http://127.0.0.1:$((P+9))/" "$SHA"

echo "結果：PASS=$pass FAIL=$fail"
[ $fail -eq 0 ]
