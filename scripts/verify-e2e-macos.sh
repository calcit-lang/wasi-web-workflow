#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

CALCIT_BIN="${CALCIT_BIN:-calcit}"
UNIONID_BIN="${UNIONID_BIN:-}"
if [[ -z "$UNIONID_BIN" ]]; then
  if command -v unionid >/dev/null 2>&1; then
    UNIONID_BIN="$(command -v unionid)"
  elif [[ -x "$HOME/.local/bin/unionid" ]]; then
    UNIONID_BIN="$HOME/.local/bin/unionid"
  else
    echo "error: unionid binary not found" >&2
    exit 1
  fi
fi

SPIN_BIN="${SPIN_BIN:-}"
if [[ -z "$SPIN_BIN" ]]; then
  if command -v spin >/dev/null 2>&1; then
    SPIN_BIN="$(command -v spin)"
  elif [[ -x "$HOME/.local/bin/spin" ]]; then
    SPIN_BIN="$HOME/.local/bin/spin"
  else
    echo "error: spin binary not found" >&2
    exit 1
  fi
fi

WASMTIME_BIN="${WASMTIME_BIN:-wasmtime}"
if ! command -v "$WASMTIME_BIN" >/dev/null 2>&1; then
  echo "error: wasmtime binary not found" >&2
  exit 1
fi

TMP_ROOT="$(mktemp -d "${TMPDIR:-/tmp}/wasi-web-workflow-e2e.XXXXXX")"
ACTIVE_SUP_PID=""

cleanup_all() {
  if [[ -n "$ACTIVE_SUP_PID" ]]; then
    kill -TERM "$ACTIVE_SUP_PID" >/dev/null 2>&1 || true
    wait "$ACTIVE_SUP_PID" >/dev/null 2>&1 || true
  fi
  rm -rf "$TMP_ROOT"
}
trap cleanup_all INT TERM EXIT

pick_two_free_ports() {
  python3 -c '
import socket
s1 = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
s2 = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
s1.bind(("127.0.0.1", 0))
s2.bind(("127.0.0.1", 0))
p1 = s1.getsockname()[1]
p2 = s2.getsockname()[1]
s1.close()
s2.close()
print(f"{p1} {p2}")
'
}

echo "==> [Pre-check] Building zero-bundler Respo ESM + WASI HTTP component, verifying unionid schema/queries, 100% static types, and dual-backend pure tests"
CALCIT_BIN="$CALCIT_BIN" bash "$ROOT_DIR/scripts/build-fullstack.sh"
"$UNIONID_BIN" project check --dir "$ROOT_DIR/db"

"$CALCIT_BIN" calcit.cirru edit format
"$CALCIT_BIN" --entry web calcit.cirru --check-only --all-defs --include-tests --deny-migration-warnings --summary-only
"$CALCIT_BIN" calcit.cirru --check-only
"$CALCIT_BIN" --entry http calcit.cirru --check-only

COV_JSON="$("$CALCIT_BIN" calcit.cirru analyze weak-types --only coverage --summary-only --format json)"
python3 -c '
import json, sys
doc = json.loads(sys.argv[1])
levels = doc["data"]["summary"]["levels"]
assert levels["partial"] == 0 and levels["none"] == 0 and levels["full"] > 0, levels
print(f"Verified 100% full static type coverage: {levels}")
' "$COV_JSON"

"$CALCIT_BIN" calcit.cirru test --backend native,js --tag pure --require-match
"$CALCIT_BIN" calcit.cirru
"$CALCIT_BIN" calcit.cirru docs check-md README.md --dep ./ --failures-only

if command -v wasm-tools >/dev/null 2>&1; then
  wasm-tools validate --features all "$ROOT_DIR/build/app.wasm"
  WIT_SURFACE="$(wasm-tools component wit "$ROOT_DIR/build/app.wasm")"
  [[ "$WIT_SURFACE" == *"export wasi:http/incoming-handler@0.2.12;"* ]]
  [[ "$WIT_SURFACE" != *"import calcit:std-crypto"* ]]
  [[ "$WIT_SURFACE" != *"import calcit:std-date"* ]]
  [[ "$WIT_SURFACE" != *"import calcit:std-hash"* ]]
  [[ "$WIT_SURFACE" != *"import calcit:http/upstream"* ]]
  echo "Verified composed WASI 0.2 HTTP component (crypto + date + hash + upstream satisfied)"
