# Prototype validation record

This record separates digital geometry checks from physical qualification. No printed part, connector, tablet, dashboard, tape bond or vehicle has been tested.

Run the digital checks with `python3 -m unittest discover -s tests -v` (WSL Python 3, OpenSCAD 2021.01).

## Test runner

`tests/test_geometry.py` renders each case with `openscad --hardwarnings --export-format binstl` in a temporary directory. A render fails on any `ERROR`, `WARNING` or `EXPORT-WARNING` line, including CGAL warnings that exit 0. An expected-empty result needs exit code 1, the exact `Current top level object is empty.` diagnostic and no STL. A nonempty result needs a binary STL whose size matches a positive facet count. An unknown fixture name fails instead of passing as empty. This is not mesh-topology analysis.

## Cradle candidate

Removal: slide 8 mm left (`release_travel`), yaw 12 degrees clockwise from above (`release_yaw`) about the rear contact line at X=0 on the tablet back, then pull out along the tablet's own plane toward the occupant's right. The top is closed (2026-11-21), so the tablet cannot lift out. Installation is the same path reversed. All values are provisional.

| Feature | Geometry | Purpose |
|---|---|---|
| Floor | Contact at the tablet bottom | Support |
| Central rear contact | Front wall of the 14 mm box rail at X=0; bevelled 15 degrees (`yaw_relief`) on its left | Yaw pivot; inward stop |
| Left yaw pocket | Wedge behind the left half, 15 degrees from the tablet back | Lets the left end move inward |
| Left wall | 0.5 mm beyond the fully slid left edge | Slide stop after release travel |
| Left lip | 5 mm over the front bezel, full height | Blocks the left edge moving outward |
| Left roof | 14 mm along the top edge from the docked left edge; its underside rises from the lip toward the rear at 40 degrees from vertical and passes 0.5 mm above the tablet's front top edge | Upward capture (the detent relies on it); the yawed left end swings in behind it |
| Right lip and corner hooks | Front overlap 7.5 mm (`release_travel - clearance`) along the whole right edge, right stop at both corners; open above the tablet's corner | Block yaw while the plug is engaged; right stop |
| Right roof | Over the top edge from 16 mm left of the right corner to the hooks; no front overlap; its underside rises from the rear rail toward the front and passes 0.5 mm above the tablet's rear top edge | Upward capture of the right end at every slide position while the plug is in; the yawed tablet pulls out in front of it |
| Top cover | Separate part over the top between the two roofs and behind the left roof; front edge 0.5 mm above the tablet's top edge; one 60 × 18 mm opening over the keys and a relief over the front camera | Blocks a lift after the yaw, so the tablet leaves only sideways; hides the top edge |
| Detent | 30 × 6 × 2 mm floor tongue rooted toward the centre; 45-degree bump | Automatic detent; compliant, excluded from rigid checks |

Contact faces (floor, rear contact, right stop) sit on the tablet faces. Faces the tablet moves past keep `clearance` (0.5 mm). USB engagement is assumed to be 6 mm until measured. `validate()` rejects a release travel that does not exceed `plug_engagement + clearance`, and a yaw relief that does not exceed the release yaw.

The pull-out sets the yaw needed: the tablet's back must pass in front of the end cap, which takes about 8 degrees for the full tablet; at 12 degrees it clears the cap's front face by about 9 mm. The 100 mm motion sample is too short to leave that way (its back would need about 13 degrees to pass its hooks) and has no top cover, so it lifts out after the yaw, as the dock did before; it needs about 4 degrees to lift past the left roof. Both use 12 degrees so the sample tests the same slide and yaw. The sloped roofs touch the tablet's top edge along a line, not a face, and a lifting tablet is pushed inward at the left (blocked by the right lip while the plug is in) and outward at the right (into the right lip). The full tablet's right edge swings about 25 mm outward during the yaw; keep hands and cables clear there.

The detent bump apex is 1.5 mm (`detent_rise`) above the floor and 1 mm (`detent_preload`) inside the docked lower-left corner arc. Its contact normal is about 22 degrees from vertical. Most spring force therefore lifts the tablet against the roofs (taking up their 0.5 mm clearance) and only about 0.4 of it pushes the tablet right against the right stop. A higher rise steepens the holding face. Holding force, tongue strain (about 0.5 % at 1.5 mm tip deflection by beam estimate) and fatigue are physical tests.

## Digital motion checks

| Test | Fixture | Result |
|---|---|---|
| `test_slide_then_yaw_then_pull_clearance` | Slide, pull (full size: one tablet width along the yawed plane) and lift (motion sample): hull of the stage's start and end envelopes (exact sweep for a convex body in translation). Yaw: 25 poses at 0.5-degree steps including both ends | Empty intersection with the rigid cradle, end cap and top cover, full size and motion sample |
| `test_released_lift_is_blocked` | 2 mm lift after the slide and the yaw, full size | Intersects the top cover |
| `test_connected_yaw_is_blocked` | 1-degree yaw at 0, 50 and 100 % of `plug_engagement` | Intersects the right hooks |
| `test_docked_lift_is_blocked` | 2 mm lift, checked separately on the left and right halves | Intersects the left roof and top-right hook |
| `test_connected_lift_is_blocked` | At 0, 50 and 100 % of `plug_engagement`: 2 mm lift, and a 1-degree roll of the right end up about the slid left end (after taking up the left roof clearance), right half only | Intersects the right roof or hooks |
| `test_docked_left_edge_outward_is_blocked` | 2 mm outward translation, left half only | Intersects the left lip |
| `test_detent_engages_docked_tablet` | Docked tablet against the bump | Intersects |
| `test_pull_without_enough_yaw_collides` | Pull (full size) and lift (sample) after 0.5 degrees | Intersects the right hooks and the left roof (negative control) |

The rigid cradle is everything except the detent bump above the floor, so along the checked path the tablet touches only the bump, whose height equals `detent_rise` by construction. Each tablet face is inset 0.01 mm (`collision_eps`) to avoid OpenSCAD's zero-volume face-contact export. Probe displacements exceed `clearance + collision_eps`. Fixture transforms are explicit matrices written independently of `tablet_pose()`.

A rotation probe about the right hook line was rejected: with a zero-overlap lip it still caught the back-left corner on a 0.03 mm sliver, a false pass.

