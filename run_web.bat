@echo off
setlocal enabledelayedexpansion
title AdaptIQ - Web & Local Network Server

echo =======================================================================
echo          AdaptIQ - Privacy-First Adaptive Learning Platform
echo            Launching Local Web Server for PC and Mobile
echo =======================================================================
echo.

:: Detect local IPv4 address
set "LOCAL_IP=127.0.0.1"
for /f "tokens=4" %%a in ('route print ^| findstr 0.0.0.0.*0.0.0.0') do (
    if not "%%a"=="0.0.0.0" (
        set "LOCAL_IP=%%a"
    )
)

echo [1/3] Detecting Local Wi-Fi / LAN IP Address...
echo       Your PC IP is: !LOCAL_IP!
echo.
echo [2/3] Access URLs:
echo       * PC Local Browser:   http://localhost:8080
echo       * Mobile Phone:       http://!LOCAL_IP!:8080
echo.
echo       (Apne mobile ko usi Wi-Fi se connect karein aur mobile browser
echo        Chrome/Safari mein http://!LOCAL_IP!:8080 open karein!)
echo.
echo [3/3] Starting Flutter Web Server on 0.0.0.0:8080...
echo.

:: Start Chrome automatically after a brief delay
start "" http://localhost:8080

:: Run Flutter on 0.0.0.0 to allow mobile access over Wi-Fi
call flutter run -d web-server --web-hostname 0.0.0.0 --web-port 8080

pause
