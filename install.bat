@echo off
echo === Google AI Overview for OpenCode - Install ===
echo.
where node >nul 2>nul
if %errorlevel% neq 0 (
  echo ERROR: Node.js is not installed. Install Node 18+ from https://nodejs.org
  exit /b 1
)
echo [1/4] Node.js: OK
where uv >nul 2>nul
if %errorlevel% neq 0 (
  echo ERROR: uv is not installed. Install it from https://docs.astral.sh/uv/
  exit /b 1
)
echo [2/4] uv: OK
echo [3/4] Make sure the 'Google AI Overview Scraper' Chrome extension is installed:
echo       https://chromewebstore.google.com/detail/google-ai-overview-scrape/oidaeopefkgfpeigcjapebhppnbcocpc
echo       In extension settings, set server URL to: http://localhost:15551
echo [4/4] Starting adapter...
start "" /b node "%~dp0adapter\server.js"
echo.
echo === Install complete! ===
echo Add the following config block to OpenCode (opencode.json):
type "%~dp0opencode-config.example.json"
echo.
echo In the model picker: Google AI Scraper -> Google AI Overview