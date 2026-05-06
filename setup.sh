#!/usr/bin/env bash
# Clones and builds llama.cpp from source with CUDA support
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
echo "Building with CUDA (this takes a few minutes)..."
# CUDA 12.0 supports up to sm_90. RTX 5070 is Blackwell (sm_120) which needs
# CUDA 12.4+. We compile for sm_89 (Ada) + PTX virtual — the driver JIT-compiles
# the PTX for Blackwell at first run with no performance penalty after that.
cmake -B "$SRC/build" "$SRC" \
    -DGGML_CUDA=ON \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_CUDA_ARCHITECTURES="89-real;89-virtual" \
    -DLLAMA_BUILD_TESTS=OFF \
    -DLLAMA_BUILD_EXAMPLES=OFF \
    -DLLAMA_BUILD_SERVER=ON

cmake --build "$SRC/build" --config Release -j"$(nproc)" --target llama-server

# Copy binary to bin/
cp "$SRC/build/bin/llama-server" "$BIN/llama-server"
chmod +x "$BIN/llama-server"

echo ""
echo "Build complete: $BIN/llama-server"
echo "Run ./start.sh to launch the server."
