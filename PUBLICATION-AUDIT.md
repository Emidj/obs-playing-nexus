# Official 1.2.0 publication — 2026-12-06

Based on public commit a455d3210975b73f0d70577462e69047deabba9e (1.1.5). Plugin/Companion sources, installer sources, shared engine inputs, license texts and build recipes are copied from the verified 1.2.0 corresponding-source archive. Original dependency archives remain available in the complete Sources release asset. Existing public images, licenses and release history are preserved.

Installer SHA256: `612a4c5e9198bf18d181f02f0331d1cd0c593e29783b33f37975bbb0fc354f9a`.
Sources ZIP SHA256: `e5bf4bdffe3cf17fa443dd832bed76adf8a080c856db09762154cae222c1f8bf`.
Plugin DLL SHA256: `e12a885c91c275a822241c01ceb1a51a921bd7c542e418448113ef50e250f83b`.
Companion EXE SHA256: `6c1b011d957a79e89ecd0acc8cc94cb8927d3066ef820cd3db668e309d593157`.

Installer: 92 general checks, 103 modern-layout checks, 12 direct-upgrade checks each from 1.1.4 and 1.1.5, 67 long-path checks, 101 five-language checks, 18 guide-recovery checks and 228 incomplete-install recovery checks. A named obs64 fixture verified running-process refusal with no payload writes. Icon resources match the approved seven ICO images in both executables. The installed Companion passed 60 GUI lifecycle checks and its own uninstaller. Normal installed-plugin discovery, visible RAW frames, lifecycle, exit 0 and removal passed on OBS 31.1.2, 32.2.2 and 33.0.1.

The native DLL is identical to the final uninstrumented DLL tested in the five-version 31/32 graphics matrix. Earlier development tests covered the new styles in 33.0.1. Full source and binary correspondence was checked before publication. Test-bank control/path quoting mistakes were corrected without changing the installer; failed preliminary attempts are not counted as passes. See README for sampled-version and physical-network/long-soak limitations. No habitual OBS installation was modified.
