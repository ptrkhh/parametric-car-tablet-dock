// v2 cradle, in the frame of the docked tablet: X occupant-right, Y toward the windshield, Z up,
// origin at the tablet's centre. Depths `d` run backward from the glass. Renders nothing by itself.
include <parameters.scad>
include <shapes.scad>

function dy(d) = d - tablet_t / 2;
module dbox(x, d, z) box(x, [dy(d[0]), dy(d[1])], z);

module validate_cradle() {
    assert(tab_r >= 3, "inside corners of the acrylic need a radius of 3");
    assert(travel >= plug_len + 0.5, "the plug must be clear before the swing");
    assert(cover_edge[0] >= tablet_t && cover_d > cover_edge[0], "the cover must lie behind the tablet");
}

// Plate of rounded outline, half sizes x and z, over the depths d.
module rounded(x, z, r, d) translate([0, dy(d[1]), 0]) rotate([90, 0, 0]) linear_extrude(d[1] - d[0])
    offset(r) square([2 * (x - r), 2 * (z - r)], center = true);

// ---- Tablet wearing the cover, at the largest sizes the cradle allows ----
module tablet() difference() {
    rounded(tablet_w / 2, tablet_h / 2, corner_r, [0, tablet_t]);
    dbox([tablet_w / 2 - plug_len - 0.5, tablet_w / 2 + 1], span(port_d, usb_marker[1] / 2), span(usb_z, usb_marker[0] / 2));
}
module cover_part(i) {
    x = tablet_w / 2 + cover_edge[1];
    if (i == 0) rounded(tablet_w / 2, tablet_h / 2, corner_r, [tablet_t, cover_d]);
    else if (i == 1) rounded(x, tablet_h / 2 + cover_edge[1], corner_r + cover_edge[1], [cover_edge[0], cover_d]);
    else if (i == 2) dbox([-x, x], [cover_edge[0], hinge[0]], [-hinge[1], hinge[1]]);
    else dbox(pen[1], [cover_edge[0], pen[0]], pen[2]);
}
module cover() for (i = [0:3]) cover_part(i);
module key(i) dbox(keys[i], key_box[0], [tablet_h / 2 - 1, tablet_h / 2 + key_box[1]]);
module key_witness() for (i = [0, 1]) key(i);
module docked() { tablet(); cover(); key_witness(); }

// Removal: slide left, turn the right end toward the occupant about the left panel's inner edge,
// then pull along the turned tablet to the right.
function swing_axis() = [-tablet_w / 2 + overlap[0], dy(-front_gap), 0];
module removal(slide, turn, pull) translate(swing_axis()) rotate([0, 0, -turn])
    translate([pull - slide, 0, 0] - swing_axis()) children();

// ---- Acrylic panels: X, Z as seen from the front ----
function half_h() = tablet_h / 2 + slit + edge_t;
module outline(in_x, in_z, r) offset(r, $fn = 48) square([2 * (face[0] - in_x - r), 2 * (half_h() - in_z - r)], center = true);
module panel_2d(side, grow = 0) offset(delta = grow) intersection() {
    m = slot_wall + slot_end;
    outline(m, m, face[1] - m);
    if (side == "left") translate([-500, -250]) square([500 - tablet_w / 2 + overlap[0], 500]);
    else offset(1, $fn = 24) offset(-1 - tab_r) offset(tab_r, $fn = 24) {
        translate([tablet_w / 2 - overlap[1], -250]) square([500, 500]);
        for (s = [-1, 1]) translate([tablet_w / 2 - overlap[2], s > 0 ? overlap[3] : -250]) square([500, 250 - overlap[3]]);
    }
}
module slab(d) translate([0, dy(d[1]), 0]) rotate([90, 0, 0]) linear_extrude(d[1] - d[0]) children();
module panel(side) slab([-front_gap - acrylic_t, -front_gap]) panel_2d(side);
module panels() { panel("left"); panel("right"); }

