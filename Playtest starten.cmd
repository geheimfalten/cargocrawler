@echo off
rem Startet eine Etappe aus PLAYTEST.md. Benutzt einen eigenen Spielstand, der richtige bleibt unberuehrt.
setlocal
set "SPIEL=%APPDATA%\craft-anything\engines\godot\Godot_v4.4.1-stable_win64.exe"
set "STAND=speicher=user://playtest.res"
echo.
echo   1  Schneidpruefstand im Wrack der Anselm Frey
echo   2  Beim Kraemer: Papiere und Preise
echo   3  Container bergen am Containerzug
echo   4  Auftrag eines Haendlers
echo   5  Raetselschiff
echo   6  Abbaustation
echo   7  Weiterspielen, wo der Playtest zuletzt war
echo.
choice /c 1234567 /n /m "Welche Etappe? "
set "WAHL=%errorlevel%"
if "%WAHL%"=="0" exit /b
if "%WAHL%"=="1" set "ARGS=neu"
if "%WAHL%"=="2" set "ARGS=neu ort=kraemer"
if "%WAHL%"=="3" set "ARGS=neu ort=4 bei=zug"
if "%WAHL%"=="4" set "ARGS=neu"
if "%WAHL%"=="5" set "ARGS=neu ort=raetsel"
if "%WAHL%"=="6" set "ARGS=neu ort=abbau"
if "%WAHL%"=="7" set "ARGS="
start "" "%SPIEL%" --path "%~dp0." -- %STAND% %ARGS%
