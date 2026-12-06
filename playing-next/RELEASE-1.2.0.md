# OBS Playing NEXUS 1.2.0

6 December 2026. Windows x64, native OBS plugin and DJ-PC Companion in one installer.

## Changes

- 18 new wide styles: EDGE (5), ANALOG (3), AURA (10).
- Adjustable width, centered cover cropping, independent background transparency,
  hue and lighting controls. Graphic headers retain their proportions.
- Video-clock animation: rotating cassette spools, vinyl and reel; light sweeps
  for EDGE and AURA. Cover art remains fixed and keeps its original colors.
- Rekordbox artwork lookup accepts duplicate database entries only when all
  candidate images are byte-identical. Conflicting images are rejected explicitly.
  This correction is shared by the plugin and Companion.
- Existing styles, source identifiers, user settings, Companion pairing and
  automatic OBS 31/32 versus OBS 33 installation layout are preserved.

## Validation and limits

The 18 styles and legacy NORMAL catalogue passed isolated Windows x64 D3D11 SDR
tests on OBS 31.1.2, 32.0.0, 32.0.4, 32.1.2 and 32.2.2. Earlier development tests
covered OBS 33.0.1. Tests include geometry restoration, portrait/landscape covers,
long text, alpha and transitions. Three category representatives were checked for
hue, lighting and video-timestamp motion. These samples do not certify every
minor OBS build, GPU, physical frame presentation or network configuration.

Rekordbox 6.8.8 live artwork recovery was verified in isolated OBS 33.0.1.
Companion passed nine local suites (460 checks), including TLS, pairing,
reconnection, artwork transport, protected profiles and executable lifecycle.
This is not a new physical two-PC test or a long-duration soak.

Use the matching 1.2.0 Companion on the DJ PC when updating both PCs.
The installer retains previous-version backups and does not edit OBS scenes.
Corresponding sources and third-party notices accompany the installer separately.
