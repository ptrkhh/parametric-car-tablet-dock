// Single source for dock dimensions. Units: mm, degrees, grams.
// PROVISIONAL = modelling choice still to be measured or fit-tested; see docs/measurements.md.
// Depths d are measured from the glass toward the windshield: Y = d - tablet_t / 2.

// ---- Public controls (override with -D) ----
part = "assembly";      // see `parts` in dock.scad
teeth = part != "fea";  // rack ridges and face teeth; the stress analysis and most checks leave them out, because they only slow it down
adapter_kind = "tee";   // audio adapter drawn in the assembly, see `adapters`
height_mm = 0;          // locked height travel
pitch_deg = 0;          // locked pitch relative to the nominal installed angle
slide_mm = 0;           // removal step 1: leftward travel, up to `travel`
release_yaw_deg = 0;    // removal step 2: right end toward the occupant, `swing`
pull_mm = 0;            // removal step 3: pull along the turned tablet toward the occupant's right

// ---- Samsung Galaxy Tab S7 SM-T875, published nominal ----
tablet_w = 253.8;       // X, landscape width
tablet_t = 6.3;         // thickness
tablet_h = 165.3;       // Z, landscape height
docked_mass = 700;      // g, with the cover's back and the pen

// ---- Tablet features (unmeasured) ----
corner_r = 9.5;         // outline corner radius, measured on Samsung's straight front and back pictures (9.3 to 9.65)
usb_z = 0;              // PROVISIONAL USB-C centre height from tablet centre, on the right edge
usb_marker = [9, 3.5];  // port recess in the reference tablet (Z, depth), not a fit dimension
camera = [-110, 62];             // rear camera centre X, Z
camera_half_angle = 35;          // view cone half-angle; recording mode unmeasured
front_camera = [0, 77];          // front camera on the top bezel, X, Z
collision_eps = 0.01;   // test-only face inset; not a print clearance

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
travel = 23;  swing = 7.5;    // slide to the left, then turn about the inner ends of the left panel

// ---- Front ----
face = [155.9, 14, 36, [1, 1.2]]; // half width, corner radius seen from the front, depth behind the glass, edge rounds in front and at the back
acrylic_t = 2;  front_gap = 0.3; // sheet; its back to the glass, which is also the room behind it in the slots, for felt tape
slot_in = [3.5, 1.7];         // depth of the slots at the side, at top and bottom
slot_wall = 2;  slot_end = 0.3; // print outside the slots; air around the panel's edges in them
rim_t = 2;  edge_t = 2;       // rim in front of the panel; printed edge above and below the tablet
slit = 2;                     // tablet edge to printed edge
tab_r = 15;                   // rounded corners of the opening, the acrylic's inside corners: they hold the tablet before the plug does, and from
                              // 40 degrees aside the picture's corners just stay free
key_open = [[-100, -30], [2, 18]]; // opening over the keys, X and d; what is in front of it stays as a printed bar
bezel_ledge = 22;             // the ledge behind the right panel starts this far from the tablet's edge
seam = [84.2, 72.6, -105, 105]; // the top cover owns what is above the first Z, and above the second left and right of these X
top_snap = [3.5, 8, 0.8, 22]; // top cover's snap tongue at each end: thickness (X), width (d), barb, length
top_peg = [3.8, 8, 12];       // rigid tongue beside it, which takes every push but the lift: thickness, width, depth
top_joint = [15.6, 1.2, 0.2];  // both start at this depth, behind the swinging cover; socket walls; play
overlap = [5, 16];            // panels over the glass, the same left and right, from the tablet's side edge: side edges; ends at the top and bottom

