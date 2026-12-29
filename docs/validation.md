# Validation record

This record keeps digital checks apart from physical qualification. Version 1 was printed in PLA and tried by hand (2026-12-24); its record is in the git tag `v1`. **Nothing of version 2 has been printed, loaded, heated, bonded or driven.**

## Test runner

`python3 tests/run.py` renders each case with `openscad --hardwarnings` and fails on any error or warning, including CGAL's. "Empty" needs OpenSCAD's exact empty-object message and no STL; "blocked" needs a solid. An unknown check name fails instead of passing as empty. Bodies are checked as rigid, at their nominal size.

## Cradle

Removal: slide 23 to the left, turn the right end 7.5° toward the occupant about the inner ends of the left panel (6.1° is enough), pull out to the right along the turned tablet. Docking is the same path reversed.

| Test | Check |
|---|---|
| `test_docked_size`, `test_front_size`, `test_front_level_with_glass` | Tablet with cover, front 311.8 × 173.3 with rounded corners; no print in front of the acrylic's face except the rim |
| `test_panel_sizes`, `test_curve_runs_into_the_printed_edge`, `test_panels_fit_and_slide_in`, `test_panels_held`, `test_other_sheet_thickness` | The panels mirror each other, their rounded corners run into the printed edge without a lip, they fit their slots with air at their edges, slide in from above, are held in every direction once the top cover is on; also for 1.8 and 2.4 sheets |
| `test_top_cover`, `test_top_cover_ties_to_the_rail` | Goes on from above, clicks at both ends, is held; its blocks sit in the rail's open end |
| `test_removal_path`, `test_removal_pose_leaves_to_the_front_right` | The whole path is clear for tablet, cover, hinge, stylus pocket and keys, with the largest adapters in place |
| `test_docked_tablet_is_held`, `test_captive_while_plugged` | Up, down, forward, back and right are blocked while docked; while the plug is in, the tablet can neither turn 2° nor lift 2 |
| `test_located_before_the_plug`, `test_crooked_entry` | The right end is guided before the plug touches, in front by the panel's rounded corners from 8.7 before its seat on, 2 before the plug, and nothing blunt stands in the way of a crooked entry |
| `test_detent` | By beam formula: holds 4 N at 70 °C, lets go by 7 N cold, stress and strain within the limits |
| `test_views_and_keys_open`, `test_picture_stays_visible`, `test_openings`, `test_rear_camera_view` | Picture, also from 40° to any side, front and rear camera, speakers and keys stay free, at their assumed places |
| `test_adapter_goes_in_from_behind`, `test_cables_have_room`, `test_clamp_reaches_every_adapter`, `test_adapter_held` | Six example adapters from 6 × 4 to 17 × 8 and 15 × 15: way in with the tablet at its left end, cables, clamp, bolt, nut, washers and key are clear, and the clamp touches the body on both faces |
| `test_clamp_nut_goes_in_and_holds` | Washer and nut slide in under the clamp's shelf, and the slot keeps the nut from turning |
| `test_rear_contacts`, `test_hinge_and_pen_clear` | The cover meets print at the rear contacts, and nothing touches the hinge or the stylus pocket |
| `test_right_stop_prints_without_support`, `test_cradle_is_one_solid` | No loose parts, nothing starting in the air at the right stop |
| `test_samples_export`, `test_usb_sample_takes_every_adapter` | The test pieces are cut from the real cradle and leave the same room |

## Joint, base and feet

| Test | Check |
|---|---|
| `test_height_and_pitch_limits`, `test_rack_engagement` | Rack and teeth seat at each index and clash between indices; the rail backs the shoe at both ends of the travel |
| `test_tablet_below_pads`, `test_dashboard_nose_keepout`, `test_mechanism_hidden_front` | The tablet hangs below the tape faces at zero height at every pitch; nothing comes within 10 of the pads' front edge below them; fork, shoe and base hide behind the front |
| `test_support_clear_of_dock_and_tablet`, `test_base_clears_removal_envelope` | Joint and base clear cradle, clamp, cables and the leaving tablet at three heights and three pitches, the base also with its feet tilted |
| `test_cables_at_extremes` | A 24 long plug and a 5 cable with a bend of 12 at each end of the adapter, and the way of the lower one into the clip, are clear at every height and pitch |
| `test_every_pad_stays_pressed`, `test_weights_fit` | With the weights a pose needs, or those of the worst pose, and 30 g more, each of the three pads is pressed down, tablet docked or out; the shelf holds them, clear of every tilted pad and of the hex key's lane |
| `test_two_axis_foot_adjustment`, `test_curved_dashboard_breaks_flat_contact`, `test_foot_clamps_have_tool_access` | Each pad lies flat on a plane tilted ±15° about both axes, the rear one, which sits under the tail, 15° in any one direction; on a curve of 250 radius it does not; bolts and keys can be reached |
| `test_support_fasteners_clear`, `test_support_parts_export`, `test_base_parts_export`, `test_all_printable_parts_export` | Bolts have room and bear on material; each part is one solid and rests on its bed side |
| `test_declared_build_volume` | **Skipped:** the print service has not supplied its usable volume |

