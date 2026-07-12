#!/usr/bin/env bash
# Serve the ChatGPT-style frontend for the vLLM server.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
export FRONTEND_PORT="${FRONTEND_PORT:-3000}"

exec python3 "$SCRIPT_DIR/frontend/serve.py"
