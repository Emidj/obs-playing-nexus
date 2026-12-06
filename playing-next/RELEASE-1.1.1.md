# OBS Playing NEXUS 1.1.1 — installer path fix

2026-11-03. Windows x64. Installer maintenance update; native plugin and stable
Companion payloads are unchanged from the validated 1.1.0 release.

The single EXE now explicitly targets .NET Framework 4.8, so the runtime selects
modern path handling before the entry point and before cached System.IO switches.
The existing runtime switches and longPathAware manifest remain enabled.
No Windows long-path registry policy is changed. The relocated uninstaller carries
the same framework metadata; no external configuration file is required.

Verified baseline: the original 1.1.0 EXE throws PathTooLongException at the same
long Unicode portable destination where 1.1.1 installs and reinstalls successfully.
Backups reach 370 characters. Modified registered files are preserved/refused;
self-uninstall removes owned files and keeps unrelated files and backups.
The dedicated regression script is installer/test-long-paths.ps1 (PowerShell 7).
It uses an isolated OBS 33.0.1 executable fixture, not the habitual installation.

The exact native plugin was installed in official portable OBS 33.0.1; normal
module discovery, visible RAW frames, lifecycle, normal exit and uninstall passed.
No new Rekordbox live-reader compatibility has been certified by this installer fix.

Microsoft reference:
https://github.com/microsoft/dotnet/blob/main/Documentation/compatibility/long-path-support.md
