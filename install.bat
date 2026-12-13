@echo off
echo === Google AI Overview for OpenCode - Install ===
echo.
where node >nul 2>nul
if %errorlevel% neq 0 (
  echo ERROR: Node.js is not installed. Install Node 18+ from https://nodejs.org
  exit /b 1
)
echo [1/5] Node.js: OK
where uv >nul 2>nul
if %errorlevel% neq 0 (
  echo ERROR: uv is not installed. Install it from https://docs.astral.sh/uv/
  exit /b 1
)
echo [2/5] uv: OK
if not exist "%ProgramFiles%\Google\Chrome\Application\chrome.exe" (
  echo ERROR: Google Chrome is not installed. Install it from https://google.com/chrome
  exit /b 1
)
echo [3/5] Chrome: OK
echo [4/5] Make sure the 'Google AI Overview Scraper' Chrome extension is installed:
echo       https://chromewebstore.google.com/detail/google-ai-overview-scrape/oidaeopefkgfpeigcjapebhppnbcocpc
echo       In extension settings, set server URL to: http://localhost:15551
echo.
echo       Also make sure the extension is enabled in your regular Chrome profile.
echo       The installer copies it from your Chrome profile so the hidden
echo       background Chrome can load it.
echo.
echo [5/5] Setting up and starting background services...
call "%~dp0setup-extension.bat"
call "%~dp0start-all.bat"
echo.
echo === Install complete! ===
echo 1. Add the following config block to OpenCode (opencode.json):
type "%~dp0opencode-config.example.json"
echo.
echo 2. In the model picker: Google AI Scraper -> Google AI Overview
echo 3. The background Chrome stays hidden; keep your regular Chrome
echo    installed but it does NOT need to be open for this to work.
pause