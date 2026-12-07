@echo off
setlocal EnableExtensions EnableDelayedExpansion
chcp 65001 >nul
title Reza Game Tools - PUBG GameLoop FPS Helper

set "BACKUP_DIR=%~dp0PUBG_FPS_Backup"
set "GPU_KEY=HKCU\Software\Microsoft\DirectX\UserGpuPreferences"
set "POWER_FILE=%BACKUP_DIR%\PreviousPowerPlan.txt"
set "GPU_BACKUP=%BACKUP_DIR%\PreviousGpuPreferences.reg"
set "GPU_WAS_MISSING=%BACKUP_DIR%\GpuPreferencesDidNotExist.txt"
set "TARGETS=%BACKUP_DIR%\GameLoopGpuTargets.txt"
set "GPU_SAFE=1"

if not exist "%BACKUP_DIR%" md "%BACKUP_DIR%" >nul 2>&1

:MENU
cls
echo ============================================================
echo       REZA GAME TOOLS - PUBG / GAMELOOP FPS HELPER
echo ============================================================
echo.
echo PC profile: Core i5-4570 / 16 GB RAM / Radeon RX 580 8 GB
echo This tool changes safe Windows settings only.
echo It does NOT edit PUBG files, keymapping, or Android settings.
echo.
echo 1. Apply safe FPS profile
echo 2. Re-apply GameLoop process priority (run after opening PUBG)
echo 3. Restore previous Windows power plan and GPU preferences
echo 4. Create system / GameLoop diagnostic report
echo 5. Exit
echo.
choice /c 12345 /n /m "Select 1-5: "
if errorlevel 5 goto END
if errorlevel 4 goto DIAG
if errorlevel 3 goto RESTORE
if errorlevel 2 goto PRIORITY
if errorlevel 1 goto APPLY

:APPLY
cls
echo [1/4] Saving the original Windows power plan (only on first run)...
if not exist "%POWER_FILE%" (
  for /f "tokens=4" %%G in ('powercfg /getactivescheme 2^>nul') do set "OLD_PLAN=%%G"
  if defined OLD_PLAN echo !OLD_PLAN!>"%POWER_FILE%"
) else (
  echo Existing backup found; keeping the original power plan backup.
)

echo [2/4] Backing up original Windows GPU preferences (only on first run)...
if not exist "%GPU_BACKUP%" if not exist "%GPU_WAS_MISSING%" (
  reg query "%GPU_KEY%" >nul 2>&1
  if not errorlevel 1 (
    reg export "%GPU_KEY%" "%GPU_BACKUP%" /y >nul 2>&1
    if errorlevel 1 (
      echo WARNING: GPU preference backup failed. GPU preferences will not be changed.
      set "GPU_SAFE=0"
    )
  ) else (
    echo This key did not exist before this tool.>"%GPU_WAS_MISSING%"
  )
) else (
  echo Existing GPU preference backup found; keeping the original backup.
)
if exist "%TARGETS%" del "%TARGETS%" >nul 2>&1

echo [3/4] Switching Windows to the High performance power plan...
powercfg /setactive SCHEME_MIN
if errorlevel 1 (
  echo WARNING: Windows could not activate the High performance power plan.
) else (
  echo High performance power plan activated.
)

echo [4/4] Finding GameLoop renderers and selecting the high-performance GPU...
for %%D in ("%ProgramFiles%\TxGameAssistant" "%ProgramFiles(x86)%\TxGameAssistant") do (
  if exist "%%~D" (
    for /r "%%~D" %%F in (AndroidEmulatorEn.exe AndroidEmulatorEx.exe aow_exe.exe) do (
      if exist "%%~fF" call :SET_GPU "%%~fF"
    )
  )
)
if not exist "%TARGETS%" (
  echo No known GameLoop renderer executable was found under standard folders.
  echo GPU preference was not changed. The actual path may be custom.
) else (
  echo Windows high-performance GPU preference was set for detected GameLoop renderer files.
)

echo.
echo Applying temporary AboveNormal priority to running GameLoop renderer processes...
call :SET_PRIORITY

echo.
echo Done. Close and reopen GameLoop, then test PUBG in Training Ground.
echo If the emulator was not open, choose option 2 after launching PUBG.
echo This tool does not guarantee a specific FPS value.
echo.
pause
goto MENU

