@echo off
setlocal DisableDelayedExpansion
pushd "%~dp0" || exit /b 1
if not exist "project.godot" (
  echo Extract the entire project first. Keep this file next to project.godot.
  pause
  exit /b 1
)
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -STA -Command ^
 "$ErrorActionPreference='Stop';" ^
 "$cache=Join-Path $env:LOCALAPPDATA 'Backstreet-Band-Godot4.txt';" ^
 "$exe=if(Test-Path -LiteralPath $cache){[IO.File]::ReadAllText($cache)};" ^
 "if(!$exe -or !(Test-Path -LiteralPath $exe -PathType Leaf)){" ^
 "  $exe=(Get-Command godot4.exe,godot.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source;" ^
 "  if(!$exe){" ^
 "    Add-Type -AssemblyName System.Windows.Forms;" ^
 "    $dialog=New-Object System.Windows.Forms.OpenFileDialog;" ^
 "    $dialog.Title='Backstreet Band - Select Godot 4 editor (.exe)';" ^
 "    $dialog.Filter='Godot 4 (Godot*.exe)|Godot*.exe|Applications (*.exe)|*.exe';" ^
 "    if($dialog.ShowDialog() -ne 'OK'){exit 0};" ^
 "    $exe=$dialog.FileName;" ^
 "  };" ^
 "};" ^
 "Start-Process -FilePath $exe -WorkingDirectory (Get-Location).Path -ArgumentList '--editor --path .';" ^
 "[IO.File]::WriteAllText($cache,$exe)"
if errorlevel 1 (
  echo Open project.godot using Godot 4 Import.
  pause
  exit /b 1
)
popd
