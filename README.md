# OBS Playing NEXUS 1.2.0

Native OBS Studio plugin and Windows x64 DJ Companion for displaying now-playing information. Companion sends title, artist and artwork to the streaming PC over TLS. **1.2.0 is the official stable release.**

## What's new

- **18 new wide styles:** EDGE (5), ANALOG (3), AURA (10), alongside the existing designs.
- Adjustable width, centered cover cropping, independent background transparency, hue and lighting. Graphic headers keep their proportions.
- Video-clock animation: rotating cassette spools, vinyl and reel, plus EDGE/AURA light sweeps. Cover art stays fixed and retains its original colors.
- Rekordbox artwork recovery now accepts duplicate database entries when all candidate images are byte-identical; conflicting images are rejected. Shared by the OBS plugin and Companion.
- Automatic installation layout for OBS 31/32 and OBS 33, five interface languages, previous-version backups and existing source identifiers retained.

## Download and installation

Download the [official 1.2.0 installer](https://github.com/Emidj/obs-playing-nexus/releases/tag/v1.2.0) (55.8 MB). One installer provides both components. Close OBS and Companion before updating; choose the OBS plugin on the streaming PC and Companion on the DJ PC. Update both components to 1.2.0. Direct upgrades from 1.1.4 and 1.1.5 were tested; uninstalling first is not required.

For a single-PC setup, use the OBS plugin locally. Run your DJ software and OBS normally under the same Windows account; elevated DJ software can deny a normal OBS process read access. Detection depends on the DJ application version and state and does not measure the audible output of an external mixer.

Read the [English illustrated guide](playing-next/docs/companion/README.en.md) or [Spanish illustrated guide](playing-next/docs/companion/README.md). The installer preserves backups and does not modify OBS scenes. Compare the downloaded files with the release SHA256SUMS.txt. The installer is unsigned.

## Preview

![OBS Playing NEXUS promotional preview](docs/images/obs-playing-nexus-preview.png)

*Promotional illustration of a now-playing overlay in OBS.*

<img src="docs/images/companion-demo.png" alt="OBS Playing Companion compact interface" width="440">

*Earlier actual Companion compact interface, idle and disconnected.*

## Validation and limits

The new styles and legacy NORMAL catalogue passed isolated Windows x64 D3D11 SDR checks on **OBS 31.1.2, 32.0.0, 32.0.4, 32.1.2 and 32.2.2**. The packaged plugin passed normal discovery, visible RAW output, lifecycle, clean process exit and uninstall on **31.1.2, 32.2.2 and 33.0.1**. Test exports are absent from the shipped DLL.

Installer checks cover fresh installation, direct upgrade from 1.1.4/1.1.5, rollback, migration, long Unicode paths, unrelated-file preservation, recovery of old installation remnants, five languages and uninstall. The installed Companion passed 60 executable lifecycle checks. Development Companion checks covered TLS, pairing, reconnection, protected profiles and artwork transport (nine local suites, 460 checks). Rekordbox 6.8.8 live artwork recovery was verified in isolated OBS 33.0.1.

These are sampled versions and controlled tests, not certification of every minor OBS/DJ build, GPU, physical frame presentation or network. No new physical two-PC session, prolonged soak or live broadcast was performed for this release. No habitual OBS installation was modified. See [release notes](playing-next/RELEASE-1.2.0.md) and [publication audit](PUBLICATION-AUDIT.md).

## Sources and build

The complete corresponding Sources ZIP is attached to the same release; it includes original Qt archives, recipes, patches and SBOM and is separate from the installer. Source files in this repository match that verified archive; dependency archives are kept in release assets rather than Git history.

See [REBUILD.txt](REBUILD.txt) and [technical documentation](playing-next/README.md). Building requires Windows x64, Visual Studio 2022 C++, CMake 3.28 or later and compatible Qt/OBS SDKs. Existing recipes contain paths from the original development environment; a clean Windows build has not been verified.

## Licenses

[LICENSE](LICENSE) preserves MIT for the author's code; **it does not license the entire combined plugin under MIT**. The combined plugin is distributed under GPLv3 using the later-version option of the GPL-2.0-or-later engine. See [COPYING](COPYING), [license map](LICENSES.md) and [third-party notices](playing-next/THIRD-PARTY-NOTICES.md). Qt is dynamically linked and retains its own terms. Third-party marks do not imply affiliation or endorsement.
