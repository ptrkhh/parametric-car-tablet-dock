// Parametric dashboard tablet dock: the joint, the base and the whole assembly. The cradle is in cradle.scad.
// Tablet frame (unpitched): X occupant-right, Y inward toward the windshield, Z up.
// Occupants are at -Y, so OpenSCAD's Front view is the occupant view.
// The tablet origin is its centre when docked.
include <cradle.scad>

parts = ["reference", "assembly", "cradle", "top_cover", "clamp", "shoe", "bridge", "tape_foot", "slide_sample", "fork", "fea"];

function member(x, list) = len([for (v = list) if (v == x) v]) > 0;
function adapter_size(kind) = [for (a = adapters) if (a[0] == kind) a[1]][0];

module validate() {
    assert(tablet_w > 0 && tablet_t > 0 && tablet_h > 0, "tablet dimensions must be positive");
    assert(corner_r > 0 && 2 * corner_r < min(tablet_w, tablet_h), "corner_r must fit the tablet outline");
    // "none" loads the modules without geometry (tests/geometry_checks.scad).
    assert(part == "none" || member(part, parts), str("unknown part: ", part));
    assert(adapter_size(adapter_kind) != undef, str("unknown adapter: ", adapter_kind));
    validate_cradle();
    assert(height_mm >= 0 && height_mm <= height_travel, "height_mm out of range");
    assert(height_mm % rack[0] == 0, "height_mm must be a multiple of the rack pitch");
    assert(rack[0] >= 2 * ridge_w(), "rack ridges overlap");
    assert(abs(pitch_deg) <= pitch_range, "pitch_deg out of range");
    assert(pitch_deg % pitch_step == 0 && nominal_pitch % pitch_step == 0,
           "pitch_deg must be a multiple of pitch_step");
    assert(pivot[0] - head_reach() >= dy(pen[0]) + 0.5, "the joint's heads must clear the cover's pen pocket");
    // The cheeks' front edge rises from the foot at the printable overhang; the nut needs material below it.
    assert(pivot_z() - 8 >= base_z() + (fork_foot[0] - pivot[0]) / tan(overhang), "fork too short for the pivot height");
    assert(max([for (a = concat(foot_pitch, foot_roll)) abs(a)]) <= foot_range, "foot angles out of range");
    assert(len(foot_pitch) == 3 && len(foot_roll) == 3, "foot_pitch and foot_roll take [left, right, rear]");
    assert(norm([foot_pitch[2], foot_roll[2]]) <= foot_range, "rear foot angles out of range: 15 degrees in one direction");
    assert(rear_reach >= pad[1] / 2 + ballast[1] / 2 + 10, "rear_reach too short: the shelf would meet the front pads");
    // One bolt size: under a washer, the tip must pass the 4 mm nut seated on its pocket floor.
    assert(max(fork_x()[1] - fork_x()[0], pinch[0]) <= m5_len - washer5[1] + m5[2] - 4,
           "a clamped joint is too wide for the standard M5 bolt");
}

// ---- Central support: one bolt for height and pitch ----
// Installed frame: pad plane at Z=0. The fork is part of the base. The cradle turns about the pivot
// line (X axis through [0, pivot[0], pivot_z()]) and slides along its own pitched Z by the height
// setting, so the slide length sits behind the tablet, not under it. Clamped stack along X, the rail
// centred on X=0: plain cheek, rail, rack, shoe, face teeth, toothed cheek.
function lift0() = tablet_bottom_z + tablet_h / 2;              // cradle origin Z at zero height and pitch
function pivot_z() = lift0() + pivot[1];                        // installed pivot Z, fixed
function teeth_k() = tan(overhang) * sin(pitch_step / 2) / 2;   // tooth half-height per radius: flanks at `overhang`
function tooth_h() = teeth_k() * teeth_r[1] + 0.4;              // tooth mid-plane above its base plane
function shoe_x() = let(x0 = rail[0] / 2 + rack[1] + teeth_play) [x0, x0 + shoe_t];
function teeth_mid() = shoe_x()[1] + tooth_h();                 // shoe tooth mid-plane
function cheek_in() = teeth_mid() + teeth_play + tooth_h();     // toothed cheek's inner plane
function cheek_out() = -rail[0] / 2 - teeth_play;               // plain cheek's inner plane
function fork_x() = [cheek_out() - cheek_t[0], cheek_in() + cheek_t[1]];
function mean(v) = (v[0] + v[1]) / 2;
// Furthest a cheek head reaches toward the tablet over the pitch range (cradle frame).
function head_reach() = joint_w / 2 * cos(pitch_range) + sqrt(pow(cheek_r, 2) - pow(joint_w / 2, 2)) * sin(pitch_range);
module pitched(pp) translate([0, pivot[0], pivot_z()]) rotate([-(nominal_pitch + pp), 0, 0])
    translate([0, -pivot[0], -pivot_z()]) children();