Not checked: the cables' free loop between clip and base, and the upper cable below the clamp.

## Filament weight

Both versions sliced on the same day with the same settings: PrusaSlicer 2.5.0, 0.4 mm nozzle, 0.2 mm layers, 4 walls, 4 top and bottom layers, 15 % gyroid (version 2's feet solid), supports wherever an overhang passes 45°, ABS at 1.04 g/cm³. The service's own slice decides the price.

| Part | Qty | Version 2, model + supports (g) | Version 1, model + supports (g) |
|---|---|---|---|
| Cradle | 1 | 128.0 + 1.4 | 187.6 + 47.5 |
| End cap | 1 | none | 25.8 + 3.7 |
| Top cover | 1 | 33.1 + 2.0 | 20.1 + 1.1 |
| Adapter's clamp; version 1's insert and cover | 1 | 7.5 + 0.0 | 12.6 + 3.4 |
| Shoe | 1 | 4.4 + 0.5 | 4.4 + 0.7 |
| Bridge | 1 | 122.7 + 4.6 | 107.5 + 8.3 |
| Foot | 3 | 10.8 + 0.0 | 9.4 + 0.0 |
| **Whole dock** | | **328 + 9 = 337** | **386 + 65 = 451** |

Version 2 needs 114 g less although it carries 700 g instead of 500. Its bridge, feet and top cover are heavier, because they carry more; the cradle is far lighter, partly because it prints without the supports that version 1 needed. Other slicers make fewer supports for version 1, so the part of the saving that is supports may be smaller at the service. The figure of 391.2 g in version 1's own documents was for 2 walls and cannot be compared with these.

## Structural analysis

| Load | Value |
|---|---|
| Hand | 20 N push or pull on any screen corner; 20 N down on a top corner; 20 N to the right |
| Undocking | 32 N in all: plug 20, catch 7, the rest as friction on the lower pads. The same 32 N against the left stop at the end of the travel |
| Adapter | 20 N on its strapping (tablet pulled off), 20 N on the clamp (tablet pushed on) |
| Right bezel | 10 N at mid height, inward and outward |
| Road | 4 g down, 4 g up, 1 g braking, accelerating and cornering, each with gravity |
| At rest | Gravity, 700 g docked |
| Tablet out | At rest and 4 g down, all weights on the shelf |
| Material, assumed near 70 °C | ABS: E 1,500 MPa, 10 MPa across the layers, so 5 MPa allowed under load (safety factor 2) and 2 MPa at rest. Acrylic: 10 MPa allowed |

**Method** (`fea_dock.py`, `fea.py`). Cradle, top cover, acrylic panels, clamp, shoe, base and feet are exported as one solid in the chosen pose, as if every joint were bonded, and solved as linear elasticity with quadratic tetrahedra. The acrylic gets the ABS's stiffness. The pads' tape faces are fixed; with `--prop` also the floor plate's two straight rear edges, 40 × 10 each, where the rear support's blocks are stuck on. Weights and adapter are added masses. The tablet with its cover is rigid and not bonded: it can only press on the pads, the rear contacts, the back of the acrylic and the stops. For each load a small optimisation finds the contact forces, none of them pulling, that hold it with the least elastic energy, gaps included; the script stops if they do not add up to the load within 1 %. Stress is the 99.5th percentile by volume in each region, because peaks at sharp inside corners depend on the mesh. Every member of the bridge and the neck of every foot is a region of its own: in a larger one its stress would drown, as it did in the first version of this record, which missed necks loaded to 14 MPa. Where walls and top layers do not fill a member's thickness, its stress is raised for the hollow middle: 5 % at the joint, 14 % in the bridge, 4 % in the floor. The feet print solid.

| Load | 0 mm, 0° (support) | 0 mm, -15° (support) | 65 mm, 0° | 65 mm, -15° | 115 mm, 0° | 115 mm, -15° | 115 mm, 15° | Highest in |
|---|---|---|---|---|---|---|---|---|
| At rest (limit 2 MPa) | 50 % | 51 % | 51 % | 54 % | 51 % | 51 % | 50 % | right front neck, 1.1 MPa |
| 4 g down | 80 % | 81 % | 82 % | 86 % | 82 % | 81 % | 80 % | right front neck, 4.3 MPa |
| 4 g up | 80 % | 81 % | 82 % | 85 % | 81 % | 81 % | 80 % | right front neck, 4.3 MPa |
| 1 g braking, accelerating, cornering | 22 % | 23 % | 27 % | 27 % | 31 % | 28 % | 27 % | right front neck, 1.6 MPa |
| Tablet out, at rest (limit 2 MPa) | 50 % | 51 % | 51 % | 51 % | 51 % | 51 % | 50 % | right shelf, 1.0 MPa |
| Tablet out, 4 g down | 80 % | 81 % | 81 % | 81 % | 81 % | 81 % | 80 % | right shelf, 4.1 MPa |
| 20 N push on a corner | 58 % | 59 % | 53 % | 56 % | 72 % | 75 % | 69 % | hub, 3.7 MPa |
| 20 N pull on a top corner | 50 % | 44 % | 58 % | 68 % | 75 % | 80 % | 68 % | hub, 4.0 MPa |
| 20 N pull on a bottom corner | 56 % | 63 % | 60 % | 59 % | 71 % | 72 % | 68 % | hub, 3.6 MPa |
| 20 N down on a top corner | 84 % | 79 % | 87 % | 87 % | 84 % | 80 % | 82 % | upright, 4.4 MPa |
| Undocking, 32 N | 86 % | 87 % | 92 % | 93 % | 88 % | 86 % | 89 % | right side wall, 4.7 MPa |
| Pulled off or pushed onto the plug, 20 N | 86 % | 87 % | 91 % | 91 % | 88 % | 86 % | 86 % | right side wall, 4.5 MPa |
| 32 N against the left stop | 45 % | 45 % | 45 % | 44 % | 55 % | 54 % | 53 % | left beam, 2.8 MPa |
| 20 N to the right | 23 % | 21 % | 32 % | 32 % | 42 % | 40 % | 41 % | right beam, 2.1 MPa |
| 10 N on the right bezel | 23 % | 21 % | 30 % | 37 % | 37 % | 40 % | 33 % | hub, 2.0 MPa |

The table shows the highest stress of any member as a share of its limit, at 1,590 g on the shelf. "Rim" is the printed edge in front of the acrylic, "top edge" the top cover's front edge, "feet" everything up to 10 above the pads, "hub" the bridge's middle under the fork. "Upright" is the wall behind the lower pads; its left end was the highest place of all, 95 %, until the gusset at the side wall was made longer, and now reaches 67 %. The acrylic stays below 28 % of its own limit. Elements are 3 long, surfaces true to 0.2. The same part under the same load usually reads up to 10 % differently from one mesh to the next, so 95 % and 104 % would mean the same thing: at the limit. The highest pose, 65 mm and -15°, was run twice: 93 % and 92 %.

**The rim beside the left panel** was the tightest place while that panel had a straight edge: 99 % when someone pulls the lower left screen corner with 20 N. With the panels' rounded corners the same pull loads it to at most 63 %, because it lands on the corner, close to the slot. Its highest value now comes from 20 N down on the top left corner: 64 to 70 % in four of the five poses without the support, and 78 % in the fifth (65 mm, 0°). A finer model of the lower left corner alone gives 4.9 MPa at the rim's inner end against an assumed strength of 10 MPa in a hot car, and 7.7 MPa if the whole pull landed on the panel's side edge instead; the straight panel read 9.2 MPa there. Single points in the sharp corner read higher. The hot hanging test of the left test piece (4 kg on that edge, [test-pieces.md](test-pieces.md)) still decides; if the rim gives, set `rim_t` from 2.0 to 2.4.

**The front feet's necks** are the tightest place in a close-up. Where a neck meets its ball there is a sharp inside corner; the 4 mm around it, measured alone in the four poses 0 mm and 0°, 65 mm and 0°, 115 mm and 0°, 115 mm and -15°, read up to 5.2 MPa at 4 g (103 %) and 1.3 MPa at rest (65 %). These four were calculated before the dock became 29 g lighter; the necks are unchanged, and in the five poses compared the force and moment through them fell by 1 to 3 %. A thicker neck would meet the socket when the foot is tilted. The feet must print solid: with 15 % infill the necks would bear about a quarter less.

**Stiffness.** A tap of 5 N on a screen corner moves it by at most 1.1 mm at the top and 0.6 mm at the bottom without the rear support, and 0.05 mm with it. 10 N on the right bezel move it 0.05 to 0.40 mm against the tablet beside it with the support and 0.31 to 0.54 mm without. Against the tablet's centre these are 0.19 to 0.42 mm and 1.3 to 1.7 mm: without the support the whole dock turns with the tablet.

**Hollow insides.** The table corrects the stress of partly hollow members, but the model still gives them the stiffness of solid ones. A rougher check with the walls as they are sliced puts the joint at 109 % of its limit, the hub at 107 %, the clamp at 104 % and the rim beside the panel at 103 % (111, 106, 107 and 99 % before the dock became lighter). It overstates bending. Read literally, the safety factor in a hot car is about 1.8 there instead of 2.

**The rail under its bolt.** The table leaves the bolt's own squeeze out. A model of 60 mm of rail, squeezed with 1,000 N, gives 20 MPa in the rail's 2 mm side walls if the fork and the shoe share the load, and 15 to 31 MPa if they only press on it. With the earlier 2.8 mm walls these were 19 and 9 to 17 MPa. A bolt pulled tight by hand can reach more than 1,000 N. So tighten it only until nothing moves; the joint's samples decide. Walls of 2.4 or 2.8 (`rail`) would cost 5 or 11 g.

**What it does not cover:** layer bonds, print defects, bolt preload, teeth, snaps, tapes, the dashboard, fatigue, creep over months, impact. The material values are assumptions for a generic hot ABS. The rear support is modelled as rigid and bonded over the whole of its two edges, so it also holds in tension; a soft or merely pressed block carries less. Poses between the lowest and 65 mm were not run. It sizes the parts for a first print; the checks below still decide.

## Physical protocols (all UNRUN for version 2)

Proposed development checks, in this order, before any installed or road use. They are not safety ratings. Record every result as pass, fail or UNRUN, with the inputs used.

1. **Test pieces.** As in [test-pieces.md](test-pieces.md): fit, plug, catch force, hot strength of the slots and of the clamp's strapping. Correct the parameters, then print the dock.
2. **Print inspection.** Record source revision, overrides, filament grade and batch, printer, nozzle, layers, walls, infill, supports. Measure the cradle's length and height, bores, nut pockets, tooth form and flat tape faces. Reject cracks, warped pads and closed slots.
3. **Joint samples.** `slide_sample`, `shoe` and `fork`: bolt, key and nut fit, the rail's walls uncrushed after tightening, seating at every index, cheeks spreading without cracks, no slip under load.
4. **Repeated docking.** 100 cycles with the unpowered tablet, looked at after 0, 10, 50 and 100: force, catch, wear, scratches, position of the plug. Any unintended unplugging, crack, jam or side load on the port is a failure.
5. **Mass, load and locking.** Weigh every part and the weights. Fix the base to a sacrificial plate, load a surrogate mass, and test full height at both pitch extremes, fore and aft, sideways and vertically. Run the README's balance check. Any slip, skipped tooth, cracked layer or permanent bend is a failure. Set loads and limits before raising them.
6. **Heat and creep.** Measure cabin and mount temperatures parked in the sun first. Proposed soak: 8 hours under measured surrogate load, three hot and cold cycles, on a fixture without the tablet. Progressive creep, a loose clamp, a strap or bond that lets go is a failure. A short soak does not establish long-term life.
7. **Adhesive.** Select the tape with its supplier for the printed surface and the dashboard material; test on expendable surfaces first, removal included. Damage-free removal from the actual dashboard stays unproven until tested.
8. **Electrical and cables.** Charging and audio in use, through the full height and pitch range and the removal, with connector temperature, dropouts and cable tension recorded.
9. **Vehicle placement and vibration.** Before bonding, check driver's sightline, vents, controls, airbag covers and deployment paths, rear camera's view and the room to take the tablet out. Then engine running, then low speed, then rough surfaces, each with a surrogate mass first and witness marks filmed at each joint.

## Qualification status

| Gate | Digital evidence | Physical status |
|---|---|---|
| Removal path and retention | Swept path and blocked moves pass for the sizes read from photos | UNRUN; real cover, clearances and catch force unmeasured |
| Panels in their slots | Fit, holding and stress checked | UNRUN; sheet thickness, hot strength, rattle |
| Adapter and clamp | Six example sizes, stress of the clamp | UNRUN; tapes when hot, real adapter, electrical function |
| Joint | Indexing, fasteners, clearances; stress with the joint bonded | UNRUN; clamp force, tooth strength, slip |
| Low placement and rear support | Hidden mechanism, nose allowance; stress with two rigid blocks | UNRUN; real dashboard, blocks and their bond |
| Feet, base and weights | Flat contact on tilted planes, balance from sliced masses | UNRUN; real contact, socket grip and creep, balance |
| Printable parts | Clean exports, one slicer run | UNRUN; service's review, build volume UNVERIFIED |
| Heat, creep, adhesive, vibration, road | Stress analysis with assumed hot values only | UNRUN |
| Sightline, airbag, vehicle functions | No vehicle model | UNRUN |
| Crash retention | Not assessed | UNQUALIFIED |

The source and samples support the next fit iteration. They are not an approval to install.
