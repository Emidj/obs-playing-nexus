param([string]$Installer,[string]$WorkRoot,[switch]$ExpectRejection,[string]$PreviousInstaller='outputs/OBS-Playing-NEXUS-Setup-1.1.4.exe')
$ErrorActionPreference='Stop'
$workspace=(Resolve-Path "$PSScriptRoot/../..").Path
$root=[IO.Path]::GetFullPath((Join-Path $workspace $WorkRoot))
if(-not $root.StartsWith((Join-Path $workspace 'work')+'\',[StringComparison]::OrdinalIgnoreCase) -or (Test-Path $root)){throw 'New work fixture required'}
New-Item -ItemType Directory $root|Out-Null
$flags=[Reflection.BindingFlags]'NonPublic,Static'
$old=[Reflection.Assembly]::LoadFrom((Resolve-Path $PreviousInstaller).Path)
$new=[Reflection.Assembly]::LoadFrom((Resolve-Path $Installer).Path)
$common=Join-Path $root 'ProgramData/obs-studio/plugins'
foreach($a in @($old,$new)){$a.GetType('ModernInstaller').GetField('CommonRoot',$flags).SetValue($null,$common)}
function Call($a,$method,[object[]]$values){[object[]]$argsCopy=$values.Clone();for($i=0;$i -lt $argsCopy.Length;$i++){$argsCopy[$i]=$values[$i].PSObject.BaseObject};$a.GetType('Engine').GetMethod($method,$flags).Invoke($null,$argsCopy)}
$checks=0
foreach($layout in @('modern-standard','modern-portable','legacy','companion')){
 $obs=Join-Path $root $layout;$role=if($layout -eq 'companion'){'companion'}else{'plugin'}
 New-Item -ItemType Directory $obs -Force|Out-Null
 if($role -eq 'plugin'){
  New-Item -ItemType Directory "$obs/bin/64bit" -Force|Out-Null
  $runtime=if($layout -eq 'legacy'){'tests/obs32/32.2.2'}else{'work/obs3301-pathfix/runtime'}
  Copy-Item "$runtime/bin/64bit/obs64.exe" "$obs/bin/64bit/obs64.exe"
  if($layout -eq 'modern-portable'){[IO.File]::WriteAllText("$obs/portable_mode.txt",'')}
 }
 Call $old Install @($role,$obs,$false,0)|Out-Null
 $payload=if($layout -eq 'modern-standard'){Join-Path $common 'obs-playing-next'}elseif($layout -eq 'modern-portable'){Join-Path $obs 'plugins/obs-playing-next'}else{$obs}
 $state=if($layout.StartsWith('modern')){Join-Path $payload 'setup/state.json'}elseif($role -eq 'companion'){Join-Path $obs 'setup/state.json'}else{Join-Path $obs 'data/obs-plugins/obs-playing-next/setup/state.json'}
 $before=(Get-FileHash $state).Hash
 [IO.File]::WriteAllText((Join-Path $payload 'foreign.txt'),'keep me')
 $rejected=$false
 try{Call $new Install @($role,$obs,$false,0)|Out-Null}catch{if(-not $ExpectRejection){throw};$rejected=$true}
 if($ExpectRejection){if($layout.StartsWith('modern') -or $layout -eq 'legacy'){if(-not $rejected -or (Get-FileHash $state).Hash -ne $before){throw 'Expected untouched invalid-record reproduction'}};"REPRODUCED $layout rejection=$rejected";continue}
 $record=Get-Content $state -Raw|ConvertFrom-Json
 if($record.Version -ne $new.GetType('Engine').GetField('Version',$flags).GetRawConstantValue()){throw 'Upgrade version mismatch'}
 foreach($f in $record.Files){if((Get-FileHash (Join-Path $payload $f.Path)).Hash -ne $f.Hash){throw 'Upgrade payload mismatch'}}
 $checks++
 Call $new Install @($role,$obs,$false,0)|Out-Null;$checks++
 Call $new Uninstall @($role,$obs,$false)|Out-Null
 if(Test-Path $state){throw 'State remained after uninstall'}
 if([IO.File]::ReadAllText((Join-Path $payload 'foreign.txt')) -ne 'keep me'){throw 'Foreign file changed'}
 $checks++;"PASS $layout upgrade/reinstall/uninstall/foreign preservation"
}
"PASS checks=$checks"