module installed(hh, pp) pitched(pp) translate([0, 0, lift0() + hh]) children();
module at_pivot() translate([0, pivot[0], pivot_z()]) children();

// Ring of face teeth about the X axis, every flank through [mid, 0, 0] (Hirth form).
// Material lies on the -X side of the toothed surface, down to x = base; `odd` selects tips.
// The ring's inner and outer rims slope away to the base, 5 degrees steeper than the flanks, because
// slicers support the corners where two slopes of `overhang` meet.
module face_teeth(mid, base, odd) if (teeth) {
    n = 2 * round(360 / pitch_step);
    k = teeth_k();
    d = [for (r = teeth_r) (mid + k * r - base) / tan(overhang - 5)];
    pts = [for (j = [0 : n - 1], p = [0 : 3]) let(
        a = j * 360 / n, r = teeth_r[p % 2] + (p < 2 ? 0 : p == 2 ? -d[0] : d[1]),
        x = p < 2 ? mid + ((j % 2 == 1) == odd ? k : -k) * teeth_r[p % 2] : base)
        [x, r * cos(a), r * sin(a)]];
    faces = [for (j = [0 : n - 1], f = [0 : 3]) let(i = 4 * j, m = 4 * ((j + 1) % n))
        f == 0 ? [i, m, m + 1, i + 1] : f == 1 ? [i, i + 2, m + 2, m] :
        f == 2 ? [i + 1, m + 1, m + 3, i + 3] : [i + 2, i + 3, m + 3, m + 2]];
    polyhedron(pts, faces);
}

// Head shared by the shoe and both cheeks, seen along X: a disc with flat front and rear sides.
module head_2d() intersection() { circle(r = cheek_r, $fn = 64); square([joint_w, 2 * cheek_r], center = true); }

// Shoe (pivot frame, turns and slides with the cradle): rack toward the rail, face teeth toward
// the +X cheek. It prints standing on a flat side, so both toothed faces print as walls.
module shoe() {
    sx = shoe_x();
    difference() {
        union() {
            plate_yz(sx) head_2d();
            intersection() {
                union() {
                    face_teeth(teeth_mid(), sx[1] - 0.01, false);
                    for (m = [-ceil(cheek_r / rack[0]) : ceil(cheek_r / rack[0])])
                        ridge(sx[0], -1, span(0, joint_w / 2), (m + 0.5) * rack[0]);
                }
                plate_yz([sx[0] - rack[1] - 1, teeth_mid() + 2]) head_2d();
            }
        }
        bore_x(sx[0] - rack[1] - 2, teeth_mid() + 3, m5[0] / 2, true);
    }
}

