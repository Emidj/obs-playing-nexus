param([string]$Installer='work/release111-pathfix/OBS-Playing-NEXUS-Setup-1.1.1.exe',[string]$PreviousInstaller='outputs/OBS-Playing-NEXUS-Setup-1.1.0.exe',[string]$WorkRoot='work/installer-path-tests-20261103')
$ErrorActionPreference='Stop'
$workspace=(Resolve-Path "$PSScriptRoot/../..").Path
$fixture=[IO.Path]::GetFullPath((Join-Path $workspace $WorkRoot))
if(-not $fixture.StartsWith((Join-Path $workspace 'work')+'\',[StringComparison]::OrdinalIgnoreCase) -or (Test-Path $fixture)){throw 'New fixture under work required'}
$target=Join-Path $fixture ('portable-ñ-'*9)
New-Item -ItemType Directory "$target/bin/64bit" -Force|Out-Null
Copy-Item (Join-Path $workspace 'work/obs3301-pathfix/runtime/bin/64bit/obs64.exe') "$target/bin/64bit/obs64.exe"
[IO.File]::WriteAllText("$target/portable_mode.txt",'')
$checks=[Collections.Generic.List[string]]::new()
function Check($value,$why){if(-not $value){throw "FAIL $why"};$checks.Add("PASS $why")}
function Run($exe,$remove,$log){$args=@($(if($remove){'/uninstall'}else{'/install'}),'/role','plugin','/target',('"'+$target+'"'),'/no-registry','/log',('"'+$log+'"'));$p=Start-Process (Resolve-Path $exe).Path -ArgumentList $args -WindowStyle Hidden -PassThru;if(-not $p.WaitForExit(60000)){throw 'Installer timeout, not PASS'};return $p.ExitCode}
$code=Run $PreviousInstaller $false "$fixture/previous-error.txt"
Check ($code -ne 0 -and (Get-Content "$fixture/previous-error.txt" -Raw).Contains('PathTooLongException')) '1.1.0 reproduces PathTooLongException on same target'
Check ((Run $Installer $false "$fixture/fixed-error.txt") -eq 0) 'corrected installer succeeds on unchanged long Unicode target'
$root="$target/plugins/obs-playing-next";$state="$root/setup/state.json"
$record=Get-Content $state -Raw|ConvertFrom-Json
foreach($file in $record.Files){Check ((Get-FileHash (Join-Path $root $file.Path)).Hash -eq $file.Hash) ('installed hash '+$file.Path)}
[IO.File]::WriteAllText("$root/user-keep.txt",'preserve unrelated file')
Check ((Run $Installer $false "$fixture/reinstall-error.txt") -eq 0) 'long-path reinstall succeeds'
$long=@(Get-ChildItem "$root/setup/backups" -Recurse -File|Where-Object {$_.FullName.Length -gt 260})
Check ($long.Count -gt 0) 'verified backups actually exceed 260 characters'
$dll="$root/obs-playing-next.dll";$before=[IO.File]::ReadAllBytes($dll);$stateHash=(Get-FileHash $state).Hash
[IO.File]::WriteAllText($dll,'modified file fixture')
Check ((Run $Installer $false "$fixture/modified-error.txt") -ne 0) 'modified registered module refuses overwrite on long path'
Check ((Get-FileHash $state).Hash -eq $stateHash -and [IO.File]::ReadAllText($dll) -eq 'modified file fixture') 'refusal preserves modified module and state'
[IO.File]::WriteAllBytes($dll,$before)
Check ((Run "$root/setup/Uninstall.exe" $true "$fixture/uninstall-error.txt") -eq 0) 'installed uninstaller bootstrap exits normally on long Unicode path'
$deadline=[DateTime]::UtcNow.AddSeconds(20)
while((Test-Path $state) -and [DateTime]::UtcNow -lt $deadline){Start-Sleep -Milliseconds 100}
Check (-not (Test-Path $state) -and -not (Test-Path $dll)) 'relocated long-path uninstaller removes owned module/state'
Check (Test-Path "$root/user-keep.txt") 'uninstall preserves unrelated file'
Check ((Get-ChildItem "$root/setup/backups" -Recurse -File).Count -gt 0) 'uninstall preserves recoverable backups'
$checks|Set-Content "$fixture/results.txt"
@{Checks=$checks.Count;ObsVersion='33.0.1';InstallerSHA256=(Get-FileHash $Installer).Hash;TargetLength=$target.Length;LongestBackup=($long|ForEach-Object {$_.FullName.Length}|Measure-Object -Maximum).Maximum;Result='PASS'}|ConvertTo-Json|Set-Content ("$workspace/outputs/release"+([Diagnostics.FileVersionInfo]::GetVersionInfo((Resolve-Path $Installer).Path).FileVersion.Split('.')[0..2] -join '')+"-long-paths.json")
"PASS long-path installer checks=$($checks.Count)"
