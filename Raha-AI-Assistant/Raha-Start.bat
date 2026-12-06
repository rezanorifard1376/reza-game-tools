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
if not errorlevel 1 (
  set "PYTHON_CMD=py"
) else (
  where python >nul 2>nul
  if not errorlevel 1 (
    set "PYTHON_CMD=python"
  ) else (
    echo Python پیدا نشد. در حال تلاش برای نصب Python 3.12 با winget...
    where winget >nul 2>nul
    if errorlevel 1 (
      echo لطفاً Python 3.11 یا 3.12 را از python.org نصب کن و Add Python to PATH را فعال کن.
      start https://www.python.org/downloads/windows/
      pause
      exit /b 1
    )
    winget install --id Python.Python.3.12 --exact --scope user --accept-package-agreements --accept-source-agreements
    if errorlevel 1 (
      echo نصب Python ناموفق بود. لطفاً آن را دستی از python.org نصب کن.
      start https://www.python.org/downloads/windows/
      pause
      exit /b 1
    )
    echo Python نصب شد. برای تازه‌سازی PATH این پنجره را ببند و دوباره Raha-Setup.bat را اجرا کن.
    pause
    exit /b 0
  )
)
if not exist ".venv\Scripts\python.exe" (
  if /I "%PYTHON_CMD%"=="py" (
    py -3 -m venv .venv
  ) else (
    python -m venv .venv
  )
  if errorlevel 1 (
    echo ساخت محیط Python ناموفق بود.
    pause
    exit /b 1
  )
)
echo در حال نصب کتابخانه‌های مورد نیاز...
.venv\Scripts\python.exe -m pip install --upgrade pip
.venv\Scripts\python.exe -m pip install -r requirements.txt
if errorlevel 1 (
  echo نصب کتابخانه‌ها ناموفق بود. اتصال اینترنت را بررسی کن.
  pause
  exit /b 1
)
echo.
echo رها در حال اجراست. پنجره سرور را نبند.
start "" cmd /c "timeout /t 3 /nobreak >nul & start http://127.0.0.1:8765"
.venv\Scripts\python.exe app.py
pause
