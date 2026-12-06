# ANALOG runtime assets

Staged copies of the approved original graphics from
`creative/next-styles-20261205/analog/`. The source PNGs are unchanged.

| Resource | SHA256 | Alpha>16 crop, x/y/width/height |
| --- | --- | --- |
| cassette-body.png | 1afb660f9a112461b1aeb658dee14bb856cbccd1ff08c5e27e315367917a607a | 83 / 74 / 1412 / 831 |
| cassette-spool.png | 0f5c6f7bd50ff8698a2629563ebab13256224ca44d9102619fd9fe36b066dd62 | 78 / 77 / 1079 / 1106 |
| vinyl-disc.png | 31b39751ba4508e9692fefd580f326823d556e84b06060d884bebd77fc655726 | 36 / 40 / 1178 / 1184 |
| vinyl-tonearm.png | d403e44dd7d119cbe7e3527abcc0d9f5fc56c31ba0b6d8c20adeeb75f0e83e47 | 64 / 132 / 1722 / 574 |

CMake embeds these files in `analog_assets`, under `:/playing/analog-assets/`.
The host crops/fits them during GUI preparation; the video thread only transforms
the prepared rotor texture. Two rotors share one texture. The body and material
reflection remain fixed; artwork and front rim draw above them. No per-frame
file reads or rasterization. Production packaging has not been rebuilt yet.

Vinyl uses a single rotor with its rotation detail painted into the same prepared
texture. Its reflection stays in scene coordinates, and its tonearm draws above
the cover. A2 placement was adjusted from the first prepared layout: the cover's
right edge meets the disc centre, with half the disc exposed, and the fixed arm
fills the 168 px header. No changes were made to the original PNGs.

Reel embeds `reel-disc.png` unchanged, SHA256
`66e96051e1ba1d2f103014ba1ca098e4d16c78a976abb413340bc4ad57752ac5`.
Alpha crop: 38 / 42 / 1161 / 1182. A single prepared rotor occupies the 110 px
slot centred at (59,61); cover and reflection stay fixed. Copper rails and text
background are independent prepared layers. No production package update.
