// Single source for dock dimensions. Units: mm, degrees, grams.
// PROVISIONAL = modelling choice still to be measured or fit-tested; see docs/measurements.md.

// ---- Public controls (override with -D) ----
part = "assembly";      // see `parts` in dock.scad
connector = "essager";  // "essager" or "cd0700"
height_mm = 0;          // locked height travel
pitch_deg = 0;          // locked pitch relative to the nominal installed angle
slide_mm = 0;           // removal step 1: leftward travel, >= 0
release_yaw_deg = 0;    // removal step 2: left edge inward / right edge outward, >= 0
pull_mm = 0;            // removal step 3: pull along the tilted tablet toward the occupant's right, >= 0

// ---- Samsung Galaxy Tab S7 SM-T875, published nominal ----
tablet_w = 253.8;       // X, landscape width
tablet_t = 6.3;         // Y, thickness
tablet_h = 165.3;       // Z, landscape height
tablet_mass = 500;      // g

// ---- Tablet features (unmeasured) ----
corner_r = 8;           // PROVISIONAL outline corner radius
usb_z = 0;              // PROVISIONAL USB-C centre height from tablet centre, on the right edge
usb_marker = [9, 3.5];  // visual port marker (Z, Y), not a fit dimension

// Removal yaw turns about the rear contact line behind the tablet centre.
yaw_pivot = [0, tablet_t / 2, 0];

// ---- Cradle retention (PROVISIONAL until the motion sample is tested) ----
clearance = 0.5;        // running clearance at lips, roofs and hooks
plug_engagement = 6;    // USB-C insertion depth; unmeasured
release_travel = 8;     // leftward slide before yaw; must exceed plug_engagement + clearance
release_yaw = 12;       // yaw that moves the left end behind the left roof
yaw_relief = 15;        // wedge angle of the left pocket behind the tablet; > release_yaw
wall = 3;               // cradle wall thickness: lips, roofs, hooks
end_wall = 3;           // left wall (slide stop)
floor_t = 6;            // bottom rail thickness under the tablet
back_t = 4;             // top-right rear rail depth; deeper overhangs its lattice and needs support
floor_web = [6, 30, 18]; // floor plate behind the tablet: thickness, depth behind the tablet back at the rail, at the ends
lip_overlap = 5;        // left lip over the front bezel
roof_len = 14;          // left roof along the top edge, from the docked left edge
hook_h = 22;            // right corner hook length along the edge
rail_h = 12;            // top-right rear rail height
lattice = [1.6, 1.6, 18, 60]; // diagonal lattice under the top-right rail: thickness (Y), bar width, bar pitch; carries the print.
                          // Last: reach of its solid gusset at the box rail. A thicker lattice draws supports, a longer gusset does not
tie = [3.6, 5, 2, 30, 10, 6]; // rear tie of the top-right corner: width, height, thickness of the web that carries it;
                          // reach of its crest and of its fillet at the box rail; haunch start ahead of the right roof;
                          // leg of the fillet along the rail
end_depth = 30;         // left end wall depth behind the tablet back
detent_preload = 1;     // bump apex interference with the docked lower-left corner
detent_rise = 1.5;      // bump apex height above the floor
detent_tongue = [30, 6, 2]; // compliant floor tongue length (X), width (Y), thickness (Z)
detent_gap = 0.6;       // slot around the tongue
collision_eps = 0.01;   // test-only face inset; not a print clearance

// ---- Connectors and right-side bay (PROVISIONAL; seated transforms unmeasured) ----
connector_gap = 2;               // tablet right edge to connector body face
plug_tip = [8.4, 2.6];           // USB-C plug shell, Z × Y
cd0700_body = [12.7, 8.9, 49.3]; // X protrusion, Y thickness, Z length; centred on the port
essager_body = [12.7, 6.3, 16];  // 90-degree elbow, X, Y, Z; unmeasured
essager_plug_drop = 4;           // plug centre below the elbow top; the cable exits downward
downstream_plug = [12, 8, 24];   // CD0700 downstream plug bodies, X, Y, Z; unmeasured
essager_relief = [6, 6, 20];     // Essager strain relief below the elbow; unmeasured
cable_d = 5;                     // downstream cable diameter allowance
insert_clearance = 0.5;          // body pocket, plug hole, outlets and cover boss; fit variants 0.3/0.5/0.7
insert_wall = 1.6;               // insert front and back walls around the thickest body
bay_w = 23;                      // bay width from the tablet edge (X)
mount_t = 5;                     // rear mount thickness behind the insert
// Printed snap tongues hold the cover and the end cap; no screws. A tongue is relaxed once seated.
snap = [1.8, 5, 1.1, 0.3];       // tongue thickness (Z, the bending direction), width (X), barb height, window clearance
snap_x = 19;                     // cover tongue X from the tablet edge
snap_end = [4.2, 4.4];           // tongue centres beyond the CD0700 body ends (Z), bay ends beyond the tongue centres

