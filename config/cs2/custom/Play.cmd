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
echo CS2 is running. Leave this window open for automatic restore.
:exit_loop
timeout /t 2 /nobreak >nul
tasklist /FI "IMAGENAME eq cs2.exe" 2>NUL | find /I "cs2.exe" >NUL
if not errorlevel 1 goto :exit_loop
echo CS2 exited.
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