// Fork cheek (pivot frame): a head round the bolt on an arm plate down to its foot on the base.
// It prints foot down, so the front edge rises at the printable overhang and the head thickens
// over a step of the same slope. xi is the inner face, dir the side the cheek lies on.
function foot_rel() = [fork_foot[0] - pivot[0], fork_foot[1] - pivot[0], base_z() - pivot_z()];
module cheek_2d() intersection() {
    f = foot_rel();
    hull() { head_2d(); translate([f[0], f[2]]) square([f[1] - f[0], 1]); }
    polygon([[f[0], f[2]], [f[1] + 1, f[2]], [f[1] + 1, f[2] + 300], [f[0] - 300 * tan(overhang), f[2] + 300]]);
}
module cheek(xi, dir, t) {
    module slab(tt) plate_yz(dir > 0 ? [xi, xi + tt] : [xi - tt, xi]) children();
    intersection() {
        slab(t + 1) cheek_2d();
        union() {
            slab(cheek_t[2]) cheek_2d();
            hull() { slab(t) head_2d(); slab(cheek_t[2]) translate([0, (cheek_t[2] - t) / tan(overhang)]) head_2d(); }
        }
    }
}
module fork() at_pivot() difference() {
    union() {
        cheek(cheek_out(), -1, cheek_t[0]);
        cheek(cheek_in(), 1, cheek_t[1]);
        intersection() {
            mirror([1, 0, 0]) face_teeth(-(teeth_mid() + teeth_play), -cheek_in() - 0.01, true);
            plate_yz([teeth_mid() - 1, cheek_in() + 1]) cheek_2d();
        }
    }
    bore_x(fork_x()[0] - 1, fork_x()[1] + 1, m5[0] / 2);
    nut_pocket(fork_x()[1], m5[1], m5[2]);
}

// ---- Standard base: box-girder bridge and three identical ball feet, installed frame ----
// Each pad carries a ball; a split socket on the bridge grips it and one bolt pinches the socket
// shut, so a pad tilts in every direction and locks with one bolt. Feet: s = -1 left, +1 right,
// 0 rear. The bridge is hollow box girders: the fork's cheeks are the side walls of a hub, a
// cross beam runs to the front sockets and a tapered tail to the rear socket and the weight
// shelf. Its underside is flat, so it prints without support.
function rb() = ball[0] / 2;
function base_z() = ball[1] - rb() * sin(socket[2]);            // bridge underside above the pad plane
function hub_x() = [cheek_out() - cheek_t[2], cheek_in() + cheek_t[2]];
function tail_y() = [fork_foot[1], foot_y + rear_reach + ballast[1] / 2 + shelf[1]];
function tail_f(y) = (y - tail_y()[0]) / (tail_y()[1] - tail_y()[0]);
function tail_w(y) = let(w0 = hub_x()[1] - hub_x()[0]) w0 + (tube[1] - w0) * tail_f(y);
function tail_h(y) = girder_h[1] + (girder_h[2] - girder_h[1]) * tail_f(y);
function shelf_y() = span(foot_y + rear_reach, ballast[1] / 2);
function foot_xf(s) = s == 0 ? mean(hub_x()) : s * foot_spacing / 2;
function foot_yf(s) = s == 0 ? foot_y + rear_reach + rear_foot : foot_y;
function tail_end() = foot_yf(0) - rb();                        // the tail's end wall holds the rear socket's front
function socket_r() = rb() + socket[0] + socket[1];

// Pad frame: tape face on Z=0, ball centre above the origin. Below `overhang` degrees of latitude
// the ball runs into a cone, so it prints pad down without support.
function neck_top() = ball[1] - rb() * sin(overhang) - (rb() * cos(overhang) - ball[2] / 2) / tan(overhang);
module tape_foot() {
    c = rb() * sin(overhang);
    rc = rb() * cos(overhang);
    hc = (rc - ball[2] / 2) / tan(overhang);
    linear_extrude(pad[2]) offset(r = pad_r) square([pad[0] - 2 * pad_r, pad[1] - 2 * pad_r], center = true);
    for (sx = [-1, 0, 1], sy = [-1, 0, 1]) if (sx != 0 || sy != 0) hull() {
        cylinder(d = pad_rib[0], h = pad[2] + pad_rib[1], $fn = 8);
        translate([sx * (pad[0] / 2 - pad_r / 2), sy * (pad[1] / 2 - pad_r / 2), 0]) cylinder(d = pad_rib[0], h = pad[2], $fn = 8);
    }
    cylinder(d = ball[2], h = neck_top() + 0.01, $fn = 48);
    translate([0, 0, ball[1]]) {
        intersection() { sphere(r = rb(), $fn = 48); translate([0, 0, rb() - c]) cube(2 * rb(), center = true); }
        translate([0, 0, -c - hc]) cylinder(r1 = ball[2] / 2, r2 = rc, h = hc + 0.01, $fn = 48);
    }
}

