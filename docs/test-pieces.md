# v2 test pieces

Two small pieces of the new dock, to try with the real tablet, cover and adapter before the whole dock is printed. All sizes in mm.

## What to make

| File (in `build/test-pieces/`) | What | How |
|---|---|---|
| `usb_sample.stl` | lower right corner with the adapter's place, about 31 g | ABS, printed as it lies in the file |
| `clamp.stl` | adapter clamp, 8 g | same |
| `left_sample.stl` | left end with the catch, 24 g | same |
| `left_sample_top.stl` | its top cover, 7 g | same |
| `sample_panels.dxf` or `.pdf` | both acrylic panels | 2 mm glossy black acrylic, laser cut at 1:1; the file is in mm |

- ABS, 0.4 nozzle, 0.2 layers, **4 walls**, 15 % gyroid, 4 top and bottom layers. Supports add about 3 g. None belongs in the panel slots. The catch is a tongue that lies on the bed: the gaps of 0.4 and 0.6 around it must stay open, also in the first layers.
- **The shop must correct for ABS shrinkage.** Uncorrected, even 0.4 % makes the tablet and the panels too tight. `left_sample.stl` must measure 159.2 tall when it is cold, 173.3 with its top cover clicked on.
- You also need: one M5 x 35 bolt with nut and **two** washers, double-sided foam tape 1 thick (acrylic foam, the kind sold for cars), strapping tape with glass fibres about 12 wide, thin slippery tape or felt.

## Putting it together

1. Cut open the thin skin that closes the slot under the clamp's shelf.
2. Slide the panels into their slots from above. Click the top cover onto the left piece; its two hooks are pushed outward from behind to let go.
3. Put slippery tape on the back of both panels where they lie over the glass: along the inner edge and round the corners.
4. Lay the tablet in the right piece, about 2 cm to the left of its place. Hold the adapter in place from behind and slide the tablet right onto its plug. Do not plug the adapter in first: a wide one would hit the panel on the way in.
5. Put foam tape on the clamp's two upright faces. Slide the clamp in from behind until both faces touch the adapter. Slide a washer and the nut in under the shelf from its open end, between the two struts; the slot keeps the nut from turning. The other washer goes under the bolt's head. Tighten.
6. Slide the tablet off to the left. Take out the bolt, then clamp and adapter as one piece. Wrap the strapping tape once around both, between the plug and the clamp's top, and overlap it. The tape must be flat: in front there is only about half a millimetre.
7. Put it back, dock the tablet again so that its port sets the place, and tighten.
8. Plug the cables in last. The lower one would not pass the shelf.

## What to report

| Try | Report | Sets |
|---|---|---|
| Measure the acrylic at three places | thickness | `acrylic_t` |
| Measure the left piece's height; move the bare tablet up and down in it | mm; loose, good, tight | shrinkage, `pad_play` |
| Hold a ruler along two edges of the bare tablet's corner | how far from the corner the curve starts; 9.5 expected | `corner_r` |
| Push the panels into their slots | loose, good, tight; in depth or along the edges | `acrylic_t`, `slot_end` |
| Tablet in: glass to acrylic | gap | `front_gap` |
| Plug in the port | straight, or off by how much, which way | `port_d` |
| Adapter's neck against the cover's edge | clear or touching | `neck_d` |
| Cover against the rear contacts | play | `cover_d`, `rear_d` |
| Pull the tablet left with a luggage scale, with and without the plug | kg | `detent` |
| Power key while sliding | clear or touching | `keys` |
| One hour at 70 °C, then hang for one minute: 4 kg on the right panel's lower rounded corner, 4 kg on the left panel's inner edge, 1 cm above its rounded corner | held, bent, broke | slots |
| Same heat, cables attached, tablet out; then dock | does the plug still find the port by itself, did tape or strap slip | clamp |

The one minute is on purpose: these loads stand for a hand's pull, not for a weight that stays.

If the curve of the tablet's corner starts more than 10 from the corner, tell me first: the right pads must then get longer.
