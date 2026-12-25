// Spatial fixtures for tests/test_geometry.py; `check` matches the test name without `test_`.
// Allowed motion / keep-out fixtures export an intersection that must be empty.
// Forbidden-motion probes export an intersection with a retaining feature that must be nonempty.
// Poses here are written as explicit matrices from the documented conventions, independently
// of dock.scad, so one sign error cannot make both agree. The cradle alone is checked in cradle_checks.scad.
include <../cad/dock.scad>
use <cradle_checks.scad>       // docked_part()
part = "none";
teeth = false;    // the locks' tests set it

check = "";
kind = "tee";     // adapter, see `adapters` in parameters.scad
stage = "";       // removal stage "slide", "swing" or "pull"; or a group of things to check
fraction = 0;     // position within the swing, 0..1
probe = 0;        // probe index within a fixture
sizes = adapter_size(kind);

function translation(v) = [[1, 0, 0, v[0]], [0, 1, 0, v[1]], [0, 0, 1, v[2]], [0, 0, 0, 1]];
// Tablet and cover through one removal stage: slide and pull are exact sweeps, the swing is one pose.
module leaving(st) {
    assert(member(st, ["slide", "swing", "pull"]), str("unknown stage: ", st));
    if (st == "swing") removal(travel, fraction * swing, 0) docked();
    else for (i = [0:6]) hull() for (f = [0, 1])
        if (st == "slide") removal(f * travel, 0, 0) docked_part(i); else removal(travel, swing, f * 320) docked_part(i);
}
module printed() { cradle_rigid(-0.1); top_cover(); }
module fitted() { panels(); clamp_at(sizes); adapter(sizes); clamp_bolt(sizes, 0.02); }
// Both cables, 5 thick, from the adapter's plugs on. The lower one runs between the clamp shelf's two struts, over
// their foot rib and along the floor plate into the clip. The upper one goes back past the clamp and hangs down behind it.
module run(points) for (i = [0 : len(points) - 2]) hull() for (p = [points[i], points[i + 1]]) translate([p[0], dy(p[1]), p[2]]) sphere(d = cable_d, $fn = 16);
module cables() {
    adapter_cables(sizes);
    x = body_x(sizes);
    z = sizes[2] / 2 + downstream_plug[2] + 9.5;
    d = port_d + sizes[3] + 9.5;
    low = -half_h() + 12.3 + cable_d / 2;
    run([[x, d, -z], [x, 20, -z], [x - 6, 24, -z], [100, 24, low], [42, 24, low], [34, 25, -half_h() + 6], [clip_at[0], clip_at[1] - 3, -half_h() + 6], [clip_at[0], clip_at[1] + 20, -half_h() + 6]]);
    run([[x, d, z], [x, 38, z], [x, 44, z - 8], [x, 44, -60]]);
}

// ---- Installed frame: pad plane at Z=0. The fork is fixed; the cradle and the shoe turn about the
// pivot line; the cradle slides along its own pitched Z by the height ----
height = 0;       // mm of height travel
pitch = 0;        // degrees from the nominal pitch
function rot_x(a) = [[1, 0, 0, 0], [0, cos(a), -sin(a), 0], [0, sin(a), cos(a), 0], [0, 0, 0, 1]];
pivot_installed = tablet_bottom_z + tablet_h / 2 + pivot[1];
function pitch_m(pp) = translation([0, pivot[0], pivot_installed]) * rot_x(-(nominal_pitch + pp))
    * translation([0, -pivot[0], -pivot_installed]);
function placement(hh, pp) = pitch_m(pp) * translation([0, 0, tablet_bottom_z + tablet_h / 2 + hh]);
module placed() multmatrix(placement(height, pitch)) children();
module loaded() placed() { printed(); fitted(); cables(); }
module shoe_at() multmatrix(pitch_m(pitch) * translation([0, pivot[0], pivot_installed])) shoe();
module support() { fork(); shoe_at(); }

