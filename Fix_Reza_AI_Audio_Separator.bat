@echo off
setlocal EnableExtensions
chcp 65001 >nul
title Reza AI Audio Separator - Dependency Repair
color 0B
set "APPDIR=%LOCALAPPDATA%\RezaAI\AudioSeparator"
set "VENV_PY=%APPDIR%\.venv\Scripts\python.exe"
set "VENV_PYW=%APPDIR%\.venv\Scripts\pythonw.exe"
set "APP=%APPDIR%\Reza_AI_Audio_Separator.py"

echo ============================================================
echo       REZA AI AUDIO SEPARATOR - QUICK REPAIR
echo ============================================================
echo.
echo This repair installs the missing imageio-ffmpeg package
echo into the same private Python environment used by the app.
echo Your audio files and saved output files will not be changed.
echo.

if not exist "%VENV_PY%" (
  echo ERROR: The app's private Python environment was not found:
  echo %VENV_PY%
  echo.
  echo Please extract the ZIP and run Setup_Reza_AI_Audio_Separator.bat again.
  pause
  exit /b 1
)
if not exist "%APP%" (
  echo ERROR: The installed app file was not found:
  echo %APP%
  echo.
  echo Please run the setup again from the extracted ZIP.
  pause
  exit /b 1
)

echo [1/2] Installing missing FFmpeg Python support...
"%VENV_PY%" -m pip install --disable-pip-version-check --upgrade imageio-ffmpeg==0.6.0
if errorlevel 1 goto REPAIR_FAILED

echo.
echo [2/2] Checking the exact Python environment used by the app...
"%VENV_PY%" -c "import sys, imageio_ffmpeg, os; p=imageio_ffmpeg.get_ffmpeg_exe(); print('Python:',sys.executable); print('imageio_ffmpeg:',imageio_ffmpeg.__file__); print('FFmpeg:',p); assert os.path.isfile(p), 'FFmpeg executable not found'"
if errorlevel 1 goto REPAIR_FAILED

echo.
echo REPAIR SUCCESSFUL. Launching Reza AI Audio Separator...
if exist "%VENV_PYW%" (
  start "" "%VENV_PYW%" "%APP%"
) else (
  start "" "%VENV_PY%" "%APP%"
)
echo.
echo If another error appears, take a screenshot of the full message.
pause
exit /b 0

:REPAIR_FAILED
echo.
echo REPAIR FAILED. Check the pip error above and your internet connection.
echo No audio file has been changed.
pause
exit /b 1
