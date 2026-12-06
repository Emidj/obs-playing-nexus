# OBS Playing NEXUS 1.2.1

Native OBS Studio plugin and Windows x64 DJ Companion for displaying title, artist and artwork. **1.2.1 is the official stable release.**

## What's new in 1.2.1

Automatic reading now supports **VirtualDJ 8.5.9644.0**, while retaining **8.5.9295.0**. The update moved deck locations and shifted internal fields; this release provides the matching audited layout instead of merely removing a version check. The same fix is included in the OBS plugin and DJ-PC Companion.

Unknown builds are still rejected. Bounded reads, type/index/playing-state checks and snapshot revalidation remain enabled. No process writes, injection, heap scans or extra polling were added to production.

The 18 EDGE/ANALOG/AURA styles and other features introduced in [1.2.0](playing-next/RELEASE-1.2.0.md) remain available. Graphic rendering and OBS installation layouts are unchanged.

## Download and installation

Download the [official 1.2.1 installer](https://github.com/Emidj/obs-playing-nexus/releases/tag/v1.2.1) (55.8 MB). One installer provides both the OBS plugin and Companion. Close OBS and Companion before updating; choose the OBS plugin on the streaming PC and Companion on the DJ PC. Update both components to 1.2.1. Direct upgrade from 1.2.0 was tested; uninstalling first is not required.

For a single-PC setup, use the OBS plugin locally. Run your DJ software and OBS normally under the same Windows account; elevated DJ software can deny a normal OBS process read access. Detection depends on the DJ application's build and state and does not measure an external mixer's audible output.

Read the [English illustrated guide](playing-next/docs/companion/README.en.md) or [Spanish illustrated guide](playing-next/docs/companion/README.md). The installer preserves backups and does not modify OBS scenes. Verify downloads against the release SHA256SUMS.txt. The installer is unsigned.

## Preview

![OBS Playing NEXUS promotional preview](docs/images/obs-playing-nexus-preview.png)

*Promotional illustration of a now-playing overlay in OBS.*

<img src="docs/images/companion-demo.png" alt="OBS Playing Companion compact interface" width="440">

*Earlier actual Companion compact interface, idle and disconnected.*

## 1.2.1 verification and limits

- Five VirtualDJ regression suites / 181 checks passed, including both layouts, two/four decks, cross-layout rejection, pause/selection and torn reads. The older 9295 layout was fixture-tested, not revalidated in a fresh live session.
- Real VirtualDJ 9644 recovered title, artist and artwork; deck 1 to 2 change, pause/resume and two/four-deck views were observed. The explicit MASTER pointer remained zero; manual MASTER behavior is fixture-tested. Both sampled videos have identical embedded artwork, so a change between different cover images was not demonstrated here.
- Isolated OBS 33.0.1 passed eight live-provider checks, rendered the real cover, shared one worker between two sources and closed normally.
- Installer passed 93 general checks and 12 direct-upgrade checks from 1.2.0 (modern standard/portable, legacy and Companion). The installed Companion passed 60 lifecycle checks; the packaged plugin passed normal discovery, visible RAW output, exit and uninstall in OBS 33.0.1.
- With user authorization, 1.2.1 was installed into the user's OBS 33.0.1 with a verified backup and unchanged scenes/profiles during deployment. The real song, artist and cover were observed in the reopened OBS; the ticker also received the track.

The 1.2.0 graphics checkpoint covered OBS 31.1.2, 32.0.0, 32.0.4, 32.1.2 and 32.2.2; no rendering changes are introduced here. These sampled checks do not certify every minor OBS/DJ build, GPU or network. No new physical two-PC session, prolonged soak or live broadcast was performed. See [release notes](playing-next/RELEASE-1.2.1.md) and [publication audit](PUBLICATION-AUDIT.md).

## Sources and build

The complete corresponding Sources ZIP is attached to this release; original Qt archives, recipes, patches and SBOM are provided separately from the installer. Source files in this repository match that verified archive; dependency archives remain in release assets rather than Git history.

See [REBUILD.txt](REBUILD.txt) and [technical documentation](playing-next/README.md). Builds require Windows x64, Visual Studio 2022 C++, CMake 3.28 or later and compatible Qt/OBS SDKs. Recipes retain paths from the original development environment; a clean Windows build has not been verified.

## Licenses

[LICENSE](LICENSE) preserves MIT for the author's code; **it does not license the entire combined plugin under MIT**. The combined plugin is distributed under GPLv3 using the later-version option of the GPL-2.0-or-later engine. See [COPYING](COPYING), [license map](LICENSES.md) and [third-party notices](playing-next/THIRD-PARTY-NOTICES.md). Qt is dynamically linked and retains its own terms. Third-party marks do not imply affiliation or endorsement.
