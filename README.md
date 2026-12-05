# OBS Playing NEXUS 1.1.5

Native OBS Studio plugin and Windows x64 DJ Companion for displaying now-playing information. Companion sends track text and artwork to the streaming PC over TLS. **1.1.5 is the official stable release.**

Includes 23 original designs. Compatibility depends on the version and state of VirtualDJ, rekordbox, Serato or Traktor; track information does not measure the audible output of an external mixer.

## Changes

- Fixes automatic track detection in Rekordbox 7.3 when an empty deck has an uninitialized MASTER value. Empty decks cannot invalidate valid playing decks; loaded decks retain strict validation.
- Applies the reader fix to both the native OBS plugin and Companion 1.1.5. Rekordbox 7.3.0.0 was already accepted by the version gate.
- Fixes the initial 1.1.5 installer's “Invalid record” error when upgrading from 1.1.4. The final package retains the prior release document required by its ownership record, without weakening file validation.
- Preserves scenes, profiles, presets and installer recovery from previous releases.

## Preview

![OBS Playing NEXUS promotional preview](docs/images/obs-playing-nexus-preview.png)

*Promotional illustration of a now-playing overlay in OBS.*

<img src="docs/images/companion-demo.png" alt="OBS Playing Companion 1.0.0 compact interface" width="440">

*Actual Companion 1.0.0 compact interface, idle and disconnected.*

## Installation

Download the [official 1.1.5 installer](https://github.com/Emidj/obs-playing-nexus/releases/tag/v1.1.5). Close OBS and Companion before updating. Choose the OBS plugin on the streaming PC and Companion on the DJ PC. Update both components to 1.1.5. You do not need to uninstall 1.1.4 first. Run Rekordbox and OBS normally under the same Windows account; an elevated Rekordbox process can deny a normal OBS process read access.

Read the [English illustrated guide](playing-next/docs/companion/README.en.md) or the [Spanish guide](playing-next/docs/companion/README.md). The installer includes uninstallation and preserves backups of replaced versions.

The installer is unsigned. Compare its SHA256 with the release manifest.

## Source and build

See [REBUILD.txt](REBUILD.txt), [technical documentation](playing-next/README.md) and [publication audit](PUBLICATION-AUDIT.md). Building requires Windows x64, Visual Studio 2022 C++, CMake 3.28 or later and compatible Qt/OBS SDKs. Existing recipes contain paths from the original development environment; a clean Windows build has not been verified.

The corresponding 1.1.5 sources include the shared engine in `shared/`, Qt sources, recipes, patches and SBOM. Original Qt archives are distributed in the complete Sources ZIP alongside the installer; they must remain in the release even though they are excluded from Git history.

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


## Earlier 1.1.3 validation and limits

The delivered installer hash is tied to recorded development evidence: 228 incomplete-install recovery checks for OBS 32/33; 100 modern migration/rollback/uninstall checks; 64 long-path checks with backups up to 350 characters; 101 language checks and seven icon images. Official isolated portable OBS 33.0.1 passed installation, normal discovery, eight RAW video samples with visible drawing, lifecycle, exit 0 and uninstall. Recovery checks include unknown-executable refusal and exact backup/restoration. Initial failed attempts were corrected and are not counted as passes.

These are development results, not a new live broadcast performed for publication. Rekordbox 7.1.19 reading on the affected machine remains pending diagnosis; this installer update does not claim to fix it. Earlier OBS 31.0.0 load/import evidence does not establish full rendering for that runtime. Branch support does not certify every OBS build, GPU or computer. Physical two-PC, clean-Windows and prolonged-broadcast limits remain as documented in earlier releases.


## 1.1.4 validation and limits

Recorded development evidence tied to the delivered installer: 197 Rekordbox memory checks, 76 worker checks against isolated fixture processes, native-source host PASS, 20 VirtualDJ selection and 22 memory checks, 74 Serato state checks and 55 Traktor checks. Companion protected profile/host checks passed after replacing an expired ephemeral test certificate; no user certificates or profiles were changed.

Packaging/runtime evidence records 101 modern installer migration/rollback/uninstall checks, 65 long-path checks, 101 language checks, seven verified icon images, and 60 installed Companion lifecycle checks. Isolated official portable OBS 33.0.1 passed normal discovery, eight RAW samples with visible drawing, lifecycle, exit 0 and uninstall. The DLL retains Qt 6.6 as its baseline and test hooks are disabled. All 1,304 imports were available in OBS 31.0.0, 31.1.2 and 33.0.0; that does not establish a new render result in every runtime, and earlier OBS 31.0 limits remain.

The affected Rekordbox diagnostic report motivated the correction, and controlled tests reproduce its decreasing-counter behavior. **Playback, track changes and pause still need confirmation on the affected PC after installing 1.1.4.** No new real VirtualDJ, Traktor or Serato sessions, physical two-PC validation or prolonged broadcast were performed for publication. Failed preliminary test/build attempts are not counted as passes. No habitual OBS installation was modified for publication.


## 1.1.5 validation and limits

Live read-only tests with Rekordbox 7.3.0.0 recovered deck 1 and then deck 2 after the user changed tracks. Development checks: 204 reader checks, 76 worker checks, 102 final installer checks with migration from 1.1.4, and direct 1.1.4 upgrade/reinstall/uninstall/foreign-file preservation in OBS 33 standard, OBS 33 portable, OBS 32 legacy and Companion. The initial package's failure was reproduced before correction.

The native and Companion binaries are unchanged between the first and final 1.1.5 installer builds. Those binaries passed isolated OBS 33.0.1 discovery/render/normal shutdown and 60 installed Companion lifecycle checks. This is not a new broadcast, clean-Windows certification, physical two-PC test or certification of every Rekordbox/OBS build. Previous validation retains its documented scope. No habitual OBS installation was changed for publication.
