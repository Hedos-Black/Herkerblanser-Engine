@echo off
setlocal
rem Remove the Mark-of-the-Web that makes SmartScreen block an unsigned build.
dir /b "%~dp0*.exe" >nul 2>&1
if errorlevel 1 (
  echo [unblock] no .exe next to this script - unzip the package first.
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-ChildItem -LiteralPath '%~dp0' -Filter '*.exe' -File | Unblock-File"
if errorlevel 1 (
  echo [unblock] could not unblock the executables.
  exit /b 1
)
echo [unblock] hbe.exe and hbe_tests.exe are now unblocked.
endlocal
exit /b 0
