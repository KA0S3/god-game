@echo off
setlocal
set "GODOT=%~dp0.tools\godot\Godot_v4.8-stable_win64.exe"
if not exist "%GODOT%" (
    echo Open project.godot in Godot 4.8 Stable Standard and press F5.
    echo https://godotengine.org/download/archive/4.8-stable/
    pause
    exit /b 1
)
if not exist "%~dp0.godot\global_script_class_cache.cfg" (
    "%~dp0.tools\godot\Godot_v4.8-stable_win64_console.exe" --headless --editor --path "%~dp0." --import
    if errorlevel 1 exit /b 1
)
start "" "%GODOT%" --path "%~dp0."
