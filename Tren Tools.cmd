@echo off
setlocal
cd /d "%~dp0"
set "engine=%USERPROFILE%\Downloads\Godot_v4.8-stable_win64.exe\Godot_v4.8-stable_win64.exe"
if defined GODOT_EXE set "engine=%GODOT_EXE%"
if not exist "%engine%" for %%G in (godot.exe) do set "engine=%%~$PATH:G"
if not exist "%engine%" (
  echo Set GODOT_EXE to the path to Godot 4.8 or add godot.exe to PATH.
  pause
  exit /b 1
)
title Tren Fighters - Development
if /I "%~1"=="studio" goto studio
if /I "%~1"=="map" goto map
echo.
echo    TREN FIGHTERS    /    DEVELOPMENT
echo.
echo    1    Character Studio
echo    2    Muscle Beach Map Preview
echo.
choice /C 12 /N /M "   Open tool [1/2] "
if errorlevel 2 goto map
:studio
start "" "%engine%" --path . --windowed --resolution 1280x720 res://tests/character_studio.tscn
exit /b
:map
start "" "%engine%" --path . --windowed --resolution 1280x720 res://tests/map_preview.tscn
