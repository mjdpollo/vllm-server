#!/usr/bin/env bash
# Serve nvidia/Gemma-4-26B-A4B-NVFP4 with vLLM.
set -euo pipefail

MODEL_DIR="${MODEL_DIR:-$HOME/models/Gemma-4-26B-A4B-NVFP4}"
HOST="${HOST:-0.0.0.0}"
PORT="${PORT:-8000}"
GPU_MEMORY_UTILIZATION="${GPU_MEMORY_UTILIZATION:-0.85}"
MAX_MODEL_LEN="${MAX_MODEL_LEN:-8192}"

# FlashInfer JIT-compiles some NVFP4/Blackwell kernels at runtime and needs nvcc.
# No system CUDA toolkit is installed, so point it at the pip-installed one.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
CUDA_HOME_CANDIDATE="$SCRIPT_DIR/.venv/lib/python3.12/site-packages/nvidia/cu13"
if [ -x "$CUDA_HOME_CANDIDATE/bin/nvcc" ]; then
    export CUDA_HOME="$CUDA_HOME_CANDIDATE"
    export PATH="$CUDA_HOME/bin:$PATH"

    # The JIT build links against -lcudart/-lnvrtc via $CUDA_HOME/lib64, but
    # this pip-distributed CUDA package only ships a "lib" dir with versioned
    # sonames (libcudart.so.13, no unversioned libcudart.so). Bridge both gaps.
    [ -e "$CUDA_HOME/lib64" ] || ln -s lib "$CUDA_HOME/lib64"
    for lib in cudart nvrtc; do
        real="$CUDA_HOME/lib/lib${lib}.so."*
        link="$CUDA_HOME/lib/lib${lib}.so"
        [ -e "$link" ] || ln -s "$(basename "$(compgen -G "$real" | head -1)")" "$link"
    done
fi

# The pip-distributed nvcc/cudart packages resolved to mismatched patch
# versions (nvcc 13.2 vs cudart headers 13.0), which trips CCCL's strict
# compiler/toolkit version-equality check. Disable that check.
export FLASHINFER_EXTRA_CUDAFLAGS="-DCCCL_DISABLE_CTK_COMPATIBILITY_CHECK"

# ninja defaults to one compile job per CPU core (32 here). Each nvcc/cicc
# process compiling these CUTLASS MoE kernels can use 5-6.5GB of RAM, so full
# parallelism OOM-killed the build. Cap it well below what 60GB RAM allows.
export MAX_JOBS="${MAX_JOBS:-8}"

if [ ! -d "$MODEL_DIR" ]; then
    echo "Model directory not found: $MODEL_DIR" >&2
    echo "Download it first with: hf download nvidia/Gemma-4-26B-A4B-NVFP4 --local-dir $MODEL_DIR" >&2
    exit 1
fi

exec uv run vllm serve "$MODEL_DIR" \
    --served-model-name gemma-4-26b-a4b-nvfp4 \
    --host "$HOST" \
    --port "$PORT" \
    --gpu-memory-utilization "$GPU_MEMORY_UTILIZATION" \
    --max-model-len "$MAX_MODEL_LEN" \
    --reasoning-parser gemma4
