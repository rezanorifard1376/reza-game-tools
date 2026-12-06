@echo off
setlocal
chcp 65001 >nul
title نصب دستیار هوشمند رها
color 0B
echo ============================================
echo       نصب دستیار هوشمند رها از GitHub
echo ============================================
echo.
set "APP_DIR=%LOCALAPPDATA%\Raha-AI-Assistant"
set "BASE=https://raw.githubusercontent.com/rezanorifard1376/reza-game-tools/main/Raha-AI-Assistant"
if not exist "%APP_DIR%" mkdir "%APP_DIR%"
if not exist "%APP_DIR%\assets" mkdir "%APP_DIR%\assets"
echo در حال دریافت فایل‌های برنامه از GitHub...
powershell -NoProfile -Command "$ErrorActionPreference='Stop'; $base=$env:BASE; $dest=$env:APP_DIR; $files=@('app.py','index.html','requirements.txt','Raha-Start.bat','README.md','.gitignore','LICENSE.txt','assets/raha-android.svg'); foreach($f in $files){ $out=Join-Path $dest $f; $parent=Split-Path -Parent $out; New-Item -ItemType Directory -Force -Path $parent | Out-Null; Invoke-WebRequest -UseBasicParsing -Uri ($base+'/'+$f) -OutFile $out }; Write-Host 'Download complete.'"
if errorlevel 1 (
  echo دریافت فایل‌ها ناموفق بود. اتصال اینترنت را بررسی کن و دوباره اجرا کن.
  pause
  exit /b 1
)
if not exist "%APP_DIR%\app.py" (
  echo فایل اصلی برنامه دریافت نشد.
  pause
  exit /b 1
)
echo.
echo فایل‌ها دریافت شدند. در حال اجرای نصب و راه‌اندازی رها...
call "%APP_DIR%\Raha-Start.bat"