The final review found that the first candidate let the right end lift up to about 2.5 mm at 5 mm of slide with the plug still engaged, loading the port; the right roof and `test_connected_lift_is_blocked` were added for it.

Limits: these checks do not prove poses between yaw samples, combined escape paths other than lift and roll during a partial slide, a pull that is not along the tablet's plane, forces, tolerance stacks or deformation. The envelope has no edge profile or camera island.

## Connector candidate

The cradle carries a rear mount behind a right-side bay, tied to both corner hooks by side rails at its outer edge. Each connector has its own insert with the same outer envelope and the same two tongue windows. One cover fits both inserts. There are no screws in the bay.

- **Insert.** The body slides in from the right into a pocket that fits it with `insert_clearance` on every side; its plug shell passes through a hole in the wall facing the tablet. The insert's front wall conceals the body from the occupant view. The CD0700's two outlets and the Essager's downward cable channel open to the front, so cables lay in from the front.
- **Cover.** A right side plate closes the entry, and a boss stops the body against plug insertion. Two printed tongues from the front flange pass through windows in the insert and the rear mount and hook behind the mount; their barbs face opposite ways. The insert's entry channel is open to the front, so the cover and its boss push straight back. The cover clears the outlets and installs with the downstream cables already plugged in.
- **Retention.** Extraction load (tablet sliding left) goes through the insert's tablet-side wall. Insertion load goes into the cover boss. The pocket holds the body in Y. **Open, failing gate:** the CD0700 outlets are sized for the placeholder downstream plug bodies (12 × 8 mm), which are as large as its end faces, so along Z (the downstream plug axis) the body is held only by its own plug shell in the insert's plug hole and, when docked, by the tablet port. Plugging or unplugging a downstream cable then loads the tablet port. Until the real plug bodies and end faces are measured and end ledges or a clamp are added, plug and unplug the CD0700's downstream cables only with the tablet removed. The Essager body is held in Z by its pocket.
- **Stops.** The tablet's right stop is in the corner hooks. The insert face stays 0.5 mm from the tablet edge, so the plug is never the end stop.

Assembly order:

1. Slide the unpowered body into its insert from the right.
2. Place the insert against the rear mount.
3. Plug the downstream cables in through the front-open outlets and press the cables into their channels.
4. Push the cover straight back until both tongues click behind the rear mount.

| Test | Check |
|---|---|
| `test_both_insert_interfaces_match` | Each insert stays inside the common envelope; insert, cover (with its tongues) and cradle do not overlap; body and plug clear every part |
| `test_connector_body_captured` | 1 mm shifts of body plus plug in ±X, ±Y and ±Z meet the insert or cover |
| `test_essager_body_held_in_z` | The Essager body alone, shifted 1 mm along ±Z, meets its insert |
| `test_cd0700_body_held_in_z` | Same for the CD0700: **expected failure**, the open gate above |
| `test_connector_clear_before_yaw` | Both configurations: insert, cover, body and downstream witnesses clear the slide sweep; with the plug added they clear 13 yaw poses (1-degree steps) and the pull sweep. The plug is out of the tablet before the yaw starts |
| `test_cable_outlets_open` | Downstream plug or strain-relief witnesses plus 10 mm of cable clear insert, cover and cradle |
| `test_device_feature_clearances` | Camera cones, speaker and key keep-outs clear cradle, insert and cover; the witnesses render nonempty |

Intended contacts (insert against the rear mount and against the cover) are separated by 0.01 mm in the fixtures so face contact does not count as overlap. Witnesses are placed from the documented rules in the fixture file, not from the CAD modules.

Limits: these checks use guessed seated transforms. They do not establish electrical seating, zero port stress, plug alignment tolerance, cable bend radius or the downstream route behind the tablet. The top CD0700 plug sits next to the assumed right speaker opening.

### Fit samples