fi

run_e2e_for_runner() {
  local runner="$1"
  local run_dir="$TMP_ROOT/$runner"
  mkdir -p "$run_dir"

  read -r unid_port http_port < <(pick_two_free_ports)
  local unid_addr="127.0.0.1:$unid_port"
  local http_addr="127.0.0.1:$http_port"
  local base_url="http://$http_addr"
  local db_file="$run_dir/e2e.redb"
  local sup_log="$run_dir/dev-up.log"

  local unid_token="e2e-unid-token-${runner}-2026"
  local jwt_secret="e2e-jwt-hs256-super-secret-key-${runner}-2026!"
  local cookie_hex="abcdef0123456789abcdef0123456789abcdef0123456789abcdef0123456789"
  local cron_secret="e2e-cron-shared-secret-${runner}-2026"
  local admin_bootstrap="e2e-bootstrap-admin-secret-${runner}-2026"

  echo ""
  echo "=================================================================="
  echo "==> Running full E2E suite on runner: $runner ($base_url)"
  echo "=================================================================="

  APP_ENV="production" \
  UNIONID_AUTH_TOKEN="$unid_token" \
  APP_JWT_SECRET="$jwt_secret" \
  APP_COOKIE_KEY_HEX="$cookie_hex" \
  APP_CRON_SECRET="$cron_secret" \
  APP_BOOTSTRAP_ADMIN_SECRET="$admin_bootstrap" \
  UNIONID_BIN="$UNIONID_BIN" \
  SPIN_BIN="$SPIN_BIN" \
  WASMTIME_BIN="$WASMTIME_BIN" \
  CALCIT_BIN="$CALCIT_BIN" \
  bash "$ROOT_DIR/scripts/dev-up.sh" \
    --runner "$runner" \
    --http-addr "$http_addr" \
    --unionid-addr "$unid_addr" \
    --db "$db_file" \
    --state-dir "$run_dir/.spin" \
    --no-cron \
    --skip-build >"$sup_log" 2>&1 &
  ACTIVE_SUP_PID=$!

  local ready=0
  for _ in $(seq 1 100); do
    if ! kill -0 "$ACTIVE_SUP_PID" >/dev/null 2>&1; then
      cat "$sup_log" >&2 || true
      echo "error: dev-up.sh ($runner) exited prematurely" >&2
      exit 1
    fi
    if curl -fsS "$base_url/health" >/dev/null 2>&1; then
      ready=1
      break
    fi
    sleep 0.1
  done
  if [[ "$ready" != "1" ]]; then
    cat "$sup_log" >&2 || true
    echo "error: timed out waiting for $base_url/health ($runner)" >&2
    exit 1
  fi

  echo "  [1/11] Verifying GET / (Respo HTML5 shell) + recursive HTTP crawl of /assets/wasi.app.web.mjs & all transitive ESM imports + ETag 304 + node --check"
  local crawled_dir="$run_dir/crawled_esm"
  mkdir -p "$crawled_dir"
  python3 - "$base_url" "$crawled_dir" <<'PY'
import os, re, subprocess, sys, urllib.error, urllib.request

base_url, out_dir = sys.argv[1], sys.argv[2]

with urllib.request.urlopen(f"{base_url}/") as resp:
    assert resp.status == 200, resp.status
    ct = resp.headers.get("Content-Type", "")
    assert "text/html" in ct.lower(), ct
    html = resp.read().decode("utf-8")
    assert '<div id="app">' in html and "/assets/wasi.app.web.mjs" in html, html[:200]
    root_etag = resp.headers.get("ETag")
    assert root_etag, "missing ETag on GET /"

req_304 = urllib.request.Request(f"{base_url}/", headers={"If-None-Match": root_etag})
try:
    urllib.request.urlopen(req_304)
    raise SystemExit("expected 304 Not Modified on GET /")
except urllib.error.HTTPError as e:
    assert e.code == 304, e.code

try:
    urllib.request.urlopen(f"{base_url}/assets/nonexistent.mjs")
    raise SystemExit("expected 404 on /assets/nonexistent.mjs")
except urllib.error.HTTPError as e:
    assert e.code == 404, e.code

spec_re = re.compile(r'^\s*(?:import|export)\s+(?:[^"\']*?\s+from\s+)?["\']([^"\']+)["\']', re.M)
queue = ["wasi.app.web.mjs"]
visited = set()

while queue:
    mod = queue.pop(0)
    if mod in visited:
        continue
    visited.add(mod)
    url = f"{base_url}/assets/{mod}"
    with urllib.request.urlopen(url) as resp:
        assert resp.status == 200, (url, resp.status)
        ct = resp.headers.get("Content-Type", "")
        assert "text/javascript" in ct.lower(), (url, ct)
        code = resp.read().decode("utf-8")
    dst = os.path.join(out_dir, mod)
    with open(dst, "w", encoding="utf-8") as fh:
        fh.write(code)
    subprocess.run(["node", "--check", dst], check=True)
    for m in spec_re.finditer(code):
        spec = m.group(1)
        assert spec.startswith("./"), f"bare non-relative import {spec} in {mod}"
        child = spec[2:]
        assert "/" not in child and ".." not in child, (mod, spec)
        if child not in visited:
            queue.append(child)

print(f"    -> Crawled & syntax-checked {len(visited)} live ES modules from {base_url}/assets/*")
PY

  echo "  [2/11] Verifying GET /health (RFC3339 date component + live unionid readiness)"
  local health_json
  health_json="$(curl -fsS "$base_url/health")"
  python3 -c '
import json, sys
d = json.loads(sys.argv[1])
assert d["ok"] is True, d
assert d["service"] == "wasi-web-workflow", d
assert d["db"] == {"ok": True, "read_only": False}, d
assert d["timestamp_rfc3339"].endswith("Z") and "T" in d["timestamp_rfc3339"], d
' "$health_json"

  echo "  [3/11] Verifying Argon2id register, 409 duplicate email, 401 bad password, 200 login (JWT + Set-Cookie sid)"
  local reg_hdr="$run_dir/reg.hdr"
  local reg_body="$run_dir/reg.json"
  local reg_code
  reg_code="$(curl -sS -D "$reg_hdr" -o "$reg_body" -w "%{http_code}" \
    -X POST -H "Content-Type: application/json" \
    -d '{"email":"Alice@Example.com","password":"correct-horse-battery-staple"}' \
    "$base_url/api/auth/register")"
  [[ "$reg_code" == "201" ]] || { cat "$reg_body" >&2; exit 1; }

  local dup_code
  dup_code="$(curl -sS -o "$run_dir/dup.json" -w "%{http_code}" \
    -X POST -H "Content-Type: application/json" \
    -d '{"email":"alice@example.com","password":"another-password-123"}' \
    "$base_url/api/auth/register")"
  [[ "$dup_code" == "409" ]] || { cat "$run_dir/dup.json" >&2; exit 1; }

  local bad_login_code
  bad_login_code="$(curl -sS -o "$run_dir/bad_login.json" -w "%{http_code}" \
    -X POST -H "Content-Type: application/json" \
    -d '{"email":"alice@example.com","password":"wrong-password-123"}' \
    "$base_url/api/auth/login")"
  [[ "$bad_login_code" == "401" ]] || { cat "$run_dir/bad_login.json" >&2; exit 1; }

  local login_hdr="$run_dir/login.hdr"
  local login_body="$run_dir/login.json"
  local login_code
  login_code="$(curl -sS -D "$login_hdr" -o "$login_body" -w "%{http_code}" \
    -X POST -H "Content-Type: application/json" \
    -d '{"email":"alice@example.com","password":"correct-horse-battery-staple"}' \
    "$base_url/api/auth/login")"
  [[ "$login_code" == "200" ]] || { cat "$login_body" >&2; exit 1; }

  local alice_jwt
  alice_jwt="$(python3 -c '
import json, sys
d = json.load(open(sys.argv[1]))
assert d["ok"] is True and d["user"]["email"] == "alice@example.com" and d["user"]["role"] == "user", d
assert "password_hash" not in d["user"], d
print(d["token"])
' "$login_body")"

  local alice_cookie
  alice_cookie="$(python3 -c '
import sys
for line in open(sys.argv[1]):
    if line.lower().startswith("set-cookie:"):
        raw = line.split(":", 1)[1].strip()
        assert "httponly" in raw.lower() and raw.startswith("sid="), raw
        print(raw.split(";", 1)[0])
        sys.exit(0)
raise SystemExit("missing Set-Cookie sid header")
' "$login_hdr")"

  echo "  [4/11] Verifying GET /api/auth/me via Bearer JWT, ChaCha20-Poly1305 Cookie sid, 401 unauthenticated, and logout"
  local unauth_me_code
  unauth_me_code="$(curl -sS -o /dev/null -w "%{http_code}" "$base_url/api/auth/me")"
  [[ "$unauth_me_code" == "401" ]]

  local me_jwt_json
  me_jwt_json="$(curl -fsS -H "Authorization: Bearer $alice_jwt" "$base_url/api/auth/me")"
  python3 -c 'import json,sys; d=json.loads(sys.argv[1]); assert d["user"]["email"]=="alice@example.com"' "$me_jwt_json"

  local me_cookie_json
  me_cookie_json="$(curl -fsS -H "Cookie: $alice_cookie" "$base_url/api/auth/me")"
  python3 -c 'import json,sys; d=json.loads(sys.argv[1]); assert d["principal"]["subject"]=="alice@example.com"' "$me_cookie_json"

  local logout_hdr="$run_dir/logout.hdr"
  curl -fsS -D "$logout_hdr" -X POST "$base_url/api/auth/logout" >/dev/null
  grep -qi "Max-Age=0" "$logout_hdr"

  echo "  [5/11] Verifying RBAC GET /api/admin/summary (403 as user, 200 as admin)"
  local alice_admin_code
  alice_admin_code="$(curl -sS -o /dev/null -w "%{http_code}" \
    -H "Authorization: Bearer $alice_jwt" "$base_url/api/admin/summary")"
  [[ "$alice_admin_code" == "403" ]]

  local unauth_admin_reg_code
  unauth_admin_reg_code="$(curl -sS -o /dev/null -w "%{http_code}" \
    -X POST -H "Content-Type: application/json" \
    -d '{"email":"admin@example.com","password":"admin-strong-password-99","role":"admin"}' \
    "$base_url/api/auth/register")"
  [[ "$unauth_admin_reg_code" == "403" ]]

  local admin_reg_body="$run_dir/admin_reg.json"
  local admin_reg_code
  admin_reg_code="$(curl -sS -o "$admin_reg_body" -w "%{http_code}" \
    -X POST -H "Content-Type: application/json" \
    -H "X-Bootstrap-Admin: $admin_bootstrap" \
    -d '{"email":"admin@example.com","password":"admin-strong-password-99","role":"admin"}' \
    "$base_url/api/auth/register")"
  [[ "$admin_reg_code" == "201" ]] || { cat "$admin_reg_body" >&2; exit 1; }
  local admin_jwt
  admin_jwt="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["token"])' "$admin_reg_body")"

  local admin_sum_code
  admin_sum_code="$(curl -sS -o "$run_dir/admin_sum0.json" -w "%{http_code}" \
    -H "Authorization: Bearer $admin_jwt" "$base_url/api/admin/summary")"
  [[ "$admin_sum_code" == "200" ]]

  echo "  [6/11] Creating 3 tasks (overdue + Idempotency-Key deterministic replay + 409 conflict on mutated retry)"
  local t1_first="$run_dir/t1_first.json"
  local t1_code
  t1_code="$(curl -sS -o "$t1_first" -w "%{http_code}" \
    -X POST -H "Authorization: Bearer $alice_jwt" \
    -H "Content-Type: application/json" \
    -H "Idempotency-Key: create-overdue-1" \
    -d '{"title":"Rotate expired webhook token","due_at_ms":1000}' \
    "$base_url/api/tasks")"
  [[ "$t1_code" == "201" ]] || { cat "$t1_first" >&2; exit 1; }

  local t1_replay="$run_dir/t1_replay.json"
  local t1_replay_code
  t1_replay_code="$(curl -sS -o "$t1_replay" -w "%{http_code}" \
    -X POST -H "Authorization: Bearer $alice_jwt" \
    -H "Content-Type: application/json" \
    -H "Idempotency-Key: create-overdue-1" \
    -d '{"title":"Rotate expired webhook token","due_at_ms":1000}' \
    "$base_url/api/tasks")"
  [[ "$t1_replay_code" == "201" ]] || { cat "$t1_replay" >&2; exit 1; }

  python3 -c '
import json, sys
f1 = json.load(open(sys.argv[1]))
f2 = json.load(open(sys.argv[2]))
assert f1["replayed"] is False, f1
assert f2["replayed"] is True, f2
assert f1["task"]["id"] == f2["task"]["id"] == 1, (f1, f2)
assert f1["task"]["state"] == {"tag": "Pending"}, f1
' "$t1_first" "$t1_replay"

  local idem_conflict_code
  idem_conflict_code="$(curl -sS -o /dev/null -w "%{http_code}" \
    -X POST -H "Authorization: Bearer $alice_jwt" \
    -H "Content-Type: application/json" \
    -H "Idempotency-Key: create-overdue-1" \
    -d '{"title":"Mutated payload with same key","due_at_ms":1000}' \
    "$base_url/api/tasks")"
  [[ "$idem_conflict_code" == "409" ]]

  curl -fsS -X POST -H "Cookie: $alice_cookie" -H "Content-Type: application/json" \
    -d '{"title":"Deploy Spin WASI component"}' "$base_url/api/tasks" >"$run_dir/t2.json"
  curl -fsS -X POST -H "Authorization: Bearer $alice_jwt" -H "Content-Type: application/json" \
    -d '{"title":"Verify redb snapshot backup","due_at_ms":4102444800000}' "$base_url/api/tasks" >"$run_dir/t3.json"

  echo "  [7/11] Verifying unionid keyset cursor pagination (GET /api/tasks?limit=2) & SHA-256 ETag 304"
  local p1_hdr="$run_dir/p1.hdr"
  local p1_json
  p1_json="$(curl -fsS -D "$p1_hdr" -H "Authorization: Bearer $alice_jwt" "$base_url/api/tasks?limit=2")"
  local next_cursor
  next_cursor="$(python3 -c '
import json, sys, urllib.parse
d = json.loads(sys.argv[1])
assert len(d["items"]) == 2 and d["has_more"] is True and d["next_cursor"], d
assert [x["id"] for x in d["items"]] == [1, 2], d
print(urllib.parse.quote(d["next_cursor"], safe=""))
' "$p1_json")"

  local etag_val
  etag_val="$(python3 -c '
import sys
for line in open(sys.argv[1]):
    if line.lower().startswith("etag:"):
        print(line.split(":", 1)[1].strip())
        break
' "$p1_hdr")"
  local not_mod_code
  not_mod_code="$(curl -sS -o /dev/null -w "%{http_code}" \
    -H "Authorization: Bearer $alice_jwt" \
    -H "If-None-Match: $etag_val" \
    "$base_url/api/tasks?limit=2")"
  [[ "$not_mod_code" == "304" ]]

  local p2_json
  p2_json="$(curl -fsS -H "Authorization: Bearer $alice_jwt" "$base_url/api/tasks?limit=2&cursor=$next_cursor")"
  python3 -c '
import json, sys
d = json.loads(sys.argv[1])
assert len(d["items"]) == 1 and d["has_more"] is False, d
assert d["items"][0]["id"] == 3, d
' "$p2_json"

  echo "  [8/11] Verifying ADT state transitions (Pending -> Running -> Done, plus 409 guard)"
  local premature_complete_code
  premature_complete_code="$(curl -sS -o /dev/null -w "%{http_code}" \
    -X POST -H "Authorization: Bearer $alice_jwt" "$base_url/api/tasks/2/complete")"
  [[ "$premature_complete_code" == "409" ]]

  local started1_json
  started1_json="$(curl -fsS -X POST -H "Authorization: Bearer $alice_jwt" \
    -H "Content-Type: application/json" -d "{\"worker\":\"${runner}-worker\"}" \
    "$base_url/api/tasks/2/start")"
  python3 -c '
import json, sys
st = json.loads(sys.argv[1])["task"]["state"]
assert st["tag"] == "Running" and st["attempt"] == 1, st
' "$started1_json"

  local started2_json
  started2_json="$(curl -fsS -X POST -H "Authorization: Bearer $alice_jwt" \
    -H "Content-Type: application/json" -d "{\"worker\":\"${runner}-worker\"}" \
    "$base_url/api/tasks/2/start")"
  python3 -c '
import json, sys
st = json.loads(sys.argv[1])["task"]["state"]
assert st["tag"] == "Running" and st["attempt"] == 2, st
' "$started2_json"

  local completed_json
  completed_json="$(curl -fsS -X POST -H "Authorization: Bearer $alice_jwt" \
    "$base_url/api/tasks/2/complete")"
  python3 -c '
import json, sys
st = json.loads(sys.argv[1])["task"]["state"]
assert st["tag"] == "Done" and isinstance(st["completed_at_ms"], (int, float)), st
' "$completed_json"

  echo "  [9/11] Verifying Cron sweep (401 without X-Cron-Secret, 200 overdue Pending -> Expired, idempotent replay)"
  local cron_unauth_code
  cron_unauth_code="$(curl -sS -o /dev/null -w "%{http_code}" \
    -X POST "$base_url/_internal/cron/sweep-expired")"
  [[ "$cron_unauth_code" == "401" ]]

  local cron_wrong_code
  cron_wrong_code="$(curl -sS -o /dev/null -w "%{http_code}" \
    -X POST -H "X-Cron-Secret: wrong-secret-value" "$base_url/_internal/cron/sweep-expired")"
  [[ "$cron_wrong_code" == "401" ]]

  local sweep1_json
  sweep1_json="$(curl -fsS -X POST \
    -H "X-Cron-Secret: $cron_secret" \
    -H "X-Cron-Run-Key: e2e-sweep-key-1" \
    "$base_url/_internal/cron/sweep-expired")"
  python3 -c '
import json, sys
d = json.loads(sys.argv[1])
assert d == {"ok": True, "run_key": "e2e-sweep-key-1", "swept": 1, "replayed": False}, d
' "$sweep1_json"

  local sweep2_json
  sweep2_json="$(curl -fsS -X POST \
    -H "X-Cron-Secret: $cron_secret" \
    -H "X-Cron-Run-Key: e2e-sweep-key-1" \
    "$base_url/_internal/cron/sweep-expired")"
  python3 -c '
import json, sys
d = json.loads(sys.argv[1])
assert d == {"ok": True, "run_key": "e2e-sweep-key-1", "swept": 1, "replayed": True}, d
' "$sweep2_json"

  local final_sum_json
  final_sum_json="$(curl -fsS -H "Authorization: Bearer $admin_jwt" "$base_url/api/admin/summary")"
  python3 -c '
import json, sys
d = json.loads(sys.argv[1])
assert d["users_total"] == 2, d
assert d["tasks_by_state"] == {"Pending": 1, "Running": 0, "Done": 1, "Expired": 1}, d
assert d["cron_runs"] == {"total_runs": 1, "total_swept": 1}, d
' "$final_sum_json"

  echo "  [10/11] Verifying live WASI HTTP 0.2 SSE streaming (GET /api/events/stream via Bearer JWT & Cookie sid)"
  local sse_unauth_code
  sse_unauth_code="$(curl -sS -o /dev/null -w "%{http_code}" "$base_url/api/events/stream")"
  [[ "$sse_unauth_code" == "401" ]]

  local sse_bad_limit_code
  sse_bad_limit_code="$(curl -sS -o /dev/null -w "%{http_code}" \
    -H "Authorization: Bearer $alice_jwt" "$base_url/api/events/stream?limit=0")"
  [[ "$sse_bad_limit_code" == "400" ]]

  local sse_jwt_hdr="$run_dir/sse_jwt.hdr"
  local sse_jwt_body="$run_dir/sse_jwt.sse"
  curl -fsS -N -D "$sse_jwt_hdr" \
    -H "Authorization: Bearer $alice_jwt" \
    "$base_url/api/events/stream?limit=2" >"$sse_jwt_body"

  local sse_cookie_hdr="$run_dir/sse_cookie.hdr"
  local sse_cookie_body="$run_dir/sse_cookie.sse"
  curl -fsS -N -D "$sse_cookie_hdr" \
    -H "Cookie: $alice_cookie" \
    "$base_url/api/events/stream" >"$sse_cookie_body"

  python3 - "$sse_jwt_hdr" "$sse_jwt_body" "$sse_cookie_hdr" "$sse_cookie_body" <<'PY'
import json, re, sys

UUID_V7_RE = re.compile(r"^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$")

def parse_headers(path):
    hdrs = {}
    for line in open(path, encoding="utf-8"):
        if ":" in line:
            k, v = line.split(":", 1)
            hdrs[k.strip().lower()] = v.strip()
    return hdrs

def parse_sse(path):
    raw = open(path, encoding="utf-8").read().replace("\r\n", "\n")
    blocks = [b for b in raw.split("\n\n") if b.strip()]
    frames = []
    for block in blocks:
        ev = {"data_lines": []}
        for line in block.split("\n"):
            if line.startswith(":"):
                continue
            field, _, val = line.partition(":")
            if val.startswith(" "):
                val = val[1:]
            if field == "data":
                ev["data_lines"].append(val)
            else:
                ev[field] = val
        ev["data"] = "\n".join(ev["data_lines"])
        frames.append(ev)
    return frames

for hdr_path in (sys.argv[1], sys.argv[3]):
    hdrs = parse_headers(hdr_path)
    ct = hdrs.get("content-type", "")
    assert "text/event-stream" in ct.lower(), hdrs
    cc = hdrs.get("cache-control", "")
    assert "no-cache" in cc.lower(), hdrs
    assert hdrs.get("x-request-id"), hdrs

jwt_hdrs = parse_headers(sys.argv[1])
jwt_frames = parse_sse(sys.argv[2])
assert len(jwt_frames) == 2, jwt_frames
f1, f2 = jwt_frames
assert f1.get("event") == "connected" and UUID_V7_RE.match(f1.get("id", "")), f1
assert f2.get("event") == "tasks-snapshot" and UUID_V7_RE.match(f2.get("id", "")), f2
assert f1["id"] != f2["id"], (f1["id"], f2["id"])
ts1 = int(f1["id"].replace("-", "")[:12], 16)
ts2 = int(f2["id"].replace("-", "")[:12], 16)
assert ts1 <= ts2, (f1["id"], f2["id"], ts1, ts2)

d1 = json.loads(f1["data"])
assert d1["ok"] is True and d1["subject"] == "alice@example.com" and d1["role"] == "user", d1
assert d1["roles"] == ["user"] and d1["request_id"] == jwt_hdrs["x-request-id"], (d1, jwt_hdrs)

d2 = json.loads(f2["data"])
assert d2["ok"] is True and d2["subject"] == "alice@example.com", d2
assert len(d2["items"]) == 2 and d2["has_more"] is True and d2["next_cursor"], d2
assert [x["state"]["tag"] for x in d2["items"]] == ["Expired", "Done"], d2

cookie_frames = parse_sse(sys.argv[4])
assert len(cookie_frames) == 2, cookie_frames
cd2 = json.loads(cookie_frames[1]["data"])
assert [x["id"] for x in cd2["items"]] == [1, 2, 3] and cd2["has_more"] is False, cd2
assert [x["state"]["tag"] for x in cd2["items"]] == ["Expired", "Done", "Pending"], cd2
PY

  echo "  [11/11] Graceful supervisor shutdown & offline unionid redb storage integrity check"
  kill -TERM "$ACTIVE_SUP_PID" >/dev/null 2>&1 || true
  wait "$ACTIVE_SUP_PID" >/dev/null 2>&1 || true
  ACTIVE_SUP_PID=""

  local check_json
  check_json="$("$UNIONID_BIN" check --db "$db_file" --format json)"
  python3 -c '
import json, sys
d = json.loads(sys.argv[1])
assert d["backend"] == "redb" and d["backend_clean"] is True, d
rows = d["profile"]["rows_checked"]
idxs = d["profile"]["index_entries_checked"]
print(f"  [PASS] Runner={sys.argv[2]} | redb clean | rows_checked={rows} | index_entries={idxs}")
' "$check_json" "$runner"
}

run_e2e_for_runner "spin"
run_e2e_for_runner "wasmtime"

echo ""
echo "==> ALL E2E VERIFICATION GATES PASSED ON BOTH SPIN AND WASMTIME!"
