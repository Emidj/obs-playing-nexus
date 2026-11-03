# OBS Playing NEXUS 1.1.3

Native OBS Studio plugin and Windows x64 DJ Companion for displaying now-playing information. Companion sends track text and artwork to the streaming PC over TLS. **1.1.3 is the official stable release.**

Includes 23 original designs. Compatibility depends on the version and state of VirtualDJ, rekordbox, Serato or Traktor; track information does not measure the audible output of an external mixer.

## Changes

- Recovers incomplete official installations when `setup/state.json` is missing. Existing payload files and older uninstallers are recognized by exact relative path and SHA-256, using 238 path/hash pairs from 15 preserved official installers.
- Keeps verified backups of recognized pre-existing files and restores them on uninstall.
- Retains protection for unknown executables, modified registered files, unrelated files, links, corrupt state and paths outside the destination. Filename or product metadata alone does not authorize replacement.
- Includes the .NET Framework 4.8 long-path correction and recovery of an orphaned generated Companion guide from the intermediate installer updates.
- Existing scenes, settings and presets are preserved. OBS 31/32/33 layout detection, Qt TLS backend selection and the unchanged Companion 1.0.0 remain available.

## Preview

![OBS Playing NEXUS promotional preview](docs/images/obs-playing-nexus-preview.png)

*Promotional illustration of a now-playing overlay in OBS.*

<img src="docs/images/companion-demo.png" alt="OBS Playing Companion 1.0.0 compact interface" width="440">

*Actual Companion 1.0.0 compact interface, idle and disconnected.*

## Installation

Download the [official 1.1.0 installer](https://github.com/Emidj/obs-playing-nexus/releases/tag/v1.1.3). Close OBS and Companion before updating. Choose the OBS plugin on the streaming PC and Companion on the DJ PC. Installation into Program Files may request administrator permission. The package updates the OBS plugin to 1.1.0 and retains the stable Companion 1.0.0 binary.

Read the [English illustrated guide](playing-next/docs/companion/README.en.md) or the [Spanish guide](playing-next/docs/companion/README.md). The installer includes uninstallation and preserves backups of replaced versions.

The installer is unsigned. Compare its SHA256 with the release manifest.

## Source and build

See [REBUILD.txt](REBUILD.txt), [technical documentation](playing-next/README.md) and [publication audit](PUBLICATION-AUDIT.md). Building requires Windows x64, Visual Studio 2022 C++, CMake 3.28 or later and compatible Qt/OBS SDKs. Existing recipes contain paths from the original development environment; a clean Windows build has not been verified.

The corresponding 1.1.0 sources include the shared engine in `shared/`, Qt sources, recipes, patches and SBOM. Original Qt archives are distributed in the complete Sources ZIP alongside the installer; they must remain in the release even though they are excluded from Git history.

## Licenses

This project contains components under several licenses. [LICENSE](LICENSE) preserves the MIT license for the author's code; **it does not license the entire combined plugin under MIT**. The combined plugin is distributed under GPLv3 by choosing the later-version option of the GPL-2.0-or-later engine. Qt and other third parties retain their own licenses. Read [LICENSES.md](LICENSES.md) and [COPYING](COPYING) before redistributing binaries.

## Earlier 1.0.1 validation

The development report records 11 public-contract checks and four related suites, 71 final installer checks, 101 installer UI checks across five languages, seven ICO images and seven checks with both real modules in isolated portable OBS 32.2.2, followed by normal shutdown. The extracted Companion and its own uninstaller passed with temporary profiles. Test tracks were fictional: this is not a new live DJ or broadcast validation. Earlier compatibility results retain their original scope.

## Earlier 1.0.0 validation

The final development report records 49/49 suites, 69 installer checks, 60 packaged Companion checks and two UI/device suites repeated at 150% scaling. The final DLL loads and closes in OBS portable 32.2.2 with all 23 original sources and no test exports. These are development results, not newly repeated publication tests. Release preparation verifies hashes, the language catalog and sources/license notices.

Successful installation on another PC and OBS compatibility were reported by the user and recorded as user acceptance, not a new matrix executed during publication. Real Twitch chat, a new benchmark and physical two-PC Traktor testing remain follow-up work. Not every Traktor version is certified, and no clean-machine reproducible build is claimed.

a plugin from [DjEmiMas](https://discord.gg/dhcqZPDYh)

## Earlier 1.1.0 validation and limits

The final artifact development report records 89 legacy installer checks for each of OBS 31.0.0, 31.1.2 and 32.2.2; 100 modern layout/migration/uninstall checks; 101 five-language UI checks; seven icon images; 60 installed Companion checks; and 81 Qt 6.6.3 TLS loopback checks. Normal OBS discovery, raw rendering (eight video samples per runtime), lifecycle and uninstall passed in isolated portable OBS 31.1.2, 32.2.2 and 33.0.0 with exit 0. Production test hooks are disabled.

OBS 31.0.0 passed DLL load/export and import checks, but full OBS startup did not complete before plugin loading on the test machine. No valid full-render result or cause is claimed for that runtime. Branch support does not certify every build, driver or PC. Standard ProgramData migration was tested with a fixture destination. Very long paths encountered Windows/.NET limits. A prolonged broadcast, new physical DJ session and clean Windows validation are not certified.

These are recorded development results; publication verifies artifact hashes, corresponding source changes and retained notices. No habitual OBS installation is changed during publication.


## Validation and limits

The delivered installer hash is tied to recorded development evidence: 228 incomplete-install recovery checks for OBS 32/33; 100 modern migration/rollback/uninstall checks; 64 long-path checks with backups up to 350 characters; 101 language checks and seven icon images. Official isolated portable OBS 33.0.1 passed installation, normal discovery, eight RAW video samples with visible drawing, lifecycle, exit 0 and uninstall. Recovery checks include unknown-executable refusal and exact backup/restoration. Initial failed attempts were corrected and are not counted as passes.

These are development results, not a new live broadcast performed for publication. Rekordbox 7.1.19 reading on the affected machine remains pending diagnosis; this installer update does not claim to fix it. Earlier OBS 31.0.0 load/import evidence does not establish full rendering for that runtime. Branch support does not certify every OBS build, GPU or computer. Physical two-PC, clean-Windows and prolonged-broadcast limits remain as documented in earlier releases.

