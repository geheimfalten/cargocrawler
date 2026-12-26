@echo off
rem Beginnt von vorn. Der bisherige Spielstand bleibt als spielstand_alt.res liegen.
start "" "%APPDATA%\craft-anything\engines\godot\Godot_v4.4.1-stable_win64.exe" --path "%~dp0." -- neu