// ---- Guides: the tablet's metal edge runs on pads near both ends, the cover stays free ----
pad_play = 0.5;               // upper pads above the metal edge
pads = [[-120, -100], [107, 109], [-137, -120]];  // X: lower left; start of the lower and upper right; upper left
pad_d = [0.25, 2.6, 3, 5];    // depths: start of all, end of the lower left, the upper left, the right pads
lead_in = 30;                 // slope of the chamfers that lead the tablet in
rear_d = 11;                  // rear contacts
rear_t = 2.5;                 // their upright's thickness
detent = [19.3, 4.5, 3.5, 1.75, 0.2]; // tongue length, width, thickness, bump height above the tablet's lower edge, preload
detent_x = [-142.8, -121.4];  // tongue: root, tip
detent_air = [1.8, 0.4, 0.6]; // its front face's depth, air in front, air behind and at the tip
detent_fea = [4.6, 0.0066];   // this tongue in fea.py: stiffness in N/mm at E 1500, strain per mm; redo when `detent` changes

// ---- Adapter bay and clamp. An adapter is [width, thickness, length, body's middle behind the plug, neck] ----
adapters = [["thinnest", [6, 4, 44, 0, 2.5]], ["thin", [9, 5, 44, 0, 2.5]], ["tee", [12.7, 7.5, 49.2, 0, 2.75]], // examples, for checks and pictures
            ["big", [17, 8, 50, 0, 2.5]], ["thick", [15, 15, 46, 3.5, 2.5]], ["long_neck", [13.5, 8, 50, 0, 6]]];
downstream_plug = [12, 8, 24]; // plugs in the adapter's ends, X, Y, Z; unmeasured
cable_d = 5;                  // their cables' diameter
adapter_fit = [[6, 17], [2, 11]]; // least and most the clamp reaches: body's width, its back behind the plug's middle
neck_min = 2.5;  neck_w = 12;  neck_d = 4.8;      // shortest neck; largest neck across Z and in depth
foam_t = 1;                   // foam tape on the clamp
strap = [0.3, 7, 19];         // strapping tape round adapter and clamp: thickness allowed, its lower and upper edge (Z)
clamp_z = [-29, -6.5, 20];    // clamp: bottom and top of the foot, top of both faces
clamp_t = 3.6;                // its side plate
clamp_bolt_at = [5.3, 24.5];   // clamp bolt: left of the clamp's side face, depth behind the glass
clamp_shelf = [4, 16.6, 2.8]; // shelf under the clamp: thickness, width (d; a washer passes between the struts), thickness of the two ribs below

// ---- Back: box rail, floor plate, upright, and the top cover's plate, which ties the upper corners to the rail ----
hinge_cut = [15.2, 8];        // rail's front face behind the hinge: depth, half height; the tablet can stand 1 back while it goes in
pen_cut = [23.2, 48];         // the same behind the pen pocket and above it: depth, from this Z up
support_edge = [34, 10, 2];   // straight edge for the rear support's two blocks, 40 wide at X -80 and 80: depth, height, thickness
plate_ribs = [[-98.8, -80.8, -62.8, 97.2], 2.4, 12]; // ribs from the upright to that edge, over which the plate alone would bend: X, thickness, height
floor_plate = [2.4, 43.5, 22]; // behind the upright: thickness, depth at the rail and at the ends; the rear support pushes on its edge
upright_h = [38, 16, 11];     // the upright's height at the rail, 121 left of it, and 100 right of it
bay_strut = [80, 8, 2.4];      // two struts from the floor to the clamp shelf's free end: left edge on the floor, width; rib at their feet
top_plate = [56, 112, 5.5, 1.6, [-90, 108]]; // top cover's plate: depth at the rail, half width where it leaves the back edge; rib along its rear
                              // edge: height, thickness, ends (the rear camera looks out left of it)
top_t = 1.2;                  // that plate and the wall it starts from: six layers, print solid
tenon = [16, 0.15];           // top cover's two blocks in the rail's open end: length, play a side
clip_at = [28, 30];           // cable clip on the floor plate: X, depth of its front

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
pivot = [37.5, 56];        // pitch axis: Y behind the tablet centre plane, Z above the tablet centre at zero height (cradle frame);
                           // this far back the joint's heads clear the cover's pen pocket
