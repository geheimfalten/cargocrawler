@echo off
rem Startet eine Etappe aus PLAYTEST.md. Benutzt einen eigenen Spielstand, der richtige bleibt unberuehrt.
setlocal
set "SPIEL=%APPDATA%\craft-anything\engines\godot\Godot_v4.4.1-stable_win64.exe"
set "STAND=speicher=user://playtest.res"
echo.
echo   1  Von vorn, im Wrack der Anselm Frey
echo   2  Beim Kraemer: Papiere und Preise
echo   3  Raetselschiff
echo   4  Abbaustation
echo   5  Weiterspielen, wo der Playtest zuletzt war
echo.
choice /c 12345 /n /m "Welche Etappe? "
set "WAHL=%errorlevel%"
if "%WAHL%"=="0" exit /b
if "%WAHL%"=="1" set "ARGS=neu"
if "%WAHL%"=="2" set "ARGS=neu ort=kraemer"
if "%WAHL%"=="3" set "ARGS=neu ort=raetsel"
if "%WAHL%"=="4" set "ARGS=neu ort=abbau"
if "%WAHL%"=="5" set "ARGS="
start "" "%SPIEL%" --path "%~dp0." -- %STAND% %ARGS%
