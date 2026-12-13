@echo off
REM ============================================================
REM  Copies the Google AI Overview Scraper extension from the
REM  regular Chrome profile to the config folder so the hidden
REM  background Chrome can load it unpacked.
REM ============================================================
setlocal

set "EXT_ID=oidaeopefkgfpeigcjapebhppnbcocpc"
set "CHROME_DATA=%LOCALAPPDATA%\Google\Chrome\User Data"
set "DEST=%USERPROFILE%\.config\opencode\extensions\google-ai-overview"

REM Find the extension in any Chrome profile (Default, Profile N)
set "SRC="
for /d %%P in ("%CHROME_DATA%\Default\Extensions\%EXT_ID%\*" "%CHROME_DATA%\Profile *\Extensions\%EXT_ID%\*") do (
  if not defined SRC if exist "%%P\manifest.json" set "SRC=%%P"
)

if not defined SRC (
  echo ERROR: Could not find the 'Google AI Overview Scraper' extension in Chrome.
  echo Install it first from:
  echo   https://chromewebstore.google.com/detail/google-ai-overview-scrape/oidaeopefkgfpeigcjapebhppnbcocpc
  exit /b 1
)

echo Found extension: %SRC%
if exist "%DEST%" rmdir /s /q "%DEST%"
xcopy "%SRC%" "%DEST%\" /E /I /Q /Y >nul
echo Copied to: %DEST%