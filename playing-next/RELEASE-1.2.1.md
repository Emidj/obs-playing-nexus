# OBS Playing NEXUS 1.2.1 — VirtualDJ 9644 compatibility

Adds automatic reading for VirtualDJ 8.5.9644.0 Windows x64, while retaining
the previously supported 8.5.9295.0 build. The new build moved its global deck
locations and shifted deck/song fields; removing the old version gate alone
would not restore metadata. Each exact build now selects its own audited layout.

The fix is shared by the native OBS plugin and DJ-PC Companion. Unknown builds
are still rejected. Pointer/type/index/playing-state checks, bounded UTF-8 reads,
snapshot revalidation and the existing demand-driven worker remain in place.
No memory writes, injection, heap scans or extra polling were added to production.

Live read-only checks recovered real title, artist and artwork, observed a switch
from deck 1 to deck 2, and verified clearing/recovery when all decks paused and
deck 2 resumed. Both two- and four-deck views were observed. The live MASTER
pointer was zero in these samples; manual MASTER behavior is covered by fixtures,
not claimed as a new live validation. The two sampled videos have the same
embedded artwork content; different-cover change was not demonstrated here.

The five VirtualDJ regression suites pass, including the original layout,
new two/four-deck layouts, cross-layout rejection, pause/selection and torn reads.
This does not certify other VirtualDJ builds or a new physical two-PC session.

Use the matching updated Companion on the DJ PC when applicable. Existing styles
and OBS installation layouts are unchanged. The official 1.2.0 files are preserved.
