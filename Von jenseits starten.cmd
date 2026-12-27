@echo off
rem Startet eines der Schiffe, die von jenseits zurueckkamen. Eigener Spielstand, der richtige bleibt unberuehrt.
setlocal
set "SPIEL=%APPDATA%\craft-anything\engines\godot\Godot_v4.4.1-stable_win64.exe"
echo.
echo   1  Die Ebbe             (Tanker)
echo   2  Das Zwischenlager    (Containertraeger)
echo   3  Die Zugabe           (Bergungsschiff)
echo   4  Der junge Stein      (Geologieschiff)
echo   5  Das kleine Wetter    (Vermessungsboot)
echo.
choice /c 12345 /n /m "Welches Schiff? "
set "WAHL=%errorlevel%"
if "%WAHL%"=="0" exit /b
if "%WAHL%"=="1" set "ORT=tanker"
if "%WAHL%"=="2" set "ORT=traeger"
if "%WAHL%"=="3" set "ORT=bergung"
if "%WAHL%"=="4" set "ORT=geologe"
if "%WAHL%"=="5" set "ORT=vermesser"
start "" "%SPIEL%" --path "%~dp0." -- speicher=user://jenseits.res ort=%ORT%_jenseits
