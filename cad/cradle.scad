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

// Removal: slide left, turn the right end toward the occupant about the inner ends of the left panel,
// then pull along the turned tablet to the right.
function swing_axis() = [-end_x(tablet_h / 2), dy(-front_gap), 0];
module removal(slide, turn, pull) translate(swing_axis()) rotate([0, 0, -turn])
    translate([pull - slide, 0, 0] - swing_axis()) children();

// ---- Acrylic panels: X, Z as seen from the front ----
function half_h() = tablet_h / 2 + slit + edge_t;
module outline(in_x, in_z, r) offset(r, $fn = 48) square([2 * (face[0] - in_x - r), 2 * (half_h() - in_z - r)], center = true);
function end_x(z) = tablet_w / 2 - overlap[1] + (half_h() - slot_wall - slot_end - z) / 2;     // slanted inner ends of the panels
module panel_2d(side, grow = 0) offset(delta = grow) mirror([side == "left" ? 1 : 0, 0]) intersection() {
    m = slot_wall + slot_end;
    z = half_h() - slot_wall - slot_in[1];      // the printed rim's edge, into which the opening's rounded corners run
    outline(m, m, face[1] - m);
    offset(1, $fn = 24) offset(-1, $fn = 24) difference() {
        polygon([for (s = [1, -1], q = s > 0 ? [z + 9, z - 3] : [z - 3, z + 9]) [end_x(q), s * q], [500, -z - 9], [500, z + 9]]);
        offset(tab_r, $fn = 192) square([tablet_w - 2 * (overlap[0] + tab_r), 2 * (z - tab_r)], center = true);
    }
}
module slab(d) translate([0, dy(d[1]), 0]) rotate([90, 0, 0]) linear_extrude(d[1] - d[0]) children();
module panel(side) slab([-front_gap - acrylic_t, -front_gap]) panel_2d(side);
module panels() { panel("left"); panel("right"); }

