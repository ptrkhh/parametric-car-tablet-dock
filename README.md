# Parametric car tablet dock

OpenSCAD prototype of a dashboard dock for a bare Samsung Galaxy Tab S7 (SM-T875) in landscape, USB-C on the occupant's right. The tablet slides left to unplug, tilts (left edge inward), and pulls out toward the occupant's right, the driver in a right-hand-drive car. The top is closed, so it cannot lift out. Height adjusts 115 mm in 2.5 mm steps and pitch ±15° in 5° steps, both locked by one bolt; three standard tape feet on ball joints tilt ±15° in every direction. Both owned connectors (Essager 90° USB-C cable, CableCreation CD0700 adapter) fit interchangeable inserts under one cover.

At the lowest height the screen hangs in front of the dashboard nose with its bottom edge 83 mm below the tape faces at the nominal pitch (72 mm at +15°, 86 mm at -15°). At full height the bottom edge is 32 mm above the tape faces. A rounded housing with an open back covers the front, sides and top, and the fork, shoe and base stay hidden behind the screen in the occupant view. The height slide therefore sits behind the tablet: a fork on the base straddles a hollow rail on the cradle's back, and the bolt through both is the pitch axis.

The feet always stand on the dashboard top; the height range covers two ways of placing the screen:

- **Standing:** the screen stands above the dashboard top, as on a dashboard with vents or trim below its front edge that must stay clear. Use the upper part of the range.
- **Hanging:** the screen hangs down in front of the dashboard's face and covers what is there, for example a single-DIN head unit, which then looks like a double-DIN one. Use the lower part of the range, with the rear support below.

Because the screen hangs ahead of the front feet, the dock on its own tips forward and would pull on its tape all the time. A tail behind the front feet carries a third foot toward the windshield and an open shelf beside it for stick-on wheel weights. About 575 g of weights at the default 150 mm tail leaves every pad pressed down at rest. Weights cost less than printed length, so the tail is short and the shelf roomy; no printed part is meant to act as weight. Nothing but tape touches the car, so the tail length (`rear_reach`) is the only setting that depends on the dashboard's depth.

