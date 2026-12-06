@echo off
setlocal
cd /d "%~dp0"
call "%~dp0Unblock.cmd" >nul 2>&1
if not exist "%~dp0hbe.exe" (
  echo hbe.exe was not found next to this script.
  pause
  exit /b 1
)
echo Starting the scripted Starfall demo in HBE Studio...
start "" "%~dp0hbe.exe" studio "%~dp0examples\game_starfall.hbm" --width 1200 --height 800
endlocal
exit /b 0