rail = [16, 2, 2.8, 1.2];  // box rail: width (X; the most the one bolt length allows), side and rear walls, front wall (the rear contact), cross webs
joint_w = 30;              // shoe, rack and cheek heads along Y, centred on the pitch axis
cheek_t = [5, 7, 5];       // fork cheeks (X): plain head, toothed head with the nut pocket, arm plates
cheek_r = 20;              // cheek head and shoe radius; at zero height the heads stop under the top cover's plate
teeth_r = [11, 19];        // face-tooth annulus on the shoe and the +X cheek
teeth_play = 0.2;          // axial play at an index, at the rack, the face teeth and the plain cheek
shoe_t = 3;                // shoe core between its rack and its face teeth
fork_foot = [65, 127];     // cheek feet on the base (installed Y); the front clears the rail by 1 mm at -15 degrees,
                           // the rear ends inside the cross beam, so the beam lands on the hub
m5 = [5.6, 8.4, 4.4, 8.5, 5]; // clearance hole, nut pocket across flats, pocket depth, head diameter, head height
m5_len = 35;               // the only purchased screw: every clamp takes this M5 length
washer5 = [10, 1];         // M5 washer OD, thickness

// ---- Standard base: box-girder bridge and three identical ball feet (PROVISIONAL; no dashboard measured) ----
foot_spacing = 140;        // between the front feet's ball centres (X)
foot_y = 131;              // front feet centre line (installed Y), behind the swept cradle
pad = [50, 70, 1.6];       // flat tape pad X, Y, plate thickness
pad_r = 8;                 // pad corner radius
pad_rib = [3.2, 5.8];      // pad stiffening ribs, which spread the neck's load over the tape: thickness, height at the neck
foot_pitch = [0, 0, 0];    // [left, right, rear] about X; + raises the pad's inward (+Y) edge
foot_roll = [0, 0, 0];     // [left, right, rear] about Y; + lowers the pad's occupant-right (+X) edge
foot_range = 15;           // ± per axis; the rear foot, under the tail, 15 in any one direction
ball = [16, 17, 12.4];      // ball diameter, ball centre above the pad plane, neck diameter
socket = [0.15, 4, 18, 40]; // split socket: radial clearance, wall at the equator, grip below and above the equator (degrees of latitude)
pinch = [30, 11, 13.5, 2, 16.5, 5.5]; // socket clamp bar: length (the M5 joint), width, bolt axis from the ball centre, slit, height, bottom chamfer
nose_gap = 10;             // dashboard nose allowance: nothing below the pad plane within this of the pads' front edge
tube = [3.2, 16, 1.2];     // hollow girders: wall, width of the cross beam and of the tail end, web under the wide roofs
girder_h = [28, 30, 16, 22, 10, 11]; // girder heights: hub, tail root, tail end, cross beam at the hub, at the feet;
                           // leg of the fillets between the cross beam and the hub
// The screen hangs ahead of the front feet, so the dock tips forward. A tail carries a third foot at its
// end and an open shelf on both sides, toward the windshield: stick-on weights there cancel the pull on
// the rear tape. They lie round the rear foot, because the front pads would pull on their tape when the
// tablet is out if weights and foot were apart. Weights are cheaper than printed length, so the tail is
// short and the shelf roomy; no printed part is meant to act as weight.
rear_reach = 85;           // weights' middle behind the front feet (Y); longer needs fewer weights
rear_foot = 7;             // rear foot behind the weights' middle
ballast = [48, 80, 48];    // weights' envelope X, Y, Z on each side
shelf = [2.8, 1.6, 10, 20]; // shelf plate, rib thickness, rib and rim height at the outer edge, rib height at the channel
channel = 21.5;            // half width of the channel for tail, rear socket and its bolt between the two halves of the shelf
key_lane = 11;             // lane for the hex key to the rear socket's bolt, through the right half

// ---- Print service ----
overhang = 40;             // steepest face, in degrees from vertical, that is designed to print without support
shell_t = 1.6;             // thin outer walls: four 0.4 mm lines, print solid
build_volume = [0, 0, 0];  // usable ABS volume X, Y, Z; 0 = not yet supplied, fit unverified

$fn = 32;