:SET_GPU
if "%GPU_SAFE%"=="0" exit /b 0
findstr /i /x /c:"%~1" "%TARGETS%" >nul 2>&1
if errorlevel 1 (
  >>"%TARGETS%" echo %~1
  reg add "%GPU_KEY%" /v "%~1" /t REG_SZ /d "GpuPreference=2;" /f >nul 2>&1
  if errorlevel 1 echo WARNING: Could not set GPU preference for %~1
)
exit /b 0

:PRIORITY
cls
echo Setting AboveNormal priority for running GameLoop renderer processes...
call :SET_PRIORITY
echo.
echo If PUBG was not open, launch it first and run option 2 again.
echo The priority returns to its normal default after the emulator process closes.
echo.
pause
goto MENU

:SET_PRIORITY
powershell -NoProfile -ExecutionPolicy Bypass -Command "$names=@('AndroidEmulatorEn','AndroidEmulatorEx','aow_exe'); $found=$false; foreach($n in $names){ Get-Process -Name $n -ErrorAction SilentlyContinue | ForEach-Object { try { $_.PriorityClass=[System.Diagnostics.ProcessPriorityClass]::AboveNormal; Write-Host ('Priority set: '+$_.ProcessName); $found=$true } catch { Write-Host ('Could not change priority: '+$_.ProcessName) } } }; if(-not $found){ Write-Host 'No known GameLoop renderer process is running. Open PUBG in GameLoop and retry.' }"
exit /b 0

:RESTORE
cls
echo Restoring the previous Windows power plan...
if exist "%POWER_FILE%" (
  set /p OLD_PLAN=<"%POWER_FILE%"
  if defined OLD_PLAN (
    powercfg /setactive !OLD_PLAN!
    if errorlevel 1 echo WARNING: The saved power plan is no longer available.
    if not errorlevel 1 echo Previous power plan restored.
  )
) else (
  echo No saved power-plan backup was found.
)

echo Restoring previous Windows GPU preferences...
if exist "%GPU_BACKUP%" (
  reg import "%GPU_BACKUP%" >nul 2>&1
  if errorlevel 1 (echo WARNING: Could not import the saved GPU preferences.) else echo Previous GPU preferences restored.
) else if exist "%GPU_WAS_MISSING%" (
  if exist "%TARGETS%" (
    for /f "usebackq delims=" %%P in ("%TARGETS%") do reg delete "%GPU_KEY%" /v "%%P" /f >nul 2>&1
  )
  echo This tool's GPU preference entries were removed; other GPU preferences were left alone.
) else (
  echo No saved GPU-preference backup was found; no registry change was made.
)
echo.
echo If GameLoop is still open, close it and start it again to clear temporary process priority.
echo.
pause
goto MENU

:DIAG
cls
echo Creating diagnostic report...
set "REPORT=%~dp0PUBG_GameLoop_FPS_Report.txt"
(
  echo Reza Game Tools - PUBG / GameLoop FPS Diagnostic
  echo Date: %DATE% %TIME%
  echo.
  echo --- CPU ---
  powershell -NoProfile -Command "Get-CimInstance Win32_Processor | Select-Object -ExpandProperty Name"
  echo.
  echo --- RAM ---
  powershell -NoProfile -Command "'{0:N1} GB total RAM' -f ((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory/1GB)"
  echo.
  echo --- GPU ---
  powershell -NoProfile -Command "Get-CimInstance Win32_VideoController | ForEach-Object { $_.Name }"
  echo.
  echo --- Active power plan ---
  powercfg /getactivescheme
  echo.
  echo --- GameLoop processes ---
  powershell -NoProfile -Command "Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.ProcessName -match 'AndroidEmulator|aow_exe|AppMarket|QMEmulator' } | Select-Object ProcessName,Id,PriorityClass"
  echo.
  echo --- Detected GameLoop renderer files ---
  if exist "%TARGETS%" type "%TARGETS%"
) >"%REPORT%" 2>&1
echo.
echo Report saved:
echo %REPORT%
echo Send this report if the GameLoop install path or renderer files were not detected.
echo.
start notepad.exe "%REPORT%"
pause
goto MENU

:END
endlocal
exit /b 0
