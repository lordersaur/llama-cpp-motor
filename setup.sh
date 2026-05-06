#!/usr/bin/env bash
# Downloads the latest llama.cpp pre-built CUDA binary for Linux x86_64
set -euo pipefail

INSTALL_DIR="$(cd "$(dirname "$0")" && pwd)/bin"
mkdir -p "$INSTALL_DIR"

echo "Fetching latest llama.cpp release info..."
RELEASE_JSON=$(curl -s https://api.github.com/repos/ggml-org/llama.cpp/releases/latest)
VERSION=$(echo "$RELEASE_JSON" | python3 -c "import sys,json; print(json.load(sys.stdin)['tag_name'])")
echo "Latest release: $VERSION"

# CUDA 12 build for Linux x86_64
ASSET="llama-${VERSION}-bin-ubuntu-x64.zip"
DOWNLOAD_URL=$(echo "$RELEASE_JSON" | python3 -c "
import sys, json
assets = json.load(sys.stdin)['assets']
for a in assets:
    if 'ubuntu' in a['name'] and 'cuda' in a['name'].lower() and 'x64' in a['name']:
        print(a['browser_download_url'])
        break
")

if [ -z "$DOWNLOAD_URL" ]; then
    echo "Falling back to non-CUDA build (will be CPU only)..."
    DOWNLOAD_URL=$(echo "$RELEASE_JSON" | python3 -c "
import sys, json
assets = json.load(sys.stdin)['assets']
for a in assets:
    if 'ubuntu' in a['name'] and 'x64' in a['name']:
        print(a['browser_download_url'])
        break
")
fi

echo "Downloading: $DOWNLOAD_URL"
curl -L "$DOWNLOAD_URL" -o /tmp/llama-cpp.zip
unzip -o /tmp/llama-cpp.zip -d "$INSTALL_DIR"
rm /tmp/llama-cpp.zip

# Find and symlink the server binary
SERVER_BIN=$(find "$INSTALL_DIR" -name "llama-server" -type f | head -1)
if [ -n "$SERVER_BIN" ]; then
    chmod +x "$SERVER_BIN"
    ln -sf "$SERVER_BIN" "$INSTALL_DIR/llama-server"
    echo "Server binary: $SERVER_BIN"
fi

echo "Done. Run ./start.sh to launch the server."
