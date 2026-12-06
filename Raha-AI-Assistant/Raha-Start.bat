@echo off
setlocal
chcp 65001 >nul
cd /d "%~dp0"
title Raha AI Assistant
color 0B
echo ============================================
echo          RAHA AI - دستیار هوشمند
echo ============================================
echo.
where py >nul 2>nul
if errorlevel 1 (
  echo Python پیدا نشد؛ تلاش برای نصب Python 3.12 با winget...
  where winget >nul 2>nul
  if errorlevel 1 (
    start https://www.python.org/downloads/windows/
    echo Python 3.11 یا 3.12 را نصب کن و Add Python to PATH را فعال کن.
    pause
    exit /b 1
  )
  winget install --id Python.Python.3.12 --exact --scope user --accept-package-agreements --accept-source-agreements
)
if not exist ".venv\Scripts\python.exe" (
  py -3.12 -m venv .venv 2>nul
  if errorlevel 1 py -3.11 -m venv .venv 2>nul
  if errorlevel 1 py -3 -m venv .venv
  if errorlevel 1 (echo ساخت محیط Python ناموفق بود.& pause & exit /b 1)
)
.venv\Scripts\python.exe -m pip install --upgrade pip
.venv\Scripts\python.exe -m pip install -r requirements.txt
if errorlevel 1 (echo نصب کتابخانه‌ها ناموفق بود؛ اینترنت را بررسی کن.& pause & exit /b 1)
start "" cmd /c "timeout /t 3 /nobreak >nul & start http://127.0.0.1:8765"
.venv\Scripts\python.exe app.py
pause