// ---- Printed front: one shape, cut into the body and the top cover at the seam ----
function rim_d() = -front_gap - acrylic_t - rim_t;
function rim_x() = [-tablet_w / 2 + overlap[0] + 2, tablet_w / 2 - overlap[2] - 2];   // the rim runs 2 past the panels' inner ends
function side_x() = face[0] - shell_t;                                                // side walls' inner face
module face_block() hull() for (x = [-1, 1], z = [-1, 1])
    translate([x * (face[0] - face[1]), 0, z * (half_h() - face[1])]) rotate([-90, 0, 0]) rotate_extrude($fn = 48)
        for (e = [[rim_d() + face[3][0], face[3][0]], [face[2] - face[3][1], face[3][1]]])
            intersection() { translate([face[1] - e[1], dy(e[0])]) circle(e[1], $fn = 16); translate([0, -100]) square(200); }
// Both ends of the front, seen from above: the rim, then a slope down to the glass. The slope stands
// only above and below the opening; nearer to the tablet the cover's edge would meet it in the swing.
module rim_ends() {
    k = -rim_d();
    for (s = [0, 1]) let(x = rim_x()[s], o = s == 0 ? -1 : 1) {
        box(o < 0 ? [-200, x] : [x, 200], [dy(rim_d()), dy(1)], [-100, 100]);
        for (z = [[-100, -half_h() + edge_t], [half_h() - edge_t, 100]]) translate([0, 0, z[0]]) linear_extrude(z[1] - z[0])
            polygon([[x + o, dy(rim_d())], [x, dy(rim_d())], [x - o * k, dy(0)], [x - o * k, dy(1)], [x + o, dy(1)]]);
    }
}
module front() intersection() {
    face_block();
    union() {
        difference() {
            rim_ends();
            slab([rim_d() - 1, 0]) outline(slot_wall + slot_in[0], slot_wall + slot_in[1], face[1] - slot_wall - slot_in[1]);
            slab([-0.5, 2]) outline(slot_wall + slot_in[0], slot_wall + slot_in[1], 6);      // the tablet's corner slides past here
            for (s = ["left", "right"]) slab([-front_gap - acrylic_t, 0]) panel_2d(s, slot_end);
        }
        // Behind the glass: thin walls round the outside, thicker where the panels rest.
        difference() {
            slab([0, face[2]]) difference() { outline(-1, -1, face[1]); outline(shell_t, shell_t, face[1] - shell_t); }
            dbox([-face[0] + face[1], face[0] - face[1]], [top_joint[0], 100], [-100, 0]);           // open below behind the floor
        }
        slab([0, 4]) difference() { outline(-1, -1, face[1]); outline(edge_t, edge_t, face[1] - edge_t); }
        intersection() {
            slab([0, 1.4]) difference() { outline(-1, -1, face[1]); outline(slot_wall + slot_in[0], slot_wall + slot_in[1], 6); }
            union() { dbox([-200, rim_x()[0]], [-1, 2], [-100, 100]); dbox([rim_x()[1], 200], [-1, 2], [-100, 100]); }
        }
        dbox([-200, -face[0] + slot_wall + slot_in[0]], [0, tablet_t - 0.3], [-100, 100]);            // left column: slot and slide stop
        dbox([tablet_w / 2 + bezel_ledge, 200], [0, 2.2], [-70, 66]);
    }
}
// The opening is 1 longer at both ends, for its corner rounds.
module key_cut() translate([0, 0, 80]) linear_extrude(20) offset(1, $fn = 32) let(x = key_open[0], d = key_open[1])
    translate([x[0], dy(d[0] + 1)]) square([x[1] - x[0], d[1] - d[0] - 2]);
module above_seam(up) {
    dbox([-200, 200], [-50, 100], [seam[0] + up, 200]);
    for (x = [[-200, seam[2]], [seam[3], 200]]) dbox(x, [-50, 100], [seam[1] + up, 200]);
}

