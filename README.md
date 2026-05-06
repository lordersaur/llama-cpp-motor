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
| `MODEL_PATH` | `/home/gs/Downloads/gemma-4-E4B-it-UD-Q8_K_XL.gguf` | GGUF file |
| `HOST` | `0.0.0.0` | Bind address |
| `PORT` | `8080` | Port |
| `GPU_LAYERS` | `-1` | GPU layers (-1 = all) |
| `CTX_SIZE` | `8192` | Context window in tokens |
| `PARALLEL` | `1` | Parallel request slots |
