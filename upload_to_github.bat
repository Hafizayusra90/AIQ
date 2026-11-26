@echo off
title Upload AdaptIQ to GitHub (hafizayusra90/AIQ)
echo =======================================================================
echo          AdaptIQ - Pushing Project to GitHub Repository
echo =======================================================================
echo.

echo [1/3] Adding all files and staging changes...
git add .

echo [2/3] Checking Git commit...
git commit -m "AdaptIQ - Privacy-First Adaptive Learning Platform" 2>nul

echo [3/3] Pushing to GitHub (https://github.com/hafizayusra90/AIQ.git)...
git push -u origin main

if %ERRORLEVEL% EQU 0 (
    echo.
    echo =======================================================================
    echo  SUCCESS! Project successfully uploaded to:
    echo  https://github.com/hafizayusra90/AIQ
    echo =======================================================================
) else (
    echo.
    echo =======================================================================
    echo  Push failed! Please ensure you created the empty repository "AIQ" at:
    echo  https://github.com/new?name=AIQ
    echo =======================================================================
)

echo.
pause
