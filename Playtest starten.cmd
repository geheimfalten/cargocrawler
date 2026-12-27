@echo off
rem Startet eine Etappe aus PLAYTEST.md. Benutzt einen eigenen Spielstand, der richtige bleibt unberuehrt.
setlocal
set "SPIEL=%APPDATA%\craft-anything\engines\godot\Godot_v4.4.1-stable_win64.exe"
set "STAND=speicher=user://playtest.res"
echo.
echo   1  Bewegungsparcours mit allen drei Figuren
echo   2  Schneidpruefstand im Wrack der Anselm Frey
echo   3  Beim Kraemer: Papiere und Preise
echo   4  Container bergen am Containerzug
echo   5  Auftrag eines Haendlers
echo   6  Raetselschiff
echo   7  Abbaustation
echo   8  Bordgeraete und Kabelschiesser in der Modulmesse
echo   9  Werftschiff
echo   W  Weiterspielen, wo der Playtest zuletzt war
echo.
choice /c 123456789W /n /m "Welche Etappe? "
set "WAHL=%errorlevel%"
if "%WAHL%"=="0" exit /b
if "%WAHL%"=="1" start "" "%SPIEL%" --path "%~dp0." res://parcours/parcours.tscn
if "%WAHL%"=="1" exit /b
if "%WAHL%"=="2" set "ARGS=neu"
if "%WAHL%"=="3" set "ARGS=neu ort=kraemer"
if "%WAHL%"=="4" set "ARGS=neu ort=4 bei=zug"
if "%WAHL%"=="5" set "ARGS=neu"
if "%WAHL%"=="6" set "ARGS=neu ort=raetsel"
if "%WAHL%"=="7" set "ARGS=neu ort=abbau"
if "%WAHL%"=="8" set "ARGS=neu ort=pruefschiff plan=messe"
if "%WAHL%"=="9" set "ARGS=neu ort=werftschiff"
if "%WAHL%"=="10" set "ARGS="
start "" "%SPIEL%" --path "%~dp0." -- %STAND% %ARGS%