// ---- Printed front: one shape, cut into the body and the top cover at the seam ----
function rim_d() = -front_gap - acrylic_t - rim_t;
function rim_x() = [-1, 1] * (tablet_w / 2 - overlap[1] - 2);                         // the rim runs 2 past the panels' inner ends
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
            slab([0, face[2]]) difference() { outline(-1, -1, face[1]); outline(shell_t, top_t, face[1] - shell_t); }
            dbox([-face[0] + face[1], face[0] - face[1]], [top_joint[0], 100], [-100, 0]);           // open below behind the floor
        }
        slab([0, 4]) difference() { outline(-1, -1, face[1]); outline(edge_t, edge_t, face[1] - edge_t); }
        intersection() {
            slab([0, 1.4]) difference() { outline(-1, -1, face[1]); outline(slot_wall + slot_in[0], slot_wall + slot_in[1], 6); }
            for (s = [0, 1]) mirror([s, 0, 0]) dbox([rim_x()[1] + 2, 200], [-1, 2], [-100, 100]);        // ends with the panel: the power key turns past here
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
    d = joint_d();
    drop = (side_x() - x0) / tan(overhang);
    y = [top_joint[0], d[0][1], d[1][1] + top_joint[1]];
    bottom = [seam[1] - top_peg[2] - 1.5, seam[1] - top_snap[3] - 4];      // under the peg, under the snap tongue
    difference() {
        for (i = [0, 1]) plate_xz([dy(y[i]) - 0.1 * i, dy(y[i + 1])])
            polygon([[x0, seam[1]], [side_x() + 1, seam[1]], [side_x() + 1, bottom[i] - drop], [side_x(), bottom[i] - drop], [x0, bottom[i]]]);
        dbox([pocket_x(), side_x()], d[0], [seam[1] - top_peg[2] - 0.3, 100]);
        dbox([pocket_x(), side_x()], d[1], [0, 100]);
        dbox([0, side_x()], d[1], [0, seam[1] - top_snap[3]]);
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
    top_tie();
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
            // Upright: rear contact along the lower edge, and the floor's stiffness. At the left it slants back just behind the turning cover.
            translate([0, 0, b]) linear_extrude(low() + 7 - b) polygon([for (p = [[side_x() + 1, rear_d], [x0, rear_d], [x0 - travel - overlap[1] + 1, swing_d()],
                [-side_x() - 1, swing_d()], [-side_x() - 1, swing_d() + rear_t], [x0 - travel - overlap[1] + 1, swing_d() + rear_t], [x0, rear_d + rear_t], [side_x() + 1, rear_d + rear_t]]) [p[0], dy(p[1])]]);
            wedge([swing_d(), swing_d() + rear_t], [[-side_x() - 1, b + 1], [-side_x() + 14, b + 1], [-side_x() + 14, low() + 7], [-side_x(), low() + 24], [-side_x() - 1, low() + 24]]);     // eases its corner with the side wall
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
    d = [strut_d()[0][0], strut_d()[1][1]];
    x = [bolt_x()[0] - r - 3, side_x() + 1];
    z = clamp_z[0] - clamp_shelf[0];
    difference() {
        union() {
            dbox(x, d, [z, clamp_z[0]]);
            // Thicker side wall where the shelf ends on it.
            plate_xz([dy(d[0] - 4), dy(d[1] + 2)]) let(s = side_x(), t = 1.5) polygon([[s + 0.5, z - 12], [s, z - 12], [s - t, z - 12 + t / tan(overhang)], [s - t, clamp_z[0] + 15], [s + 0.5, clamp_z[0] + 15]]);
            // The nut slides between the ribs, which keep it from turning; above it they leave room for a washer.
            for (y = [[d[0], clamp_bolt_at[1] - m5[1] / 2], [clamp_bolt_at[1] + m5[1] / 2, d[1]]]) plate_xz([dy(y[0]), dy(y[1])])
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
            polygon([[-7.4, 1.5], [clamp_t, 1.5], [clamp_t, end], [left, end], [left, 4.2], [-7.4, 4.2]]);      // cut corner: the cover's edge
        box(span(-clamp_bolt_at[0], m5[0] / 2), [s[0] - m5[0] / 2 - 0.3, s[1] + m5[0] / 2 + 0.3], [z[0] - 1, z[1] + 1]);
    }
    plate_yz([0, clamp_t]) polygon([[-4.3, z[2]], [3, z[2]], [3, 5], [14, z[1]], [14, z[0]], [1.5, z[0]], [-4.3, z[0] + 5.8 / tan(overhang)]]);
    plate_yz([-7.4, clamp_t]) polygon([[0, z[2]], [3.35, z[2]], [3.35, -20], [1.5, -19.6 - 1.5 / tan(overhang)], [0, -19.6]]);     // starts above a cable's plug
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

// ---- Back ----
function rail_y() = [dy(rear_d), pivot[0] + joint_w / 2];
function rail_z() = [pivot[1] - height_travel - cheek_r, pivot[1] + cheek_r];    // rack zone
function rail_top() = half_h() - top_t - 0.3;
// Hollow cells between the walls and cross webs. The first web stands just behind the front wall of the part above the pen
// pocket, which would otherwise start in the air.
function rail_cells() = let(t = rail[3], a = rail_y()[0] + rail[2], s = pivot[0] - m5[0] / 2, e = pivot[0] + m5[0] / 2,
    m = dy(pen_cut[0]) + rail[2] + t) [[a, m - t / 2], [m + t / 2, s - t], [s, e], [e + t, rail_y()[1] - rail[1]]];
// Rail from the side: its front steps back behind the hinge and the pen pocket, its foot clears the dashboard's nose.
module rail_side(top) {
    b = -half_h();
    ry = rail_y();
    zc = rail_z()[0] + cheek_r - sqrt(pow(cheek_r, 2) - pow(joint_w / 2, 2));      // the shoe's lowest rear corner
    h = [dy(hinge_cut[0]), hinge_cut[1]];
    polygon([[ry[0], b], [dy(floor_plate[1]), b], [ry[1], zc], [ry[1], top], [dy(pen_cut[0]), top], [dy(pen_cut[0]), pen_cut[1]], [ry[0], pen_cut[1]],
        [ry[0], h[1] + (h[0] - ry[0]) / tan(overhang)], [h[0], h[1]], [h[0], -h[1]], [ry[0], -h[1]]]);
}
function ridge_w() = rack[1] / tan(overhang) + rack[2] / 2;      // half width at the root
// Rack ridge along Y at height z on a face normal to X at x: flanks at `overhang`, flat crest, rising toward dir (+1 or -1).
module ridge(x, dir, y, z) if (teeth) translate([x, y[1], z]) rotate([90, 0, 0]) linear_extrude(y[1] - y[0])
    polygon([[-0.01 * dir, -ridge_w()], [dir * rack[1], -rack[2] / 2], [dir * rack[1], rack[2] / 2], [-0.01 * dir, ridge_w()]]);
module rail() difference() {
    p = rack[0];
    union() {
        difference() {
            plate_yz(span(0, rail[0] / 2)) rail_side(rail_top());
            intersection() {
                for (c = rail_cells()) box(span(0, rail[0] / 2 - rail[1]), c, [-100, 100]);
                plate_yz(span(0, rail[0])) intersection() {
                    offset(delta = -rail[1]) rail_side(100);
                    translate([rail[2] - rail[1], 0]) offset(delta = -rail[1]) rail_side(100);
                }
            }
        }
        intersection() {
            for (n = [-floor(cheek_r / p) : floor((height_travel + cheek_r) / p)]) ridge(rail[0] / 2, 1, span(pivot[0], joint_w / 2), pivot[1] - n * p);
            plate_yz([0, rail[0]]) rail_side(rail_top());
        }
    }
    // Slot with a pointed top, so it prints without support, also where the rack's ridges cross it.
    plate_yz(span(0, rail[0])) let(r = m5[0] / 2, z0 = pivot[1] - height_travel - r, z1 = pivot[1] + r)
        polygon([[pivot[0] - r, z0], [pivot[0] + r, z0], [pivot[0] + r, z1], [pivot[0], z1 + r / tan(25)], [pivot[0] - r, z1]]);
}
module back() {
    b = -half_h();
    rail();
    // Floor plate behind the upright; on the left it starts behind the swinging cover.
    intersection() {
        slab([0, 50]) outline(0, 0, face[1]);
        translate([0, 0, b]) linear_extrude(floor_plate[0]) polygon([for (p = [[-150, swing_d() + 1], [swing_axis()[0] - 3, swing_d() + 1], [swing_axis()[0] + 1, rear_d + 1], [150, rear_d + 1],
            [150, floor_plate[2]], [2 * rail[0], floor_plate[1]], [-2 * rail[0], floor_plate[1]], [-150, floor_plate[2]]]) [p[0], dy(p[1])]]);
    }
    // The upright grows toward the rail: a beam for the weight on the pads at both ends.
    wedge([rear_d, rear_d + rear_t], [[swing_axis()[0] + 0.9, b + upright_h[1]], [swing_axis()[0] + 0.9, b], [100, b], [100, b + upright_h[2]], [0, b + upright_h[0]]]);
    for (s = [-80, 80]) {
        dbox(span(s, 20), [20, support_edge[0]], [b, b + floor_plate[0]]);
        dbox(span(s, 20), [support_edge[0] - support_edge[2], support_edge[0]], [b, b + support_edge[1]]);
    }
    for (x = plate_ribs[0]) let(e = support_edge[0] - 0.1)
        plate_yz([x, x + plate_ribs[1]]) polygon([[dy(rear_d + 1), b], [dy(e), b], [dy(e), b + support_edge[1]], [dy(rear_d + rear_t), b + plate_ribs[2]], [dy(rear_d + 1), b + plate_ribs[2]]]);
    strut();
    cable_clip();
}
// Two struts from the floor to the free end of the clamp's shelf, which would otherwise swing the side wall when the
// plug is pulled. One stands in front of the way in for washer and nut, one behind it; a rib ties their feet to the upright.
function strut_d() = let(r = washer5[0] / 2 + 0.2, d = clamp_bolt_at[1], t = clamp_shelf[2]) [[d - r - t, d - r], [d + clamp_shelf[1] / 2 - t, d + clamp_shelf[1] / 2]];
module strut() {
    b = -half_h();
    x = bolt_x()[0] - m5[0] / 2 - 1.8;     // just past the shelf's free end
    z = clamp_z[0];
    k = bay_strut;
    for (d = strut_d()) plate_xz([dy(d[0]), dy(d[1])]) polygon([[k[0], b], [k[0] + k[1], b], [x, z - 9], [x, z], [x - k[1], z]]);
    box([k[0] + 3, k[0] + 3 + k[2]], [dy(rear_d + 1), dy(support_edge[0] - 0.1)], [b, b + 12]);
}
// Open clip for a cable that comes along the floor plate and leaves toward the base beside the fork.
module cable_clip() {
    c = cable_d;
    z = -half_h() + floor_plate[0];
    for (s = [-1, 1]) translate([clip_at[0], 0, 0]) scale([s, 1, 1]) {
        dbox([c / 2 + 0.5, c / 2 + 2], [clip_at[1], clip_at[1] + 10], [z - 0.1, z + c + 2.5]);
        plate_xz([dy(clip_at[1]), dy(clip_at[1] + 10)]) polygon([[c / 2 + 1, z + c - 0.7], [c / 2 - 0.5, z + c + 1], [c / 2 - 0.5, z + c + 2.5], [c / 2 + 1, z + c + 2.5]]);
    }
}
// Part of the top cover: a plate back to the rail's rear, two hollow blocks down into the rail, and the upper right rear contact.
module top_tie() {
    t = half_h();
    y = [for (p = [[-top_plate[1], face[2] - 3], [-2 * rail[0], top_plate[0]], [2 * rail[0], top_plate[0]], [top_plate[1], face[2] - 3]]) [p[0], dy(p[1])]];
    translate([0, 0, t - top_t]) linear_extrude(top_t) polygon(y);
    e = top_plate[4];
    intersection() {
        translate([0, 0, t - 20]) linear_extrude(19) difference() {
            polygon(y);
            offset(delta = -top_plate[3]) polygon(concat(y, [[top_plate[1], -50], [-top_plate[1], -50]]));
        }
        z = t - top_t;
        plate_xz([0, 100]) for (s = [0, 1]) let(x = (s * 2 - 1) * (rail[0] / 2 + 0.3), o = s * 2 - 1)
            polygon([[x, z + 0.1], [x, z - top_plate[2]], [e[s] - o * 12, z - top_plate[2]], [e[s], z], [e[s], z + 0.1]]);
    }
    for (i = [1, 3]) let(c = rail_cells()[i], x = rail[0] / 2 - rail[1] - tenon[1], y0 = max(c[0], dy(pen_cut[0]) + rail[2]))
        difference() {
            box([-x, x], [y0 + tenon[1], c[1] - tenon[1]], [t - top_t - 0.3 - tenon[0], t - 1]);
            box(span(0, x - shell_t), [y0 + tenon[1] + shell_t, c[1] - tenon[1] - shell_t], [0, t - top_t]);
        }
    for (s = [-1, 1]) scale([s, 1, 1]) dbox([rail[0] / 2 + 0.2, rail[0] / 2 + 2.6], [pen_cut[0], top_plate[0]], [t - top_t - top_plate[2], t - 1]);   // stiffen the plate beside the rail
    // Rear contact right of the pen pocket. Ribs carry its push to the plate's rear edge and to the side wall.
    dbox([77, 120], [rear_d, rear_d + rear_t], [64, t - 1]);
    for (r = [[77, 42], [118.4, 33.5]]) plate_yz([r[0], r[0] + 1.6])
        polygon([[dy(rear_d + 1), 64], [dy(rear_d + 2), 64], [dy(rear_d + 19), t - 6], [dy(r[1]), t - 6], [dy(r[1]), t - 1], [dy(rear_d + 1), t - 1]]);
    intersection() {
        slab([0, 50]) outline(0.5, 0.5, face[1]);
        union() { dbox([119, 200], [rear_d, rear_d + 1.6], [t - 9, t - 1]); dbox([105, 200], [32.4, 34], [t - 6, t - 1]); }
    }
}
module cradle_rigid(skin = 0.3) { body_print(skin); back(); }
module cradle() { cradle_rigid(); detent_bump(); }
