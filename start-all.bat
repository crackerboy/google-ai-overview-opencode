@echo off
REM ============================================================
REM  Google AI Overview - OpenCode background service launcher
REM  Hidden Chrome + Backend (15551) + Adapter (15600)
REM
REM  Edit the paths below if your install differs.
REM ============================================================
setlocal

set "CHROME=%ProgramFiles%\Google\Chrome\Application\chrome.exe"
set "EXT=%USERPROFILE%\.config\opencode\extensions\google-ai-overview"
set "PROFILE=%USERPROFILE%\.config\opencode\profiles\chrome-hidden"
set "UVX=%USERPROFILE%\.local\bin\uvx.exe"
set "NODE=node"
set "ADAPTER=%~dp0adapter\server.js"
set "DEBUG_PORT=9223"
set "BACKEND_PORT=15551"
set "ADAPTER_PORT=15600"

REM --- 1) Hidden Chrome (already running? skip) ---
netstat -ano | findstr ":%DEBUG_PORT%" | findstr "LISTENING" >nul
if %errorlevel% neq 0 (
  echo [1/4] Starting hidden Chrome...
  start "" "%CHROME%" --user-data-dir="%PROFILE%" --disable-extensions-except="%EXT%" --load-extension="%EXT%" --remote-debugging-port=%DEBUG_PORT% --window-position=-10000,-10000 --no-first-run --no-default-browser-check about:blank
) else (
  echo [1/4] Hidden Chrome already running.
)

REM --- 2) Backend ---
netstat -ano | findstr ":%BACKEND_PORT%" | findstr "LISTENING" >nul
if %errorlevel% neq 0 (
  echo [2/4] Starting backend...
  start "" /b "%UVX%" google-ai-scraper --backend --port %BACKEND_PORT%
) else (
  echo [2/4] Backend already running.
)

REM --- 3) Adapter ---
netstat -ano | findstr ":%ADAPTER_PORT%" | findstr "LISTENING" >nul
if %errorlevel% neq 0 (
  echo [3/4] Starting adapter...
  start "" /b "%NODE%" "%ADAPTER%"
) else (
  echo [3/4] Adapter already running.
)

REM --- 4) Wait and verify ---
echo [4/4] Waiting for services...
timeout /t 4 /nobreak >nul
powershell -NoProfile -Command "try { $a = Invoke-RestMethod 'http://127.0.0.1:%BACKEND_PORT%/health' -TimeoutSec 5; Write-Host ('Backend: ' + $a.extension_status) } catch { Write-Host 'Backend: not ready' }"
echo.
echo Google AI Overview service ready.