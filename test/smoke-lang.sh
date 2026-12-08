#!/usr/bin/env bash
set -euo pipefail

EXPECTED_NODE_MAJOR="${EXPECTED_NODE_MAJOR:-24}"

echo "--> Checking Node.js, npm, pnpm, and native addon toolchain"
NODE_VER_OUT="$(node --version)"
echo "node --version: ${NODE_VER_OUT}"
if [[ "${NODE_VER_OUT}" != "v${EXPECTED_NODE_MAJOR}."* ]]; then
    echo "ERROR: Expected Node major v${EXPECTED_NODE_MAJOR}.x, got: ${NODE_VER_OUT}" >&2
    exit 1
fi

npm --version
pnpm --version
gcc --version | head -n 1
g++ --version | head -n 1
make --version | head -n 1
python3 --version
pkg-config --version

echo "--> Checking /usr/local/bin path isolation for xvfb-run-safe"
XVFB_WRAPPER_PATH="$(command -v xvfb-run-safe)"
if [ "${XVFB_WRAPPER_PATH}" != "/usr/local/bin/xvfb-run-safe" ]; then
    echo "ERROR: Expected xvfb-run-safe at /usr/local/bin/xvfb-run-safe, got ${XVFB_WRAPPER_PATH}" >&2
    exit 1
fi

echo "--> Verifying Xvfb + Mesa llvmpipe software rendering and Node execution"
GLX_OUT="$(xvfb-run-safe glxinfo -B)"
echo "${GLX_OUT}"
if ! echo "${GLX_OUT}" | grep -qiE "llvmpipe|Mesa"; then
    echo "ERROR: Expected Mesa software renderer in glxinfo output" >&2
    exit 1
fi

TMP_DIR="$(mktemp -d)"
trap 'rm -rf "${TMP_DIR}"' EXIT

cat <<'EOF' > "${TMP_DIR}/check.mjs"
import assert from "node:assert/strict";
import fs from "node:fs";
import path from "node:path";

const outFile = path.join(process.cwd(), "ok.txt");
fs.writeFileSync(outFile, "node-ok", "utf8");
assert.equal(fs.readFileSync(outFile, "utf8"), "node-ok");
console.log("node_smoke_ok");
EOF

(
    cd "${TMP_DIR}"
    xvfb-run-safe node check.mjs | grep -q "node_smoke_ok"
)
