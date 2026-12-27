# Tablet dock v2 design

Status: approved by the user on 2026-12-24. Amended the same day: where "Changes to the spec, settled here" in the [build plan](../plans/2026-12-24-dock-v2.md) differs from this document (detent force, rim, slots, slot test loads, bridge length), the plan wins. Builds on [the first design](2026-10-19-tablet-dock-design.md) and on the printed prototype (tag `v1`). Where the two disagree, this document wins; anything it does not mention stays as in v1.

Depths are measured backward from the front of the tablet's glass (glass = 0) unless stated. X, Z and left/right are as in v1: seen by the occupant, origin at the tablet's centre. Millimetres and degrees.

## Why

The user printed v1 in PLA and fitted it. The front stood 9.9 in front of the glass, the right bezel wobbled on its two clips, the strip in front of the glass's right edge bent, the USB-C port was deeper than modelled, and one cartridge could not take its cable. The tablet now also wears the back half of the Samsung Book Cover Keyboard, which v1 has no room for. v2 fixes these and should look like a factory head unit: one glossy black frame nearly flush with the screen.

## Goals

1. Above and below the tablet the print is level with the glass. Left and right of it, 2 mm glossy acrylic panels cut by the user are the bezel, as close to the glass as they can be without scraping it.
2. The right side is solid: no removable right bezel and no clips in the visible front.
3. No printed strip in front of the glass. The tablet is guided near the top and near the bottom, with chamfers that lead it to the port.
4. The plug meets the port without being steered by it.
5. One mount that adjusts to different adapters, thin or thick, without spare parts, and always puts the plug exactly at the port.
6. Room for the tablet with the cover's back on it, including its hinge and stylus pocket, with generous clearance there because those areas carry nothing.
7. The tablet slides left as far as the housing allows, so the plug is well clear before the tablet is tilted.

