@echo off
setlocal DisableDelayedExpansion
set "BB_HOME=%~dp0"
(
"%SystemRoot%\System32\WindowsPowerShell\v1.0\powershell.exe" -NoProfile -STA -Command ^
 "$ErrorActionPreference='Stop';" ^
 "$docs=[Environment]::GetFolderPath('MyDocuments');" ^
 "$localized=-join [char[]](1044,1086,1082,1091,1084,1077,1085,1090,1099);" ^
 "$roots=@($env:BB_HOME,($env:USERPROFILE+'\OneDrive\'+$localized+'\GitHub\Backstreet-Band'),($docs+'\GitHub\Backstreet-Band'),($env:OneDrive+'\Documents\GitHub\Backstreet-Band'));" ^
 "$saved=Join-Path $env:LOCALAPPDATA 'Backstreet-Band-project.txt';" ^
 "if(Test-Path -LiteralPath $saved){$roots += [IO.File]::ReadAllText($saved)};" ^
 "$root=$roots | Where-Object { [IO.File]::Exists($_+'\project.godot') -and [IO.File]::Exists($_+'\Main.tscn') -and [IO.File]::ReadAllText($_+'\project.godot').Contains('Backstreet Band') } | Select-Object -First 1;" ^
 "if(!$root){" ^
 "  Add-Type -AssemblyName System.Windows.Forms;" ^
 "  $project=New-Object System.Windows.Forms.OpenFileDialog;" ^
 "  $project.Title='Select Backstreet Band project.godot';" ^
 "  $project.Filter='Godot project|project.godot';" ^
 "  if($project.ShowDialog() -ne 'OK'){exit 0};" ^
 "  $root=[IO.Path]::GetDirectoryName($project.FileName);" ^
 "  [IO.File]::WriteAllText($saved,$root);" ^
 "};" ^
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
 "$git=(Get-Command git.exe -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source;" ^
 "if(!$git){$git=Get-ChildItem -Path ($env:LOCALAPPDATA+'\GitHubDesktop\app-*\resources\app\git\cmd\git.exe') -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName};" ^
 "$updated=$false;" ^
 "if($git -and (Test-Path -LiteralPath ($root+'\.git'))){" ^
 "  $origin=& $git -C $root remote get-url origin;" ^
 "  $branch=& $git -C $root branch --show-current;" ^
 "  $changes=& $git -C $root status --porcelain;" ^
 "  if($LASTEXITCODE -eq 0 -and !$changes -and $branch -eq 'main' -and $origin -match '^(https://github\.com/|git@github\.com:)g34113925-hue/Backstreet-Band(\.git)?/?$'){" ^
 "    $env:GIT_TERMINAL_PROMPT='0';" ^
 "    & $git -C $root -c credential.interactive=false pull --no-rebase --ff-only --no-autostash origin main;" ^
 "    $updated=($LASTEXITCODE -eq 0);" ^
 "  };" ^
 "};" ^
 "if(!$updated){Write-Warning 'Update skipped. Playing local files. Check GitHub Desktop.'; Start-Sleep -Seconds 2};" ^
 "Start-Process -FilePath $exe -WorkingDirectory $root -ArgumentList '--editor --path . Main.tscn -- --bb-play';" ^
 "[IO.File]::WriteAllText($cache,$exe)"
if errorlevel 1 pause
exit /b
)
