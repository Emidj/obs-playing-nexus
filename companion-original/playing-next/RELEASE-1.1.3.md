# OBS Playing NEXUS 1.1.3 — interrupted-install recovery

2026-11-03. Installer maintenance only. Native plugin and Companion unchanged.
Retains the .NET 4.8 long-path correction and orphaned generated-guide recovery.

When setup/state.json is missing, existing official payload files and uninstallers
are recognized by exact path and SHA256 from the 15 preserved official installers.
Unknown executables are not accepted based on product metadata or filename.
Known pre-existing files are backed up, verified and restored on uninstall.
Modified registered files, unrelated files, links and corrupt installation state
remain protected. Active settings and OBS scenes are not touched by this recovery.
RecoveryHashes.cs records the exact allowed path/hash pairs in the source package.

This installer recovery does not certify Rekordbox 7.1.19 live reading.
