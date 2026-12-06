# AURA approved artwork

All ten source PNGs are unchanged copies from
`creative/next-styles-20261205/aura/`. Each placement matches its approved
`header.svg` visible-alpha crop, preserving aspect ratio. Header clipped to
168x120; cover x76/y16/88x88, text from x184 to width-16. Optional text background
x176/y8/(width-192)x104 is independently faded. Geometry scales uniformly with
height; width only extends the clean text area.

| Resource | Persisted / internal | Crop x/y/w/h | SHA256 |
| --- | --- | --- | --- |
| crystal-bloom.png | 25 / 23 | 148 / 143 / 1046 / 747 | 5ee88de8aa9ff9d79d48232508a6cf1a4f23c0c74ae06d26f6b50264d632ee6f |
| liquid-harmony.png | 26 / 24 | 62 / 165 / 1231 / 712 | a74b7cd6a09f5d67ac006cfe86ab1830ee14e4360a2464963d3e7b8db2a319d9 |
| nexus-flow.png | 27 / 25 | 91 / 225 / 1097 / 559 | 86703f547ace543624956169a4fbdd18795d36b63f8185125ebf0ec5fa33cfef |
| organic-motion.png | 28 / 26 | 60 / 162 / 1150 / 789 | 1e2eabb6084778f3b2720376fc49d0ad6fcbdc240ec1dce9b813a8817be24e18 |
| cloudscape.png | 29 / 27 | 34 / 266 / 1273 / 572 | 28380f866837baa707941b471e52c56bcc4e9d2c7e7cb6b43a154c58d5a86da0 |
| sunset-groove.png | 30 / 28 | 86 / 184 / 913 / 653 | cb28ad74f02e3d3ecbbc73016be72b9c2699af9f80c61a2d895d8b29cab7f456 |
| artistic-pulse.png | 31 / 29 | 64 / 184 / 1126 / 693 | 4dc0b574da967f3271e9e76c611196fe62fe747a6303cd08ef05d3e8ad2ef3fb |
| sakura-dreams.png | 32 / 30 | 24 / 201 / 1051 / 685 | d2008c71a9f770cb8032e885aca01d9932dfd9cc8a21e3eca55802f7db04af85 |
| prism-waves.png | 33 / 31 | 79 / 267 / 844 / 560 | 895da6ad3254fabf7de71f083ce37316c71eb01abc1f9e388ee640feceb1c90b |
| infinite-motion.png | 34 / 32 | 134 / 267 / 940 / 507 | 6f2825e08d1846ec1cf6d54fd5a2e0072f350e0aed199d666bc1b7c7bd32c577 |

The shared AURA preparation uses authored descriptors from `aura-styles.hpp`.
A low-opacity light silhouette follows the ornament alpha. Only its GPU clip
sweeps with video time; no light or ornament enters the text area. Intensity zero
disables the light without removing the artwork. Cover and rim remain fixed;
color hue affects ornament/rim, not the cover. No per-frame file read or raster.
Development integration only; published installer and habitual OBS unchanged.
