# Prototype inputs

All values are mm, degrees or grams. Each value states its source and status. This is geometric prototype input, not fitted manufacturing data. `cad/parameters.scad` is the single source; this file explains where each value comes from.

## Published (manufacturer nominal)

| Input | Value | Source |
|---|---|---|
| SM-T875 width × thickness × height (X, Y, Z) | 253.8 × 6.3 × 165.3 | [Samsung specification](https://www.samsung.com/hk_en/business/tablets/galaxy-tab-s/galaxy-tab-s7-lte-t875-sm-t875nzketgy/) via the design brief |
| SM-T875 mass | 500 g | Same source |

Nominal dimensions are not measured on the user's tablet.

## Measured

None yet. No tablet, connector, dashboard or print-service value has been measured for this model.

## Modelling assumptions (provisional)

| Parameter | Value | Why / what replaces it |
|---|---|---|
| `corner_r` | 8 | Outline corner radius guess; measure the tablet corners |
| `usb_z` | 0 | USB-C assumed at the right edge centre and mid-thickness; measure |
| `usb_marker` | 9 × 3.5 | Visual port marker only, not a fit dimension |
| `yaw_pivot` | [0, 3.15, 0] | Removal yaw turns about the rear contact line behind the tablet centre |

### Cradle retention

| Parameter | Value | Why / what replaces it |
|---|---|---|
| `clearance` | 0.5 | Running clearance at lips, roofs and hooks; motion-sample variants 0.3 / 0.5 / 0.7 |
| `plug_engagement` | 6 | USB-C insertion depth guess; measure with both connectors |
| `release_travel` | 8 | Must exceed `plug_engagement + clearance`; set from the measured engagement, not from the 15 mm protrusion estimate |
| `release_yaw`, `yaw_relief` | 12°, 15° | Mechanism choice; see docs/validation.md |
| `detent_preload`, `detent_rise` | 1, 1.5 | Tune on the motion sample |
| `lip_overlap`, hook overlap | 5, 7.5 | Cover the front bezel; check against the real screen edge |
| `floor_web` | 6 thick; 30 deep behind the tablet at the rail, 18 at the ends | Floor plate behind the tablet: a flat beam that takes fore/aft loads from the ends to the rail. It prints mostly as infill |
| `lattice`, `tie` | lattice 1.6 thick with 1.6 bars at 18 pitch, its gusset reaching 60 from the rail; tie 3.6 × 5 on a 2 web; above the tie a crest 30 long that rises to the housing's top at the rail, landing on a horn of the rail's rear wall; a flat fillet 30 along the tie and 6 along the rail's side; haunch behind the rear rail from 10 ahead of the right roof | Top-right corner brace: the lattice carries the rear rail and the top hook while printing, the tie holds the top hook against an outward pull. The gusset, the crest, the fillet and the haunch take the stress peaks out of the corners where the webs land on the rail and where the roof starts; sizes set by the analysis. Nothing hangs under the tie beside the rail: at the lowest heights the joint's heads pass 0.7 mm below it, so the tie's web stops 2 mm outside the fork's cheek and the tie is reinforced above and beside instead |
| `roof_len`, roofs | 14; undersides slope 40° from vertical | The left roof rises from the lip, the right roof from the rear rail; each passes 0.5 mm above the tablet's nearer top edge. The detent relies on the left roof |

### Connectors

Both bodies are centred on the port in thickness (Y). Each body face starts `connector_gap` = 2 mm beyond the tablet edge, and the USB-C plug shell (8.4 × 2.6) reaches 6 mm into the port. These seated transforms are guesses: measure the plug shoulder, shell length and seating depth for each connector.

| Parameter | Value | Source / status |
|---|---|---|
| `cd0700_body` | 12.7 (X out from the edge) × 8.9 (Y) × 49.3 (Z, along the edge) | CableCreation dimension image in the design brief (1.94 × 0.50 × 0.35 in); verify on the owned adapter |
| CD0700 sockets | One at each Z end, facing up and down | Design brief |
| `essager_body` | 12.7 × 6.3 × 16, plug centre 4 below its top, cable exits downward | Unmeasured placeholder |
| `downstream_plug` | 12 × 8 × 24, outside the bay | Unmeasured placeholder for the CD0700's charging and audio plugs |
| `essager_relief` | 6 × 6 × 20 below the elbow | Unmeasured placeholder |
| `cable_d` | 5 | Cable diameter allowance |
| `insert_clearance` | 0.5 | Pocket, plug hole, outlets and cover boss; fit variants 0.3 / 0.5 / 0.7 |

The user's ~15 mm protrusion estimate is not used for any dimension.

The insert wall between the tablet edge and the connector body is `connector_gap - clearance - insert_clearance`: 1.0 mm at default (0.8 mm at 0.7). It carries the USB-C extraction load. `validate()` rejects walls under 0.4 mm. Thicken it once the seated transform is measured.

### Device features (placeholders)

None of these positions is measured. They are keep-out references for the geometry checks, not evidence of clearance.

| Parameter | Value |
|---|---|
| `camera` | Rear camera centre X=-110, Z=62 on the back face; view cone half-angle 35° (`camera_half_angle`), 250 mm long |
| `front_camera` | X=0, Z=77 on the front face; same half-angle, 150 mm long |
| `speaker_z`, `speaker_h` | Openings on both side edges at Z=±50, 16 high, 4 mm keep-out outward |
| `control_x` | Keys on the top edge from X=-95 to -45, 10 mm keep-out above |

Microphone openings are not modelled because no position is known.

### Central support

| Parameter | Value | Why / what replaces it |
|---|---|---|
| `tablet_bottom_z` | -83: the tablet bottom 83 mm below the tape faces at zero height and pitch | The user's figure of about 80 mm (2026-11-21): the feet stand on the dashboard top above a single-DIN head unit and the tablet's bottom edge is level with the head unit's bottom edge, so the tablet covers it like a double-DIN unit. Unmeasured; measure the dashboard top to the head unit's bottom edge. The joint cannot go lower: the fork is as short as it prints without support, and at zero height its heads stop 0.7 mm under the rear tie |
| `pad_drop` | 5 | Required depth of the tablet's lowest point below the tape faces at zero height, at every pitch index |
| `nominal_pitch` | 0 (vertical screen) | Occupant eye position unmeasured; must stay a multiple of `pitch_step` |
| `height_travel`, `pitch_range`, `pitch_step` | 115, ±15, 5 | Travel from 83 below to 32 above the tape faces (2026-11-21; the brief asked for 50). At 117.5 the joint's heads would meet the floor plate. 5° step is the plan's initial choice. Height travels along the cradle's own vertical, which tilts with pitch |
| `rack` | 2.5 pitch, 0.9 high ridges with a 0.25 crest | Height index. Flanks stand 40° from vertical so they print on the rail's wall without support. `height_mm` must be a multiple of 2.5 |
| `pivot` | 28.5 behind the tablet centre plane, 56 above the tablet centre at zero height | Pitch axis and the one bolt. 28.5 keeps the fork's -X cheek behind the tablet's left half as it swings inward on removal; `validate()` rejects less |
| `rail` | 14 wide, 2.8 side and rear walls, 3.5 front wall, 1.2 cross webs | Hollow box on the cradle's back from the floor to the top edge; depth runs from the tablet's back to 15 behind the pitch axis (40.4). The front wall is the rear contact and is bevelled 15° on its left for the yaw. Wall thickness set by the analysis: the rail is twisted between the floor and the clamp |
| `joint_w`, `cheek_r` | 30, 20 | Shoe and cheek heads: a 40 mm disc with flat front and rear sides 30 apart, so the tooth ring's top and bottom arcs carry the load. 29 before; smaller so the joint fits between the fork's lowest printable height and the rear tie. For the same load on the screen the teeth carry about half as much force again as on the 29 mm heads |
| Face teeth | 72 teeth (5°) on r = 11–19, flanks 40° from the face, depth 0.4–0.7, pitch 1.0–1.7 | At the edge of FDM resolution with a 0.4 mm nozzle; the fork and shoe coupons decide; a 10° `pitch_step` is the fallback. The ring's rims slope to the face so it prints on a wall |
| `teeth_play` | 0.2 axial at the plain cheek, the rack and the teeth | About ±0.4–0.6 degrees of rotational play and ±0.2 mm of height play before the flanks meet |
| `cheek_t` | 5 plain head, 7 toothed head (4.4 of it the nut pocket), 5 arm plates | The fork is 32.0 mm wide, inside the reach of the M5 × 35 (34.4 mm); `validate()` rejects a wider one |
| `shoe_t` | 3 core | Shoe 5.0 mm thick over rack and teeth |
| `fork_foot` | cheek feet from Y = 56 to 118 | The cheeks' front edge rises from Y = 56 at 40° from vertical so the fork prints without support; `validate()` rejects a pivot too low for that. At -15° the rail passes 1 mm in front of the hub. The rear end lies inside the cross beam, so the beam lands on the hub's thick walls and not on the tail |

At zero height and pitch the tablet spans Z -83 to 82.3 and the pitch axis is at Z 55.65, so the fork's top (Z 75.65) is 6.65 mm below the tablet's top edge at zero height and further below it at every other height. The tablet's lowest point at zero height is -86.5 at -15°, -83 at 0° and -71.7 at +15°. At full height (115) the bottom edge is at Z 32 at 0°. The cradle's deepest point behind the tablet (the rail's foot) stays inside the dashboard-nose allowance at -15°.

### Rear support

Required whenever the tablet's bottom edge is 20 mm or more below the tape faces (the user's ruling, 2026-11-21: they can fit their own support there, and it may be mandatory if it saves filament). As analysed: two blocks, each 40 mm wide, centred 80 mm left and right of the middle, bonded to the rear edge of the cradle's floor plate and to the surface behind, and treated as rigid. The blocks are not printed parts and no surface behind the tablet is modelled or measured. With the screen upright the floor plate's rear edge there is about 60 mm in front of the pads' front edge. A soft or one-sided support carries less than the analysis assumes.

### Standard base

No mounting space or dashboard contact has been measured; every value below is a prototype choice.

| Parameter | Value | Note |
|---|---|---|
| `pad`, `pad_r`, `pad_rib` | 50 (X) × 70 (Y) × 2.4 plate, 8 corner radius, eight 1.6 mm ribs 5 high at the neck | Flat tape face about 3,445 mm² per pad, 10,335 mm² over three pads before unbonded regions; not an adhesive capacity |
| `ball` | 16 diameter, centre 17 above the tape face, on a 9.5 mm neck | Below 40° of latitude the ball runs into a cone so it prints pad down without support |
| `socket` | 0.15 radial clearance, 4 wall, grips from 18° below to 40° above the equator | The opening below is 0.4 mm smaller in radius than the ball: the ball snaps in and stays while the bolt is loose. The pad tilts 15° about X and Y together before the socket's rim reaches the cone |
| `pinch` | clamp bar 30 long (the M5 joint), 11 wide, 16.5 high, bolt axis 13.5 from the ball centre, 2 mm slit | One bolt along Y, head at the front, nut captive at the rear. The bar's underside is chamfered so a tilted pad passes beneath it |
| `foot_spacing`, `foot_y` | 140 between the front balls, front feet on Y=122 | Pads cover Y=87–157, behind the cradle's path below the tape plane. 108 before: the lower screen swings further back at -15° |
| `nose_gap` | 10 | Dashboard-nose allowance: below the tape plane nothing comes within 10 mm of the pads' front edge (Y ≥ 77) at any height, pitch or removal pose. Assumes a level dashboard ahead of the pads |
| `foot_range` | ±15° about X (`foot_pitch`) and about Y (`foot_roll`) per foot | + pitch raises the pad's inward edge; + roll lowers its occupant-right edge |
| `tube`, `girder_h` | 1.6 walls; hub 28 high, tail 26 to 12, cross beam 22 to 10, 8 mm fillets (seen from above) where the cross beam meets the hub | Hollow box girders with a flat underside 14.5 mm above the tape plane. The fork's cheeks are the hub's side walls. Roofs bridge at most 13 mm. Heights and walls set by the analysis |
| `rear_reach` | 150 (at least 85) | Rear foot and shelf centre behind the front feet, at Y=272. The base's pads and shelf cover Y=87–313, about 230 mm of dashboard top; the dashboard's depth is unmeasured. Kept short because weights cost less than printed length. A longer tail needs fewer weights and puts less total mass on the tape |
| `ballast`, `shelf` | weight envelope 100 × 80 × 20 on a 1.6 mm plate with a rib along its front and rear edges, 22 high at the tail and 6 at the outer rim | 160 cm³: roughly 750 g of 5 g steel wheel-weight segments (assumed 19 × 13 × 4 mm). They hold by their own adhesive; the shelf is beside the tail, level with the rear foot |

### Housing

| Parameter | Value | Note |
|---|---|---|
| `shell_t`, `shell_out`, `shell_gap` | 1.6 wall; outside 3.0 from the parts it hides; 0.5 seams at the end cap and the top cover | The outside is where the first design's 2.5 mm wall and 0.5 mm gap put it. The front face sits 13.05 mm in front of the tablet centre plane (9.9 mm proud of the screen), as before |
| `shell_r` | 14 corner radius seen from the front, 4 mm edge round | The right hooks lose 9 mm 45° corners (`hook_chamfer`) to fit inside the rounded corners |
| Extent | 311.8 wide (±155.9, symmetric about the tablet), Z -88.65 to 89.15, front face to 33.15 behind the tablet centre plane | Open at the back and underneath |
| `key_hole` | Opening in the top cover: 5 beyond `control_x` at each end, 18 deep, 4 corner radius | 60 × 18 mm over the keys' placeholder position, centred on the tablet's edge. The cover's top is 6.5 mm above the keys, so the opening is fingertip-wide. Measure the keys before printing |
| `cover_tab` | Top cover tabs reach 2 under the fixed skin, 0.2 clear above and below | One tab in a pocket in the top of the left wall, 15 long; two under the end cap's top skin, either side of the right roof |
| `cap_snap` | 15 beyond the tablet's right edge, Z ±74 | Two tongues from the end cap pass through windows in the hooks' rear beams and hook behind them; two pads beside them seat the cap on the right lip |

### Planning mass and lever arms

Printed masses are sliced filament weights without supports (docs/validation.md, "Filament weight"), not solid volumes. Hardware is estimated from standard steel fastener sizes. The connector and cable figure is an allowance. Each part's centre of mass is taken as the centroid of its solid shape. Weigh every item before a load test.

| Item | Mass (g) |
|---|---|
| Tablet (nominal) | 500 |
| Cradle, with the housing's left cap and chin | 161 |
| End cap | 26 |
| Top cover | 20 |
| Insert and cover (CD0700) | 12 |
| Connector and cables (allowance) | 40 |
| Shoe | 3 |
| Bridge with fork, tail, shelf and sockets | 96 |
| Three feet | 27 |
| Four M5 × 35 bolts with nuts and washers | 34 |
| **Total without weights** | **919** |
| Weights that cancel the rear foot's pull (default tail, tablet docked) | 574 |
| **Total supported by the tape** | **1,493** |

The first design weighed 1,350 g without weights by solid volumes; sliced the same way it was about 980 g, and 1,480 g with its weights.

At height 0 and pitch 0, without weights, the combined centre of mass is about X=9, Y=28, Z=4 in the installed frame: 94 mm toward the occupants from the front feet's line (Y=122) and 59 mm ahead of the front pads' front edge (Y=87). The dock therefore tips forward about the front feet and the rear foot's tape is pulled upward, even at rest. Treating the three feet as point supports, at the default `rear_reach` of 150:

| Pose | Pull on the rear foot, tablet docked | Tablet removed | Weights that cancel the docked pull |
|---|---|---|---|
| Height 0 or 115, pitch 0 | 5.6 N (1.6 kPa over the pad) | 1.6 N | 574 g |
| Height 115, pitch -15° | 6.3 N | 1.9 N | 646 g |
| Height 115, pitch +15° | 4.8 N | 1.4 N | 493 g |
| Height 0, pitch -15° | 4.9 N | 1.4 N | 495 g |

The feet stand 14 mm further back than before the low range, which is why the weights grew from about 500 g. Where the rear support is fitted the dock leans on it (roughly 10 N at rest at the lowest position) and the rear foot is not pulled; the weights are then not needed for balance. The weights needed scale with 150 / `rear_reach`. The shelf's centre is level with the rear foot in Y, so weights there act at the full `rear_reach`. A lighter dock did not reduce the weights much: most of what was removed sat behind the front feet (carriage, bridge, tray), where it had been helping the balance. Sustained pull is the critical adhesive case, so the weights are set by the balance check in the README, not from this table; test the bond hot with and without the tablet. These numbers are planning inputs, not a load rating.

### Print service

`build_volume` is `[0, 0, 0]`: the service has not supplied its usable ABS volume, so `test_declared_build_volume` is skipped and part fit is unverified. The cradle needs about 306 × 57 mm of bed and 178 mm of height in its candidate floor-down orientation (a 257 mm square if laid diagonally), the bridge with its fork and tail about 198 × 300 mm and 61 mm of height (a 275 mm square if turned 30°), the top cover about 252 × 45 mm and the end cap about 177 × 46 mm; every other part fits a 70 × 70 mm footprint. Enter the volume once known and rerun the suite; split the cradle only if it then fails, and shorten `rear_reach` before splitting the bridge.

### Cable allowance

The keep-outs assume one 5 mm cable (`cable_d`): behind the bay, along the bottom behind the floor, backward through the clip beside the fork (cradle frame), and a corridor beside the fork (X=24–46, Y=66–96 in the installed frame) down to the base. The loop between the clip and the corridor hangs free and is not modelled. Bend radius, plug-to-cable strain reliefs, loop length and the CD0700's second cable are unmeasured.

### Hardware

| Item | Value | Note |
|---|---|---|
| Bolts | 4 × M5 × 35 socket head (ISO 4762), 4 DIN 934 nuts, 4 DIN 125 washers | The only purchased screws (`m5_len`). One washer under each head. Under its washer the tip reaches 34 mm; `validate()` rejects any clamped joint wider than 34.4 mm, where the tip would stop short of the 4 mm nut on its pocket floor |
| Support bolt | 1 | The pitch axis. Fork 32.0 mm wide; head and washer on the -X cheek; nut captive in the +X cheek; through the rail's slot and the shoe |
| Foot bolts | 3 | Socket clamp bars 30 mm long; along Y, head at the front, nut captive at the rear |
| `m5` | 5.6 clearance hole, 8.4 across-flats nut pocket, 4.4 deep, head 8.5 × 5 | [ISO 4762 example](https://www.accu.co.uk/metric-cap-head-screws/652691-SSC-M5-50-TI5): 8.5 head, 5 high, 4 mm hex drive. [DIN 934](https://www.performancefastenersltd.co.uk/_files/ugd/aa5dc8_659865f859d941c2905d0a253d751077.pdf): 8 AF × 4. Ordinary steel or stainless hardware. Bolt holes that print lying down have a teardrop roof; the washer and nut bear outside it |
| `washer5` | 10 OD × 1 | [DIN 125](https://www.westfieldfasteners.co.uk/Datasheets/Washer_FormA_M.pdf) M5: 5.3 ID, 10 OD, 1 thick |

### Joints without screws

Bolts stay only where a joint is set and then locked. The support joint locks on teeth, so the bolt there only has to keep the teeth engaged; the feet lock by friction on a ball, and once all three pads are bonded they carry almost no moment. The other joints hold by shape and carry no stress once assembled.

| Joint | How it holds | Note |
|---|---|---|
| Fork to bridge | One print | The `fork` part exports alone as a trial piece for the joint |
| Height and pitch | One bolt through fork, rail and shoe | Was two bolts, a carriage and a keyed rail |
| Feet | A ball in a split socket, one bolt each | Was two bolts, a yoke and four gap washers per foot |
| Cover and insert to the rear mount | Two tongues from the cover's flange pass through windows in the insert and the mount and hook behind the mount | The tongues take the plug's push in shear. The insert's entry channel is open to the front so the cover and its boss push straight back |
| End cap to the hooks | Two tongues from the cap pass through windows in the hooks' rear beams and hook behind them; two pads seat the cap on the right lip | |
| Top cover to the cradle | A tab in a pocket in the left wall; two tabs under the end cap's top skin, either side of the right roof; a rib on the rear rail | Loose fit, no snap. It goes on before the end cap and comes off after it |
| Weights | Their own adhesive, on an open shelf | Was a tray with a sliding lid |
| `snap` | Tongue 1.8 thick (Z) × 5 wide (X), 1.1 barb, 0.3 window clearance | Catch 0.8 mm deep, 0.2 mm behind the far face. The two tongues of a part have opposite barbs, so the part is located within the clearance and both must be pressed toward the middle to release it. Free length 19 to 23 mm: fitting bends a tongue 1.1 mm, under 1 % strain by beam formulas for a 2 GPa material; unmeasured for the print |
| `snap_x`, `snap_end` | Cover tongues 19 beyond the tablet edge; centres 4.2 beyond the CD0700 body ends; bay ends 4.4 beyond the centres | Same bay size as before (Z ±33.25) |

`tablet_envelope()` is the nominal box with rounded outline corners. It has no edge profile, camera island or other protrusion because none is measured. Collision results depend on this envelope.

## Missing inputs

Each item below blocks the dependent fitted export or qualification, not provisional CAD.

- USB-C port centre, depth and plug engagement travel for both connectors.
- Rear camera position, island protrusion and the recording mode's field of view.
- Button, speaker and microphone opening positions and sizes.
- Tablet edge profile and actual corner radius.
- Essager body and strain relief; CD0700 body as owned (manufacturer image gives 49.3 × 12.7 × 8.9 nominal).
- Downstream cable diameters, bend radii and plug bodies.
- Print service usable ABS build volume, filament identity, slicer settings (walls, infill, supports), dimensional capability and achievable clearances.
- The actual filament's stiffness and strength when hot; the analysis assumes values (docs/validation.md).
- Nominal installed screen pitch for the occupants' eye positions.
- Installation envelope in the target car (a hanging installation, in front of a single-DIN head unit under the dashboard top): dashboard top to the head unit's bottom edge, how far its face and knobs stand in front of the dashboard's front edge, driver sightline, airbag and vehicle-function clearance.
- Usable depth of the dashboard top behind its front edge, and its shape under the tail and shelf; these set `rear_reach`.
- The weights to be used (piece size, mass and adhesive) and the weighed dock, which replace the planning figures for the shelf.
- The dashboard nose profile ahead of the pads and what the rear support will stand against; these set `nose_gap` and the support blocks' length.