// Joint of the top cover, the same at both ends (drawn for the right). A peg and a snap tongue go down
// into two pockets beside the side wall; the tongue's barb hooks under the pocket's inner wall and
// is pushed outward, from behind, to let go.
function joint_d() = let(a = top_joint[0] + top_joint[1], b = a + top_peg[1] + 2 * top_joint[2] + top_joint[1])  // pockets' depths
    [[a, a + top_peg[1] + 2 * top_joint[2]], [b, b + top_snap[1] + 2 * top_joint[2]]];
function pocket_x() = side_x() - top_joint[2] - top_snap[0] - top_snap[2] - 0.2;       // inner wall's face; the barb needs room to pass
module joint_sockets() {
    x0 = pocket_x() - shell_t;
    z = seam[1] - top_snap[3];
    d = joint_d();
    y = [dy(top_joint[0]), dy(d[1][1] + top_joint[1])];
    drop = (side_x() - x0) / tan(overhang);
    difference() {
        plate_xz(y) polygon([[x0, seam[1]], [side_x() + 1, seam[1]], [side_x() + 1, z - 4 - drop], [side_x(), z - 4 - drop], [x0, z - 4]]);
        dbox([pocket_x(), side_x()], d[0], [seam[1] - top_peg[2] - 0.3, 100]);
        dbox([pocket_x(), side_x()], d[1], [0, 100]);
        dbox([0, side_x()], d[1], [0, z]);
    }
}
module joint_tongues(barbs) {
    p = top_joint[2];
    d = joint_d();
    x = pocket_x() + p;
    z = seam[1] - top_snap[3] - p;             // catch face
    top = half_h() - 1;
    dbox([x, side_x() + 1], [d[0][0] + p, d[1][1] - p], [seam[1] + 0.1, top]);
    dbox([side_x() - p - top_peg[0], side_x() - p], [d[0][0] + p, d[0][1] - p], [seam[1] - top_peg[2], top]);
    dbox([x, x + top_snap[0]], [d[1][0] + p, d[1][1] - p], [z - 3, top]);
    if (barbs) plate_xz([dy(d[1][0] + p), dy(d[1][1] - p)])
        polygon([[x + 1, z], [x - top_snap[2], z], [x - top_snap[2], z - 0.6], [x, z - 3], [x + 1, z - 3]]);
}
module both_ends() { children(); mirror([1, 0, 0]) children(); }
// 700 g at 4 g on one end, times two, on that end's tongue; and its strain while it snaps in.
function top_snap_stress() = let(F = 55, t = top_snap[0], w = top_snap[1], h = top_snap[2]) F / (t * w) + 3 * F * (t + h) / (w * t * t);
function top_snap_strain() = 1.5 * top_snap[0] * top_snap[2] / pow(top_snap[3], 2);

module front_body() {
    difference() { front(); above_seam(0); detent_slot(); }
    right_stop([1 - half_h(), -69], [1 - half_h(), -69]);
    intersection() { face_block(); both_ends() joint_sockets(); }
}
module top_cover(barbs = true) {
    difference() { intersection() { front(); above_seam(0.1); } key_cut(); }
    right_stop([69, half_h() - 1], [seam[1] + 0.1, half_h() - 1]);
    guides_top();
    dbox([key_open[0][0] - 10, -8], [key_open[1][1] + 1, key_open[1][1] + 2.6], [half_h() - 8, half_h() - 1]);   // stiffens the top behind the opening
    intersection() { union() { face_block(); dbox([-150, 150], [0, 50], [40, 80]); } both_ends() joint_tongues(barbs); }
}

