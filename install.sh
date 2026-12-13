#!/usr/bin/env bash
set -euo pipefail

echo "=== Google AI Overview for OpenCode — Install (macOS/Linux) ==="
echo ""

command -v node >/dev/null 2>&1 || { echo "ERROR: Node.js required (18+). https://nodejs.org"; exit 1; }
echo "[1/5] Node.js: OK ($(node --version))"

command -v uv >/dev/null 2>&1 || { echo "ERROR: uv required. https://docs.astral.sh/uv/"; exit 1; }
echo "[2/5] uv: OK ($(uv --version))"

CHROME=""
case "$(uname -s)" in
  Linux*) CHROME="$(command -v google-chrome || command -v chromium || true)" ;;
  Darwin*) CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" ;;
esac
if [[ -z "$CHROME" || ! -x "$CHROME" ]]; then
  echo "ERROR: Google Chrome not found. https://google.com/chrome"
  exit 1
fi
echo "[3/5] Chrome: OK"

echo "[4/5] Make sure the 'Google AI Overview Scraper' Chrome extension is installed and enabled:"
echo "       https://chromewebstore.google.com/detail/google-ai-overview-scrape/oidaeopefkgfpeigcjapebhppnbcocpc"
echo "       In extension settings, set server URL to: http://localhost:15551"

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
echo "[5/5] Copying extension from Chrome profile..."
EXT_ID="oidaeopefkgfpeigcjapebhppnbcocpc"
DEST="$HOME/.config/opencode/extensions/google-ai-overview"
SRC=""
# Linux: ~/.config/google-chrome ; macOS: ~/Library/Application Support/Google/Chrome
for base in "$HOME/.config/google-chrome" "$HOME/.config/chromium" "$HOME/Library/Application Support/Google/Chrome"; do
  for p in "$base"/Default/Extensions/$EXT_ID/* "$base"/Profile\ */Extensions/$EXT_ID/*; do
    if [[ -f "$p/manifest.json" ]]; then SRC="$p"; break 2; fi
  done
done
if [[ -z "$SRC" ]]; then
  echo "ERROR: extension not found in Chrome profile. Install it from the Web Store first."
  exit 1
fi
rm -rf "$DEST"
cp -r "$SRC" "$DEST"
echo "Copied to: $DEST"

"$SCRIPT_DIR/start-all.sh"
echo ""
echo "=== Install complete! ==="
echo "1. Add the config block from opencode-config.example.json to opencode.json"
echo "2. In the model picker: Google AI Scraper -> Google AI Overview"
echo "3. Your regular Chrome does NOT need to be open for this to work."