// Split socket, ball centre at the origin, clamp bar on the +X side: bolt along Y, head at the front.
function pinch_z() = -rb() * sin(socket[2]) + pinch[5] + (pinch[4] - pinch[5]) / 2;  // bolt axis above the ball centre
module socket_body() {
    zb = -rb() * sin(socket[2]);
    c = pinch[5] * tan(overhang - 8);      // chamfer; at `overhang` its corners would get supports
    translate([0, 0, zb]) cylinder(r = socket_r(), h = rb() * sin(socket[3]) - zb, $fn = 48);
    hull() {
        box([pinch[2] - pinch[1] / 2, pinch[2] + pinch[1] / 2 - c],
            span(0, pinch[0] / 2 - c), [zb, zb + 0.01]);
        box(span(pinch[2], pinch[1] / 2), span(0, pinch[0] / 2), [zb + pinch[5], zb + pinch[4]]);
    }
}
module socket_cut() {
    zb = -rb() * sin(socket[2]);
    sphere(r = rb() + socket[0], $fn = 48);
    box([0, pinch[2] + pinch[1]], span(0, pinch[3] / 2), [zb - 1, zb + pinch[4] + 1]);
    translate([pinch[2], 0, pinch_z()]) {
        bore_y(-pinch[0] / 2 - 1, pinch[0] / 2 + 1, m5[0] / 2);
        rotate([0, 0, 90]) nut_pocket(pinch[0] / 2, m5[1], m5[2]);
    }
}
module at_socket(s) translate([foot_xf(s), foot_yf(s), ball[1]]) rotate([0, 0, s == 0 ? 90 : 0]) mirror([s < 0 ? 1 : 0, 0, 0]) children();

// Hollow box girder between two stations [x centre, y, width, height]; ends closed.
module station(p, d) translate([p[0] - p[2] / 2 + d, p[1], base_z() + d]) cube([p[2] - 2 * d, 0.01, p[3] - 2 * d]);
module girder_y(a, b, void) hull() {
    d = void ? tube[0] : 0;
    station([a[0], a[1] + d, a[2], a[3]], d);
    station([b[0], b[1] - d, b[2], b[3]], d);
}
function tail_station(y) = [mean(hub_x()), y, tail_w(y), tail_h(y)];
module cross_beam(void) for (s = [-1, 1]) hull() {
    d = void ? tube[0] : 0;
    x1 = s * (foot_spacing / 2 - rb());                 // the end wall holds the socket's inner side
    translate([s * d, foot_y - tube[1] / 2 + d, base_z() + d]) cube([0.01, tube[1] - 2 * d, girder_h[3] - 2 * d]);
    translate([x1 - s * d, foot_y - tube[1] / 2 + d, base_z() + d]) cube([0.01, tube[1] - 2 * d, girder_h[4] - 2 * d]);
}
// Fillets, seen from above, in the four corners where the cross beam's walls meet the hub's: the
// stress of a twisting load on the screen peaked in those corners.
module beam_fillets() for (s = [-1, 1], f = [-1, 1]) {
    x = hub_x()[s < 0 ? 0 : 1];
    y = foot_y + f * tube[1] / 2;
    g = girder_h[5];
    zt = girder_h[3] + (girder_h[4] - girder_h[3]) * (abs(x) + g) / (foot_spacing / 2 - socket_r() + 1);   // beam height at the fillet's tip
    translate([0, 0, base_z()]) linear_extrude(zt) polygon([[x - s, y - f], [x + s * g, y - f], [x - s, y + f * g]]);
}
module girders(void) {
    hx = hub_x();
    girder_y([mean(hx), fork_foot[0], hx[1] - hx[0], girder_h[0]], [mean(hx), fork_foot[1], hx[1] - hx[0], girder_h[0]], void);
    girder_y(tail_station(tail_y()[0]), tail_station(tail_end()), void);
    cross_beam(void);
}

