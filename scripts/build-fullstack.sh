#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

CALCIT_BIN="${CALCIT_BIN:-calcit}"
NODE_BIN="${NODE_BIN:-node}"

bash "$ROOT_DIR/scripts/link-local-modules.sh"

mkdir -p "$ROOT_DIR/build"
rm -rf "$ROOT_DIR/build/js-out"

echo "[build-fullstack] 1/3 emitting zero-bundler Respo ES Modules -> build/js-out/"
"$CALCIT_BIN" calcit.cirru --entry web --emit-path "$ROOT_DIR/build/js-out" js

echo "[build-fullstack] 2/3 verifying relative-only ESM specifiers, node --check, and wasi.app.assets coverage"
REGISTERED_JSON="$("$CALCIT_BIN" calcit.cirru query def wasi.app.assets/registered-js-modules --format json)"
python3 - "$ROOT_DIR/build/js-out" "$REGISTERED_JSON" <<'PY'
import glob, json, os, re, sys

js_dir = sys.argv[1]
def_doc = json.loads(sys.argv[2])
code = def_doc["data"]["code"]
# code shape: ['def', 'registered-js-modules', ['[]', '|$runtime.mjs', ...]]
raw_list = code[2][1:]
registered = {tok[1:] if tok.startswith("|") else tok for tok in raw_list}

files = sorted(glob.glob(os.path.join(js_dir, "*.mjs")))
assert files, f"no .mjs files emitted in {js_dir}"

emitted = set()
spec_re = re.compile(r'^\s*(?:import|export)\s+(?:[^"\']*?\s+from\s+)?["\']([^"\']+)["\']', re.M)

for path in files:
    name = os.path.basename(path)
    emitted.add(name)
    src = open(path, encoding="utf-8").read()
    for match in spec_re.finditer(src):
        spec = match.group(1)
        if not spec.startswith("./"):
            raise SystemExit(f"error: bare non-relative import '{spec}' found in {path}")
        target = os.path.normpath(os.path.join(js_dir, spec))
        if not os.path.isfile(target):
            raise SystemExit(f"error: unresolved relative import '{spec}' in {path}")

missing = sorted(emitted - registered)
extra = sorted(registered - emitted)
if missing or extra:
    raise SystemExit(
        f"error: wasi.app.assets/registered-js-modules out of sync with build/js-out (missing={missing}, extra={extra})"
    )

print(f"[build-fullstack] verified {len(files)} browser-native .mjs modules (0 bare imports, 100% embedded in wasi.app.assets)")
PY

for mjs in "$ROOT_DIR/build/js-out"/*.mjs; do
  "$NODE_BIN" --check "$mjs"
done

echo "[build-fullstack] 3/3 compiling composed WASI HTTP 0.2 component (with embedded SPA) -> build/app.wasm"
"$CALCIT_BIN" calcit.cirru wasi --entry http --world http --output "$ROOT_DIR/build/app.wasm"
ls -lh "$ROOT_DIR/build/app.wasm"
