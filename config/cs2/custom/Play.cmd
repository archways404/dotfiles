@echo off
setlocal EnableExtensions EnableDelayedExpansion
title CS2 Stretched Launcher

set "QRES=%~dp0QRes.exe"

if not exist "%QRES%" (
    echo QRes.exe is missing from this folder.
    pause
    exit /b 1
)

tasklist /FI "IMAGENAME eq cs2.exe" 2>NUL | find /I "cs2.exe" >NUL
if not errorlevel 1 (
    echo CS2 is already running. Close it before using this launcher.
    pause
    exit /b 1
)

echo Switching to 1440x1080 at 360 Hz...
"%QRES%" /x:1440 /y:1080 /r:360
if errorlevel 1 goto :switch_failed

set "PREVIOUS_PLAN="
for /f "tokens=4" %%G in ('powercfg /getactivescheme') do set "PREVIOUS_PLAN=%%G"
echo Launching CS2 through Steam...
start "" "steam://rungameid/730"

echo Waiting for CS2 to start...
set /a WAITED=0
:wait_for_start
tasklist /FI "IMAGENAME eq cs2.exe" 2>NUL | find /I "cs2.exe" >NUL
if not errorlevel 1 goto :wait_for_exit
timeout /t 1 /nobreak >nul
set /a WAITED+=1
if !WAITED! GEQ 180 goto :launch_timeout
goto :wait_for_start

:wait_for_exit
rem Let Steam and Process Lasso finish applying their launch settings.
timeout /t 5 /nobreak >nul
powershell.exe -NoProfile -NonInteractive -Command "$ErrorActionPreference='Stop'; $p=Get-Process cs2; if ([Environment]::ProcessorCount -ne 16) { Write-Warning 'Skipping SMT profile: expected 16 logical CPUs'; exit 1 }; $p.ProcessorAffinity=[IntPtr]0x5558; $p.Refresh(); if ($p.ProcessorAffinity.ToInt64() -ne 0x5558) { exit 1 }; Write-Host 'CS2 affinity 0x5558'; Get-Process -Name Elgato.WaveLink -ErrorAction SilentlyContinue | ForEach-Object { $_.ProcessorAffinity=[IntPtr]1 }; exit 0"
if errorlevel 1 echo Could not fully apply gaming affinity.
if defined PREVIOUS_PLAN powercfg /setactive SCHEME_MIN
powercfg /getactivescheme
echo CS2 is running. Leave this window open for automatic restore.
:exit_loop
timeout /t 2 /nobreak >nul
tasklist /FI "IMAGENAME eq cs2.exe" 2>NUL | find /I "cs2.exe" >NUL
if not errorlevel 1 goto :exit_loop
echo CS2 exited.
rem Respect manual plan changes during play.
if defined PREVIOUS_PLAN (
    powercfg /getactivescheme | find /i "8c5e7fda-e8bf-4a96-9a85-a6e23a8c635c" >nul
    if not errorlevel 1 powercfg /setactive "!PREVIOUS_PLAN!"
)
goto :restore

:launch_timeout
echo CS2 did not start within 180 seconds.
set "FAILED=1"
goto :restore

:switch_failed
echo QRes could not switch to 1440x1080 at 360 Hz.
pause
exit /b 1

:restore
echo Restoring 2560x1440 at 360 Hz...
"%QRES%" /x:2560 /y:1440 /r:360
if errorlevel 1 (
    echo Automatic restore failed. Double-click Restore Desktop.cmd.
    pause
    exit /b 1
)

if defined FAILED (
    pause
    exit /b 1
)

echo Desktop restored.
exit /b 0

