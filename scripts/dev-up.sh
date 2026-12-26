#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

RUNNER="${WASI_RUNNER:-spin}"
HTTP_ADDR="${HTTP_ADDR:-127.0.0.1:8080}"
UNIONID_ADDR="${UNIONID_ADDR:-127.0.0.1:7879}"
DB_PATH="${DB_PATH:-$ROOT_DIR/data/app.redb}"
CRON_INTERVAL_SEC="${CRON_INTERVAL_SEC:-30}"
SKIP_BUILD="${SKIP_BUILD:-0}"
STATE_DIR="${SPIN_STATE_DIR:-$ROOT_DIR/.spin}"

while [[ $# -gt 0 ]]; do
  case "$1" in
    --runner)
      RUNNER="$2"
      shift 2
      ;;
    --http-addr)
      HTTP_ADDR="$2"
      shift 2
      ;;
    --unionid-addr)
      UNIONID_ADDR="$2"
      shift 2
      ;;
    --db)
      DB_PATH="$2"
      shift 2
      ;;
    --cron-interval)
      CRON_INTERVAL_SEC="$2"
      shift 2
      ;;
    --no-cron)
      CRON_INTERVAL_SEC="0"
      shift
      ;;
    --skip-build)
      SKIP_BUILD="1"
      shift
      ;;
    --state-dir)
      STATE_DIR="$2"
      shift 2
      ;;
    -h|--help)
      cat <<'EOF'
Usage: bash scripts/dev-up.sh [options]

Options:
  --runner <spin|wasmtime>   Select WASI HTTP 0.2 runtime (default: spin)
  --http-addr <host:port>    HTTP listen address (default: 127.0.0.1:8080)
  --unionid-addr <host:port> Unionid HTTP v1 address (default: 127.0.0.1:7879)
  --db <path.redb>           Unionid redb database path (default: data/app.redb)
  --cron-interval <sec>      Background Cron sweep interval in seconds (default: 30; 0 disables)
  --no-cron                  Disable background Cron ticker
  --skip-build               Reuse existing build/app.wasm
  --state-dir <dir>          Spin runtime state directory (default: .spin)
EOF
      exit 0
      ;;
    *)
      echo "error: unknown option '$1'" >&2
      exit 1
      ;;
  esac
done

if [[ "$RUNNER" != "spin" && "$RUNNER" != "wasmtime" ]]; then
  echo "error: --runner must be 'spin' or 'wasmtime' (got '$RUNNER')" >&2
  exit 1
fi

CALCIT_BIN="${CALCIT_BIN:-calcit}"
UNIONID_BIN="${UNIONID_BIN:-}"
if [[ -z "$UNIONID_BIN" ]]; then
  if command -v unionid >/dev/null 2>&1; then
    UNIONID_BIN="$(command -v unionid)"
  elif [[ -x "$HOME/.local/bin/unionid" ]]; then
    UNIONID_BIN="$HOME/.local/bin/unionid"
  else
    echo "error: unionid binary not found in PATH or ~/.local/bin/unionid" >&2
    exit 1
  fi
fi

SPIN_BIN="${SPIN_BIN:-}"
if [[ "$RUNNER" == "spin" && -z "$SPIN_BIN" ]]; then
  if command -v spin >/dev/null 2>&1; then
    SPIN_BIN="$(command -v spin)"
  elif [[ -x "$HOME/.local/bin/spin" ]]; then
    SPIN_BIN="$HOME/.local/bin/spin"
  else
    echo "error: spin binary not found in PATH or ~/.local/bin/spin" >&2
    exit 1
  fi
fi

WASMTIME_BIN="${WASMTIME_BIN:-wasmtime}"
if [[ "$RUNNER" == "wasmtime" ]] && ! command -v "$WASMTIME_BIN" >/dev/null 2>&1; then
  echo "error: wasmtime binary not found in PATH" >&2
  exit 1
fi