// ---- Guides ----
function low() = -tablet_h / 2;                    // tablet's lower edge
function floor_z() = -half_h() + edge_t;           // top of the floor between the pads
module wedge(d, pts) plate_xz([dy(d[0]), dy(d[1])]) polygon(pts);
// Stops the tablet's metal edge, clear of the cover's edge behind it and of the speakers between; the plate
// behind the acrylic ties it to the side wall. The lower one stands on the floor, the upper one hangs from the top cover.
module right_stop(z, tie) intersection() {
    face_block();
    union() {
        dbox([tablet_w / 2, tablet_w / 2 + 3], [0.5, tablet_t - 0.3], z);
        dbox([tablet_w / 2, side_x() + 1], [0, 2.2], tie);
    }
}
module guides_top() {
    z0 = tablet_h / 2 + pad_play;
    z1 = half_h() - 1;
    k = (half_h() - edge_t - z0) / tan(lead_in);
    x = pads[2];
    wedge([pad_d[0], pad_d[2]], [[x[0], z1], [x[0], z0], [x[1] - k, z0], [x[1], z0 + k * tan(lead_in)], [x[1], z1]]);
    wedge([pad_d[0], pad_d[3]], [[pads[1][1] - k, z1], [pads[1][1] - k, z0 + k * tan(lead_in)], [pads[1][1], z0], [tablet_w / 2 + 1, z0], [tablet_w / 2 + 1, z1]]);
}
// Behind this depth the floor's upright gives way to the left end of the cover, which swings back there.
function swing_d() = top_joint[0];
module guides_body() {
    b = -half_h();
    k = (low() - floor_z()) / tan(lead_in);
    r = tablet_w / 2;
    x0 = swing_axis()[0];
    d = [detent_air[0], detent_air[0] + detent[1]];
    intersection() {
        face_block();
        union() {
            difference() {
                union() {
                    dbox([-face[0], face[0]], [0, rear_d + rear_t], [b, floor_z()]);
                    dbox([-face[0], x0], [0, swing_d() + rear_t], [b, floor_z()]);
                }
                detent_slot();
            }
            // Upright: rear contact along the lower edge, and the floor's stiffness.
            translate([0, 0, b]) linear_extrude(low() + 7 - b) polygon([for (p = [[side_x() + 1, rear_d], [x0, rear_d], [x0 - 4, swing_d()],
                [-side_x() - 1, swing_d()], [-side_x() - 1, swing_d() + rear_t], [x0 - 3, swing_d() + rear_t], [x0 + 1, rear_d + rear_t], [side_x() + 1, rear_d + rear_t]]) [p[0], dy(p[1])]]);
            translate([0, 0, b]) linear_extrude(low() + 10.65 - b)       // higher at the right end
                polygon([[r - 10.5, dy(rear_d + rear_t)], [r - 7.9, dy(rear_d)], [r, dy(rear_d)], [r, dy(rear_d + rear_t)]]);
            wedge([pad_d[0], pad_d[1]], [[pads[0][0], b + 1], [pads[0][0], low()], [pads[0][1] - k, low()], [pads[0][1], floor_z()], [pads[0][1], b + 1]]);
            wedge([pad_d[0], detent_air[0] - detent_air[1]], [[pads[2][0], b + 1], [pads[2][0], low()], [pads[0][0] + 1, low()], [pads[0][0] + 1, b + 1]]);
            wedge([pad_d[0], pad_d[3]], [[pads[1][0], b + 1], [pads[1][0], floor_z()], [pads[1][0] + k, low()], [r + 1, low()], [r + 1, b + 1]]);
            dbox([-face[0], detent_x[1]], d, [b, b + detent[2]]);        // detent tongue, rooted at the left end
        }
    }
}

