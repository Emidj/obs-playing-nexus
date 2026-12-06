param([string]$Installer='work/r113-installer/OBS-Playing-NEXUS-Setup-1.1.3.exe',[string]$WorkRoot='work/r113-orphans')
$ErrorActionPreference='Stop';$workspace=(Resolve-Path "$PSScriptRoot/../..").Path;$root=[IO.Path]::GetFullPath((Join-Path $workspace $WorkRoot));if(-not $root.StartsWith((Join-Path $workspace 'work')+'\',[StringComparison]::OrdinalIgnoreCase) -or (Test-Path $root)){throw 'New isolated fixture required'}
New-Item -ItemType Directory $root|Out-Null
$checks=[Collections.Generic.List[string]]::new()
function Check($ok,$why){if(-not $ok){throw "FAIL $why"};$checks.Add("PASS $why")}
function Run($exe,$target,$remove,$log){$p=Start-Process (Resolve-Path $exe).Path -ArgumentList @($(if($remove){'/uninstall'}else{'/install'}),'/role','plugin','/target',('"'+$target+'"'),'/no-registry','/log',('"'+$log+'"')) -WindowStyle Hidden -PassThru;if(-not $p.WaitForExit(60000)){throw 'Timeout not PASS'};return $p.ExitCode}
$old="$workspace/outputs/OBS-Playing-NEXUS-Setup-1.1.0.exe"
foreach($v in @('33','32')){
 $target="$root/OBS-$v";New-Item -ItemType Directory "$target/bin/64bit" -Force|Out-Null;$runtime=if($v -eq '33'){'work/obs3301-pathfix/runtime'}else{'tests/obs32/32.2.2'};Copy-Item "$workspace/$runtime/bin/64bit/obs64.exe" "$target/bin/64bit/obs64.exe";[IO.File]::WriteAllText("$target/portable_mode.txt",'')
 $plugin=if($v -eq '33'){"$target/plugins/obs-playing-next"}else{$target};$setup=if($v -eq '33'){"$plugin/setup"}else{"$plugin/data/obs-plugins/obs-playing-next/setup"}
 Check ((Run $old $target $false "$root/old-$v.log") -eq 0) "OBS $v installs actual old official payload"
 $previous=Get-Content "$setup/state.json" -Raw|ConvertFrom-Json
 Remove-Item -LiteralPath "$setup/state.json"
 Check ((Run "$workspace/outputs/OBS-Playing-NEXUS-Setup-1.1.2.exe" $target $false "$root/repro-$v.log") -ne 0 -and (Get-Content "$root/repro-$v.log" -Raw).Contains('Destino ocupado')) "OBS $v reproduces 1.1.2 incomplete-install conflict"
 Check ((Run $Installer $target $false "$root/recover-$v.log") -eq 0) "OBS $v recovers complete official payload without state"
 $state=Get-Content "$setup/state.json" -Raw|ConvertFrom-Json
 foreach($file in $state.Files){if($file.Original){Check ((Get-FileHash (Join-Path $setup $file.Original)).Hash -eq $file.OriginalHash) "OBS $v verified recovery backup $($file.Path)"}}
 Check ((Run $Installer $target $true "$root/uninstall-$v.log") -eq 0) "OBS $v uninstalls recovered installation"
 foreach($file in $previous.Files){Check ((Get-FileHash (Join-Path $plugin $file.Path)).Hash -eq $file.Hash) "OBS $v restores original $($file.Path)"}
 $uninstaller="$setup/Uninstall.exe";$original=[IO.File]::ReadAllBytes($uninstaller);[IO.File]::WriteAllText($uninstaller,'unknown executable fixture')
 Check ((Run $Installer $target $false "$root/foreign-$v.log") -ne 0) "OBS $v rejects unrecognized orphan executable"
 Check ([IO.File]::ReadAllText($uninstaller) -eq 'unknown executable fixture') "OBS $v preserves unknown executable"
 [IO.File]::WriteAllBytes($uninstaller,$original)
}
$checks|Set-Content "$root/results.txt";@{Result='PASS';Checks=$checks.Count;InstallerSHA256=(Get-FileHash $Installer).Hash}|ConvertTo-Json|Set-Content "$workspace/outputs/release113-orphan-recovery.json"
"PASS incomplete-install recovery checks=$($checks.Count)"