export APP_ENV="${APP_ENV:-dev}"
export UNIONID_AUTH_TOKEN="${UNIONID_AUTH_TOKEN:-wasi-workflow-dev-unionid-token-2026}"
export APP_JWT_SECRET="${APP_JWT_SECRET:-wasi-workflow-dev-jwt-hs256-secret-key-2026!}"
export APP_COOKIE_KEY_HEX="${APP_COOKIE_KEY_HEX:-0123456789abcdef0123456789abcdef0123456789abcdef0123456789abcdef}"
export APP_CRON_SECRET="${APP_CRON_SECRET:-wasi-workflow-dev-cron-secret-2026}"
export APP_BOOTSTRAP_ADMIN_SECRET="${APP_BOOTSTRAP_ADMIN_SECRET:-wasi-workflow-dev-bootstrap-admin-2026}"

UNIONID_URL="http://$UNIONID_ADDR"
HTTP_URL="http://$HTTP_ADDR"

if [[ ! -f "$ROOT_DIR/.calcit/modules/calcit.std/calcit.cirru" || \
      ! -f "$ROOT_DIR/.calcit/modules/calcit.web/calcit.cirru" || \
      ! -f "$ROOT_DIR/.calcit/modules/unionid.calcit/calcit.cirru" || \
      ! -f "$ROOT_DIR/.calcit/modules/respo.calcit/calcit.cirru" || \
      ! -f "$ROOT_DIR/.calcit/modules/respo-ui.calcit/calcit.cirru" || \
      ! -f "$ROOT_DIR/.calcit/modules/respo-router.calcit/calcit.cirru" || \
      ! -f "$ROOT_DIR/.calcit/modules/js-ffi/calcit.cirru" ]]; then
  bash "$ROOT_DIR/scripts/link-local-modules.sh"
fi

if [[ "$SKIP_BUILD" != "1" || ! -f "$ROOT_DIR/build/app.wasm" ]]; then
  echo "[dev-up] building zero-bundler Respo ESM + WASI HTTP 0.2 component -> build/app.wasm"
  CALCIT_BIN="$CALCIT_BIN" bash "$ROOT_DIR/scripts/build-fullstack.sh"
fi

mkdir -p "$(dirname "$DB_PATH")"
echo "[dev-up] applying unionid migrations -> $DB_PATH"
"$UNIONID_BIN" migration apply --db "$DB_PATH" --dir "$ROOT_DIR/db/migrations" --queries "$ROOT_DIR/db/queries"

UNIONID_PID=""
HTTP_PID=""
CRON_PID=""
CLEANED_UP=0

cleanup() {
  if [[ "$CLEANED_UP" == "1" ]]; then
    return 0
  fi
  CLEANED_UP=1
  echo "[dev-up] shutting down child processes..."

  if [[ -n "$CRON_PID" ]]; then
    kill "$CRON_PID" >/dev/null 2>&1 || true
    wait "$CRON_PID" >/dev/null 2>&1 || true
  fi
  if [[ -n "$HTTP_PID" ]]; then
    kill "$HTTP_PID" >/dev/null 2>&1 || true
    wait "$HTTP_PID" >/dev/null 2>&1 || true
  fi
  if [[ -n "$UNIONID_PID" ]]; then
    kill -TERM "$UNIONID_PID" >/dev/null 2>&1 || true
    wait "$UNIONID_PID" >/dev/null 2>&1 || true
  fi
  echo "[dev-up] clean shutdown complete (redb lock released)"
}

trap cleanup INT TERM EXIT

echo "[dev-up] starting unionid HTTP v1 server on $UNIONID_URL"
"$UNIONID_BIN" server \
  --db "$DB_PATH" \
  --no-tcp \
  --http-addr "$UNIONID_ADDR" \
  --http-auth-token-env UNIONID_AUTH_TOKEN &
UNIONID_PID=$!