// M5 witnesses along a bolt axis (X), head on the -X side. b = [head face, nut face, length].
// The one support bolt crosses the plain cheek, the rail's slot, the shoe and the toothed cheek.
k_teeth = tan(overhang) * sin(pitch_step / 2) / 2;                       // tooth half-height per radius
shoe_out = rail[0] / 2 + rack[1] + teeth_play + shoe_t;                 // shoe core's +X face
cheek_b = shoe_out + 2 * (k_teeth * teeth_r[1] + 0.4) + teeth_play;     // +X cheek inner plane
pitch_bolt = [-(rail[0] / 2 + teeth_play + cheek_t[0]), cheek_b + cheek_t[1], 35];
// A hex rod (the nut) has a flat toward +Z, as the nut pockets do.
module rod_x(x0, x1, d, fn = 32) translate([x0, 0, 0]) rotate([0, 90, 0]) rotate([0, 0, fn == 6 ? 30 : 0]) cylinder(d = d, h = x1 - x0, $fn = fn);
module bolt_clear(b, short = false) {
    wt = washer5[1];
    rod_x(b[0] - wt, b[0] - wt + b[2], 5);                                  // shank
    rod_x(b[0] - wt - collision_eps, b[0] - collision_eps, washer5[0]);         // washer
    rod_x(b[0] - wt - m5[4], b[0] - wt - collision_eps, m5[3]);             // head
    if (!short) rod_x(b[0] - wt - m5[4] - 60, b[0] - wt - m5[4], m5[3]);     // hex key and hand
    else {      // the key's short arm (29 on common 4 mm keys) in the head, its long arm (74) swung 60 degrees and more: one flat of the hexagon
        rod_x(b[0] - wt - m5[4] - 32, b[0] - wt - m5[4], m5[3]);
        translate([b[0] - wt - m5[4] - 32, 0, 0]) rotate([0, 90, 0]) linear_extrude(8) polygon([[0, 0], for (a = [-35 : 5 : 35]) [-80 * cos(a), 80 * sin(a)]]);
    }
    rod_x(b[1] - m5[2] + collision_eps, b[1] - m5[2] + 4, 8 / cos(30), 6);  // 8 AF × 4 nut on the pocket floor
}
// Rings that must lie wholly inside material: under the washer and under the nut.
// Inset by collision_eps from the faces and the bore so no face coincides with the part.
module bolt_bearing(b) {
    e = collision_eps;
    // The holes are teardrops with a flat roof just above the bore; bearing counts outside it.
    difference() { rod_x(b[0] + e, b[0] + 0.5, washer5[0]); rod_x(b[0] - 1, b[0] + 1, m5[0] + 1); }
    difference() { rod_x(b[1] - m5[2] - 0.5, b[1] - m5[2] - e, 8); rod_x(b[1] - m5[2] - 1, b[1], m5[0] + 1); }
}
module at_pitch_bolt() translate([0, pivot[0], pivot_installed]) children();

// Free volume for the cables beside the fork, from the base up past the pitch axis.
module cable_corridor() translate([24, fork_foot[0] + 10, 20]) cube([22, 30, pivot_installed - 20 + 12]);

// ---- Standard base: ball feet on independently tilted planar dashboard fixtures ----
foot_side = 1;    // -1 left, +1 right, 0 rear
fpitch = 0;       // foot angle about X for the foot under test
froll = 0;        // foot angle about Y for the foot under test
function rot_y(a) = [[cos(a), 0, sin(a), 0], [0, 1, 0, 0], [-sin(a), 0, cos(a), 0], [0, 0, 0, 1]];
// Hub and tail from the parameters, independently of the CAD's functions.
hub = [-(rail[0] / 2 + teeth_play + cheek_t[2]), cheek_b + cheek_t[2]];
tail_end = foot_y + rear_reach + ballast[1] / 2 + shelf[1];
function tail_width(y) = let(w0 = hub[1] - hub[0]) w0 + (tube[1] - w0) * (y - fork_foot[1]) / (tail_end - fork_foot[1]);
function foot_x(s) = s == 0 ? (hub[0] + hub[1]) / 2 + tail_width(foot_y + rear_reach - pad[1] / 2) / 2 + 5 + pad[0] / 2
    : s * foot_spacing / 2;
