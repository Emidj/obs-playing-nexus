# OBS Playing NEXUS 1.1.2 — recovery of an orphaned generated guide

2026-11-03. Installer-only maintenance; native plugin and Companion unchanged.
Keeps the .NET 4.8 long-path correction from 1.1.1.

A failed older installation can leave data/GUIA.txt without setup/state.json.
The installer now recognizes only the exact guide paths with the generated
OBS Playing NEXUS header, limited to 64 KiB. It preserves a verified backup before
replacement and records it for uninstall restoration. Other unowned documents,
modified registered files, links and invalid state still refuse installation.
Modern payload backups are hash-verified before replacing files.

This update addresses installer recovery, not the separate Rekordbox reader issue.