// Open shelf for stick-on weights on both sides of the tail: a plate on the bridge's underside plane, a rib
// along its front and rear edges that crosses the channel, walls along the channel, and a low rim outside.
module shelf_plate() {
    m = mean(hub_x());
    y = [shelf_y()[0] - shelf[1], shelf_y()[1] + shelf[1]];
    z0 = base_z();
    x = [channel, channel + shelf[1], channel + shelf[1] + ballast[0], channel + 2 * shelf[1] + ballast[0]];
    key = [foot_yf(0) + pinch[2], ball[1] + pinch_z()];
    box(span(m, x[0] + 0.1), [y[0], tail_end()], [z0, z0 + shelf[0]]);
    for (e = [[y[0], y[0] + shelf[1]], [y[1] - shelf[1], y[1]]]) plate_xz(e)
        polygon([[m - x[3], z0], [m + x[3], z0], [m + x[3], z0 + shelf[2]], [m + x[0], z0 + shelf[3]], [m - x[0], z0 + shelf[3]], [m - x[3], z0 + shelf[2]]]);
    box(span(m, x[0] + 0.1), [tail_end() - shelf[1], tail_end()], [z0, z0 + tail_h(tail_end())]);      // ties both walls to the tail's end
    for (s = [-1, 1]) translate([m, 0, 0]) scale([s, 1, 1]) difference() {
        union() {
            box([x[0], x[3]], y, [z0, z0 + shelf[0]]);
            box([x[0], x[1]], y, [z0, z0 + shelf[3]]);
            box([x[2], x[3]], y, [z0, z0 + shelf[2]]);
        }
        if (s > 0) {
            translate([0, key[0], key[1]]) bore_x(x[0] - 1, x[1] + 1, key_lane / 2);
            box([x[2] - 1, x[3] + 1], span(key[0], key_lane / 2), [key[1] - key_lane / 2, z0 + shelf[2] + 1]);
        }
    }
}

module bridge() {
    hx = hub_x();
    difference() {
        union() {
            difference() { girders(false); girders(true); }
            // Thin centre web: the wide roofs of the hub and the tail's first part are printed on it. It carries little.
            intersection() {
                girders(false);
                box(span(mean(hx), tube[2] / 2), [fork_foot[0], mean(tail_y())], [0, 100]);
            }
            shelf_plate();
            if (girder_h[5] > 0) beam_fillets();
            for (s = [-1, 1, 0]) at_socket(s) socket_body();
        }
        for (s = [-1, 1, 0]) at_socket(s) socket_cut();
    }
    fork();
}

module tape_foot_at(s, fp, fr)
    translate([foot_xf(s), foot_yf(s), ball[1]]) rotate([0, fr, 0]) rotate([fp, 0, 0]) translate([0, 0, -ball[1]]) tape_foot();
module base(fp = foot_pitch, fr = foot_roll) {
    bridge();
    for (i = [0, 1, 2]) tape_foot_at([-1, 1, 0][i], fp[i], fr[i]);
}

