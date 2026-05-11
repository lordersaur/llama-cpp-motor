#!/usr/bin/env bash
# Clones and builds llama.cpp from source — Metal (macOS) or CUDA (Linux/NVIDIA)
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

# Usage: ./setup.sh [metal|cuda]  — defaults to auto-detect
BACKEND="${1:-auto}"
if [[ "$BACKEND" == "auto" ]]; then
    [[ "$(uname)" == "Darwin" ]] && BACKEND="metal" || BACKEND="cuda"
fi

echo ""
rm -rf "$SRC/build"

if [[ "$BACKEND" == "metal" ]]; then
    echo "Building with Metal (Apple Silicon)..."
    cmake -B "$SRC/build" "$SRC" \
        -DGGML_METAL=ON \
        -DGGML_CUDA=OFF \
        -DCMAKE_BUILD_TYPE=Release \
        -DLLAMA_BUILD_TESTS=OFF \
        -DLLAMA_BUILD_EXAMPLES=OFF \
        -DLLAMA_BUILD_SERVER=ON
    cmake --build "$SRC/build" --config Release -j"$(sysctl -n hw.logicalcpu)" --target llama-server
else
    echo "Building with CUDA (NVIDIA)..."
    # RTX 5070 is Blackwell (sm_120). Compile for sm_89 (Ada) + PTX virtual —
    # the driver JIT-compiles PTX for Blackwell at first run, no perf penalty after.
    cmake -B "$SRC/build" "$SRC" \
        -DGGML_CUDA=ON \
        -DGGML_METAL=OFF \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_CUDA_ARCHITECTURES="89-real;89-virtual" \
        -DLLAMA_BUILD_TESTS=OFF \
        -DLLAMA_BUILD_EXAMPLES=OFF \
        -DLLAMA_BUILD_SERVER=ON
    cmake --build "$SRC/build" --config Release -j"$(nproc)" --target llama-server
fi

# Copy binary to bin/
cp "$SRC/build/bin/llama-server" "$BIN/llama-server"
chmod +x "$BIN/llama-server"

echo ""
echo "Build complete: $BIN/llama-server"
echo "Run ./start.sh to launch the server."
