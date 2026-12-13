#!/usr/bin/env bash
set -euo pipefail

echo "=== Google AI Overview for OpenCode — Install ==="
echo ""

if ! command -v node >/dev/null 2>&1; then
  echo "ERROR: Node.js is not installed. Install Node 18+ from https://nodejs.org"
  exit 1
fi
echo "[1/4] Node.js: OK ($(node --version))"

if ! command -v uv >/dev/null 2>&1; then
  echo "ERROR: uv is not installed. Install it from https://docs.astral.sh/uv/"
  exit 1
fi
echo "[2/4] uv: OK ($(uv --version))"

echo "[3/4] Make sure the 'Google AI Overview Scraper' Chrome extension is installed:"
echo "      https://chromewebstore.google.com/detail/google-ai-overview-scrape/oidaeopefkgfpeigcjapebhppnbcocpc"
echo "      In extension settings, set server URL to: http://localhost:15551"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
echo "[4/4] Starting adapter..."
nohup node "$SCRIPT_DIR/adapter/server.js" >/dev/null 2>&1 &
echo ""
echo "=== Install complete! ==="
echo "Add the following config block to OpenCode (opencode.json):"
echo ""
cat "$SCRIPT_DIR/opencode-config.example.json"
echo ""
echo "In the model picker: Google AI Scraper -> Google AI Overview"