// ---- Device feature placeholders (PROVISIONAL; measure the tablet) ----
camera = [-110, 62];             // rear camera centre X, Z
camera_half_angle = 35;          // view cone half-angle; recording mode unmeasured
front_camera = [0, 77];          // front camera on the top bezel, X, Z
speaker_z = [-50, 50];           // speaker openings on both side edges
speaker_h = 16;                  // speaker opening height
control_x = [-95, -45];          // power and volume keys on the top edge

// ---- Central support (PROVISIONAL; installation height and viewing angle unmeasured) ----
// One M5 bolt locks height and pitch. A fork on the base (two cheeks) straddles a hollow box rail
// on the cradle; the bolt is the pitch axis and passes through a slot in the rail. A toothed shoe
// between the rail and one cheek carries a rack toward the rail (height) and face teeth toward
// the cheek (pitch). The slide sits behind the tablet, so the screen can hang below the tape faces.
height_travel = 115;       // locked height range, along the cradle's own vertical (tilts with pitch)
rack = [2.5, 0.9, 0.25];   // height index: ridge pitch, ridge height, crest flat; flanks at `overhang`
pitch_range = 15;          // ± locked pitch about the nominal angle
pitch_step = 5;            // face-tooth index
nominal_pitch = 0;         // installed screen pitch at pitch_deg = 0; vertical until measured
tablet_bottom_z = -83;     // tablet bottom above the pad plane at zero height and pitch: level with the bottom of a single-DIN
                           // head unit under the dashboard top, which the tablet then covers like a double-DIN one
pad_drop = 5;              // the tablet's lowest point must sit this far below the pad plane at zero height, every pitch
pivot = [28.5, 56];        // pitch axis: Y behind the tablet centre plane, Z above the tablet centre at zero height (cradle frame)
rail = [14, 2.8, 3.5, 1.2];  // box rail: width (X), side and rear walls, front wall (the rear contact), cross webs
joint_w = 30;              // shoe, rack and cheek heads along Y, centred on the pitch axis
cheek_t = [5, 7, 5];       // fork cheeks (X): plain head, toothed head with the nut pocket, arm plates
cheek_r = 20;              // cheek head and shoe radius; at zero height the heads stop 0.7 mm under the rear tie
teeth_r = [11, 19];        // face-tooth annulus on the shoe and the +X cheek
teeth_play = 0.2;          // axial play at an index, at the rack, the face teeth and the plain cheek
shoe_t = 3;                // shoe core between its rack and its face teeth
fork_foot = [56, 118];     // cheek feet on the base (installed Y); the front clears the rail by 1 mm at -15 degrees,
                           // the rear ends inside the cross beam, so the beam lands on the hub
m5 = [5.6, 8.4, 4.4, 8.5, 5]; // clearance hole, nut pocket across flats, pocket depth, head diameter, head height
m5_len = 35;               // the only purchased screw: every clamp takes this M5 length
washer5 = [10, 1];         // M5 washer OD, thickness