// One bonded solid for stress analysis (fea.py): the whole dock in the installed pose with every joint gap filled, as if
// all bolts were tight. The top cover is bonded in its sockets and on the rail's end, the panels on the rim. Not a printed part.
module fea_body() {
    installed(height_mm, pitch_deg) {
        cradle_rigid(-0.1);
        top_cover(false);
        top_filler();
        panels();
        clamp_at(adapter_size(adapter_kind));
    }
    base();
    pitched(pitch_deg) at_pivot() {
        shoe();
        plate_yz([fork_x()[0], fork_x()[1]]) intersection() { head_2d(); circle(r = teeth_r[1]); }
    }
    for (s = [-1, 1, 0]) at_socket(s) difference() {
        hull() socket_body();
        translate([pinch[2], 0, pinch_z()]) along_y(-pinch[0], pinch[0], m5[0] / 2);
    }
}
module top_filler() {
    d = joint_d();
    intersection() { face_block(); both_ends() dbox([pocket_x() - 0.2, side_x() + 0.2], [d[0][0] - 0.2, d[1][1] + 0.2], [seam[1] - top_snap[3], seam[1] - 0.05]); }
    intersection() {
        plate_yz(span(0, rail[0] / 2 - 1)) rail_side(rail_top());
        box([-6, 6], [dy(pen_cut[0]) + 1, rail_y()[1] - 1], [rail_top() - tenon[0], rail_top()]);
    }
}

