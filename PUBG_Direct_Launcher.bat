@echo off
setlocal EnableExtensions
chcp 65001 >nul

title PUBG Mobile - Direct Launcher
set "UI_PATH="
set "EMU_EXE="

rem Read GameLoop UI install path from common registry locations.
for %%K in (
  "HKCU\SOFTWARE\Tencent\MobileGamePC\UI"
  "HKLM\SOFTWARE\Tencent\MobileGamePC\UI"
  "HKLM\SOFTWARE\WOW6432Node\Tencent\MobileGamePC\UI"
) do (
  if not defined UI_PATH (
    for /f "tokens=2,*" %%A in ('reg query %%K /v InstallPath 2^>nul ^| findstr /i "InstallPath"') do set "UI_PATH=%%B"
  )
)

rem Check the registry path first, then common old GameLoop folders on C:-F:.
if defined UI_PATH if exist "%UI_PATH%\AndroidEmulatorEn.exe" set "EMU_EXE=%UI_PATH%\AndroidEmulatorEn.exe"
if not defined EMU_EXE if defined UI_PATH if exist "%UI_PATH%\AndroidEmulator.exe" set "EMU_EXE=%UI_PATH%\AndroidEmulator.exe"

for %%D in (C D E F) do (
  if not defined EMU_EXE if exist "%%D:\Program Files\TxGameAssistant\ui\AndroidEmulatorEn.exe" set "EMU_EXE=%%D:\Program Files\TxGameAssistant\ui\AndroidEmulatorEn.exe"
  if not defined EMU_EXE if exist "%%D:\Program Files (x86)\TxGameAssistant\ui\AndroidEmulatorEn.exe" set "EMU_EXE=%%D:\Program Files (x86)\TxGameAssistant\ui\AndroidEmulatorEn.exe"
  if not defined EMU_EXE if exist "%%D:\TxGameAssistant\ui\AndroidEmulatorEn.exe" set "EMU_EXE=%%D:\TxGameAssistant\ui\AndroidEmulatorEn.exe"
  if not defined EMU_EXE if exist "%%D:\Program Files\TxGameAssistant\ui\AndroidEmulator.exe" set "EMU_EXE=%%D:\Program Files\TxGameAssistant\ui\AndroidEmulator.exe"
  if not defined EMU_EXE if exist "%%D:\Program Files (x86)\TxGameAssistant\ui\AndroidEmulator.exe" set "EMU_EXE=%%D:\Program Files (x86)\TxGameAssistant\ui\AndroidEmulator.exe"
  if not defined EMU_EXE if exist "%%D:\TxGameAssistant\ui\AndroidEmulator.exe" set "EMU_EXE=%%D:\TxGameAssistant\ui\AndroidEmulator.exe"
)

if not defined EMU_EXE (
  echo GameLoop emulator file was not found.
  echo Open GameLoop once and check that PUBG Mobile is installed.
  echo If GameLoop is installed in a custom folder, this launcher needs its path.
  pause
  exit /b 1
)

rem Global PUBG Mobile package ID.
start "" "%EMU_EXE%" -cmd StartApk -param "" -startpkg com.tencent.ig -engine aow -vm 100
exit /b 0
