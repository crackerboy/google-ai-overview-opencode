#!/usr/bin/env bash
# ============================================================
#  Google AI Overview — OpenCode background service launcher
#  Hidden Chrome + Backend (15551) + Adapter (15600)
#  macOS / Linux version
# ============================================================
set -uo pipefail

# --- Config (edit if your install differs) ---
CHROME="${CHROME:-}"
if [[ -z "$CHROME" ]]; then
  case "$(uname -s)" in
    Linux*) CHROME="$(command -v google-chrome || command -v chromium || command -v chromium-browser || echo "")" ;;
    Darwin*) CHROME="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome" ;;
  esac
fi
EXT="${EXT:-$HOME/.config/opencode/extensions/google-ai-overview}"
PROFILE="${PROFILE:-$HOME/.config/opencode/profiles/chrome-hidden}"
ADAPTER="$(cd "$(dirname "$0")" && pwd)/adapter/server.js"
DEBUG_PORT="${DEBUG_PORT:-9223}"
BACKEND_PORT="${BACKEND_PORT:-15551}"
ADAPTER_PORT="${ADAPTER_PORT:-15600}"

port_open() { (command -v nc >/dev/null 2>&1 && nc -z 127.0.0.1 "$1" >/dev/null 2>&1) || (command -v lsof >/dev/null 2>&1 && lsof -iTCP:"$1" -sTCP:LISTEN >/dev/null 2>&1); }

# 1) Hidden Chrome
if port_open "$DEBUG_PORT"; then
  echo "[1/4] Hidden Chrome already running."
else
  echo "[1/4] Starting hidden Chrome..."
  if [[ -x "$CHROME" ]]; then
    nohup "$CHROME" --user-data-dir="$PROFILE" --disable-extensions-except="$EXT" --load-extension="$EXT" --remote-debugging-port="$DEBUG_PORT" --window-position=-10000,-10000 --no-first-run --no-default-browser-check about:blank >/dev/null 2>&1 &
  else
    echo "  WARNING: Chrome not found; set CHROME to its path."
  fi
fi

# 2) Backend
if port_open "$BACKEND_PORT"; then
  echo "[2/4] Backend already running."
else
  echo "[2/4] Starting backend..."
  nohup uvx google-ai-scraper --backend --port "$BACKEND_PORT" >/dev/null 2>&1 &
fi

# 3) Adapter
if port_open "$ADAPTER_PORT"; then
  echo "[3/4] Adapter already running."
else
  echo "[3/4] Starting adapter..."
  nohup node "$ADAPTER" >/dev/null 2>&1 &
fi

# 4) Verify
echo "[4/4] Waiting for services..."
sleep 4
if port_open "$BACKEND_PORT"; then
  echo "Backend: up"
else
  echo "Backend: not ready yet"
fi
echo ""
echo "Google AI Overview service ready."