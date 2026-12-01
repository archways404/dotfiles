@echo off
setlocal
title Check CS2 Stretched Setup

set "QRES=%~dp0QRes.exe"

if not exist "%QRES%" (
    echo QRes.exe is missing from this folder.
    pause
    exit /b 1
)

echo QRes found:
echo %QRES%
echo.
echo Current primary-display mode:
"%QRES%" /S
set "RESULT=%ERRORLEVEL%"

echo.
if "%RESULT%"=="0" (
    echo Setup looks good. Nothing was changed.
) else (
    echo QRes failed with error code %RESULT%.
)
pause
exit /b %RESULT%