// ---- Detent: a bump on the tongue's tip, which the tablet's rounded corner presses down ----
function detent_apex() = -tablet_w / 2 + corner_r - sqrt(pow(corner_r - detent[4], 2) - pow(corner_r - detent[3], 2));
module detent_slot() dbox([detent_x[0], detent_x[1] + detent_air[2]], [detent_air[0] - detent_air[1], detent_air[0] + detent[1] + detent_air[2]], [-half_h() - 1, 0]);
module detent_bump() {
    top = -half_h() + detent[2];
    h = low() + detent[3] - top;
    x = detent_apex();
    wedge([detent_air[0], detent_air[0] + detent[1]], [[x - h - 0.2, top - 0.2], [x, top + h], [min(x + h + 0.2, detent_x[1]), top + max(-0.2, h - detent_x[1] + x)], [detent_x[1], top - 0.2]]);
}
// Pull along X that takes the corner over the bump, for a plastic of stiffness E: the largest value while the
// tongue gives way by s. Above half the tablet's weight the bump first lifts the tablet to the upper pad.
function detent_force(E) = max([for (i = [0:200])
    let(h = detent[3], s = h * i / 200, V = detent_fea[0] * E / 1500 * s, y = h - s - (V > 3.4 ? pad_play + 0.08 : 0))
    if (y >= 0) let(mu = 0.3, a = min(45, acos(1 - y / corner_r)), G = (tan(a) + mu) / (1 - mu * tan(a)), e = detent[2] / 2 + 0.5 + h / 2)
        V * G / (1 - 1.5 * e / detent[0] * G)]);
function detent_strain() = detent_fea[1] * detent[3];

module body_print(skin = 0.3) { front_body(); guides_body(); bay(skin); }

// ---- Adapter bay. The tablet's port places the adapter. Foam tape on the clamp's two faces and a strap of thin
// tape round both make adapter and clamp one piece, which a single bolt holds on the shelf. There is no stop
// between tablet and adapter: 2.5 of room is too little for a wall that survives pulling the tablet off the plug.
function body_x(a) = tablet_w / 2 + a[4] + a[0] / 2;                          // adapter body's middle
function clamp_xy(a) = [tablet_w / 2 + a[4] + a[0] + foam_t, port_d + a[3] + a[1] / 2 + foam_t];
module adapter_box(a) dbox(span(body_x(a), a[0] / 2), span(port_d + a[3], a[1] / 2), span(usb_z, a[2] / 2));
module adapter_neck(a) dbox([tablet_w / 2, tablet_w / 2 + a[4] + 0.1], span(port_d, neck_d / 2), span(usb_z, neck_w / 2));
module adapter(a) { adapter_box(a); adapter_neck(a); }
module adapter_plug() hull() for (z = [-1, 1]) translate([tablet_w / 2 - plug_len, dy(port_d), usb_z + z * 2.9]) rotate([0, 90, 0]) cylinder(d = 2.6, h = plug_len + 0.1);
// A plug no wider than the body in each end, its cable bent toward the back at once: 36 long in all.
module adapter_cables(a) for (s = [0, 1]) translate([body_x(a), dy(port_d + a[3]), usb_z]) mirror([0, 0, s]) translate([0, 0, a[2] / 2]) {
    p = [min(downstream_plug[0], a[0]), downstream_plug[1], downstream_plug[2]];
    r = 12 - cable_d / 2;
    linear_extrude(p[2]) offset(3) square([max(0.01, p[0] - 6), p[1] - 6], center = true);
    translate([0, r, p[2] - 0.1]) rotate([90, 0, -90]) rotate_extrude(angle = 90) translate([r, 0]) circle(d = cable_d);
    translate([0, r - 0.1, p[2] + r - 0.1]) rotate([-90, 0, 0]) cylinder(d = cable_d, h = 40);
}
module adapter_strap(a) translate([0, 0, strap[1]]) linear_extrude(strap[2] - strap[1]) difference() {
    offset(strap[0]) strapped(a);
    strapped(a);
}
module strapped(a) hull() projection(cut = true) translate([0, 0, -strap[2]]) { adapter_box(a); clamp_at(a); }