// What fea_dock.py needs to load fea_body(), in the cradle frame: where the tablet and its cover can press on the dock (each
// patch is [name, box, direction of the dock's push on the tablet, free gap]), where other loads act, what the pads stand on.
function fea_box(x, d, z) = [[x[0], dy(d[0]), z[0]], [x[1], dy(d[1]), z[1]]];
function fea_data() = let(e = 0.3, w = tablet_w / 2, h = tablet_h / 2, a = adapter_size(adapter_kind), cx = clamp_xy(a)[0], b = -half_h(),
    glass = span(-front_gap, e), rear = span(rear_d, e)) [
    ["tablet", [tablet_w, tablet_t, tablet_h, docked_mass]],
    ["pose", [lift0() + height_mm, nominal_pitch + pitch_deg, pivot[0], pivot_z()]],
    ["pads", [for (s = [-1, 1, 0]) [foot_xf(s), foot_yf(s), pad[0] / 2, pad[1] / 2]]],
    ["base", [fork_foot[0], base_z() + girder_h[0], cheek_r]],
    ["neck", [ball[2] / 2, pad[2] + pad_rib[1], neck_top()]],                    // plain part of the feet's necks: radius, from, to
    // Rear support (fea_dock.py --prop): two 40 mm blocks behind the floor plate's straight edge, bonded to it and to the dashboard.
    ["prop", [for (s = [-1, 1]) fea_box(span(s * 80, 20), span(support_edge[0], e), [b - e, b + support_edge[1] + e])]],
    // The bridge's members, each on its own, so that a hot spot in one does not drown in the volume of all.
    ["members", let(z = [pad[2] + pad_rib[1] + 3, 80], x = hub_x(), y = shelf_y(), w = channel + 2 * shelf[1] + ballast[0]) [
        ["hub", [[x[0] - 1, 0, z[0]], [x[1] + 1, foot_y + tube[1] / 2 + girder_h[5], base_z() + girder_h[0]]]],
        for (s = [-1, 1]) [s < 0 ? "beam L" : "beam R", [[min(s * 20, s * 57), foot_y - 25, z[0]], [max(s * 20, s * 57), foot_y + 25, z[1]]]],
        for (s = [-1, 1, 0]) [s < 0 ? "socket L" : s > 0 ? "socket R" : "socket B", [[foot_xf(s) - (s == 0 ? 16 : 13), foot_yf(s) - 13, z[0]], [foot_xf(s) + (s == 0 ? 16 : 13), foot_yf(s) + (s == 0 ? 20 : 13), z[1]]]],
        ["tail", [[x[0] - 1, foot_y + tube[1] / 2 + girder_h[5], z[0]], [x[1] + 1, tail_end() - 5, z[1]]]],
        for (s = [-1, 1]) [s < 0 ? "shelf L" : "shelf R", [[min(s * w, s * channel) + mean(x) - 1, y[0] - 3, z[0]], [max(s * w, s * channel) + mean(x) + 1, y[1] + 3, z[1]]]]]],
    ["shelf", [for (s = [-1, 1]) let(x = span(mean(hub_x()) + s * (channel + shelf[1] + ballast[0] / 2), ballast[0] / 2 - 0.5))
        [[x[0], shelf_y()[0] + 0.5, base_z() + shelf[0] - e], [x[1], shelf_y()[1] - 0.5, base_z() + shelf[0] + e]]]],
    ["strap", fea_box(span(cx + clamp_t, 0.2), [0, 40], [strap[1], strap[2]])],       // the clamp's outer face
    ["clamp", fea_box(span(cx, 0.2), [0, 40], [-20, clamp_z[2]])],                // the face toward the adapter
    ["bezel", fea_box([w + 13, face[0] - 2], [rim_d() - e, 0], [-12, 12])],
    ["regions", [["rail", fea_box(span(0, rail[0] / 2 + 0.05), [rear_d - 0.1, 60], [b + floor_plate[0], rail_top() - tenon[0]]), 1],
        ["floor", fea_box([-200, 200], [-10, 60], [b - 1, b + floor_plate[0]]), 0.96],
        ["upright", fea_box([swing_axis()[0], side_x() - 0.1], [rear_d - 0.1, rear_d + rear_t + 0.1], [b + floor_plate[0], b + upright_h[0] + 1]), 1],
        ["upright L", fea_box([-side_x() + 0.1, swing_axis()[0]], [rear_d - 0.1, swing_d() + rear_t + 0.1], [b + floor_plate[0], low() + 17.1]), 1],
        ["bay", fea_box([bay_strut[0] - 1, side_x() - 1.6], [strut_d()[0][0] - 0.1, strut_d()[1][1] + 0.1], [b + floor_plate[0], clamp_z[0] - 0.4]), 1],
        ["clamp", fea_box([cx - 14, cx + 4], [port_d, 50], [clamp_z[0] + 0.5, clamp_z[2] + 1]), 1],
        ["left", fea_box([-200, -side_x() + 0.1], [-front_gap - acrylic_t, 40], [b + 11, seam[1]]), 1],
        ["right", fea_box([side_x() - 0.1, 200], [-front_gap - acrylic_t, 40], [b + 11, seam[1]]), 1],
        ["top", fea_box([-141, 141], [-front_gap + 0.02, 60], [half_h() - 25, half_h() + 1]), 1],      // behind the acrylic
        ["top edge", fea_box([-141, 141], [-front_gap - acrylic_t, -front_gap + 0.02], [half_h() - slot_wall, half_h() + 1]), 1],
        ["joints", fea_box([-200, -pocket_x() + 2], [top_joint[0] - 0.1, 40], [40, half_h() + 1]), 1],
        ["joints R", fea_box([pocket_x() - 2, 200], [top_joint[0] - 0.1, 40], [40, half_h() + 1]), 1],
        ["rim", fea_box([-200, 200], [rim_d() - 1, -front_gap - acrylic_t - 0.02], [-100, 100]), 1],
        ["panels", fea_box(span(0, face[0] - slot_wall - slot_end - 0.05), [-front_gap - acrylic_t + 0.02, -0.2], span(0, half_h() - slot_wall - slot_end - 0.05)), 2]]],   // acrylic: twice the limit
    ["patches", concat(
        [["pad left", fea_box([pads[2][0], pads[0][1] - 1], [0, 3], span(-h, e)), [0, 0, 1], 0], ["pad right", fea_box([pads[1][0] + 3, w], [0, 5], span(-h, e)), [0, 0, 1], 0],
         ["top pad left", fea_box(pads[2], [0, 3], span(h + pad_play, e)), [0, 0, -1], pad_play], ["top pad right", fea_box([pads[1][1] + 1, w], [0, 5], span(h + pad_play, e)), [0, 0, -1], pad_play]],
        [for (x = [-110, -50, 50, 115]) [str("rear ", x), fea_box(span(x, 8), rear, [-h + 4, -h + 8]), [0, -1, 0], 0]],
        [for (z = [-60, -25, 30]) [str("spine ", z), fea_box(span(0, rail[0] / 2), rear, span(z, 8)), [0, -1, 0], 0]],
        [["rear top", fea_box([78, 119], rear, [66, 77]), [0, -1, 0], 0]],
        [for (s = [-1, 1], t = [-1, 1]) [str("corner ", s < 0 ? "left " : "right ", t < 0 ? "bottom" : "top"),
            fea_box(span(s * (w - overlap[1] + 6.5), 3.5), glass, span(t * (h - 1.25), 1.05)), [0, 1, 0], front_gap]],
        [for (s = [-1, 1], z = [-73, -45, 0, 45, 73]) [str(s < 0 ? "left" : "right", " edge ", z), fea_box(span(s * (w - overlap[0] / 2), overlap[0] / 2), glass, span(z, 8)), [0, 1, 0], front_gap]],
        [for (z = [[-h + 1, -70], [70, h - 1]]) [str("stop ", z[0] < 0 ? "bottom" : "top"), fea_box(span(w, e), [0.4, 6.1], z), [-1, 0, 0], 0]],
        [["catch", fea_box([detent_x[0], detent_x[1]], [detent_air[0] - 0.1, detent_air[0] + detent[1] + 0.1], [b - e, b + detent[2] + e]), [1, 0, 0], 0]],
        [for (z = [-50, 0, 50]) [str("slide stop ", z), fea_box(span(-face[0] + slot_wall + slot_in[0], e), [0, tablet_t], span(z, 8)), [1, 0, 0], 0]])]];