// ---- Standard base: box-girder bridge and three identical ball feet (PROVISIONAL; no dashboard measured) ----
foot_spacing = 140;        // between the front feet's ball centres (X)
foot_y = 122;              // front feet centre line (installed Y), behind the swept cradle
pad = [50, 70, 2.4];       // flat tape pad X, Y, plate thickness
pad_r = 8;                 // pad corner radius
pad_rib = [1.6, 5];        // pad stiffening ribs: thickness, height at the neck
foot_pitch = [0, 0, 0];    // [left, right, rear] about X; + raises the pad's inward (+Y) edge
foot_roll = [0, 0, 0];     // [left, right, rear] about Y; + lowers the pad's occupant-right (+X) edge
foot_range = 15;           // ± per axis
ball = [16, 17, 9.5];      // ball diameter, ball centre above the pad plane, neck diameter
socket = [0.15, 4, 18, 40]; // split socket: radial clearance, wall at the equator, grip below and above the equator (degrees of latitude)
pinch = [30, 11, 13.5, 2, 16.5, 5.5]; // socket clamp bar: length (the M5 joint), width, bolt axis from the ball centre, slit, height, bottom chamfer
nose_gap = 10;             // dashboard nose allowance: nothing below the pad plane within this of the pads' front edge
tube = [1.6, 16];          // hollow girders: wall, width of the cross beam and of the tail end
girder_h = [28, 26, 12, 22, 10, 8]; // girder heights: hub, tail root, tail end, cross beam at the hub, at the feet;
                           // leg of the fillets between the cross beam and the hub
// The screen hangs ahead of the front feet, so the dock tips forward. A tail carries a third foot
// and an open shelf toward the windshield: stick-on weights there cancel the pull on the rear tape.
// Weights are cheaper than printed length, so the tail is short and the shelf roomy; no printed
// part is meant to act as weight.
rear_reach = 150;          // rear foot behind the front feet (Y); longer needs fewer weights
ballast = [100, 80, 20];   // weights' envelope on the shelf X, Y, Z, beside the rear foot
shelf = [1.6, 1.2, 6, 22];  // shelf plate, rib thickness, rib and rim height at the outer edge, rib height at the tail

// ---- Housing: OEM-style surround on the front and sides; the back stays open (PROVISIONAL) ----
shell_t = 1.6;             // wall thickness: four 0.4 mm lines, prints solid
shell_gap = 0.5;           // seam between the fixed housing and the end cap
shell_out = 3;             // outer surface outside the cover, hooks and roofs it hides; fixes the look whatever the wall
shell_r = [14, 4];         // corner radius seen from the front, edge round on the front and back edges
hook_chamfer = 9;          // outer corners of the right hooks, so they stay inside the rounded corners
cap_snap = [15, 74];       // end cap snap tongues: X from the tablet edge, ±Z through the right hooks
key_hole = [5, 18, 4];     // top cover opening over the keys: margin beyond control_x at each end, depth (Y) centred on
                           // the tablet's edge (a fingertip reaches 6.5 mm down to the keys), corner radius
cover_tab = [2, 0.2];      // top cover tabs: reach under the fixed skin, clearance above and below

// ---- Print service ----
overhang = 40;             // steepest face, in degrees from vertical, that is designed to print without support
build_volume = [0, 0, 0];  // usable ABS volume X, Y, Z; 0 = not yet supplied, fit unverified

// ---- Motion sample: reduced cradle and surrogate with the same retention geometry ----
sample_w = 100;
sample_h = 60;

$fn = 32;

// ==== v2 cradle. Depths d are measured from the glass toward the windshield: Y = d - tablet_t / 2 ====
// ---- Tablet wearing the back half of the Book Cover Keyboard (from photos; PROVISIONAL) ----
cover_d = 10;                 // rear face of the cover (9.5 to 10.5)
cover_edge = [6.5, 1.5];      // depth where its overhanging edge may start, overhang past the tablet's edges
hinge = [14, 6];              // allowed depth, half height about Z = 0
pen = [22, [-85, 72], [50, 75]];                  // allowed depth, X, Z
keys = [[-96, -76], [-63, -36]];                  // power, volume (X)
key_box = [[1.6, 4.7], 0.8];  // keys' depth range, height above the edge
port_d = 4.1;                 // port centre
speaker = [56, 68];           // speaker holes on both side edges, |Z|
plug_len = 6.7;               // USB-C plug shell

// ---- Removal ----
travel = 23;  swing = 8;      // slide to the left, then turn about the left panel's inner edge