Export `part="fit_sample"` (the cradle's right side from the top hook down past the bay), plus `part="insert"` for each connector and `part="cover"`, at `insert_clearance` 0.3, 0.5 and 0.7:

```
openscad --hardwarnings --export-format binstl -D 'part="fit_sample"' -o build/prototype/fit_sample.stl cad/dock.scad
openscad --hardwarnings --export-format binstl -D 'part="insert"' -D 'connector="cd0700"' -D insert_clearance=0.5 -o build/prototype/insert_cd0700_0.5.stl cad/dock.scad
openscad --hardwarnings --export-format binstl -D 'part="cover"' -D insert_clearance=0.5 -o build/prototype/cover_0.5.stl cad/dock.scad
```

Label every printed piece with its connector and clearance. Assemble unpowered first. Hold the bare tablet's right edge against the top hook's stop and measure plug axial alignment, seating depth, extraction distance, body restraint and cable bend. Inspect the 0.8 to 1.2 mm tablet-side wall on every sample. Any tablet load through the USB port, or a stop that lets the plug bottom before the tablet reaches the hook, is a failure.

Physical checks, all UNRUN: connector fit, alignment and seating, extraction and insertion retention, charging during use for both connectors, CD0700 audio, cover fitting with cables connected, real camera view, speaker, microphone and key clearance.

## Central support candidate

- **Arrangement.** A fork with two cheeks, printed as one piece with the bridge, straddles a hollow box rail on the cradle's back. One M5 × 35 bolt through both cheeks and a slot in the rail is the pitch axis and the only fastener: tightened, it squeezes the stack plain cheek, rail, shoe, toothed cheek. Height moves the cradle along its own pitched vertical, behind the tablet, so nothing stands under the pitch axis and the screen can hang below the tape faces with the fork hidden behind it (design brief revisions 2026-11-19 and 2026-11-20).
- **Height.** The rail's +X side carries a rack of horizontal ridges (2.5 mm pitch, 0.9 mm high, flanks 40° from vertical) over the whole travel. The shoe has the matching rack. Clamped, the height can only sit on a 2.5 mm index. The bolt in its slot also stops the travel at both ends.
- **Pitch.** The shoe's other face and the +X cheek carry matching 5-degree face teeth (Hirth form) on a ring of 11 to 19 mm radius; the -X cheek and the rail's -X side are plain. Every index from -15 to +15 degrees meshes with 0.2 mm axial play. 1 degree off an index the teeth collide.
- **Rail.** A 14 × 40 mm box of 2.8 mm walls with cross webs either side of the slot, from the floor to the tablet's top edge. Its front wall is the tablet's rear contact. The closed section is there for twisting stiffness: pushing a screen corner twists the rail between the floor and the clamp.
- **Adjusting.** Do this with the tablet removed and one hand under the cradle. Loosen the bolt about four turns, spread the cheeks about 2 mm so the rack and the teeth clear, move to the next index, reseat and tighten. Both settings are free while the bolt is loose. Do not force the joint across engaged teeth.
- **Fitting the cradle.** The cradle goes onto the fork from the front: the rail slides back between the cheeks, the shoe drops in between the rail and the +X cheek, and the bolt goes through from the -X side.
- **Cable.** The route runs behind the bay, along the floor's back edge and backward through a clip beside the fork. From the clip a free loop reaches a corridor beside the fork down to the base. The loop needs at least about 80 mm of cable plus bend allowance and must not sag below the tape plane or into the joint.

| Test | Check |
|---|---|
| `test_height_and_pitch_limits` | Height outside 0–115, off the 2.5 mm index, pitch outside ±15 and pitch off the 5-degree index are rejected; all seven pitch indexes mesh at heights 0 and 115; ±1 degree off -15, 0 and +15 collides; heights 0, 2.5, 57.5 and 115 mesh at both pitch limits; half a rack pitch off an index collides |
| `test_rack_engagement` | The rail's rack side backs both ends of the shoe at heights 0 and 115; `validate()` rejects a pivot too low for the fork's printable front edge |
| `test_support_and_cable_clearance_at_extremes` | At heights 0/57.5/115 and pitch -15/0/+15: the slide and pull sweeps and 7 yaw poses clear fork and shoe; cradle, housing, connector hardware, fork and shoe do not overlap; the cable route and corridor are clear; the camera, speaker and key keep-outs clear the support |
| `test_support_fasteners_clear` | At the same nine poses: the bolt's shank, washer, head, a 60 mm hex-key path and seated nut clear every part; rings under the washer and the nut lie inside material outside the bolt hole's teardrop roof. A fork too wide for the bolt is rejected |
| `test_fixture_does_not_shadow_cad` | No fixture name replaces a CAD module, function or variable |

The shadowing test exists because a fixture helper named `along_x` once silently replaced the CAD module of the same name inside every check, halving every bolt hole and the lug radius.

Limits: the cable keep-outs are free volumes, not a simulated cable. The loop between clip and corridor is not modelled at all. The teeth and ridges are rigid solids; tooth strength, cheek flex during adjustment, clamp force and slip under load are physical tests. The pitch axis is 28.5 mm behind the tablet's centre plane (76 mm before), which shortens the lever the tablet's weight has on the joint.

## Low placement

| Test | Check |
|---|---|
| `test_tablet_below_pads` | At zero height and every pitch index the tablet reaches at least `pad_drop` (5 mm) below the tape plane. Negative control: with `tablet_bottom_z` = -14 the +15° pose no longer does |
| `test_dashboard_nose_keepout` | At heights 0/57.5/115 and pitch -15/0/+15, nothing (cradle, housing, end cap, connector hardware, docked and tilted-out tablet, cable route, fork, shoe) enters the region below the tape plane within `nose_gap` (10 mm) of the pads' front edge |
| `test_mechanism_hidden_front` | At zero height and pitch -15/0/+15, the occupant-view silhouette of fork, shoe, bridge and feet lies inside the silhouette of the tablet and housing |

Limits: the keep-out assumes a level dashboard ahead of the pads and no foot tilt. A real nose radius, a rising dashboard or tilted feet change it. The front-view check is an orthographic projection: an occupant whose eye is above the tablet sees over its top edge to what stands behind it. What stands behind the screen below the dashboard top (a head unit's face and knobs, vents) is not modelled; `tablet_bottom_z` must be set from a measurement. At zero height the fork's top is 6.65 mm below the tablet's top edge. At full height the base shows below the housing.

## Housing

The housing is one rounded shell (14 mm corners seen from the front, 4 mm edge rounds) around the front, sides and top, open at the back and underneath. Its outside is where a 2.5 mm wall put it (`shell_out`); the wall is now 1.6 mm, four 0.4 mm lines, so it prints solid whatever the infill. Its front face stands 9.9 mm proud of the screen. To keep the removal path free it covers the screen only where the cradle already does (5 mm lip on the left, 7.5 mm lip and hooks on the right), and has a 6 mm chin under the tablet and a 6 mm edge above it. The left end and the chin are part of the cradle print. The right end cap is separate and comes off for connector access. Two pads seat it on the right lip, and a printed tongue beside each passes through the hook's rear beam and hooks behind it. Under the left cap's top skin a fill leans out from the cradle's left wall, so the skin prints without support.

The top between the two corner roofs, and behind the left roof, is the top cover (2026-11-21, at the user's request: a closed top, with the tablet leaving sideways instead of upward). Its front edge passes 0.5 mm above the tablet's top edge, so the yawed tablet swings out under it. It has one 60 × 18 mm opening over the power and volume keys (`key_hole`; the keys' position is a placeholder) and a shallow relief in its front edge for the front camera's assumed view cone, which the edge would otherwise clip by 0.8 mm. It is a separate part because a top skin printed over the open cradle stands on supports from the floor: sliced in one piece the cradle went from 176 g to 279 g. Printed top face down the cover is 20.1 g and 1.1 g of supports. No screws or snaps hold it. It is laid on 2.5 mm to the right and pushed left, so a tab enters a pocket under the top skin in the left wall; the end cap's top skin then lies over two tabs at its right end, which straddle the right roof, and stops it sliding back. A rib rests on the top-right rear rail and another stiffens its rear edge. It carries no load: the two roofs still hold the tablet down.

| Test | Check |
|---|---|
| `test_slide_then_yaw_then_pull_clearance` | Now includes the housing, end cap and top cover |
| `test_device_feature_clearances` | Now includes the housing, end cap and top cover: the key keep-out passes through the cover's opening and the front camera's cone through its relief |
| `test_top_cover_fit` | Seated, the top cover clears cradle, end cap and connector hardware; with the end cap off it reaches its seat from 2.5 mm to the right; the end cap then pushes on over it from 25 mm out |
| `test_top_cover_held` | A 1 mm move of the seated cover meets the left wall's pocket (up, left half), the end cap (up, and to the right), the pocket and the right roof (forward and back) and the rear rail (down) |
| `test_housing_fit` | The end cap, with its tongues through the hooks' rear beams, clears cradle, inserts, cover with its tongues, connector bodies, downstream plugs and cable route for both connectors |
| `test_snaps_hold` | A 1 mm pull forward or push to the right on the end cap or the cover meets the cradle; the insert moved 1 mm up or down meets the cover. Without barbs the cap and cover pull straight off |
| `test_snaps_go_in` | End cap and cover reach their seats along a straight push from 25 mm out, with either connector and its cables in place. Run without barbs, which the tongues spring over; with them the rigid shapes are blocked |

Physical checks, all UNRUN: surface finish and paint, seam gaps at the end cap and the top cover, whether the loose top cover buzzes on the road, a fingertip's reach to the keys through the opening, stiffness of the 1.6 mm walls, speaker sound through the closed ends (the side speakers now vent to the back only), and appearance from the actual seats.

### Support coupons

Export `slide_sample` (the cradle's rail on a piece of its floor, with the whole slot and rack), `shoe` and `fork` (the fork alone on a foot plate) before printing the full cradle and bridge:

```
openscad --hardwarnings --export-format binstl -D 'part="slide_sample"' -o build/prototype/slide_sample.stl cad/dock.scad
```

Check bolt insertion, hex-key access, nut seating, washer bearing, full thread engagement without bottoming, positive engagement of rack and teeth at every index, that the cheeks spread far enough to change an index without cracking, and no cracked layers. The coupons omit the full cradle's lever arm. Physical checks, all UNRUN: clamp holding force, tooth and ridge strength and wear, cheek flex, slip under the declared load, how much the bolt loosens after heat cycles, cable slack through the full height range at every pitch index with the cables connected and no load on the tablet port.

## Standard feet

All three feet are the same part (`tape_foot`): a flat tape pad with stiffening ribs and a ball on a neck. Each ball sits in a split socket on the bridge; one M5 × 35 bolt through the socket's clamp bar pinches it shut. A pad therefore tilts up to 15 degrees about X and about Y at once (and turns freely about its neck) and locks with one bolt. The front sockets end a cross beam under the fork; the rear socket sits beside a tail, `rear_reach` behind the front feet, with an open shelf for the weights on the tail's other side. Set `foot_pitch=[left, right, rear]` and `foot_roll=[left, right, rear]` within ±15 degrees. These angles rotate standard parts; nothing generates a dashboard contour.

| Test | Check |
|---|---|
| `test_two_axis_foot_adjustment` | Angles beyond ±15 are rejected. For each foot at neutral and the four corner combinations, a planar fixture built from the fixture's own matrices carries the pad: a 0.25 mm film 0.05–0.3 mm below the plane over the whole pad footprint lies inside the fixture, a matching film 0.05–0.3 mm above the plane lies inside the CAD pad (full flat contact within 0.05 mm), and no part of the foot enters the fixture. A 1-degree mismatch between fixture and foot fails this. The bridge with its sockets never overlaps a pad, rib, neck or ball, with the other feet at the opposite corner. A two-element angle list is rejected |
| `test_curved_dashboard_breaks_flat_contact` | On a 250 mm radius dashboard (axis X) tangent at the pad centre, the flat pad's contact film is not wholly inside: about 2.5 mm gap at the pad ends. Tangency is not contact |
| `test_weights_fit` | A block the size of the stated weight envelope (100 × 80 × 20) sits on the shelf clear of the bridge and of every pad at every angle combination, and the shelf plate lies under all of it. A block 1 mm larger per face meets the ribs. `rear_reach` = 80, which would put the shelf over the front pads, is rejected |
| `test_foot_clamps_have_tool_access` | At the same angle combinations: all three bolts' shanks, washers, heads, 60 mm hex-key paths and seated nuts clear every base part and all three dashboard planes; rings under each washer and nut lie inside material |
| `test_base_clears_removal_envelope` | At heights 0/57.5/115 and pitch -15/0/+15 the slide and pull sweeps and 4 yaw poses clear the base. At height 0 (the lowest cradle) and all three pitches, cradle, housing, connector hardware, cable keep-outs and shoe clear the base at every foot angle combination |

The tool-access check assumes the cradle is off while the feet are set: stand the base on the surface, set all three feet without rocking, tighten the three socket bolts (heads at the front), then fit the cradle, weights and tape. The bridge's underside is 14.5 mm above the pad plane on a flat surface; a dashboard that rises under it must not touch it.

Limits: a ball joint locks by friction only. Once all three pads are bonded the joints carry almost no moment, so a relaxed clamp shows as a rattle, not as a moving dock; a debonded pad is a failure either way. The socket's grip, the force to snap a ball in, and creep of the clamp are physical tests.

Physical checks, all UNRUN: contact on the real dashboard surface and other dashboards (curvature, soft skins, texture, coatings, aged material), rocking after the clamps are tightened, socket friction and bolt torque, hot creep at the sockets, adhesive selection, bond and removal damage, driver sightline, vent and control access, and airbag cover and deployment-path clearance. Reject a placement without full flat contact; do not fill a substantial gap with stacked tape. A different location or pad concept may be needed if the real dashboard falls outside this model.

## Motion sample

`part="motion_sample"` is `cradle(100, 60)`: the same clearances, hook overlap, roof, lip, pocket angle and detent around a smaller tablet. `part="surrogate"` is the matching 100 × 60 × 6.3 mm dummy with the tablet's provisional `corner_r`, so the detent contact matches the full cradle. The sample does not reproduce the full tablet's lever arm or mass. It contains no connector or device cutouts. Do not force a real tablet into it.

```
openscad --hardwarnings --export-format binstl -D 'part="motion_sample"' -o build/prototype/motion_sample.stl cad/dock.scad
openscad --hardwarnings --export-format binstl -D 'part="surrogate"' -o build/prototype/surrogate.stl cad/dock.scad
```

Add `-D clearance=0.3` (or 0.7) to the `motion_sample` command for clearance variants (the surrogate does not change), and mark each printed piece with its value.

Test procedure: deburr both pieces. Seat the surrogate (installation: place it tilted, press the right edge inward until flat, slide right over the detent). Then remove it: slide left against the detent to the wall, press the left edge inward, lift. Record any interference before changing a clearance, and recheck full-size geometry after any change.

Physical checks, all UNRUN: slide force, tongue deflection and recovery, bump wear, automatic reseating, retention under upward and outward load, repeated cycles, actual USB disengagement margin, screen/bezel coverage of the 7.5 mm hooks and 5 mm lip, and hot ABS creep.

## Printable exports

`test_all_printable_parts_export` renders all 14 printed pieces (the eight dock parts, with both inserts, and the five samples, one of them the fork alone) in their candidate bed orientations: the cradle, motion sample, fit sample and rail coupon floor down, the end cap on its outer side, the top cover top face down, the bridge and the fork underside down, the shoe on a flat side, the inserts and cover entry side down, the foot pad down. Each must render without diagnostics, form one connected solid and rest on Z=0; the surrogate must measure 100 × 60 × 6.3 mm. A solid is counted from the STL as a closed shell with positive volume, so the closed cells of the rail and the girders do not count as extra pieces. `test_declared_build_volume` is **skipped** because the service has not supplied its usable volume; part fit is UNVERIFIED. By the exported sizes, a 256 mm cube would reject the cradle (305.8 × 56.9 × 177.8 mm floor down; laid diagonally it needs 257 mm) and the bridge with its default tail (197.8 × 285.7 × 77.1 mm), which needs a 300 mm bed. Bed sizes for every part are in the README.

A candidate orientation, a connected solid and a clean export are not slicer approval, mesh qualification or a print-quality result.

## Filament weight

The print service charges by grams of filament, supports included. `grams.py` slices each exported STL with PrusaSlicer 2.8.1 from the command line, once without and once with supports, and reads the filament weight from the G-code. Settings: 0.4 mm nozzle, 0.2 mm layers, 2 walls, 4 top and 4 bottom layers, 15 % gyroid infill, supports wherever an overhang passes 45° from vertical (bridges unsupported), ABS at 1.04 g/cm³, part in its exported orientation. These are assumptions; the service's own slice decides the price.

| Part | Qty | Model (g) | Supports (g) | Was, model + supports (g) |
|---|---|---|---|---|
| Cradle | 1 | 161.2 | 22.8 | 119.7 + 46.7 |
| End cap | 1 | 26.0 | 3.7 | 32.0 + 2.9 |
| Top cover | 1 | 20.1 | 1.1 | none: the top was open |
| Inserts (Essager, CD0700) | 1 each | 7.6, 7.2 | 1.6, 2.4 | same parts |
| Cover | 1 | 4.9 | 0.4 | same part |
| Shoe | 1 | 3.3 | 0.6 | carriage 27.1 + 5.2 |
| Bridge | 1 | 95.9 | 5.7 | 103.3 + 15.0, and the tray lid 16.0 |
| Foot | 3 | 8.9 | 0.0 | pad 11.6 + 0.3 and yoke 5.2 + 0.4, each |
| **Whole dock** | | **352.9** | **38.3** | **368.2 + 76.3 = 444.5** |

"Was" is the design with eight bolts (commit 7e4a19d) sliced with the same settings: 444.5 g, of which 76 g supports. The dock is now 391.2 g, 12 % less, and it has a closed top, which the old design did not; without the top cover it is 370.0 g, 17 % less. The supports fell by 50 % and the parts by 4 %. The old parts were solid blocks that the slicer hollowed, so their sliced weight was already far below their solid volume (728 g); the saving comes from removing parts (carriage, yokes, tray and lid) and from shapes that print without supports. The cradle itself is heavier than before (184.0 g against 166.4 g with supports): what its supports saved went into the rail's walls, the top-right brace and the right-hand column, which the analysis below asked for and the first design did not have. Of the 391.2 g, 14.2 g is the reinforcement that first brought a pull on a top corner from 132 % of the limit to 98 % (see "Structural analysis"), 21.2 g is the top cover, and 7.7 g is the low range of 2026-11-21 (83 mm below the tape faces, 115 mm of travel): before it the dock was 383.5 g (cradle 162.6 + 13.8, shoe 4.9 + 0.6, bridge 93.2 + 6.7). The parts did not grow (352.9 g against 353.2 g); the supports did, by 8.0 g. About 9 g of the cradle's supports now stand under the last 16 mm of the rear tie and under its fillet beside the rail, where the joint's heads pass and no printed arch can stand; the bridge's supports fell by 1.0 g with the shorter fork. A cross beam taller than 22 mm at the hub was tried and dropped because it drew 3 g of supports inside the girders. A closed top printed in one piece with the cradle would have cost 102 g instead (cradle 182.2 g and 96.5 g of supports).

What the supports were for, and what replaced them: the hooks' and roofs' flat undersides (now sloped or standing on a lip and a wall), the housing's top skin over the left cap (a fill that leans out from the left wall), the top-right rear rail (a lattice web behind the tablet's back), the fork's and shoe's tooth-ring rims (sloped) and round bolt holes lying down (teardrop roofs). `overhang` = 40° from vertical is the steepest face that is designed to print unsupported. The slicer still proposes some supports; the main ones are named in the README's printing notes.

Limits: one slicer, one set of settings, no printer profile. Sliced weight moves with wall count and infill for the remaining solid blocks (hooks, lips, the floor under the tablet, the fork's heads). No part has been printed or weighed.

## Structural analysis

Loads agreed with the user on 2026-11-20 ("normal use"), against which the parts are sized:

| Load | Value |
|---|---|
| Hand | 20 N push or pull on any screen corner; 20 N down on a top corner; 20 N sideways (the slide) |
| Road | 4 g bump (downward); 1 g braking, accelerating and cornering, each with gravity |
| At rest | Gravity alone, with the tablet docked |
| Stiffness | A 5 N tap on a screen corner should move that corner less than about 1.5 mm |
| Material | ABS near 70 °C, assumed: E = 1,500 MPa, Poisson 0.38, yield across the layers about 10 MPa |
| Limits | von Mises 5 MPa under hand and road loads (safety factor 2); 2 MPa at rest (creep) |

Method (`fea_dock.py`, `fea.py`): the cradle, shoe, base and feet are exported as one bonded solid in the chosen pose (`part="fea"`, joints filled as if all four bolts were tight, teeth and rack omitted), meshed with tetrahedra of about 3 mm (fTetWild) and solved as linear elasticity with quadratic elements (PARDISO). The pads' tape faces are fixed. With `--prop` the rear support is added: the floor plate's rear edge is also fixed over two 40 mm lengths, 80 mm left and right of the middle, as if firm blocks were bonded there and to the surface behind. The weights (590 g on the shelf; none in the poses with the rear support) and the connector with its cables (40 g at the bay) are added masses. The tablet is rigid and not bonded: it can only press on the cradle's contact faces (floor, rear contact, top rail, lips, hooks, roofs, right stop, left wall; 30 patches). A first run loads each patch with 1 N to get the cradle's compliance; for each load case a small quadratic program finds the patch forces, none negative, that hold the tablet in equilibrium with the least elastic energy, the 0.5 mm running gaps included; a second run applies them. Stress is reported per region as the 99.5th percentile by volume (p99.5), because peak values at sharp inside corners and at the fixed faces depend on the mesh. `fea.py --selftest` checks the solver against beam theory (tip deflection within 5 %, bending stress within 15 %).

Results, p99.5 von Mises in MPa by region, worst case first:

Each cell is the highest p99.5 stress in any region as a share of its limit, for the pose in the column heading (height, pitch). "Supported" poses have the rear support and no weights; the others have no support and 590 g of weights. Regions: rail, floor, left end, right end, top-right brace, joint (fork, shoe and the clamped part of the rail), base, feet. About 200,000 elements and 1.1 million unknowns per pose. Analysed 2026-11-21 for the range from 83 mm below to 32 mm above the tape faces.

| Load | 0 mm, 0°, supported | 0 mm, -15°, supported | 65 mm, 0° | 65 mm, -15° | 115 mm, 0° | 115 mm, -15° | 115 mm, +15° | Highest region (MPa) |
|---|---|---|---|---|---|---|---|---|
| At rest (limit 2 MPa) | 10 % | 14 % | 57 % | 57 % | 57 % | 58 % | 56 % | base 1.17 |
| 4 g bump | 16 % | 22 % | 91 % | 92 % | 92 % | 93 % | 90 % | base 4.66 |
| 1 g braking, accelerating, cornering | 34 % | 35 % | 37 % | 37 % | 37 % | 37 % | 38 % | floor 1.88 |
| 20 N push on a corner | 48 % | 50 % | 60 % | 68 % | 78 % | 90 % | 71 % | feet 4.48 |
| 20 N pull on a bottom corner | 49 % | 51 % | 60 % | 62 % | 52 % | 58 % | 51 % | rail 3.09 |
| 20 N pull on a top corner | 79 % | 80 % | 97 % | 99 % | 95 % | 98 % | 94 % | brace 4.95 |
| 20 N down on a top corner | 26 % | 27 % | 99 % | 98 % | 99 % | 98 % | 96 % | base 4.97 |
| 20 N slide left or right | 95 % | 96 % | 95 % | 96 % | 92 % | 93 % | 98 % | floor 4.88 |

Movement of a screen corner under a 5 N tap, tablet seated (running gaps closed):

| Corner tapped with 5 N | 0 mm, 0°, supported | 0 mm, -15°, supported | 65 mm, 0° | 65 mm, -15° | 115 mm, 0° | 115 mm, -15° | 115 mm, +15° |
|---|---|---|---|---|---|---|---|
| Top left | 0.08 mm | 0.09 mm | 1.2 mm | 1.4 mm | 1.5 mm | 1.7 mm | 1.3 mm |
| Top right | 0.08 mm | 0.09 mm | 1.3 mm | 1.4 mm | 1.6 mm | 1.9 mm | 1.4 mm |
| Bottom left | 0.07 mm | 0.07 mm | 0.8 mm | 0.8 mm | 0.6 mm | 0.7 mm | 0.6 mm |
| Bottom right | 0.02 mm | 0.02 mm | 0.9 mm | 0.9 mm | 0.5 mm | 0.6 mm | 0.5 mm |

What this says:

- **Within the limits:** every load at all seven poses: the dock at rest, a 4 g bump, 1 g in every horizontal direction, a 20 N push on any corner, a 20 N pull on any corner, 20 N down on a top corner and the 20 N slide. The highest is 99 %. Two more poses without the support, where an upward tilt lifts the bottom edge to less than 20 mm below the tape faces, were run the same way: 52.5 mm at +15° reaches 99 % and 57.5 mm at +10° reaches 98 %.
- **The rear support is part of the sizing.** Without it the lowest position is at 119 % upright and 122 % at -15° (a pull on the top-left corner: brace 6.0 to 6.1 MPa at the tie's root, rail 5.1 MPa); with it the same poses are at 79 and 80 % for that load and the base and the joint are nearly unloaded. It is therefore required whenever the bottom edge is 20 mm or more below the tape faces, and the poses without it start at 65 mm (bottom edge 18 mm below). Requiring it cost no filament; holding the lowest position without it would have.
- **Closest to the limit:** without the support, a 20 N pull outward on a top corner (94 to 99 %; the peaks, 4.7 to 5.0 MPa, are in the top-right brace and in the rail below the clamp) and 20 N down on a top corner (96 to 99 %, in the base where the cross beam meets the hub). The slide is at 92 to 98 % at every pose, in the floor plate, support or not. Results near the limit move by about 3 % from one mesh to the next, so 99 % is at the limit, not comfortably inside it: the 65 mm, -15° pose reads 102 % on a finer surface tolerance (brace 5.09 MPa at the tie's root, rail 5.00 MPa below the clamp). By the rule above that pose has the support, because at -15° its bottom edge is 21.5 mm below the tape faces; it was run without as the boundary case.
- **Stiffness:** with the support a 5 N tap moves any corner less than 0.1 mm. Without it, at 65 mm a corner moves 0.8 to 1.4 mm; at full height a top corner moves 1.3 to 1.9 mm (1.7 and 1.9 mm at -15°, above the 1.5 mm aim) and a bottom corner 0.5 to 0.7 mm.
- **Flex of the open left end:** the cradle is held at its centre and the left cap stands on the end of the floor plate, so hand loads on the left half lean it. The largest elastic movement anywhere on the dock, at the top of the left cap: 13 to 16 mm for a 20 N pull on the top-left corner, 9 to 12 mm for a pull on the bottom-left corner, 12 to 14 mm for the 20 N slide and about 10 mm for 20 N down on the top-left corner. Loads on the right half move the dock 2 to 9 mm. The left end itself stays under 1.5 MPa; the floor plate that carries it reaches 3.1 MPa in the pulls and 4.6 MPa in the slide. No limit was set for this movement, and the reinforcement below did not change it.
- **The low range (2026-11-21).** Moving the lowest position from 29 to 83 mm below the tape faces and the travel from 50 to 115 mm put the joint at the top of the rail, where the tie's gusset stood, and the feet 14 mm further back. The first analysis of that gave 154 to 157 % at the lowest position and 130 % at full height, without a support. Seven rounds followed: the tie's gusset replaced by a crest above the tie and the hub lengthened under the cross beam (125 % and 110 %); the tie 3.6 mm wide (121 % and 108 %); fillets where the cross beam meets the hub, the rear support at the lowest position (96 %) and the first unsupported pose at 65 mm (110 %); the crest raised to the housing's top and a fillet at the tie's root (109 %); the fillet lengthened past the web's end, the lattice's gusset 60 mm long and the rail's walls 2.7 mm (101 %); the rail's walls 2.8 mm (99 %). The first three rounds were run for 80 mm below and 20 mm above; the range was then widened to its final values. The same analysis of the earlier design with the corrected base region (below) gave 100 to 102 % for 20 N down on a top corner, not the 94 % in the earlier table.
- **Closing the top-corner pull (2026-11-21, before the low range).** The first analysis of this design gave 128 to 132 % (brace 6.6 MPa, rail 5.5, joint 5.4), with 20 N down on a top corner at 98 to 103 % and the slide at 96 to 99 %. Six rounds of the same analysis followed: brace webs 1.2 to 1.6 mm, rail walls 2 to 2.4 mm and fork arm plates 4 to 5 mm (120 %); tie 4 to 6 mm tall, tail root 24 to 26 mm, floor ends 14 to 18 mm deep (115 %); a gusset where the tie lands on the rail (110 %, two poses); a larger gusset and one under the lattice (107 %); the tie's gusset as thick as the tie and a haunch behind the rear rail where the right roof starts (105 %); the tie's web 2 mm and the lattice's gusset 45 mm long (98 %). Together they cost 14.2 g. Each round moved the peak to the next sharp corner of the thin webs. Two things the slicer supports and so were not used: a lattice thicker than 1.6 mm, and a gusset thicker than the lattice.
- **Earlier iterations**, same method, lowest height: with 1.2 mm rail and girder walls and no rear tie, a top-corner pull reached 498 % (brace 25 MPa) and the 4 g bump 253 % (the weight shelf sagged 26 mm); adding the tie cut the brace's stress in a top-corner pull by 2 to 3 times; the shelf's ribs were then made tall at the tail, the rail's walls 2 mm, the girders' 1.6 mm and the floor plate 6 mm, which gave the 128 to 132 % above.

Findings that changed the design:

- **Top-right corner.** A pull on the tablet's top edge is held at the top-right hook. With only the 12 × 4 mm rear rail behind that hook, as in the first design, the brace region reached 20 to 25 MPa in this analysis (the first design itself was not analysed). A rear tie from the top hook to the rail's rear corner makes the corner a triangle seen from above, and gussets spread it into the rail; the right lip and the wall behind the tablet's edge make the right side a column.
- **Twisting.** Pushing a screen corner twists the member between the floor and the clamp, so the rail is a closed box and the base's members are closed girders; a closed section resists twisting far better than a plate or an open channel of the same weight. The rail's walls ended at 2.4 mm; the step from 1.2 to 2 mm cost 13 g.
- **Supports are weight.** See "Filament weight".

Limits: linear, small-displacement analysis of an ideal solid. The rear support is modelled as rigid and bonded on both faces, so it also holds in tension; a soft pad, or one that is only pressed on, carries less, and the surface it stands on is assumed not to move. Supported poses between the lowest position and 62.5 mm were not run. The base region of the earlier tables stopped 8 mm above the girders' underside and missed the top of the cross beam at the hub; it now covers the whole base. Where the rail passes 1 mm in front of the hub (heights up to about 65 mm at -15°) the standard mesh (0.2 mm surface tolerance) fuses the two in a few elements; the 65 mm, -15° pose was rerun at 0.1 mm, which keeps them apart, and reads 3 % higher (see above). The top cover (2026-11-21) is not in the analysed body: it is a loose 20 g part that carries no load, and the analysis was not rerun for its weight or for the tab pocket in the top of the left wall. It does not model layer bonds, infill inside the remaining solid blocks, print defects, bolt preload, tooth and rack contact, the snap tongues, the tape or the dashboard. The material values are assumptions for a generic hot ABS, not measurements of the filament. Fatigue, creep over months and impact are not analysed. Poses analysed are listed with the results; the others are not. It sizes the parts for a first print; the load, heat and vibration protocols below still decide.

## Physical protocols (all UNRUN)

These are proposed development checks, to be run in order, before any installed or road-use decision. They are not safety ratings and do not replace engineering qualification. Record every result as pass, fail or UNRUN, with the inputs used.

1. **Inputs and print inspection.** Record source revision, overrides, filament grade and batch, printer, nozzle, layer height, walls, infill, orientation, supports and post-processing. Have the service inspect every STL in its slicer for defects, unsupported surfaces and build-volume fit. Measure coupons, bores, nut pockets, tooth form and flat tape faces. Reject cracks, warped pads, loose body capture or obstructed controls. Repeat with the final material after any PLA trial.
2. **Fit and repeated removal.** Start with the surrogate and motion sample. Plan 100 install/remove cycles, inspecting at 0, 10, 50 and 100. Record slide force against the detent with a gauge, detent recovery, wear and permanent set. Confirm that lift and outward escape are blocked while docked, that the right end cannot lift or roll up at partial slides while the plug is still engaged, and that the tilt cannot start before the real USB plug is out. Any unintended unplugging, fracture, jam or side load on the port is a failure. Only then repeat with the unpowered bare tablet, recording real seating and end-stop positions for both connectors; never force the tablet against its port.
3. **Mass, load and locking.** Weigh every supported part and the weights, and replace the planning figures in docs/measurements.md. Measure each centre of mass and lever arm from the tape footprint and record F = Σmᵢ·a and M = Σrᵢ × Fᵢ for the chosen bench accelerations; do not invent a universal road acceleration. Fix the base to a sacrificial plate, load a surrogate mass, and test full height at both pitch extremes. Load in both fore/aft directions, both sides and vertically. Without weights the planning centre of mass sits 82 mm toward the occupants from the front feet's line, so the rear foot's tape is pulled upward permanently (about 4.9 N at the default tail). Run the balance check in the README with the real parts and record the weights that make the dock sit on all three pads at the worst setting (full height, -15 degrees). Forward vehicle acceleration (inertial load toward the occupants) adds pull on the rear foot. Include a long hot dwell under the static load alone, with and without the tablet. Record force, direction, dwell, clamp torque, pad-end lift and movement. Any clamp slip, tooth skip, cracked layer or permanent deformation is a failure. Set loads and pass thresholds before increasing them.
4. **Heat and creep.** First measure cabin and mount temperatures in the intended parked conditions. Choose a test temperature within the filament, tape and connector specifications; no generic ABS temperature rating is assumed. Proposed development soak: 8 hours under measured surrogate load, three hot/cool cycles, deflection read hourly and after cooling, on a fixture without the tablet. Progressive creep, a released detent, a loose clamp, bond lift or permanent set is a failure. A short soak does not establish long-term life.
5. **Adhesive contact and removal.** Select the tape grade with its supplier for the printed surface and the dashboard material. Test first on expendable representative surfaces, including texture and soft skin. Follow the tape's cleaning, pressure, dwell and removal instructions; no primer or solvent is assumed safe for the vehicle. Record bonded area, temperature, dwell, load and removal method. Reject rocking, unbonded regions, edge lift, finish marks, delamination or residue that an approved method cannot remove. Damage-free removal from the actual aged dashboard stays unproven until tested.
6. **Electrical and cables.** After mechanical fit passes, verify charging during use with each connector, then CD0700 audio. Move through the full height and pitch range and the removal sequence with cables connected. Record charging status, connector temperature, dropouts and cable tension. Reject intermittent charging or audio, crushed cables, strain-relief contact or port loading. Confirm the cover fits with the downstream cables plugged in.
7. **Vehicle placement and vibration.** Before bonding, check driver sightline, vents, controls, airbag covers and deployment paths (vehicle documentation), camera view and removal hand clearance in the W124; repeat for every other vehicle. After the bench, heat and bond checks, observe stationary with the engine running and surrogate mass, with witness marks filmed at each joint. Then a controlled low-speed run before representative rough surfaces; record speed, surface and duration. Reject any loosening, unintended release or unplugging, persistent wobble or unusable camera footage. If the central support fails, identify whether the fork, shoe, rail, cradle, foot joint, adhesive or dashboard moves before considering twin supports.
8. **Camera footage.** Record road footage at both height limits and every pitch index intended for use. Check that the lens's full field of view clears the cradle, housing, support, cables, dashboard and reflections. The CAD camera placeholders are not evidence.

## Qualification status

| Gate | Digital evidence | Physical status |
|---|---|---|
| Removal path and retention | Sampled sweeps and forbidden-motion probes pass for the nominal envelope, full size and sample | UNRUN; real protrusions, clearances and detent force unmeasured |
| Connector fit and cable outlets | Both inserts, cover, keep-outs and removal path checked with guessed seated transforms; CD0700 Z retention FAILS (open gate) | UNRUN; bodies, seating, retention and electrical function unmeasured |
| Height and pitch joint | Rack and tooth indexing, rack engagement, fastener fit and clearances at nine poses checked; stress analysed with the joint bonded | UNRUN; clamp force, tooth and ridge strength (the teeth are 1.0 to 1.7 mm apart), cheek spread, stiffness and fatigue |
| Low placement and hidden support | Tablet below the tape at every pitch, dashboard-nose keep-out, front silhouette at zero height | UNRUN; what stands behind the screen, real dashboard nose, eye-position sightline |
| Rear support | Stress and stiffness with two rigid bonded blocks at the lowest position, two pitches | UNRUN; a real block on the real surface, its stiffness, bond and creep; nothing behind the tablet is modelled |
| Housing | Removal path, blocked lift, feature keep-outs, end cap and top cover fit checked | UNRUN; finish, seams, wall stiffness, speaker sound, top cover rattle |
| Snap tongues | Seated clearances, holding against a 1 mm move and straight fitting paths checked as rigid shapes | UNRUN; whether printed tongues survive fitting and release and hold when hot |
| Feet and base | Flat contact on tilted planar fixtures for all three feet; curved fixture shows a gap; ball joints, tool access and removal clearances checked | UNRUN; real dashboard contact, rocking, socket grip and creep |
| Rear foot and weights | Shelf carries its stated weight envelope clear of every tilted pad; statics from planning masses only | UNRUN; balance check with the real parts, weights staying stuck when hot, tail stiffness and creep |
| Printable parts | Clean exports, connected solids, candidate bed orientation; one slicer run for filament weight and supports | UNRUN; service slicer review, build volume UNVERIFIED, print inspection, weighed parts |
| Cabin heat and creep | No thermal analysis | UNRUN |
| Adhesive contact and removal damage | Planar fixtures only | UNRUN |
| Load, vibration and road stability | Linear stress analysis for the agreed loads with assumed material values; planning mass and lever arms | UNRUN |
| Camera footage | Placeholder view cone only | UNRUN |
| Sightline, airbag, vehicle functions | No vehicle model | UNRUN |
| Crash retention | Not assessed | UNQUALIFIED |

The source and samples support the next measurement and fit iteration. They are not fitted manufacturing exports or an approval to install.
