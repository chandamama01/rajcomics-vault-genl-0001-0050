
@echo off
title Python HTTP Server

:: Set server port
set PORT=8000

:: Set folder to serve (current batch file directory)
cd /d "%~dp0"

echo ========================================
echo       Python HTTP Server
echo ========================================
echo.
echo Serving folder: %CD%
echo Server Port: %PORT%
echo.
echo Open in browser:
echo http://localhost:%PORT%
echo.
echo Press CTRL+C to stop the server.
echo ========================================
echo.

py -m http.server %PORT% --bind 0.0.0.0

pause