// ---- Front ----
face = [155.9, 14, 36, [1, 1.2]]; // half width, corner radius seen from the front, depth behind the glass, edge rounds in front and at the back
acrylic_t = 2;  front_gap = 0.3;  slot_play = 0.3; // sheet; its back to the glass; room behind it for felt tape
slot_in = [3.5, 1.7];         // depth of the slots at the side, at top and bottom
slot_wall = 2;  slot_end = 0.3; // print outside the slots; air around the panel's edges in them
rim_t = 2;  edge_t = 2;       // rim in front of the panel; printed edge above and below the tablet
slit = 2;                     // tablet edge to printed edge
tab_r = 3;                    // inside corners of the acrylic
key_open = [[-100, -30], [2, 18]]; // opening over the keys, X and d; what is in front of it stays as a printed bar
bezel_ledge = 22;             // the ledge behind the right panel starts this far from the tablet's edge
seam = [84.2, 72.6, -118, 105]; // the top cover owns what is above the first Z, and above the second left and right of these X
top_snap = [3.5, 8, 0.8, 22]; // top cover's snap tongue at each end: thickness (X), width (d), barb, length
top_peg = [3.8, 8, 12];       // rigid tongue beside it, which takes every push but the lift: thickness, width, depth
top_joint = [15, 1.2, 0.2];   // both start at this depth, behind the swinging cover; socket walls; play
overlap = [5, 7.5, 18, 74.5]; // panel over the glass: left, right, at the right corner tabs, |Z| where the tabs start

// ---- Guides: the tablet's metal edge runs on pads near both ends, the cover stays free ----
pad_play = 0.5;               // upper pads above the metal edge
pads = [[-120, -100], [107, 109], [-137, -120]];  // X: lower left; start of the lower and upper right; upper left
pad_d = [0.25, 2.6, 3, 5];    // depths: start of all, end of the lower left, the upper left, the right pads
lead_in = 30;                 // slope of the chamfers that lead the tablet in
rear_d = 11;                  // rear contacts
rear_t = 2.5;                 // their upright's thickness
detent = [19.3, 4.5, 3.5, 1.65, 0.2]; // tongue length, width, thickness, bump height above the tablet's lower edge, preload
detent_x = [-142.8, -121.4];  // tongue: root, tip
detent_air = [1.8, 0.4, 0.6]; // its front face's depth, air in front, air behind and at the tip
detent_fea = [4.6, 0.0066];   // this tongue in fea.py: stiffness in N/mm at E 1500, strain per mm; redo when `detent` changes

// ---- Adapter bay and clamp. An adapter is [width, thickness, length, body's middle behind the plug, neck] ----
adapter_fit = [[6, 17], [2, 11]]; // least and most the clamp reaches: body's width, its back behind the plug's middle
neck_min = 2.5;  neck_w = 12;  neck_d = 4.8;      // shortest neck; largest neck across Z and in depth
foam_t = 1;                   // foam tape on the clamp
strap = [0.3, 7, 19];         // strapping tape round adapter and clamp: thickness allowed, its lower and upper edge (Z)
clamp_z = [-29, -8, 20];      // clamp: bottom and top of the foot, top of both faces
clamp_bolt_at = [5.3, 24.5];   // clamp bolt: left of the clamp's side face, depth behind the glass
clamp_shelf = [4, 14, 2.8];   // shelf under the clamp: thickness, width (d), thickness of the two ribs below

// ---- Back: box rail, floor plate, upright, and the top cover's plate, which ties the upper corners to the rail ----
pivot2 = [37.5, 56];          // pitch axis, as `pivot`, moved back for the pen pocket
hinge_cut = [15.2, 8];        // rail's front face behind the hinge: depth, half height; the tablet can stand 1 back while it goes in
pen_cut = [23.2, 48];         // the same behind the pen pocket and above it: depth, from this Z up
floor_plate = [2.4, 43.5, 22]; // behind the upright: thickness, depth at the rail and at the ends; the rear support pushes on its edge
upright_h = [38, 16, 11];     // the upright's height at the rail, 121 left of it, and 100 right of it
bay_strut = [80, 8, 2.4];      // two struts from the floor to the clamp shelf's free end: left edge on the floor, width; rib at their feet
top_plate = [56, 112, 5, 1.6, [-90, 108]]; // top cover's plate: depth at the rail, half width where it leaves the back edge; rib along its rear
                              // edge: height, thickness, ends (the rear camera looks out left of it)
tenon = [16, 0.15];           // top cover's two blocks in the rail's open end: length, play a side
clip_at = [28, 30];           // cable clip on the floor plate: X, depth of its front
