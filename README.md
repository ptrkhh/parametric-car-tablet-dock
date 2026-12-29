# Parametric car tablet dock

OpenSCAD model of a dashboard dock for a Samsung Galaxy Tab S7 (SM-T875) in landscape, USB-C on the occupant's right. The tablet keeps the back half of its Book Cover Keyboard on, stylus included. The front is flush: two laser-cut panels of 2 mm glossy black acrylic, 0.3 mm in front of the glass, sit in printed slots left and right of the screen. They mirror each other and frame it with rounded corners.

The tablet slides 23 mm to the left to unplug, turns its right end toward the occupant, and pulls out to the right, toward the driver in a right-hand-drive car. Any slim USB-C audio adapter fits: one clamp on one bolt is set once, with the tablet docked, so the plug's place does not depend on a measurement. Height adjusts 115 mm in 2.5 mm steps and pitch ±15° in 5° steps, both locked by one bolt. Three tape feet on ball joints tilt 15° in every direction.

At the lowest height the screen hangs in front of the dashboard nose, its bottom edge 83 mm below the tape faces at the nominal pitch (69 mm at +15°, 89 mm at -15°). At full height the bottom edge is 32 mm above them. Fork, shoe and base stay hidden behind the screen in the occupant's view.

The feet always stand on the dashboard top; the height range covers two ways of placing the screen:

- **Standing:** the screen stands above the dashboard top, clear of vents or trim below its front edge. Use the upper part of the range.
- **Hanging:** the screen hangs down in front of the dashboard's face and covers what is there, for example a single-DIN head unit, which then looks like a double-DIN one. Use the lower part of the range, with the rear support below.

Because the screen hangs ahead of the front feet, the dock on its own tips forward and would pull on its tape all the time. A tail behind the front feet carries a third foot at its end and, on both sides of it, an open shelf for stick-on wheel weights. About 1,570 g keep every pad pressed down at every setting, with the tablet docked or out. Weights cost less than printed length, so the tail is short; no printed part is meant to act as weight. Nothing but tape touches the car.

