@echo off
rem Creates modular_pathology\<name>\ from the "example" template and includes it in modular_pathology.dme.
cd /d "%~dp0"
set /p moduleName="Modpack name (folder, lowercase_with_underscores): "
set "moduleName=%moduleName: =_%"
if exist "%moduleName%" (
	echo Folder "%moduleName%" already exists.
	pause
	exit /b 1
)

xcopy "example" "%moduleName%" /s /i /q >nul
ren "%moduleName%\_example.dm" "_%moduleName%.dm"
ren "%moduleName%\_example.dme" "_%moduleName%.dme"
ren "%moduleName%\code\example.dm" "%moduleName%.dm"

Powershell -NoProfile -Command ^
	"$n = '%moduleName%';" ^
	"foreach ($f in @(\"$n\_$n.dm\", \"$n\_$n.dme\", \"$n\code\$n.dm\")) {" ^
	"  $t = [IO.File]::ReadAllText($f) -replace 'Example modpack', $n -replace 'example', $n -replace '\"author\"', ('\"' + $env:USERNAME + '\"');" ^
	"  [IO.File]::WriteAllText($f, $t.Replace(\"`r`n\", \"`n\")) };" ^
	"$dme = 'modular_pathology.dme';" ^
	"$lines = [IO.File]::ReadAllLines($dme);" ^
	"$start = [Array]::IndexOf($lines, '// --- MODULES START --- //');" ^
	"$end = [Array]::IndexOf($lines, '// --- MODULES END --- //');" ^
	"if ($start -lt 0 -or $end -lt 0) { Write-Host 'Error: MODULES START/END markers not found'; exit 1 }" ^
	"$mods = @($lines[($start + 1)..($end - 1)] | Where-Object { $_ }) + \"#include `\"$n/_$n.dme`\"\" | Sort-Object -Unique;" ^
	"$out = @($lines[0..$start]) + $mods + @($lines[$end..($lines.Length - 1)]);" ^
	"[IO.File]::WriteAllText($dme, ($out -join \"`n\") + \"`n\")"

echo Created modular_pathology\%moduleName%. Set desc/author in _%moduleName%.dm.
pause