// Where the clamp's bolt can stand, left to right.
function bolt_x() = let(e = tablet_w / 2 + neck_min + foam_t - clamp_bolt_at[0]) [e + adapter_fit[0][0], e + adapter_fit[0][1]];
// `skin` closes the slot below, so that the shelf prints as a bridge without support; it is cut open by hand.
module bay(skin) {
    r = m5[0] / 2 + 0.3;
    d = span(clamp_bolt_at[1], clamp_shelf[1] / 2);
    x = [bolt_x()[0] - r - 3, side_x() + 1];
    z = clamp_z[0] - clamp_shelf[0];
    difference() {
        union() {
            dbox(x, d, [z, clamp_z[0]]);
            // The nut slides between the ribs, which keep it from turning.
            for (y = [[d[0], d[0] + clamp_shelf[2]], [d[1] - clamp_shelf[2], d[1]]]) plate_xz([dy(y[0]), dy(y[1])])
                polygon([[x[0], z + 0.1], [x[1], z + 0.1], [x[1], z - 2 - (x[1] - x[0]) / tan(overhang)], [x[0], z - 2]]);
        }
        dbox([bolt_x()[0] - r, bolt_x()[1] + r], span(clamp_bolt_at[1], m5[0] / 2), [z + skin, clamp_z[0] + 1]);
        dbox([x[0] - 1, bolt_x()[1] + washer5[0] / 2 + 0.3], span(clamp_bolt_at[1], washer5[0] / 2 + 0.2), [z - washer5[1] - 0.3, z]);   // washer above the nut
    }
}
// The clamp, its side face at X = 0 and its back face at Y = 0. Prints standing on its foot.
module clamp() {
    z = clamp_z;
    s = [clamp_bolt_at[1] - port_d - adapter_fit[1][1] - foam_t, clamp_bolt_at[1] - port_d - adapter_fit[1][0] - foam_t];    // bolt behind the back face
    end = s[1] + m5[0] / 2 + 3.1;
    left = -clamp_bolt_at[0] - m5[0] / 2 - 4.2;
    difference() {
        translate([0, 0, z[0]]) linear_extrude(z[1] - z[0])
            polygon([[-7.4, 1.5], [3.2, 1.5], [3.2, end], [left, end], [left, 4.2], [-7.4, 4.2]]);      // cut corner: the cover's edge
        box(span(-clamp_bolt_at[0], m5[0] / 2), [s[0] - m5[0] / 2 - 0.3, s[1] + m5[0] / 2 + 0.3], [z[0] - 1, z[1] + 1]);
    }
    plate_yz([0, 3.2]) polygon([[-4.3, z[2]], [3, z[2]], [3, 5], [14, z[1]], [14, z[0]], [1.5, z[0]], [-4.3, z[0] + 5.8 / tan(overhang)]]);
    plate_yz([-7.4, 3.2]) polygon([[0, z[2]], [3.2, z[2]], [3.2, -20], [1.5, -19.6 - 1.5 / tan(overhang)], [0, -19.6]]);     // starts above a cable's plug
}
module clamp_at(a) translate([clamp_xy(a)[0], dy(clamp_xy(a)[1]), 0]) clamp();
// M5 x 35 pointing down, two washers, nut, and the short arm of its key; `gap` takes them off the print.
module clamp_bolt(a, gap = 0) translate([clamp_xy(a)[0] - clamp_bolt_at[0], dy(clamp_bolt_at[1]), 0]) {
    top = clamp_z[1] + washer5[1] + gap;
    under = clamp_z[0] - clamp_shelf[0] - washer5[1] - gap;
    for (z = [clamp_z[1] + gap, under]) translate([0, 0, z]) cylinder(d = washer5[0], h = washer5[1]);
    translate([0, 0, top - m5_len]) cylinder(d = 5, h = m5_len + 1);
    translate([0, 0, top]) cylinder(d = m5[3], h = m5[4] + 28);
    translate([0, 0, under - 4]) cylinder(d = 8 / cos(30), h = 4.1, $fn = 6);
}
