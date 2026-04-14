#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
OUT="${SCRIPT_DIR}/bin/mcp-hello"

echo "Building mcp-hello → ${OUT}"
mkdir -p "$(dirname "$OUT")"
(cd "${SCRIPT_DIR}/mcp-hello" && go build -o "$OUT" .)
echo "Done. Binary: ${OUT}"