function foot_at_y(s) = s == 0 ? foot_y + rear_reach : foot_y;
function hand(s) = s < 0 ? -1 : 1;                 // which side the socket's clamp bar is on
function fi(s) = s < 0 ? 0 : s > 0 ? 1 : 2;        // index into [left, right, rear]
// Pad frame (pad bottom centre at the origin) to installed: roll, then pitch, about the ball centre.
function pad_m(s, p, r) = translation([foot_x(s), foot_at_y(s), ball[1]]) * rot_y(r) * rot_x(p) * translation([0, 0, -ball[1]]);
// Dashboard: a 120 mm square slab whose top plane carries the pad, lowered by collision_eps.
module dash(s, p, r) multmatrix(pad_m(s, p, r)) translate([-60, -60, -20 - collision_eps]) cube([120, 120, 20]);
module pad_outline() offset(r = pad_r) square([pad[0] - 2 * pad_r, pad[1] - 2 * pad_r], center = true);
// Films 0.05–0.3 mm below and above the fixture plane over the pad footprint. The lower one
// must lie inside the dashboard and the upper one inside the CAD pad: together they require
// the real tape face to sit on the plane with full flat contact.
module contact_film(s, p, r, z = -0.3) multmatrix(pad_m(s, p, r)) translate([0, 0, z])
    linear_extrude(0.25) offset(delta = -0.2) pad_outline();
// Feet at test angles: the foot under test gets (fpitch, froll), the others the opposite corner.
function test_pitch() = [for (s = [-1, 1, 0]) s == foot_side ? fpitch : -fpitch];
function test_roll() = [for (s = [-1, 1, 0]) s == foot_side ? froll : -froll];
foot_bolt = [-pinch[0] / 2, pinch[0] / 2, 35];
bolt_up = -ball[0] / 2 * sin(socket[2]) + pinch[5] + (pinch[4] - pinch[5]) / 2;   // bolt axis above the ball centre
// One bolt per foot: along Y through the socket's clamp bar, head at the front.
module at_foot_bolt(s) translate([foot_x(s) + hand(s) * pinch[2], foot_at_y(s), ball[1] + bolt_up]) rotate([0, 0, 90]) children();
module foot_hardware(fn) for (s = [-1, 1, 0])
    at_foot_bolt(s) { if (fn == "clear") bolt_clear(foot_bolt, s == 0); else bolt_bearing(foot_bolt); }
module test_base() base(test_pitch(), test_roll());

// ---- Weight shelf: written from the parameters, independently of the CAD's shelf functions ----
grow = 0;         // enlarges the weight block per face; the negative control
shelf_x1 = (hub[0] + hub[1]) / 2 - tail_width(foot_y + rear_reach - ballast[1] / 2) / 2;
shelf_top = ball[1] - ball[0] / 2 * sin(socket[2]) + shelf[0];
// Weights filling the stated envelope on the shelf, inset by collision_eps.
module ballast_block() let(e = collision_eps - grow)
    translate([shelf_x1 - ballast[0] + e, foot_y + rear_reach - ballast[1] / 2 + e, shelf_top + e])
        cube([ballast[0] - 2 * e, ballast[1] - 2 * e, ballast[2] - 2 * e]);

if (check == "runner_solid") cube(1);
else if (check == "runner_empty") intersection() { cube(1); translate([2, 0, 0]) cube(1); }
else if (check == "pitch_teeth_lock")
    // Empty at a tooth index; any turn beyond the axial play off an index meets the mating teeth.
    intersection() { shoe_at(); fork(); }
else if (check == "height_rack_lock")
    // Empty at a rack index; a height between two indexes puts the shoe's ridges into the rail's.
    intersection() { shoe_at(); placed() cradle_rigid(); }
else if (check == "rack_engagement") {
    // The rail's rack side wall backs the shoe at both ends of the shoe (probe 0 bottom, 1 top).
    z = pivot_installed + (probe == 0 ? -cheek_r + 1 : cheek_r - 1.5);
    intersection() { placed() cradle_rigid(); translate([rail[0] / 2 - 0.6, pivot[0] + 6, z]) cube([0.4, 5, 0.5]); }
}
else if (check == "tablet_below_pads")
    // At zero height the tablet reaches at least pad_drop below the pad plane.
    intersection() { placed() tablet(); translate([-500, -500, -500]) cube([1000, 1000, 500 - pad_drop]); }
else if (check == "dashboard_nose_keepout") {
    // Nothing below the pad plane closer than nose_gap to the pads' front edge (level dashboard).
    y0 = foot_y - pad[1] / 2 - nose_gap;
    intersection() {
        translate([-500, y0, -500]) cube([1000, 500, 500]);
        union() { loaded(); placed() { docked(); leaving("swing"); } support(); }
    }
}
else if (check == "mechanism_hidden_front")
    // Occupant (front) silhouette at zero height: support and base lie inside the tablet and the dock's front.
    linear_extrude(1) difference() {
        projection() rotate([90, 0, 0]) { support(); test_base(); }
        projection() rotate([90, 0, 0]) placed() { docked(); printed(); panels(); }
    }
