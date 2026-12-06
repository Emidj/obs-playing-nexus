# OBS Playing NEXUS 1.1.4 — Rekordbox decreasing playback counter

2026-11-04. Fixes Rekordbox automatic track detection when its validated counter
runs backwards (remaining-time/countdown representation). The affected report
records 218 plausible decreasing steps, 291895 to 267189 ms, while metadata and
process access both succeed. The old forward-only test never admitted playback.

Accepts either direction with two successive plausible steps in the same direction.
Retains speed/jump limits, 100 ms minimum sampling, pause grace/expiry, track identity
reset, master snapshot validation and rejection of merely loaded tracks.
Applies to the native OBS source and the Companion reader. No guessed field offsets,
security exclusions, administrator requirement or process writes are introduced.

Preserves installer recovery improvements from 1.1.3 and long-path handling.
A final test on the affected PC remains necessary after installation.

## Other DJ providers

VirtualDJ already uses its explicit playing flag. Traktor already uses the absolute
playback rate. Serato already uses the absolute rate supplied by telemetry and
ignores position for selection. No forward-only counter condition exists in those
readers. Existing VirtualDJ selection/memory tests and added Serato/Traktor
countdown-position, reverse-rate and pause regressions pass. These are controlled
fixtures, not new live sessions in all three DJ applications.
