@echo off
setlocal EnableExtensions
chcp 65001 >nul
title GameLoop TUpdate - Network Control

set "UPDATER=C:\Program Files\TxGameAssistant\AppMarket\GF186\TUpdate.exe"
set "RULEOUT=GameLoop_TUpdate_Block_OUT"
set "RULEIN=GameLoop_TUpdate_Block_IN"

net session >nul 2>&1
if not "%errorlevel%"=="0" (
  echo.
  echo Please right-click this file and choose Run as administrator.
  echo.
  pause
  exit /b 1
)

if not exist "%UPDATER%" (
  echo.
  echo ERROR: TUpdate.exe was not found at:
  echo %UPDATER%
  echo.
  echo Check whether GameLoop was installed in a different folder.
  pause
  exit /b 2
)

:MENU
cls
echo =====================================================
echo        GameLoop automatic updater network control
echo =====================================================
echo.
echo Detected updater:
echo %UPDATER%
echo.
echo 1. BLOCK TUpdate internet access
echo 2. REMOVE the block and allow TUpdate again
echo 3. Exit
echo.
choice /c 123 /n /m "Choose 1, 2 or 3: "
if errorlevel 3 goto END
if errorlevel 2 goto UNBLOCK
if errorlevel 1 goto BLOCK

:BLOCK
netsh advfirewall firewall delete rule name="%RULEOUT%" >nul 2>&1
netsh advfirewall firewall delete rule name="%RULEIN%" >nul 2>&1
netsh advfirewall firewall add rule name="%RULEOUT%" dir=out action=block program="%UPDATER%" enable=yes profile=any >nul
if errorlevel 1 (
  echo.
  echo ERROR: Could not create the outbound firewall rule.
  pause
  goto MENU
)
netsh advfirewall firewall add rule name="%RULEIN%" dir=in action=block program="%UPDATER%" enable=yes profile=any >nul
echo.
echo SUCCESS: Windows Firewall is blocking TUpdate network traffic.
echo GameLoop files and PUBG keymapping files were not changed.
echo NOTE: Other GameLoop components may still check for or download updates.
echo.
pause
goto MENU

:UNBLOCK
netsh advfirewall firewall delete rule name="%RULEOUT%" >nul 2>&1
netsh advfirewall firewall delete rule name="%RULEIN%" >nul 2>&1
echo.
echo TUpdate firewall block rules were removed.
echo TUpdate can connect again, subject to other firewall rules.
echo.
pause
goto MENU

:END
endlocal
exit /b 0
