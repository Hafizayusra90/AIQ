@echo off
title AdaptIQ - Mobile Runner

echo =======================================================================
echo          AdaptIQ - Privacy-First Adaptive Learning Platform
echo                  Mobile & Device Deployment Launcher
echo =======================================================================
echo.

echo [1/2] Scanning for connected Mobile Devices and Emulators...
echo.
call flutter devices
echo.

echo =======================================================================
echo Choose an option:
echo [1] Run on default connected Android Device / Emulator
echo [2] Run in Chrome with Mobile Screen View (Device Emulation)
echo [3] Run on Windows Desktop
echo =======================================================================
set /p choice="Enter choice (1, 2, or 3): "

if "%choice%"=="1" (
    echo.
    echo Launching on connected mobile device...
    call flutter run
) else if "%choice%"=="2" (
    echo.
    echo Launching in Chrome (press F12 in Chrome and click Toggle Device Emulation for mobile screen)...
    call flutter run -d chrome
) else if "%choice%"=="3" (
    echo.
    echo Launching native Windows Desktop build...
    call flutter run -d windows
) else (
    echo Invalid choice. Defaulting to flutter run...
    call flutter run
)

pause
