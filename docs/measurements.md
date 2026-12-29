# Prototype inputs

All values are mm, degrees or grams. `cad/parameters.scad` is the single source of every dimension; this file says where the inputs come from and how sure they are. Depths `d` are measured from the glass toward the windshield. Version 1's inputs are in the git tag `v1`.

## Published

| Input | Value | Source |
|---|---|---|
| SM-T875 width × height × thickness | 253.8 × 165.3 × 6.3 | [Samsung specification](https://www.samsung.com/hk_en/business/tablets/galaxy-tab-s/galaxy-tab-s7-lte-t875-sm-t875nzketgy/) |
| SM-T875 mass | 500 g | Same |
| USB-C plug force | 5 to 20 N in; 8 to 20 N out, 6 to 20 N once worn | [Connector maker's data sheet](https://www.tti.com/content/dam/tti-commons/supplier/amphenol/doc/amphenol-commercial-usb-type-c-connector-system-datasheet-specifications.pdf) |
| CD0700 body, one example adapter | 49.3 (Z) × 12.7 (X) × 8.9 (depth) | [Maker's drawing](https://cdn.shopify.com/s/files/1/0592/1521/6811/products/usbcto3.5mmaudio_4.jpg?v=1664431874) |

## Read from photos

From the user's nine photos of 2026-12-24, scaled from the tablet's published size. Estimates, not caliper readings.

| Parameter | Value | Note |
|---|---|---|
| `port_d`, `usb_z` | port centre 4.1 deep (±0.2), middle of the edge | v1 used 3.15, and its plug hole was off |
| `cover_d`, `cover_edge` | tablet with cover 10 thick (±0.5); the cover's overhanging edge starts about 8 deep and stands 0.5 to 1.5 out | The model allows a start at 6.5 and 1.5 all round |
| `hinge` | 12 deep across the full width at mid height, about 6 tall | The model allows 14 deep, ±6 |
| `pen` | stylus pocket up to 20 deep, X -81 to 68, Z 55 to 73 | The model allows 22 deep, X -85 to 72, Z 50 to 75 |
| `keys` | power X -93 to -76, volume X -60 to -36 | Up to 3 further left if the camera was not square |
| `speaker` | holes on both side edges, 56 to 68 above and below the middle | |

## Assumed

| Parameter | Value | What replaces it |
|---|---|---|
| `corner_r` | 9.5 | Measured on 2026-12-27 on five of Samsung's straight front and back pictures of the SM-T870 ([front](https://img.global.news.samsung.com/nl/wp-content/uploads/2021/02/SM-T870_001_Front_Mystic-Navy.png)), scaled by the published size: 9.3 to 9.65 at all 20 corners. The acrylic's corners then hold the tablet 2 before the plug touches, and 3 before it the pads have it within 0.1 of its height. At 12 the acrylic would hold it too late |
| `docked_mass` | 700 | Tablet 500 plus 200 for the cover's back and the pen (the user's assumption); weigh |
| `camera`, `front_camera` | rear camera X -110, Z 62, view cone ±35°; front camera X 0, Z 77 | Measure. Keep-outs for the checks, not evidence of a clear view |
| `downstream_plug`, `cable_d` | plugs in the adapter's ends 12 × 8 × 24, cables 5 | The cables to be used |
| `adapters` | six examples, 6 to 17 wide and 4 to 15 thick | Only for checks and pictures; the clamp covers the range between |
| ABS near 70 °C | E 1,500 MPa, 5 MPa under load, 2 MPa at rest | The actual filament |
| Acrylic near 70 °C | 10 MPa under load | The actual sheet |
| `build_volume` | `[0, 0, 0]`, not supplied | The print service's usable volume. The cradle needs 312 mm of length, or a 264 mm square laid diagonally; the bridge 178 × 235 |

Microphones are not modelled, because no position is known.

## Fits to tune with the test pieces

| Parameter | Value | Note |
|---|---|---|
| `front_gap` | 0.3 | Glass to the back of the acrylic; slippery tape takes up to 0.25 of it at the edges |
| `acrylic_t`, `slot_end` | 2; 0.3 | Sheet thickness; air round the panel's edges in the slots |
| `pad_play` | 0.5 | Upper pads above the tablet's metal edge |
| `rear_d` | 11 | Rear contacts, 0.5 behind the thickest cover expected; felt takes up the rest |
| `overlap`, `tab_r` | 5, 16; 15 | Each panel over the glass: 5 at the side; its ends at the top and bottom reach 16 in. Radius of the opening's corners, which run into the printed edge: a smaller one holds the tablet too late (8: after the plug), a larger one hides the picture's corners from the side. The glass's black border is about 8.4 wide |
| `travel`, `swing` | 23, 7.5° | Slide to the left, then turn about the inner ends of the left panel; 6.1° is enough |
| `detent` | bump 1.75 above the tablet's lower edge | Calculated 4.1 N hot, 4.6 N cold; allowed are 4 to 7 |
| `neck_min`, `neck_w`, `neck_d` | 2.5; 12 × 4.8 | Shortest and largest adapter neck between body and tablet |
| `tenon`, `top_joint`, `top_snap` | 0.15 a side; 0.2 play; 0.8 barb | Top cover's joints |

## Placement

| Parameter | Value | Note |
|---|---|---|
| `tablet_bottom_z` | -83: the tablet's bottom below the tape faces at zero height and pitch | The user's figure of about 80 mm, the bottom of a single-DIN head unit under the dashboard's top. Unmeasured |
| `height_travel`, `pitch_range`, `pitch_step` | 115, ±15, 5 | The bottom edge goes from 83 below to 32 above the tape faces. At zero height the lowest point is 89 below at -15° and 69 below at +15° |
| `pivot` | 37.5 behind the tablet's centre plane, 56 above its centre at zero height | 9 further back than in v1, so that the joint clears the stylus pocket |
| `nose_gap` | 10 | Below the tape faces nothing comes within 10 of the pads' front edge at any height, pitch or removal pose. Assumes a level dashboard ahead of the pads |
| `foot_y`, `foot_spacing` | front feet at Y 131, 140 apart | 3 further forward would break the nose allowance at the lowest position and -15° |
| `rear_reach`, `rear_foot` | 85, 7 | Middle of the weights behind the front feet, and the rear foot behind that. The two lie close together because the front pads would pull on their tape when the tablet is out if they did not. The bridge is 235 long, against 300 in v1. Pads and shelf cover 162 of dashboard top behind the pads' front edge; its real depth is unmeasured |
| `ballast`, `channel`, `key_lane` | 48 × 80 × 48 on each side of the tail; 21.5; 11 | 343 cm³ without the lane for the hex key, about 1,610 g of steel wheel weights at 4.7 g/cm³ with their gaps |
| `foot_range` | 15 | About both axes at the front feet, in any one direction at the rear foot, which sits under the tail |
| `ball` | 16, centre 17 above the tape, neck 12.4 | The necks carry the whole dock; the feet therefore print solid |

**Rear support.** Required whenever the tablet's bottom edge is 20 mm or more below the tape faces (the user's ruling, 2026-11-21). As analysed: two blocks, each 40 wide, centred 80 left and right of the middle, bonded to the two straight edges at the rear of the cradle's floor plate (`support_edge`, 40 × 10 each) and to the surface behind, and rigid. No surface behind the tablet is modelled or measured. A soft or one-sided support carries less.

## Masses and weights

Printed masses are sliced filament weights without supports ([validation.md](validation.md), "Filament weight"). Bolts, about 45 g in all and most of them near the front feet, are left out. Weigh every item before a load test.

| Item | Mass (g) |
|---|---|
| Tablet with cover and pen | 700 |
| Cradle, top cover, clamp | 128 + 33 + 8 |
| Acrylic panels | 27 |
| Adapter and cables (allowance) | 40 |
| Shoe, bridge, three feet | 4 + 123 + 32 |
| **Total without weights** | **1,095** |
| Weights that cancel the rear foot's pull, at most | 1,538 |

The combined centre of mass lies 105 mm ahead of the front feet's line at zero height and pitch, so the dock tips forward and the rear foot's tape is pulled upward, even at rest. Weights on the shelf act 84 mm behind that line:

| Pose, tablet docked | Weights that cancel the pull |
|---|---|
| Height 0 or 115, pitch 0 | 1,370 g |
| Height 115, pitch -15° | 1,538 g |
| Height 115, pitch +15° | 1,180 g |

Without the tablet 335 g are enough at the worst pose. With the weights of the docked tablet left on the shelf and the tablet out, each front pad still presses with about 330 g or more and the rear one with 830 g or more. v1 needed 574 g at pitch 0 with its 500 g tablet and 300 mm bridge; the heavier tablet and the shorter bridge ask for more. `test_every_pad_stays_pressed` checks that the shelf holds the weights of the worst pose and that no pad pulls on its tape, tablet docked or out. Where the rear support is fitted the dock leans on it, and the weights are not needed for balance. A sustained pull is what tape stands least, so set the weights by the balance check in the README, not from this table.

## Hardware

| Item | Value | Note |
|---|---|---|
| Bolts | 5 × M5 × 35 socket head (ISO 4762), 5 DIN 934 nuts, 6 DIN 125 washers | The only purchased screws (`m5_len`); `validate()` rejects a joint too wide for them |
| `m5` | 5.6 clearance hole, 8.4 across-flats nut pocket, 4.4 deep, head 8.5 × 5 | [ISO 4762 example](https://www.accu.co.uk/metric-cap-head-screws/652691-SSC-M5-50-TI5); [DIN 934](https://www.performancefastenersltd.co.uk/_files/ugd/aa5dc8_659865f859d941c2905d0a253d751077.pdf): 8 AF × 4 |
| `washer5` | 10 OD × 1 | [DIN 125](https://www.westfieldfasteners.co.uk/Datasheets/Washer_FormA_M.pdf) |

## Missing

- Caliper readings of the tablet with its cover: port depth, cover thickness and overhang, hinge, stylus pocket, keys, cameras, microphones.
- The adapter to be used, its cables, and their plugs and bend radii.
- The print service's usable volume, filament, and how it corrects for shrinkage.
- The filament's and the acrylic's strength when hot.
- The installed screen pitch for the occupants' eyes, and the driver's sightline.
- The dashboard: depth of its top, its nose, what stands behind a hanging screen, airbag and vehicle-function clearance.
- The weights to be used, and the weighed dock.
