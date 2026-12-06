param([string]$OutputRoot='work/phase27-native-rc',[string]$BuildRoot='work/core-phase08h-build',[string]$Qt66Root='')
$ErrorActionPreference='Stop'
$workspace=(Resolve-Path (Join-Path $PSScriptRoot '../..')).Path
$out=[IO.Path]::GetFullPath((Join-Path $workspace $OutputRoot))
if(-not $out.StartsWith((Join-Path $workspace 'work')+'\',[StringComparison]::OrdinalIgnoreCase) -or (Test-Path -LiteralPath $out)){throw 'New output under work required'}
New-Item -ItemType Directory -Path $out | Out-Null
function Payload($from,$relative){$to=Join-Path $out $relative;New-Item -ItemType Directory -Path (Split-Path $to) -Force | Out-Null;Copy-Item -LiteralPath $from -Destination $to}
$bin='obs-plugins/64bit'
Payload (Join-Path $workspace ($BuildRoot+'/RelWithDebInfo/obs-playing-next.dll')) "$bin/obs-playing-next.dll"
Payload (Join-Path $workspace 'obs-playing/obs-playing-db.dll') "$bin/obs-playing-db.dll"
$qt='C:/Users/emidj/Desktop/OBS Twitch alerts/OBS Twitch Overlays/.deps/obs-deps-qt6-2025-07-11-x64'
Payload "$qt/plugins/tls/qschannelbackend.dll" "$bin/playing-qt-plugins/tls/qschannelbackend.dll"
if($Qt66Root){Payload (Join-Path (Resolve-Path $Qt66Root).Path 'plugins/tls/qschannelbackend.dll') 'compat/qt66/qschannelbackend.dll'}
foreach($license in (Get-ChildItem (Join-Path $PSScriptRoot 'qt66-licenses') -File)){Payload $license.FullName ('docs/qt-licenses/'+$license.Name)}
foreach($file in @('LICENSE','THIRD-PARTY-NOTICES.txt','playing-next/THIRD-PARTY-NOTICES.md','playing-next/COMPATIBILITY.md','playing-next/HARDENING.md','playing-next/TRAKTOR.md','playing-next/RELEASE-1.0.0.md','playing-next/RELEASE-1.0.1.md','playing-next/RELEASE-1.1.0.md','playing-next/RELEASE-1.1.4.md','playing-next/RELEASE-1.1.5.md','playing-next/RELEASE-1.2.0.md','playing-next/RELEASE-1.2.1.md','playing-next/OBS-31-33-STUDY.md','playing-next/NOW-PLAYING-BRIDGE.md')){Payload (Join-Path $workspace $file) ('docs/'+(Split-Path $file -Leaf))}
foreach($name in @('README.md','README.html','README.en.md','README.en.html')){Payload (Join-Path $workspace "playing-next/docs/companion/$name") "docs/companion/$name"}
foreach($image in (Get-ChildItem (Join-Path $workspace 'playing-next/docs/companion/imagenes') -File)){Payload $image.FullName ('docs/companion/imagenes/'+$image.Name)}
Copy-Item -LiteralPath (Join-Path $workspace 'playing-next') -Destination (Join-Path $out 'source/playing-next') -Recurse
$shared='C:/Users/emidj/Desktop/OBS Twitch alerts/OBS Twitch Overlays'
foreach($lock in @('sources.lock.json','renderer.lock.json')){
 foreach($entry in (Get-Content (Join-Path $workspace "playing-next/tests/visual-audit/$lock") -Raw|ConvertFrom-Json)){
 $from=Join-Path $shared $entry.path
 if((Get-FileHash -LiteralPath $from).Hash -ne $entry.sha256){throw "Shared hash mismatch $($entry.path)"}
 Payload $from ('source/shared/'+$entry.path)
 }
}
foreach($file in (Get-ChildItem -LiteralPath $shared -File | Where-Object Name -Match '^(LICENSE|COPYING)')){Payload $file.FullName ('source/shared/'+$file.Name)}
@'
OBS Playing NEXUS 1.2.1 â€” Windows x64 / OBS 31.x / 32.x / 33.x.
No es instalador. Payload plugin: obs-plugins/64bit; no incluye Qt de OBS.
Companion separado en PC DJ; fuente nativa en PC streaming.
Conservar versiones previas y configuraciÃ³n. No copiar herramientas de prueba.
Consulte docs/RELEASE-1.2.1.md para pruebas realizadas y seguimiento posterior.
El cierre estable no certifica todas las versiones, equipos ni redes.
CÃ³digo combinado del renderer GPL-2.0-or-later; cÃ³digo propio MIT.
Fuentes Playing y motor auditado incluidas. Qt/licencias/receta se suministran
junto al paquete Companion asociado. Libobs/Qt SDK del OBS elegido para rebuild.
CMake: PLAYING_BUILD_OBS_SOURCE=ON, PLAYING_BUILD_SHARED_VISUAL=ON,
PLAYING_SHARED_ROOT=<source/shared>, libobs_DIR y Qt6_DIR explÃ­citos.
PLAYING_SOURCE_TEST_HOOKS=OFF. Consulte source/playing-next/README.md.
'@ | Set-Content (Join-Path $out 'LEEME.txt') -Encoding utf8
$rows=Get-ChildItem $out -Recurse -File|ForEach-Object{[pscustomobject]@{Path=$_.FullName.Substring($out.Length+1);Bytes=$_.Length;SHA256=(Get-FileHash $_.FullName).Hash}}
$rows|Sort-Object Path|Export-Csv (Join-Path $out 'SHA256SUMS.csv') -NoTypeInformation
Compress-Archive -Path "$out/*" -DestinationPath ($out+'.zip')
Get-FileHash ($out+'.zip')
