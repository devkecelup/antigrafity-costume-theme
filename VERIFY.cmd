@echo off
chcp 65001 >nul
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" -Verify %*
set "RC=%ERRORLEVEL%"
echo.
echo Tekan tombol apa saja untuk menutup jendela ini...
pause >nul
exit /b %RC%
