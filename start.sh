#!/usr/bin/env bash
# Start the vLLM server and the chat frontend together.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

cleanup() {
    kill "${VLLM_PID:-}" "${FRONTEND_PID:-}" 2>/dev/null || true
}
trap cleanup EXIT INT TERM

"$SCRIPT_DIR/serve.sh" &
VLLM_PID=$!

"$SCRIPT_DIR/serve_frontend.sh" &
FRONTEND_PID=$!

wait -n "$VLLM_PID" "$FRONTEND_PID"
