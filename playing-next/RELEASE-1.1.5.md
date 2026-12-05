# OBS Playing NEXUS 1.1.5 — Rekordbox 7.3 empty-deck compatibility

Rekordbox 7.3.0 can expose an invalid MASTER value on an empty deck. Previously,
that value rejected the complete automatic snapshot, including a playing deck
whose metadata and position were readable. Empty decks now remain ineligible
for selection without invalidating loaded decks. Loaded decks still require
validated MASTER, widget and position data, including snapshot revalidation.

The shared reader correction applies to the native OBS source and Companion.
The 6.x/7.x version gate already accepted 7.3.0.0; no version restriction was removed.
Pause, countdown, seek, track change and ambiguous-MASTER safeguards remain.

Live read-only validation on Rekordbox 7.3.0.0 recovered automatic deck-1 metadata
after the fix. Regression fixtures cover an empty deck with invalid MASTER and
rejection when that same deck becomes loaded. These checks do not certify every
Rekordbox build, layout or DJ configuration.

Run Rekordbox and OBS normally under the same Windows account. An elevated
Rekordbox process denied the normal reader access (Windows error 5) during the
initial test. The plugin does not bypass Windows process permissions.

Preserves all installer compatibility and recovery fixes from 1.1.4.
