param([string]$Datei)
$root = Split-Path $PSScriptRoot
$g = Join-Path $env:APPDATA 'craft-anything\engines\godot\Godot_v4.4.1-stable_win64_console.exe'
$tmp = Join-Path $root ".tmp\$([IO.Path]::GetFileNameWithoutExtension($Datei))"
New-Item -ItemType Directory -Force $tmp | Out-Null
Set-Content (Join-Path $root '.tmp\.gdignore') ''
$env:APPDATA = $tmp; $env:LOCALAPPDATA = $tmp
& $g --headless --path $root -s tools/check.gd -- ($Datei -replace '\\','/')
exit $LASTEXITCODE
