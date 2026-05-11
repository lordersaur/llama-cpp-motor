#!/usr/bin/env bash
# Clones and builds llama.cpp from source with Metal support (Apple Silicon)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
SRC="$ROOT/llama.cpp"
BIN="$ROOT/bin"
mkdir -p "$BIN"

# Clone or update
if [ -d "$SRC/.git" ]; then
    echo "Updating llama.cpp source..."
    git -C "$SRC" pull --ff-only
else
    echo "Cloning llama.cpp..."
    git clone --depth=1 https://github.com/ggml-org/llama.cpp "$SRC"
fi

echo ""
echo "Building with Metal (this takes a few minutes)..."
rm -rf "$SRC/build"
cmake -B "$SRC/build" "$SRC" \
    -DGGML_METAL=ON \
    -DGGML_CUDA=OFF \
    -DCMAKE_BUILD_TYPE=Release \
    -DLLAMA_BUILD_TESTS=OFF \
    -DLLAMA_BUILD_EXAMPLES=OFF \
    -DLLAMA_BUILD_SERVER=ON

cmake --build "$SRC/build" --config Release -j"$(sysctl -n hw.logicalcpu)" --target llama-server

# Copy binary to bin/
cp "$SRC/build/bin/llama-server" "$BIN/llama-server"
chmod +x "$BIN/llama-server"

echo ""
echo "Build complete: $BIN/llama-server"
echo "Run ./start.sh to launch the server."