**Rear support, required at low positions.** Whenever the tablet's bottom edge is 20 mm or more below the tape faces, two firm blocks must stand between the rear edge of the cradle's floor plate and whatever is behind it (the head unit's surround, the dashboard face), stuck to both. The dock leans into them. The parts are sized on that: without the blocks the lowest position reaches 122 % of the stress limit, with them 96 %. The blocks are not printed parts; see Assembly. Above that depth nothing is behind the screen to stand against, and the dock carries the agreed loads on its own.

The only screws are four identical M5 × 35 bolts: one locks height and pitch, and one pinches each foot's ball socket. The fork prints as part of the bridge, the connector cover and the end cap clip on with printed tongues, the end cap holds the top cover down, and the weights hold by their own adhesive.

The print service charges by grams of filament, supports included, so every part is shaped to print without supports and is sized by stress analysis against agreed loads (docs/validation.md, "Structural analysis" and "Filament weight").

**Status: unqualified prototype.** The geometry checks pass for the declared, mostly unmeasured inputs. Nothing has been printed, fitted, loaded, heated, bonded or driven. This is not a production-ready, universal-fit, damage-free-removal, crash-safe or road-qualified design. Crash retention is not designed or tested: in a collision the tablet or dock may detach and strike occupants. Without the weights on the shelf the rear foot's tape is pulled upward all the time, even when parked; the weights are set by a balance check, not by a rating (see Assembly and docs/measurements.md). At low positions the stress analysis counts on the rear support described above. See [docs/validation.md](docs/validation.md) for what is and is not established.

## Renderings

OpenSCAD previews of the current model (provisional geometry, nominal tablet), in `docs/images/`.

| | |
|---|---|
| ![Occupant view](docs/images/assembly-front.png) Occupant view (Front view): housing, screen and nothing else; USB-C on the right | ![Seen from the driver's side](docs/images/housing-occupant.png) Housing from above the driver's side; the top is closed, with one opening over the power and volume keys |
| ![Front three-quarter view](docs/images/assembly-iso.png) Front three-quarter view | ![Rear view](docs/images/assembly-rear.png) Rear, lowest height: the fork at the top of the box rail, lattice and tie of the top-right corner, and the bridge with its tail, weight shelf and three ball feet |
| ![The one-bolt joint](docs/images/joint-exploded.png) The one-bolt joint pulled apart along the bolt: rail with rack and slot, fork, toothed shoe | ![Ball foot](docs/images/foot-ball.png) A pad's ball below its split socket; one bolt through the clamp bar pinches it |
| ![Zero height, screen down](docs/images/adjust-low-down.png) Right side: 0 mm height, -15° pitch; the screen hangs below the tape faces, ahead of the feet | ![Zero height, screen up](docs/images/adjust-low-up.png) Right side: 0 mm height, +15° pitch; the bottom edge is still 72 mm below the tape faces |
| ![Full height, screen up](docs/images/adjust-high-up.png) Right side: 115 mm height, +15° pitch | ![Feet tilted](docs/images/base-feet-tilted.png) Feet at opposite ±15° corners |
| ![Removal step 1](docs/images/removal-1-slide.png) Removal 1: slide 8 mm left, plug out | ![Removal step 2](docs/images/removal-2-tilt-top.png) Removal 2 (top view): left edge inward 12° |
| ![Removal step 3](docs/images/removal-3-pull.png) Removal 3: pull out toward the occupant's right | ![Motion sample](docs/images/motion-sample.png) Motion sample with its surrogate |
| ![CD0700 bay exploded](docs/images/connector-bay-cd0700.png) CD0700 bay, exploded: right end of the cradle, insert with the connector, and the cover whose two tongues pass through both and hook behind the mount | ![Essager bay exploded](docs/images/connector-bay-essager.png) The same with the Essager insert |

## Files

| Path | Contents |
|---|---|
| `cad/parameters.scad` | Every dimension, limit and clearance; provisional values are marked |
| `cad/dock.scad` | Geometry, assembly poses, bed orientations and the `part` selector |
| `export.py` | Regenerates every STL, clearance variant, preview and `manifest.json` |
| `grams.py` | Sliced filament weight of STLs, model and supports, from a headless PrusaSlicer run |
| `fea.py` | Linear stress analysis of one STL (tetrahedral mesh, quadratic elements) |
| `fea_dock.py` | Loads the whole dock with the agreed load cases through `fea.py` |
| `tests/geometry_checks.scad` | Spatial fixtures for allowed motion, forbidden motion and keep-outs |
| `tests/test_geometry.py` | Runs OpenSCAD on each fixture and part |
| `docs/measurements.md` | Source and status of each input; hardware; mass and lever arms |
| `docs/validation.md` | Digital checks, structural analysis, filament weight, physical protocols and qualification status |
| `docs/superpowers/` | Approved design brief and implementation plan |

## Setup and checks

Requires OpenSCAD 2021.01 and Python 3 (standard library only). From WSL:

```
python3 -m unittest discover -s tests -v
```

The suite takes about nine minutes and runs renders in parallel within available memory. `test_declared_build_volume` is skipped until the print service's usable volume is entered in `build_volume`.

The weight and stress tools are optional and need more: `grams.py` needs PrusaSlicer (set `SLICER` to its command-line binary), and `fea.py` and `fea_dock.py` need the Python packages listed at the top of `fea.py`.

```
python3 grams.py build/prototype/cradle.stl build/prototype/bridge.stl
python3 fea_dock.py --height 115 --pitch 0             # one pose, about a quarter of an hour
python3 fea_dock.py --height 0 --pitch 0 --prop --weights 0   # a low pose, with the rear support
```

## Preview and controls

Open `cad/dock.scad` in OpenSCAD; the Front view is the occupant view. Override controls with `-D`:

| Control | Range | Meaning |
|---|---|---|
| `part` | see below | What to render; default `assembly` |
| `connector` | `"essager"`, `"cd0700"` | Which insert and connector to show or export |
| `height_mm` | 0–115, multiples of 2.5 | Locked height, along the cradle's own vertical (tilts with pitch) |
| `pitch_deg` | -15 to 15, multiples of 5 | Locked pitch from the nominal angle; + turns the screen toward the roof |
| `slide_mm`, `release_yaw_deg`, `pull_mm` | ≥ 0 | Removal poses: slide left, tilt the left edge inward, pull out to the right along the tilted tablet |
| `foot_pitch`, `foot_roll` | `[left, right, rear]`, ±15 each | Pad angles on their ball joints, to match the dashboard slope |
| `rear_reach` | ≥ 85, default 150 | Rear foot and weight shelf behind the front feet; a longer tail needs fewer weights, a shorter one more |

Example: `openscad -D height_mm=115 -D pitch_deg=15 -D slide_mm=8 -D release_yaw_deg=12 cad/dock.scad`

Invalid values (out of range, off the height or pitch index, unknown `part` or `connector`) stop the render with an assertion message.

## Printed parts

Export every part in its candidate bed orientation, plus the 0.3 / 0.5 / 0.7 mm clearance variants of the inserts, cover and motion sample, previews and `manifest.json`:

```
python3 export.py   # writes build/prototype/ (git-ignored); previews need xvfb-run
```

Each STL must render without diagnostics, form one connected solid and rest on Z=0, or the script stops. `manifest.json` records the source revision (none if the tree is dirty), source hashes, OpenSCAD version, every `-D` override, and each STL's bounds and hash.

| Part | Qty | Size on bed (mm) | Filament, model + supports (g) | Orientation |
|---|---|---|---|---|
| `cradle` (with the left cap and chin of the housing) | 1 | 305.8 × 57.1 × 177.8 | 161 + 23 | Floor down |
| `end_cap` (right end of the housing) | 1 | 176.9 × 45.3 × 44.7 | 26 + 4 | Outer side down; its two tongues need light support |
| `top_cover` (top of the housing, with the opening over the keys) | 1 | 251.6 × 45.4 × 6.4 | 20 + 1 | Top face down; its three tabs sit 1.8 mm above the bed and need light support |
| `insert` (`essager`, `cd0700`) | 1 each | 66.5 × 14.1 × 22.5 | 8 + 2 and 7 + 2 | Entry side down |
| `cover` | 1 | 66.5 × 25.6 × 10.8 | 5 + 0.4 | Side plate down; its two tongues need light support |
| `shoe` | 1 | 5.0 × 40.0 × 30.0 | 3 + 1 | On a flat side |
| `bridge` (with the fork, cross beam, tail, weight shelf and three sockets) | 1 | 198.3 × 299.7 × 61.1 | 96 + 6 | Underside down |
| `tape_foot` | 3 | 50.0 × 70.0 × 25.0 | 9 + 0 each | Tape face down; keep it flat |

Filament figures are a PrusaSlicer run with supports wherever an overhang passes 45° (0.4 mm nozzle, 0.2 mm layers, 2 walls, 15 % infill, ABS); see docs/validation.md, "Filament weight". The whole dock is 391 g (353 g of parts and 38 g of supports), against 445 g (368 g and 76 g) for the design with eight bolts and an open top, sliced the same way. The top cover is 21 g of that; printed in one piece with the cradle, a closed top would cost 102 g, nearly all of it supports.

The cradle needs a bed of at least about 306 × 57 mm and 178 mm of height; laid diagonally it needs a 257 mm square. Do not split it until the service states its usable volume; then choose splits away from the hooks, roofs, detent and rail, and recheck the joint. The bridge is the base part on the dashboard and is now the largest footprint, 198 × 300 mm: it reaches from the fork's heads, 109 mm ahead of the front feet, to the shelf's rear edge. At 299.7 mm it has no margin square-on on a 300 mm bed; turned 30° it fits a 275 mm square. Shortening the tail instead is a poor trade: each millimetre taken off `rear_reach` saves under 0.1 g of filament and adds about 4 g of weights. The base needs about 230 mm of dashboard top behind the front pads' front edge at the default. The top cover needs about 252 × 45 mm of bed.

Fit and mechanism samples, to print first: `motion_sample` with `surrogate`, `fit_sample` with both inserts and the cover, and `slide_sample` (the cradle's rail on a piece of floor) with `shoe` and `fork` (the fork alone on a foot plate, so the joint can be tried without printing the bridge). Variants and procedures are in [docs/validation.md](docs/validation.md).

### Printing notes for the service review

- Material: PLA for indoor fit samples only; PETG for mechanism samples; ABS is the proposed final material, subject to the actual filament and to heat testing. Ask for warp control on the large flat parts.
- Check every STL in the service's slicer for defects, supports and printable features. STL export is not mesh or manufacturing qualification.
- Walls are deliberately thin and hollow members are modelled hollow (the rail's cells, the base's girders), so the weight does not depend on the infill setting. Print 1.2 mm walls as three lines, 1.6 mm walls as four, 2 mm walls as five, 2.4 mm walls as six and 2.8 mm walls as seven. Do not raise infill to "strengthen" the parts; the stress analysis is for these walls.
- Nothing is designed to overhang by more than 40° from vertical, and flat roofs span at most 14 mm, so most supports a slicer proposes can be blocked. Supports are needed in four places: under the tab of the left roof where it passes the lip's edge (cradle), under the detent tongue 4 mm above the bed (cradle; it must not fuse to the tongue), under the rounded bottom corner of the housing, and under the last 16 mm of the rear tie and its fillet beside the box rail, where nothing may stand below because the joint passes there (about 9 g of the cradle's supports; the tie bridges that gap, so try it unsupported on a sample). The roofs' undersides are capture faces; remove scars there.
- Weak layer directions to review: the cradle's rail carries the fore/aft moment across its layers when printed floor down; the fork's cheeks bend partly across layers. The face teeth (1.0–1.7 mm pitch, 0.4–0.7 mm deep) are at the edge of what a 0.4 mm nozzle resolves, finer than before because the joint's heads shrank to reach the low position; if the fork and shoe samples do not index cleanly, a 10° `pitch_step` doubles the teeth. The rack (2.5 mm pitch, 0.9 mm deep) is near FDM resolution.
- Thin webs: the lattice behind the tablet's back is 1.6 mm thick (four lines) with 1.6 mm bars, and the web under the rear tie is 2 mm (five lines). They carry the print of the rail and the tie above them and stay in the part. Where the lattice meets the box rail a gusset grows out of the rail and meets the web in a pointed arch. The tie has nothing under it beside the rail: there it is deepened upward by a crest, on a horn of the rail's rear wall, and widened by a flat fillet. These places carry the highest stress in the dock, so reject a print with gaps or loose lines there.
- Top cover: it prints top face down, so the visible top is the bed surface. It is a loose fit by design (0.2 mm at its tabs, 0.5 mm seams) and carries no load; if it buzzes on the road, a strip of felt on its rib over the rear rail stops it.
- Snap tongues: two on the cover and two on the end cap, 1.8 × 5 mm and 19 to 23 mm long. In these orientations they bend within their layers, so do not reorient these two parts; the tongues hang free above the bed and need light support. Fitting bends each one about 1.1 mm once (under 1 % strain); seated, they carry no load.
- Clearances (0.5 rail, 0.5 insert, 0.2 at rack, teeth and plain cheek, 0.15 ball socket, 0.3 tongue windows, 0.5 housing seams, 0.2 top cover tabs) are print allowances to tune with the samples.
- Housing finish: the front and side faces are the visible surfaces; sand and paint them for the OEM look. Keep the left lip's and hooks' inner edges, which the tablet touches, unpainted.

## Hardware

Ordinary steel or stainless metric hardware; verify every size on a coupon.

| Item | Qty | Use |
|---|---|---|
| M5 × 35 socket head (ISO 4762) | 4 | Height and pitch (1), foot sockets (3) |
| DIN 934 M5 nut | 4 | One per bolt, in captive pockets |
| DIN 125 M5 washer (10 OD × 1) | 4 | Under each bolt head |
| Weights: stick-on steel wheel weights (5 g segments) | about 575–650 g at the default tail; none needed for balance where the rear support is fitted | Open shelf, 100 × 80 mm, stacked up to 20 mm high (roughly 750 g) |

That is the whole hardware list: one bolt size, one nut, one washer, four of each. One bolt squeezes the fork, the shoe and the rail together and so locks height and pitch, both on teeth; one bolt pinches each foot's ball socket. Everything else holds by shape or by its own adhesive: the fork is part of the bridge print, the cover and end cap clip on with tongues that are relaxed once seated, the top cover is trapped between the left wall and the end cap, and the weights stick to the shelf. `validate()` rejects a clamped joint too wide for the M5 × 35.

Tape: not selected. Choose the grade with its supplier for the printed surface and the actual dashboard material.

## Assembly

1. Snap a pad's ball into each of the three sockets from below; it clicks past the socket's rim. Leave the three socket bolts loose (heads at the front).
2. Stand the base on the chosen surface without tape, with the pads behind the dashboard's front edge so the screen can hang in front of it. Let each pad lie flat with no rocking, then tighten the three socket bolts. The base then follows the dashboard's slope from front to rear; correct the screen angle with the pitch index. The bridge sits 14.5 mm above the pad plane and must not touch the dashboard. Set the feet with the cradle off; check driver sightline, vents, controls and airbag covers before going further.
3. Bring the cradle to the fork from the front so the rail on its back slides between the fork's two cheeks. Drop the shoe between the rail and the right-hand cheek, rack toward the rail. Push the bolt through from the left (washer under its head), through the rail's slot and the shoe, into the nut in the right-hand cheek.
4. Choose height and pitch, let the rack and the teeth seat, and tighten. Keep the bolt fitted: it is also the pitch axis and the travel stop.
5. With the tablet removed, slide the unpowered connector into its insert from the right, place the insert against the rear mount, plug in the downstream cables through the front outlets, and lay the cables in their channels and the cable clip. Push the cover straight back onto the insert until both tongues click behind the rear mount. Leave a cable loop of at least 80 mm between the clip and the base, clear of the joint and above the tape plane.
6. Lay the top cover on the cradle about 3 mm to the right of its seat, with its long rib on the rear rail, and push it left until its tab is inside the left wall and the seam is even. Then push the end cap straight back over the right end until both tongues click behind the hooks; its top slides over the cover's two right-hand tabs and holds the cover down.
7. Set the weights before any tape goes on. With the tablet docked at the height and pitch you will use, stand the dock on a table with the front pads at the table's edge and the screen hanging over it. Without weights the rear pad lifts. Stick wheel weights onto the shelf, starting next to the tail, until the dock sits on all three pads on its own, then add about 30 g more. Press each strip down firmly; later layers stick onto the first. Expect about 575 g at the default 150 mm tail (650 g at full height and -15° pitch). Repeat the check after changing height, pitch, tablet or connector.
8. Rear support: if the tablet's bottom edge is 20 mm or more below the tape faces at the height and pitch you will use, fit two firm blocks behind the rear edge of the cradle's floor plate, each about 40 mm wide and centred about 80 mm left and right of the middle, long enough to reach the surface behind (about 60 mm at upright pitch if that surface is flush with the pads' front edge, less with the screen tilted down). Stick each block to the floor plate's edge and to the surface behind. Use something that does not squash (wood, rigid foam, a printed block), not soft foam. Refit them after changing height or pitch.
9. Only after the fit, load and heat checks in docs/validation.md pass, bond the pads with the selected tape following its surface preparation, pressure and dwell instructions.

**Install the tablet:** hold it tilted (left edge toward the windshield) and push it in from the right, under the top cover's front edge, until it reaches the left wall. Press the right edge inward until it is flat against the guides, then slide right to engage USB-C and the detent.

**Remove the tablet:** slide left against the detent until USB-C is out and the tablet reaches the left wall, press the left edge inward (the right edge swings about 25 mm outward), then pull it out to the right along its own tilt, toward the driver in a right-hand-drive car. It passes about 9 mm in front of the end cap and needs about a tablet's width of free space on that side. Do not adjust or remove the tablet while driving.

**Power and volume keys:** reach them through the opening in the top cover (60 × 18 mm, above the keys' assumed position; measure the tablet before printing).

**Adjust height or pitch:** remove the tablet and hold the cradle. Loosen the bolt about four turns and spread the fork's cheeks about 2 mm so the rack and the teeth clear; both settings are now free. Height moves in 2.5 mm steps along the screen's own vertical (at ±15° pitch the full travel also moves the screen about 30 mm fore/aft), pitch in 5° steps. Reseat and tighten. Never force the joint across engaged teeth.

**CD0700 cables:** plug and unplug its downstream cables only with the tablet removed. Its body is held along that axis only by its own plug shell (an open gate in docs/validation.md), so doing it with the tablet docked loads the tablet's port.

**Swap connector:** with the tablet removed, reach behind the right hooks, press the end cap's two barbs toward the middle and pull the cap forward. The top cover's right end is then free: leave it in place, or slide it 3 mm right and lift it off. Release the cover the same way behind the rear mount. Unplug the downstream cables, slide the connector out, fit the other insert and connector, then reassemble as in steps 5 and 6.

## Handoff record

With every delivered prototype, keep the `manifest.json` from `python3 export.py` (source revision, every `-D` override and hash per STL), and record the measurement assumptions in docs/measurements.md, the hardware list, the filament grade and batch, printer, nozzle, layer height, walls, infill, orientation, supports, the weighed filament per part and post-processing. Physical results go into docs/validation.md as pass, fail or UNRUN.