READY_UNID=0
for _ in $(seq 1 60); do
  if ! kill -0 "$UNIONID_PID" >/dev/null 2>&1; then
    echo "error: unionid server exited prematurely" >&2
    exit 1
  fi
  if curl -fsS -H "Authorization: Bearer $UNIONID_AUTH_TOKEN" "$UNIONID_URL/v1/health" >/dev/null 2>&1; then
    READY_UNID=1
    break
  fi
  sleep 0.1
done
if [[ "$READY_UNID" != "1" ]]; then
  echo "error: timed out waiting for unionid /v1/health on $UNIONID_URL" >&2
  exit 1
fi

if [[ "$RUNNER" == "spin" ]]; then
  echo "[dev-up] starting Spin 4.4+ WASI HTTP runtime on $HTTP_URL"
  SPIN_VARIABLE_UNIONID_URL="$UNIONID_URL" \
  "$SPIN_BIN" up \
    --from "$ROOT_DIR/spin.toml" \
    --listen "$HTTP_ADDR" \
    --state-dir "$STATE_DIR" \
    -e "APP_ENV=$APP_ENV" \
    -e "CALCIT_HTTP_UPSTREAMS=unionid=$UNIONID_URL" \
    -e "UNIONID_AUTH_TOKEN=$UNIONID_AUTH_TOKEN" \
    -e "APP_JWT_SECRET=$APP_JWT_SECRET" \
    -e "APP_COOKIE_KEY_HEX=$APP_COOKIE_KEY_HEX" \
    -e "APP_CRON_SECRET=$APP_CRON_SECRET" \
    -e "APP_BOOTSTRAP_ADMIN_SECRET=$APP_BOOTSTRAP_ADMIN_SECRET" &
  HTTP_PID=$!
else
  echo "[dev-up] starting wasmtime serve WASI HTTP runtime on $HTTP_URL"
  "$WASMTIME_BIN" serve \
    -Scli=y \
    --addr "$HTTP_ADDR" \
    --env "APP_ENV=$APP_ENV" \
    --env "CALCIT_HTTP_UPSTREAMS=unionid=$UNIONID_URL" \
    --env "UNIONID_AUTH_TOKEN=$UNIONID_AUTH_TOKEN" \
    --env "APP_JWT_SECRET=$APP_JWT_SECRET" \
    --env "APP_COOKIE_KEY_HEX=$APP_COOKIE_KEY_HEX" \
    --env "APP_CRON_SECRET=$APP_CRON_SECRET" \
    --env "APP_BOOTSTRAP_ADMIN_SECRET=$APP_BOOTSTRAP_ADMIN_SECRET" \
    "$ROOT_DIR/build/app.wasm" &
  HTTP_PID=$!
fi

READY_HTTP=0
for _ in $(seq 1 80); do
  if ! kill -0 "$HTTP_PID" >/dev/null 2>&1; then
    echo "error: WASI HTTP runner ($RUNNER) exited prematurely" >&2
    exit 1
  fi
  if curl -fsS "$HTTP_URL/health" >/dev/null 2>&1; then
    READY_HTTP=1
    break
  fi
  sleep 0.1
done
if [[ "$READY_HTTP" != "1" ]]; then
  echo "error: timed out waiting for $HTTP_URL/health ($RUNNER)" >&2
  exit 1
fi

if [[ "$CRON_INTERVAL_SEC" != "0" ]]; then
  echo "[dev-up] starting background Cron ticker every ${CRON_INTERVAL_SEC}s -> POST /_internal/cron/sweep-expired"
  (
    while true; do
      sleep "$CRON_INTERVAL_SEC"
      curl -fsS -X POST \
        -H "X-Cron-Secret: $APP_CRON_SECRET" \
        "$HTTP_URL/_internal/cron/sweep-expired" >/dev/null 2>&1 || true
    done
  ) &
  CRON_PID=$!
fi

echo "[dev-up] ready ($RUNNER): $HTTP_URL/health (unionid: $UNIONID_URL)"
wait "$HTTP_PID"
