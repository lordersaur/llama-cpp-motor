# llama-cpp-motor

Bare llama.cpp server as a drop-in backend for the Gemma ADK agent.
Exposes an OpenAI-compatible API — no Unsloth Studio required.

## Setup

```bash
./setup.sh      # downloads latest llama.cpp CUDA binary
./start.sh      # launches the server
```

## API

Once running the server speaks the same OpenAI-compatible API:

| Endpoint | Description |
|----------|-------------|
| `GET  /health` | Health check |
| `GET  /metrics` | Prometheus metrics |
| `POST /v1/chat/completions` | Chat |
| `GET  /v1/models` | List loaded model |

## Pointing the ADK agent at this motor

In `gemma-adk-agent/.env` change:

```env
UNSLOTH_BASE_URL=http://localhost:8080/v1
UNSLOTH_API_KEY=     # leave blank — no auth needed
```

## Config (`.env`)

| Variable | Default | Description |
|----------|---------|-------------|
| `MODEL_PATH` | `/home/gs/Downloads/gemma-4-31B-it-IQ4_XS.gguf` | GGUF file |
| `HOST` | `0.0.0.0` | Bind address |
| `PORT` | `8080` | Port |
| `GPU_LAYERS` | `16` | GPU layers to offload |
| `CTX_SIZE` | `8192` | Context window in tokens |
| `REASONING_BUDGET` | `1024` | Budget reserved for Gemma thinking tokens |
| `PARALLEL` | `1` | Parallel request slots |
| `FLASH_ATTN` | `auto` | Flash attention mode: `on`, `off`, or `auto` |
| `WARMUP` | `on` | Model warmup: `on` or `off` |

For Gemma 4 31B on a 12 GB GPU, start with:

```env
GPU_LAYERS=16
FLASH_ATTN=auto
WARMUP=on
```

If the server segfaults on first prompt decode, try:

```env
GPU_LAYERS=12
FLASH_ATTN=off
WARMUP=off
```
