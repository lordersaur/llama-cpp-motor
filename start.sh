#!/usr/bin/env bash
set -euo pipefail

# Load config
set -a; source "$(dirname "$0")/.env"; set +a

SERVER_BIN="$(dirname "$0")/bin/llama-server"

if [ ! -f "$SERVER_BIN" ]; then
    echo "llama-server not found. Run ./setup.sh first."
    exit 1
fi

if [ ! -f "$MODEL_PATH" ]; then
    echo "Model not found: $MODEL_PATH"
    exit 1
fi

echo "Starting llama-server..."
echo "  Model:   $MODEL_PATH"
echo "  Address: http://$HOST:$PORT"
echo "  GPU layers: $GPU_LAYERS"
echo "  Context: $CTX_SIZE tokens"
echo ""

exec "$SERVER_BIN" \
    --model "$MODEL_PATH" \
    --host "$HOST" \
    --port "$PORT" \
    --n-gpu-layers "$GPU_LAYERS" \
    --ctx-size "$CTX_SIZE" \
    --parallel "$PARALLEL" \
    --metrics