else if (check == "support_clear") {
    if (stage == "parts") {
        intersection() { support(); placed() { printed(); fitted(); } }
        intersection() { fork(); shoe_at(); }
    }
    else if (stage == "camera") intersection() {
        support();
        placed() translate([camera[0], dy(tablet_t), camera[1]]) rotate([-90, 0, 0]) cylinder(h = 250, r1 = 0, r2 = 250 * tan(camera_half_angle));
    }
    else intersection() { support(); placed() leaving(stage); }
}
else if (check == "cables_at_extremes") {
    intersection() { placed() cables(); union() { support(); test_base(); placed() { printed(); panels(); clamp_at(sizes); docked(); } } }
    intersection() { cable_corridor(); union() { support(); placed() { printed(); docked(); } } }
}
else if (check == "support_fasteners_clear")
    intersection() { at_pitch_bolt() bolt_clear(pitch_bolt); union() { support(); loaded(); } }
else if (check == "foot_contact") {
    // The foot under test sits flat on its own tilted plane and nothing of it enters the plane.
    difference() { contact_film(foot_side, fpitch, froll); dash(foot_side, fpitch, froll); }
    difference() { contact_film(foot_side, fpitch, froll, 0.05); tape_foot_at(foot_side, fpitch, froll); }
    intersection() { tape_foot_at(foot_side, fpitch, froll); dash(foot_side, fpitch, froll); }
}
else if (check == "curved_dashboard_gap")
    // A 250 mm radius dashboard (axis X) tangent at the pad centre: the flat pad cannot touch
    // all of it, so the contact film is not wholly inside.
    difference() {
        contact_film(foot_side, 0, 0);
        translate([foot_x(foot_side), foot_at_y(foot_side), -250 - collision_eps]) rotate([0, 90, 0]) cylinder(r = 250, h = 120, center = true, $fn = 360);
    }
else if (check == "foot_joints_clear")
    // The bridge with its sockets never overlaps a pad, ball or neck at the test angles.
    for (s = [-1, 1, 0]) intersection() { bridge(); tape_foot_at(s, test_pitch()[fi(s)], test_roll()[fi(s)]); }
else if (check == "foot_clamps_tool_access")
    intersection() {
        foot_hardware("clear");
        union() {
            test_base();
            for (s = [-1, 1, 0]) dash(s, test_pitch()[fi(s)], test_roll()[fi(s)]);
        }
    }
else if (check == "foot_clamps_bearing") difference() { foot_hardware("bearing"); test_base(); }
else if (check == "weights_fit") {
    // Probe 0: weights filling the stated envelope clear the bridge and every tilted pad.
    // Probe 1: the shelf plate lies under the whole envelope.
    if (probe == 0) intersection() { ballast_block(); test_base(); }
    else difference() {
        translate([shelf_x1 - ballast[0] + 0.1, foot_y + rear_reach - ballast[1] / 2 + 0.1, shelf_top - 0.3])
            cube([ballast[0] - 0.2, ballast[1] - 0.2, 0.2]);
        bridge();
    }
}
else if (check == "base_clear")
    intersection() {
        test_base();
        if (stage == "parts") { loaded(); shoe_at(); cable_corridor(); }
        else placed() leaving(stage);
    }
else if (check == "mass") {
    // One part where it sits in the dock, for its centre of mass.
    if (stage == "bridge") bridge();
    else if (stage == "shoe") shoe_at();
    else if (stage == "feet") for (s = [-1, 1, 0]) multmatrix(pad_m(s, 0, 0)) tape_foot();
    else placed() if (stage == "cradle") cradle(); else if (stage == "top_cover") top_cover(); else if (stage == "clamp") clamp_at(sizes);
        else if (stage == "panels") panels(); else if (stage == "tablet") docked(); else adapter_box(sizes);
}
else if (check == "support_fasteners_bearing")
    difference() { at_pitch_bolt() bolt_bearing(pitch_bolt); support(); }
else assert(false, str("unknown check: ", check));
