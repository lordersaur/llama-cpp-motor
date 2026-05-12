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

LOG_DIR="$(dirname "$0")/logs"
mkdir -p "$LOG_DIR"
LOG_FILE="$LOG_DIR/$(date +%Y%m%d_%H%M%S)_server.log"

echo "Starting llama-server..."
echo "  Model:   $MODEL_PATH"
echo "  Address: http://$HOST:$PORT"
echo "  GPU layers: $GPU_LAYERS"
echo "  Context: $CTX_SIZE tokens"
echo "  Reasoning budget: $REASONING_BUDGET tokens"
echo "  Flash attention: ${FLASH_ATTN:-auto}"
echo "  Warmup: ${WARMUP:-on}"
echo "  Server log: $LOG_FILE"
echo ""

TEMPLATE_FILE="$(dirname "$0")/gemma4_chat_template.jinja"

ARGS=(
    --model "$MODEL_PATH"
    --host "$HOST"
    --port "$PORT"
    --n-gpu-layers "$GPU_LAYERS"
    --ctx-size "$CTX_SIZE"
    --parallel "$PARALLEL"
    --reasoning-budget "$REASONING_BUDGET"
    --chat-template-file "$TEMPLATE_FILE"
    --flash-attn "${FLASH_ATTN:-auto}"
    --metrics
)

if [ "${WARMUP:-on}" = "off" ]; then
    ARGS+=(--no-warmup)
fi

exec "$SERVER_BIN" \
    "${ARGS[@]}" \
    2>&1 | tee "$LOG_FILE"
