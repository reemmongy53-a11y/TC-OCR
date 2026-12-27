
@echo off
title Run Flutter Web

cd /d "%~dp0"

call "C:\flutter_windows_3.50.3-stable\flutter\bin\flutter.bat" run -d chrome --web-port 5000

pause
