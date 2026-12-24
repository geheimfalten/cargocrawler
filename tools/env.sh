export GODOT="$APPDATA/craft-anything/engines/godot/Godot_v4.4.1-stable_win64_console.exe"
# Die Codex-App aktualisiert sich selbst, deshalb steht ihr Ordner nicht fest
cxpath() {
	local d
	d=$(powershell.exe -NoProfile -Command "(Get-AppxPackage -Name OpenAI.Codex | Sort-Object Version | Select-Object -Last 1).InstallLocation" | tr -d '\r\n')
	CXR="$(cygpath -u "$d")/app/resources"
	export PATH="$CXR:$CXR/cua_node/bin:$PATH"
}
