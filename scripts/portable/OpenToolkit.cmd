@echo off
setlocal
set "BUNDLE=%~dp0"
if not defined REMIX_STUDIO_SETTINGS_DIR set "REMIX_STUDIO_SETTINGS_DIR=%BUNDLE%data\settings"
if not defined OPENREMIX_RUNTIME_PATH set "OPENREMIX_RUNTIME_PATH=%BUNDLE%runtime\openremix\remix.dll"
if not defined REMIX_RUNTIME_PATH set "REMIX_RUNTIME_PATH=%BUNDLE%runtime\remix-plus\d3d9.dll"
if not exist "%REMIX_STUDIO_SETTINGS_DIR%" mkdir "%REMIX_STUDIO_SETTINGS_DIR%" || (pause & exit /b 1)
rem Headless runs keep the console and return the exit code.
if /i "%~1"=="--headless" goto console
start "" "%BUNDLE%bin\OpenToolkit.exe" --path "%BUNDLE%app" %*
exit /b
:console
"%BUNDLE%bin\OpenToolkit.console.exe" --path "%BUNDLE%app" %*
exit /b %ERRORLEVEL%
