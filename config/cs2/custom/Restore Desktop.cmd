@echo off
setlocal
title Restore Desktop

set "QRES=%~dp0QRes.exe"

if not exist "%QRES%" (
    echo QRes.exe is missing from this folder.
    pause
    exit /b 1
)

echo Restoring 2560x1440 at 360 Hz...
"%QRES%" /x:2560 /y:1440 /r:360
set "RESULT=%ERRORLEVEL%"

echo.
if "%RESULT%"=="0" (
    echo Desktop restored to 2560x1440 at 360 Hz.
) else (
    echo Restore failed with error code %RESULT%.
)
pause
exit /b %RESULT%