Not goals: the small-cable (Essager) cartridge, which is cancelled; docking the bare tablet; the keyboard half; swapping adapters often (the user expects zero to two swaps in the dock's life).

It fails if the tablet can come out while driving, if the plug takes the load of a misaligned tablet, or if the front wobbles again.

## What the user decided

- Fixed front: acrylic and right bezel not meant to come off in use; the adapter goes in from behind.
- The user will buy an audio adapter thin enough not to hold the acrylic off the glass. It replaces the CableCreation CD0700, whose 8.9 body is about 0.05 too thick for the gap below even with every dimension at nominal.
- The acrylic is laser cut. The edges above and below the tablet are 2 tall, so the dock is as low as it can be.
- v1's cartridge latch need not stay if something better does without it.
- The acrylic slides into printed slots; it is not glued. The sides may be thicker for that.
- No spacers for the adapter. A strip of soft foam in front of a thin one is fine.
- A printed rim about 4 in front of the glass around the panels, and matt printed edges above and below the tablet, are accepted.
- The cover back and pen are taken as 200 g.
- Undocking by dragging the tablet left by its glass is acceptable, at the 14 to 32 N given below; the frame gets no finger grip.
- Earlier rulings stand: loads of 20 N on any screen corner, 4 g bumps, 1 g braking and cornering, safety factor 2 at about 70 °C; one bolt size (M5 x 35) and clips before screws; cost is sliced grams; weights are added, not printed; rear support mandatory when the tablet's bottom hangs 20 or more below the tape faces; universal, no car-specific anchors.

## Inputs

"Photo" values come from the user's nine photos of 2026-12-24, scaled from the tablet's published size. They are estimates, not caliper readings.

| Input | Value | Source |
|---|---|---|
| Tablet | 253.8 x 165.3 x 6.3 | Published |
| Port centre | 4.1 deep (±0.2), centred along the edge | Photo; v1 used 3.15 |
| Tablet with cover, flat area | 10 thick (±0.5), solid from about 4 inside the cover's edge. The overhanging edge itself starts about 8 deep, with air in front of it | Photo |
| Hinge | 12 deep, across the full width at Z = 0, about 6 tall | Photo. Allow 14 deep, Z ±6 |
| Stylus pocket | up to 20 deep, X -81 to 68, upper edge Z 72 to 73.4, about 18 tall | Photo; height estimated. Allow 22 deep, X -85 to 72, Z 50 to 75 |
| Cover beyond the tablet's edges | 0.5 to 1.5 on every side | Photo. Allow 1.5 |
| Power key, volume key | X -93 to -76, X -60 to -36 (up to 3 further left if the camera was not square to the edge) | Three photos agree; v1's opening stopped at X -40 |
| Speaker holes, both side edges | Z ±56 to ±68 | Photo; v1 assumed ±42 to ±58 |
| Mass | tablet 500 g, cover back and pen 200 g | Published; user-approved assumption (Samsung lists the whole cover, keyboard included, at 398 g) |
| USB-C plug force | 5 to 20 N in; 8 to 20 N out, 6 to 20 N once worn | [Connector maker's data sheet](https://www.tti.com/content/dam/tti-commons/supplier/amphenol/doc/amphenol-commercial-usb-type-c-connector-system-datasheet-specifications.pdf) |
| CD0700 body, as an example adapter | 49.3 (Z) x 12.7 (X) x 8.9 (depth), rounded | [Maker's drawing](https://cdn.shopify.com/s/files/1/0592/1521/6811/products/usbcto3.5mmaudio_4.jpg?v=1664431874) |
| CD0700 collar and plug | 9.4 from body to plug tip; collar 10.7 wide (Z) | Same drawing. Collar length about 2.75, assuming a 6.65 plug shell; collar depth unknown, allow 6 |

v1's plug hole was 9.4 wide, narrower than the collar, so v1 could not have seated this adapter fully.

## Approaches

**Front and adapter access**

- *Fixed front, adapter from behind (chosen).* The right bezel is part of the cradle's print, so nothing visible can wobble. Swapping means reaching behind the dock.
- *Lift-off front.* Acrylic and right bezel come off as one piece. Easier swaps, but clips would hold the tablet in and could rattle. Rejected: the user will hardly ever swap.

**Acrylic**

- *Two side panels in printed slots, locked by the top cover (chosen; the user's idea).* No glue, and the panels can be replaced. The body prints standing up, so the slots print without support. The cost is a printed rim about 4 in front of the glass around the outside of each panel, and matt printed edges, 2 tall, above and below the tablet: acrylic that thin cannot be held in a slot.
- *Panels bonded on with silicone.* The whole front stays gloss, but the bond is all that holds the tablet in, its area is small, and no strength was found for it when hot. Rejected.
- *Acrylic hooks welded to the back of the panels with acrylic cement, hung in keyholes.* Gloss to the outer edge and no rim. More pieces to cut, and the welding has to be neat. The fallback if the rim looks wrong.

**Holding the adapter**

- *One clamp on one bolt, set with the tablet docked (chosen).* Described below. One small print and a fifth M5 x 35, the size already used. It adjusts without steps in width and thickness.
- *Wedge plate with spacers.* No bolt, but the width goes in steps and only foam deals with the thickness. Rejected by the user.
- *Cartridge tray with snap tongues, or a pocket shaped to one adapter, as in v1.* A new adapter needs a new print, and the plug's place depends on measurements.

## Design

### Front

- The back of the acrylic sits 0.3 in front of the glass (`front_gap`), so its face is 2.3 in front of the glass, against 9.9 in v1.
- **Slots:** each panel is held on three sides: the outer side, the bottom and the top. The slot takes 3.5 of the panel at the side and 2.4 at top and bottom. The rim in front of it is 1.6 thick, so it stands 3.9 in front of the glass, and is 5.5 wide at the sides and 3.7 at top and bottom. It runs 2 past the panel's inner end and closes the slots there, so the panel cannot slide toward the tablet, then slopes down to the level of the glass.
- **Assembly:** the panels slide down into the body from above; then the top cover goes on and closes the slots. The cover includes the two rounded top corners, because the panels could not pass them otherwise. It also takes the push of the upper guide tab, so it hooks over the body at both ends and does not depend on clips alone.
- **Fit:** 2 mm sheet varies in thickness, so the slot is a parameter, set from the user's own sheet. A strip of thin felt tape behind the panel takes up the rest and stops rattles.
- The acrylic itself never touches the glass. Slippery tape 0.3 thick (PTFE or UHMW) on the back of the acrylic, where it overlaps the glass, is what the glass runs on.
- The front keeps v1's width and corner radius. It is 173.3 tall, against 177.8: the tablet, a slit of 2 above and below it, and a 2 printed edge above and below that.
- **Changed on 2026-12-26 at the user's wish: both panels are the same, mirrored, with rounded inner corners.** Each overlaps the glass by 5 at the side. The corners have a radius of 15 and run into the printed edge above and below; the user did not want the visible lips of the first version (radius 8). These corners are the front guides: they hold the glass 2 before the plug touches (tablet corner radius 9.5, measured on Samsung's pictures on 2026-12-27; the first figure, 3, assumed 8). The tablet turns 7.5° about the left panel's inner ends. This replaces the next two points.
- The panels overlap the glass by 5 on the left and 7.5 on the right. The black border is about 8.4 wide, so no picture is covered when docked.
- At the two right corners a small tab of the right panel reaches 18 in from the tablet's edge, within the black border above and below the picture. These tabs are the front guides. Every inside corner of the acrylic has a radius of at least 3, because acrylic cracks from sharp ones. Clean cut edges with soapy water, not alcohol, which can craze them.
- The acrylic cannot overlap at the top and bottom, because the tablet and cover leave through the opening. The opening clears the cover's overhang, which leaves a dark slit of about 2 above and below the tablet.
- The printed edges above and below the tablet are 2 thick. The floor under the tablet gets its stiffness from an upright directly behind the cover, not from v1's 6 thickness. The top cover is 2 thick with its ribs behind the tablet.
- The key opening leaves a 2 deep printed bar in front of the keys. The opening's top is then 4 above the keys, against 6.5.
- The two acrylic panels are generated from the model and exported as a DXF for the laser and a 1:1 template.
- The left end, chin and right bezel are one print with the cradle. The top cover remains a separate print, because it would otherwise need supports, and it locks the acrylic.
- The front camera keeps its view.

### Removing and inserting

- Travel to the left is about 23, up from 8.5, at the same outside width. The plug needs about 6.7 to clear the port. The glued design had to stop at 20 to leave room for the bond.
- Removal: slide left, swing the right end toward the occupant 6 to 8°, pull out to the right. The tablet now turns about the acrylic's left edge, so its back moves away from the support, not into it. A plan-view check of tablet, cover, hinge and stylus pocket found the path clear from 6° at 20 to 23.5 of travel, past the rim as well; v1 needed 12°.
- The detent is still automatic, at the lower left corner, but it is a new part: v1's tongue holds only about 1 N. Alone it holds at least 8 N sideways (700 g at 1 g is 6.9 N) and lets go by 12 N. With the plug's 6 N or more, that covers 1 g twice; the first design allows plug friction to contribute as long as it is not the only retention. It is nearly unloaded while docked, because plastic under constant stress relaxes in a hot car.
- Undocking therefore takes 14 to 32 N in all, detent and plug together, dragged on the glass. The test pieces must show that it stays within that.
- The corner tabs keep the right end captive for the first 18 of travel, so a small slip cannot free the tablet.

### Guiding and locating

- **Height, below:** the tablet's metal edge rests on two raised pads near its ends. The floor between is lower so that the cover's overhanging edge touches nothing. The left pad is only about 3 deep so that the cover passes behind it during the swing. The right pad has a chamfered start.
- **Height, above:** two matching pads hold the tablet down, 0.5 above its metal edge and in front of the cover's overhang. The left one is at most 3 deep and ends at X -120, short of where the power key slides to at 23 of travel; the right one has its full height from X 109 and is at most 6 deep. v1's roofs did this job but would now hit the cover. Without the pads the detent, which pushes up more than sideways, would lift the corner and let go.
- **Depth:** the tablet sits between the slippery tape in front and firm rear contacts behind. The contacts are modelled at depth 11, 0.5 behind the thickest expected cover, and are built up once with thin adhesive felt or slippery tape until 0.2 to 0.3 of play is left. They bear at least 5 inside the tablet's edge, where the cover is solid. There are no springs: a tap would push the tablet back against them and work the plug, and they would load the acrylic all the time and slacken in heat.
- **Lead-in:** pads and rear contacts are chamfered in the print. The user breaks the back edge of the two acrylic tabs with sandpaper. The tablet reaches its final height and depth at least 3 before the plug touches the port. With the right pads starting at X 109 this just works for a tablet corner radius of 8. **Measured on 2026-12-27: 9.5.** The height is then within 0.1 at 3 before the plug and exact at 1.7, the depth is held from 2 on; accepted, the pads stay as they are.
- **Sideways:** the right stop touches the tablet's metal edge and is cut back where the cover overhangs. It leaves the speaker holes open.

### Adapter bay

- **Bay:** the adapter goes straight into the cradle from behind. A wall toward the tablet has a 12 wide slot, open to the rear, for the neck between adapter and plug. The body bears on that wall when the tablet is pulled off the plug. The ends stay open for cables.
- **Clamp:** one L-shaped print touches the adapter on its far side and its back. Its foot stands on a small shelf below the adapter. A slot in the shelf runs sideways and a slot in the foot runs front to back, so the clamp moves freely both ways until one M5 x 35 locks it.
- **Setting it:** put the adapter in with the clamp loose, dock the tablet onto the plug, push the clamp up against the adapter from behind, and tighten the bolt. The tablet's own port sets the place of the plug, so neither the thickness of the adapter nor a photo estimate of the port matters. Thin double-sided foam tape on the two faces of the clamp grips the adapter where it stands and lets the plug float slightly.
- **Thin adapters:** a 5 thick body with a centred plug leaves about 2 of air behind the acrylic. While the tablet is out, only the tape would then keep the adapter from creeping forward, by about 1 until its neck meets the front of the wall's slot. So a strip of soft foam, about 3 thick, goes on the front of the adapter and is squeezed lightly by the acrylic. It must be soft enough not to bow the panel. A thick body needs none, because the acrylic is directly in front of it. The clamp reaches bodies down to about 4 thick.
- **Swapping:** loosen the bolt, pull the adapter off the tape, set the new one the same way.
- **Adapters it takes:** 6 to 17 wide (away from the tablet) and up to about 50 long. The front of the body may be at most 4 in front of the middle of the plug, because the acrylic is there; the back may be up to 11 behind it. So a body with the plug in its middle can be 8 thick, and one with the plug near a face can be about 15; USB-C fits either way up, so either face can go to the front. Cable sockets on the two ends or the back, up to 36 for each end's plug and bend, and a neck of at least 2.5, at most 12 wide.
- **Open point, short adapters:** a body shorter than about 40 presses on the thin middle of the wall, not near its thick ends. A hand estimate gives about 50 MPa at 20 N for a 30 long body, which is too much. The tape shares the load, but the stress analysis has to show how short a body may be, or the wall has to change.
- The ledge behind the right panel starts 20 from the tablet's edge, because a 17 wide body reaches 19.5.
- The plug and neck sweep in through the space behind the tablet's right edge, so the bay's frame is open there. The load that v1 carried through that column goes through the right bezel's side wall, which is now part of the cradle.

### Back and support

- Rear contacts move to depth 11, less their shims. The box rail is relieved for the hinge and for the stylus pocket. The top-right rail still passes above the pocket, Z 75 to 82, but bears on the cover only to the right of the pocket and below Z 78, where the cover is solid.
- At the lowest height the stylus pocket is directly in front of the pitch joint, so the pivot moves back by about 9. If the relieved rail or the brace needs more, move the pivot further and add weights; the height range is not to be cut. v1's lattice brace crosses the pocket's space and has to be rerouted. Height range, pitch range, joint, ball feet and tail stay as in v1.
- The dock is heavier and leans further forward. Without the rear support, balance needs about 810 g of stick-on weights at zero pitch, against 575 g, and about 920 g at full height and -15°, against 650 g. The shelf holds about 750 g, so either `rear_reach` grows to about 185 or the shelf grows to hold about 920 g, whichever slices lighter. A longer tail also needs that much more dashboard depth.
- The left half of the back may now have a rear contact as well, since the tablet no longer swings into it. Add one only if the analysis needs it. It is the first remedy if the right tabs or their slot are over their limit, because a push on the left half levers the right end against them.
- The rear camera's view stays clear and the key opening covers X -100 to -30.

## Left to the builder

Wall, rib and detent sizes; print orientation, chosen by comparing sliced grams and layer direction; how the right bezel's top prints without support; the shape of the relieved rail. Remove the Essager parts, the connector inserts and cover and the separate end cap from the model, tests, exports and documents.

## Done when

1. The geometry suite passes with checks for: the slide, swing and pull-out path of tablet plus cover; plug clear of the port before the swing; the tablet held between tabs, rear contacts and all four pads before the plug; hinge and stylus clearance at every height and pitch; the panels sliding in with the top cover off and held with it on; the adapter going in, and the clamp reaching the thinnest, widest and thickest adapter; retention forward, up and sideways.
2. The stress analysis meets safety factor 2 for all the agreed load cases with 700 g docked, both standing and hanging with the rear support. It includes the side panels as plates with its own hot strength, the slots, rim and top cover joint, the clamp and the wall for the shortest adapter allowed, and undocking at 32 N in place of v1's 20 N slide to the left. Pressing or pulling the right bezel with 10 N moves it no more than 0.5 against the tablet's centre.
3. Sliced grams are reported against v1. The walls and infill sliced, analysed and ordered are the same: v1 was analysed as solid plastic but sliced and printed with 2 walls and 15 % infill, which leaves its thick members partly hollow.
4. README, measurements and validation documents, images and exports match v2.
5. **Two small test pieces are printed before the full dock**, in ABS, each with its piece of 2 mm acrylic in its slot. On both, the slot must survive a 40 N pull at about 70 °C (20 N, times two).
   - *USB side:* the right-hand guides, the bay and the clamp, tried with the real tablet, cover and adapter. The port depth, the cover's thickness, the gap to the glass, the plug's pull-out force, the adapter's fit and the slot at the right corner tab are confirmed there, not from photos. After a soak at about 70 °C with cables attached and the tablet out, the plug still enters the port without being steered; that tests the clamp's tape and the foam strip. It waits for the user's new adapter; the CD0700 can stand in for everything except its clearance to the acrylic.
   - *Left corner:* the detent, the two left pads and the slot, tried with the real tablet and cover. It shows the power key's clearance, the detent's holding and release force, and the left panel's slot.
