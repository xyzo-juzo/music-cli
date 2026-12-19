@echo off
setlocal
if defined WT_SESSION goto inline
if defined RADIO_NO_WT goto inline
where wt.exe >nul 2>nul
if errorlevel 1 goto inline
set "RADIO_DIR=%~dp0"
if "%RADIO_DIR:~-1%"=="\" set "RADIO_DIR=%RADIO_DIR:~0,-1%"
start "" wt.exe -w -1 new-tab -d "%RADIO_DIR%" powershell.exe -NoLogo -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0Radio.ps1" %*
if errorlevel 1 goto inline
exit /b 0
:inline
powershell.exe -NoLogo -NoProfile -STA -ExecutionPolicy Bypass -File "%~dp0Radio.ps1" %*
if errorlevel 1 pause
endlocal