module assembly() {
    a = adapter_size(adapter_kind);
    installed(height_mm, pitch_deg) {
        color("#6a6d72") render() { cradle(); top_cover(); }     // lighter than the real thing, so that its shape shows; the fast preview drops walls
        color("#101012") panels();
        color("orange") clamp_at(a);
        color("red") adapter(a);
        color("sienna") adapter_cables(a);
        removal(slide_mm, release_yaw_deg, pull_mm) { color("dimgray") tablet(); color("slategray") cover(); }
    }
    pitched(pitch_deg) at_pivot() color("gold") shoe();
    color("darkslategray") base();
}

// Candidate bed orientation: turn, then lift the lowest face to Z=0. Agree with the print service.
module on_bed(rot, lift) translate([0, 0, lift]) rotate(rot) children();

validate();
if (part == "reference") docked();
else if (part == "assembly") assembly();
// Floor down: the panels' slots, the rail and the rack print as walls.
else if (part == "cradle") on_bed([0, 0, 0], half_h()) cradle();
// Top face down: the plate lies on the bed, the ribs, tongues and rear contact rise from it as walls.
else if (part == "top_cover") on_bed([180, 0, 0], half_h()) top_cover();
else if (part == "clamp") on_bed([0, 0, 0], -clamp_z[0]) clamp();
// The fork alone is a trial piece for the joint; the dock's fork prints with the bridge.
else if (part == "fork") on_bed([0, 0, 0], -base_z()) { fork(); box(hub_x(), fork_foot, [base_z(), base_z() + 3]); }
// On a flat side: the rack and the face teeth print as walls.
else if (part == "shoe") on_bed([90, 0, 0], joint_w / 2) shoe();
// Rail coupon: the cradle's rail over the whole slot, on a piece of the floor, for the fork and shoe.
else if (part == "slide_sample") on_bed([0, 0, 0], half_h())
    intersection() { cradle_rigid(); box(span(0, rail[0] / 2 + 3), [dy(rear_d) - 1, 60], [-100, rail_z()[1] + 3]); }
// Underside down: girders, sockets, shelf and fork all rise from the bed without support.
else if (part == "bridge") on_bed([0, 0, 0], -base_z()) bridge();
else if (part == "tape_foot") tape_foot();
else if (part == "fea") { echo(str("FEA ", fea_data())); fea_body(); }
