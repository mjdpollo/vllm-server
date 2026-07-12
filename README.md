# vllm-server

Serves [`nvidia/Gemma-4-26B-A4B-NVFP4`](https://huggingface.co/nvidia/Gemma-4-26B-A4B-NVFP4) with [vLLM](https://github.com/vllm-project/vllm).

NVFP4 requires a Blackwell-generation NVIDIA GPU (RTX 50-series / B100 / B200 etc).

## Setup

Install dependencies (uses [uv](https://github.com/astral-sh/uv)):

```bash
uv sync
```

Download the model weights (not tracked in this repo) into `~/models`:

```bash
uv run hf download nvidia/Gemma-4-26B-A4B-NVFP4 --local-dir ~/models/Gemma-4-26B-A4B-NVFP4
```

## Serve

Run vLLM and the frontend together:

```bash
./start.sh
```

Ctrl+C stops both. Or run them separately (useful when iterating on one
without restarting the other):

```bash
./serve.sh
```

Environment variables (all optional):

| Variable | Default | Description |
|---|---|---|
| `MODEL_DIR` | `~/models/Gemma-4-26B-A4B-NVFP4` | Path to the downloaded model |
| `HOST` | `0.0.0.0` | Bind address |
| `PORT` | `8000` | Bind port |
| `GPU_MEMORY_UTILIZATION` | `0.85` | Fraction of GPU memory vLLM may use |
| `MAX_MODEL_LEN` | `8192` | Max context length |

## Test

```bash
curl http://localhost:8000/v1/chat/completions \
    -H "Content-Type: application/json" \
    -d '{
      "model": "gemma-4-26b-a4b-nvfp4",
      "messages": [{"role": "user", "content": "Hello!"}]
    }'
```

## Frontend

A minimal ChatGPT-style web UI (`frontend/index.html`) talks directly to the
vLLM OpenAI-compatible API from the browser (vLLM allows all CORS origins by
default). It has no dependencies beyond the Python stdlib.

```bash
./serve_frontend.sh
```

| Variable | Default | Description |
|---|---|---|
| `FRONTEND_PORT` | `3000` | Bind port for the frontend |

Over Tailscale, with vLLM and the frontend both running on this machine
(`mj26`), open:

```
http://mj26:3000
```

The page calls the API at `http://<same-hostname>:8000`, so it works the
same over Tailscale or on localhost.

### Reasoning mode

vLLM is started with `--reasoning-parser gemma4`, which parses the model's
thinking into a separate `reasoning` field (not mixed into `content`). The
frontend has a 🧠 Reasoning toggle that sends `reasoning_effort: "high"`;
the streamed thinking text shows in a collapsible "Thinking…" block above
the answer.

Via the API directly:

```bash
curl http://localhost:8000/v1/chat/completions \
    -H "Content-Type: application/json" \
    -d '{
      "model": "gemma-4-26b-a4b-nvfp4",
      "messages": [{"role": "user", "content": "What is 17*24?"}],
      "reasoning_effort": "high"
    }'
```