**Rear support, required at low positions.** Whenever the tablet's bottom edge is 20 mm or more below the tape faces, two firm blocks must stand between the rear edge of the cradle's floor plate and whatever is behind it (the head unit's surround, the dashboard face), stuck to both. The parts are sized on that. The blocks are not printed parts; see Assembly.

The only screws are five identical M5 × 35 bolts: one locks height and pitch, one holds the adapter's clamp, and one pinches each foot's ball socket. The print service charges by grams of filament, supports included, so every part is shaped to print with next to no supports and is sized by stress analysis ([docs/validation.md](docs/validation.md)).

**Status: unqualified prototype.** The geometry checks pass for the declared inputs, most of them read from photos, not measured. In the stress analysis every part stays within half its assumed strength in a hot car, some of them only just; a rougher check that counts their hollow insides puts four places up to a tenth above that. The tightest spots are the necks of the front feet; at the rim beside the left panel a test piece decides. A first version (git tag `v1`) was printed in PLA and tried by hand; its shortcomings led to this one, of which nothing has been printed yet. The [test pieces](docs/test-pieces.md) come first. This is not a production-ready, universal-fit, damage-free-removal, crash-safe or road-qualified design. Crash retention is not designed or tested: in a collision the tablet or dock may detach and strike occupants. Without the weights on the shelf the rear foot's tape is pulled upward all the time, even when parked. See [docs/validation.md](docs/validation.md) for what is and is not established.

## Renderings

Previews of the current model, in `docs/images/`.

| | |
|---|---|
| ![Occupant view](docs/images/front.png) Occupant's view | ![From the driver's side](docs/images/iso.png) From above the driver's side |
| ![Rear](docs/images/rear.png) Rear: box rail, adapter in its clamp on the left, bridge with a weight shelf on both sides of its tail and three ball feet | ![Adapter's place](docs/images/adapter.png) The adapter's place from behind: clamp, bolt and the two struts below |
| ![Lowest, screen down](docs/images/low-down.png) Lowest position, -15° | ![Highest, screen up](docs/images/high-up.png) Highest position, +15° |
| ![Removal 1](docs/images/removal-1.png) Removal 1: slide 23 mm to the left | ![Removal 2](docs/images/removal-2.png) Removal 2: turn the right end toward you |
| ![Removal 3](docs/images/removal-3.png) Removal 3: pull out to the right | ![Feet](docs/images/feet-angles.png) The three ball feet, each at the end of its range |

## Files

| Path | Contents |
|---|---|
| `cad/parameters.scad` | Every dimension, limit and clearance; provisional values are marked |
| `cad/cradle.scad` | The cradle with its front, slots, guides, adapter bay and back; top cover, clamp, acrylic panels |
| `cad/dock.scad` | Joint, bridge, feet, assembly poses, bed orientations and the `part` selector |
| `cad/shapes.scad` | Shared helper shapes |
| `cad/pieces.scad` | The test pieces and the panels as flat outlines |
| `export.py` | Regenerates every STL, the panels, previews and `manifest.json` |
| `grams.py` | Sliced filament weight of STLs, model and supports, from a headless PrusaSlicer run |
| `fea.py`, `fea_dock.py` | Linear stress analysis of one STL; loads the whole dock with the agreed load cases |
| `tests/run.py` | Runs the tests side by side |
| `tests/cradle_checks.scad`, `tests/test_cradle.py` | Fixtures and tests for tablet, cover, panels, adapter and clamp |
| `tests/geometry_checks.scad`, `tests/test_geometry.py` | Fixtures and tests for joint, base, feet, cables, weights and exports |
| `docs/measurements.md` | Source and status of each input; hardware; masses and weights |
| `docs/validation.md` | Digital checks, stress analysis, filament weight, physical protocols and qualification status |
| `docs/test-pieces.md` | The two small pieces to print and try first |
| `docs/superpowers/` | Approved designs and implementation plans |

## Setup and checks

Requires OpenSCAD 2021.01 and Python 3 (standard library only).

```
python3 tests/run.py            # everything, side by side
python3 tests/run.py clamp      # tests with "clamp" in their name
```

`test_declared_build_volume` is skipped until the print service's usable volume is entered in `build_volume`, `test_every_pad_stays_pressed` without a slicer.

The weight and stress tools need more: `grams.py` needs PrusaSlicer (set `SLICER` to its command-line binary), and `fea.py` and `fea_dock.py` need the Python packages listed at the top of `fea.py`.

```
python3 grams.py build/prototype/cradle.stl build/prototype/bridge.stl
python3 grams.py --infill 100 build/prototype/tape_foot.stl
python3 fea_dock.py --height 115 --pitch 0             # one pose
python3 fea_dock.py --height 0 --pitch 0 --prop        # a low pose, with the rear support
```

## Preview and controls

Open `cad/dock.scad` in OpenSCAD; the Front view is the occupant's view. Override controls with `-D`:

| Control | Range | Meaning |
|---|---|---|
| `part` | see below | What to render; default `assembly` |
| `adapter_kind` | a name in `adapters`, default `"tee"` | Example adapter drawn in the assembly |
| `height_mm` | 0–115, multiples of 2.5 | Locked height, along the cradle's own vertical (tilts with pitch) |
| `pitch_deg` | -15 to 15, multiples of 5 | Locked pitch; + turns the screen toward the roof |
| `slide_mm`, `release_yaw_deg`, `pull_mm` | up to 23, up to 8, ≥ 0 | Removal poses: slide left, turn the right end toward the occupant, pull out |
| `foot_pitch`, `foot_roll` | `[left, right, rear]`, ±15 each, the rear one 15 in any one direction | Pad angles on their ball joints, to match the dashboard's slope |
| `rear_reach` | ≥ 85, default 85 | Middle of the weights behind the front feet, the rear foot 7 further; a longer tail needs fewer weights and more filament |

Example: `openscad -D height_mm=115 -D pitch_deg=15 -D slide_mm=23 -D release_yaw_deg=7.5 cad/dock.scad`

Invalid values stop the render with an assertion message.

## Printed parts

```
python3 export.py   # writes build/prototype/ (git-ignored); previews need xvfb-run
```

It exports every part in its bed orientation, the acrylic panels as `panels.dxf` for the laser and `panels.pdf` at 1:1, previews and `manifest.json`. Each STL must render without diagnostics, form one connected solid and rest on Z=0, or the script stops. `manifest.json` records the source revision (none if the tree is dirty), source hashes, every `-D` override, and each file's hash.

| Part | Qty | Size on bed (mm) | Filament, model + supports (g) | Orientation |
|---|---|---|---|---|
| `cradle`, with the left end, chin and right bezel | 1 | 311.8 × 59.9 × 171.8 | 128 + 1 | Floor down |
| `top_cover` | 1 | 311.8 × 60.3 × 39.3 | 33 + 2 | Top face down |
| `clamp`, for the adapter | 1 | 15.9 × 27.6 × 49.0 | 8 + 0 | As exported |
| `shoe` | 1 | 5.0 × 40.0 × 30.0 | 4 + 1 | On a flat side |
| `bridge`, with the fork, cross beam, tail, weight shelf and three sockets | 1 | 178.0 × 235.1 × 61.1 | 123 + 5 | Underside down |
| `tape_foot` | 3 | 50.0 × 70.0 × 25.0 | 11 + 0 each | Tape face down; keep it flat; 100 % infill |

The whole dock is 337 g, 9 g of it supports. Version 1, sliced the same way, was 451 g.

Sliced with PrusaSlicer: 0.4 mm nozzle, 0.2 mm layers, **4 walls**, 4 top and bottom layers, 15 % gyroid, the feet solid, ABS, supports wherever an overhang passes 45°.

The cradle and the top cover are 312 mm long: they need a bed of that length, or a 264 mm square if laid diagonally. The bridge is 178 × 235 mm. Do not split the cradle until the service states its usable volume.

Print first: the [test pieces](docs/test-pieces.md), and `slide_sample` (the rail on a piece of floor) with `shoe` and `fork` (the fork alone on a foot plate), to try the joint without the bridge.

### Printing notes for the service

- **Material:** ABS. PLA only for trying the fit indoors. Ask for warp control on the long flat parts.
- **Shrinkage must be corrected.** Uncorrected, even 0.4 % makes the tablet and the panels too tight. The cradle must measure 311.8 long, and the front with its top cover on 173.3 tall, when cold.
- **4 walls, as sliced above; the three `tape_foot` at 100 % infill.** The stress analysis is for exactly that. Walls of 1.6 mm are four lines and print solid. More infill does not replace walls.
- Nothing is designed to overhang by more than 40° from vertical. No support belongs in the panel slots. The catch at the lower left is a tongue that lies on the bed: the gaps of 0.4 and 0.6 mm around it must stay open, also in the first layers, or it cannot bend.
- A thin printed skin closes the slot under the clamp's shelf; cut it open after printing.
- Weak layer directions to review: the cradle's rail carries the fore/aft moment across its layers, and the fork's cheeks bend partly across theirs. The face teeth (1.0–1.7 mm pitch, 0.4–0.7 mm deep) and the rack (2.5 mm pitch, 0.9 mm deep) are at the edge of what a 0.4 mm nozzle resolves; the joint's samples decide.
- **Finish:** the rim and the narrow edges above and below the screen are the visible print. Sand and paint them if you like, but not inside the slots or on the pads the tablet runs on.

## Hardware

| Item | Qty | Use |
|---|---|---|
| M5 × 35 socket head (ISO 4762) with DIN 934 nut | 5 | Height and pitch (1), adapter's clamp (1), foot sockets (3) |
| DIN 125 M5 washer (10 OD × 1) | 6 | One under each head; at the clamp also one at the nut |
| Acrylic, 2 mm glossy black, laser cut from `panels.dxf` | 2 panels | Left and right of the screen, 42.7 × 168.7 mm each, the same outline mirrored; the file is in mm. Measure the sheet first: if it is not 2.0 thick, set `acrylic_t` before the cradle is printed. Clean the edges with soapy water, not alcohol |
| Foam tape, double-sided acrylic foam, 1 mm | about 80 mm | On the clamp's two upright faces |
| Strapping tape with glass fibres, about 12 mm | one turn | Round adapter and clamp; it holds the adapter when the tablet is pulled off the plug |
| Slippery tape (PTFE or UHMW), at most 0.25 mm | a strip | Where the glass runs: the inner edges of both panels with their rounded corners |
| Thin adhesive felt | a strip | Rear contacts, and behind the panels in their slots if they rattle |
| Stick-on steel wheel weights | up to about 1,570 g | Half on each side of the tail, 48 × 80 mm each, stacked up to 48 mm high, the lane for the hex key left free; none needed for balance where the rear support is fitted |

The pads' tape is not selected. Choose the grade with its supplier for the printed surface and the actual dashboard material.

## Assembly

1. **Front.** Slide the two panels into their slots from above. Set the top cover on the cradle, its two blocks into the open end of the rail, and push down until both ends click. To take it off, push its two hooks outward from behind.
2. **Slippery tape** on the back of the panels where the glass runs, and felt on the rear contacts until the docked tablet has 0.2 to 0.3 mm of play in depth.
3. **Adapter.** Do not plug it into the tablet first: a wide one would hit the right panel as the tablet turns. Put the tablet in and leave it at its left end. Hold the adapter in place from behind and slide the tablet right onto its plug. Put foam tape on the clamp's two upright faces and slide the clamp in from behind until both faces touch the adapter. Slide a washer and the nut in under the shelf from its open end, between the two struts; the slot keeps the nut from turning. Push the bolt down through clamp and shelf, a washer under its head, and tighten. Then slide the tablet left again, take out the bolt, then clamp and adapter as one piece, and wrap the strapping tape once round both, between the plug and the clamp's top, flat and overlapped. Put them back, slide the tablet onto the plug again so that its port sets the place, and tighten.
4. **Cables,** last, because the lower plug would not pass the shelf. The lower cable runs between the two struts and into the clip on the floor plate; the upper one hangs down behind the clamp. Leave a loop of at least 80 mm between the clip and the base.
5. **Feet.** Snap a pad's ball into each of the three sockets from below. Stand the base on the chosen surface without tape, the pads behind the dashboard's front edge. Let each pad lie flat with no rocking, then tighten the three bolts. The rear one is reached from the right with the long arm of a 4 mm hex key, through the hole in the shelf's wall. The rear foot tilts 15° in any one direction, the front ones 15° about both axes. The bridge sits 14.5 mm above the pads and must not touch the dashboard. Check the driver's sightline, vents, controls and airbag covers before going further.
6. **Joint.** Bring the cradle to the fork from the front so that its rail slides between the two cheeks. Drop the shoe between the rail and the right-hand cheek, rack toward the rail. Push the bolt through from the left, washer under its head, into the nut in the right-hand cheek. Choose height and pitch, let rack and teeth seat, and tighten only until nothing moves: rack and teeth carry the load, and a bolt pulled tight with force can crush the hollow rail.
7. **Weights,** before any tape. With the tablet docked at the height and pitch you will use, stand the dock with its front pads at a table's edge, the screen hanging over it. Stick weights onto the shelf, the same on both sides, starting next to the tail and leaving the hex key's lane free, until the dock sits on all three pads on its own, then add about 30 g. Expect about 1,370 g at pitch 0 and 1,540 g at full height and -15°. Repeat after changing height or pitch.
8. **Rear support,** if the tablet's bottom edge is 20 mm or more below the tape faces: two firm blocks behind the two straight edges at the rear of the cradle's floor plate, each 40 mm wide and at least 10 mm high, centred 80 mm left and right of the middle, long enough to reach the surface behind (about 65 mm at upright pitch if that surface is flush with the pads' front edge). Stick each to the whole of its edge and to the surface. Use wood, rigid foam or a printed block, not soft foam. Refit them after changing height or pitch.
9. Only after the fit, load and heat checks in docs/validation.md pass, bond the pads with the selected tape following its instructions.

**Dock the tablet:** hold it with its left end toward the windshield, push it in from the right until it reaches the left end, press its right end in until it is flat, then slide it right onto the plug, past the catch.

**Undock:** drag the tablet left by its glass until it stops. The catch takes 4 to 7 N and the plug up to 20 N. Turn its right end toward you and pull it out to the right. Do not adjust or remove the tablet while driving.

**Power and volume keys:** through the opening in the top edge.

**Adjust height or pitch:** remove the tablet and hold the cradle. Loosen the bolt about four turns and spread the fork's cheeks about 2 mm so that rack and teeth clear. Reseat and tighten. Never force the joint across engaged teeth.

**Which adapters fit:** a straight body along the tablet's edge, 38 to 50 mm long, 6 to 17 mm wide (away from the tablet), reaching at most 4 mm in front of the plug's centre and 2 to 11 mm behind it, with the plug at the middle of its length. The neck between body and tablet is at least 2.5 mm long and at most 12 × 4.8 mm thick, and **neck and body together are 8.5 to 19.5 mm wide**: a 17 mm body needs a neck no longer than 2.5 mm, a 12 mm body can have up to 7.5 mm. **Changing it:** unplug the cables, take out the clamp's bolt, pull clamp and adapter out to the rear, cut the strapping tape, and repeat step 3 with fresh tapes.

## Handoff record

With every delivered prototype, keep the `manifest.json` from `python3 export.py` (source revision, every `-D` override and hash per STL), and record the measurement assumptions in docs/measurements.md, the hardware list, the filament grade and batch, printer, nozzle, layer height, walls, infill, orientation, supports, the weighed filament per part and post-processing. Physical results go into docs/validation.md as pass, fail or UNRUN.
