@echo off
chcp 65001 >nul
setlocal
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install.ps1" -Uninstall %*
set "RC=%ERRORLEVEL%"
echo.
if not "%RC%"=="0" (
  echo [GAGAL] Uninstall berhenti dengan error. Baca pesan di atas.
) else (
  echo Selesai. Tutup SEMUA jendela Antigravity IDE lalu buka lagi.
)
echo.
echo Tekan tombol apa saja untuk menutup jendela ini...
pause >nul
exit /b %RC%
