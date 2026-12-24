// v2 cradle, in the frame of the docked tablet: X occupant-right, Y toward the windshield, Z up,
// origin at the tablet's centre. Depths `d` run backward from the glass. Renders nothing by itself.
include <parameters.scad>
include <shapes.scad>

function dy(d) = d - tablet_t / 2;
module dbox(x, d, z) box(x, [dy(d[0]), dy(d[1])], z);

module validate_cradle() {
    assert(tab_r >= 3, "inside corners of the acrylic need a radius of 3");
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
module cover() {
    x = tablet_w / 2 + cover_edge[1];
    rounded(tablet_w / 2, tablet_h / 2, corner_r, [tablet_t, cover_d]);
    rounded(x, tablet_h / 2 + cover_edge[1], corner_r + cover_edge[1], [cover_edge[0], cover_d]);
    dbox([-x, x], [cover_edge[0], hinge[0]], [-hinge[1], hinge[1]]);
    dbox(pen[1], [cover_edge[0], pen[0]], pen[2]);
}
module key_witness() for (k = keys) dbox(k, key_box[0], [tablet_h / 2 - 1, tablet_h / 2 + key_box[1]]);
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
            slab([rim_d() - 1, 2]) outline(slot_wall + slot_in[0], slot_wall + slot_in[1], face[1] - slot_wall - slot_in[1]);
            for (s = ["left", "right"]) slab([-front_gap - acrylic_t, 0]) panel_2d(s, slot_end);
        }
        // Behind the glass: thin walls round the outside, thicker where the panels rest.
        difference() {
            slab([0, face[2]]) difference() { outline(-1, -1, face[1]); outline(shell_t, shell_t, face[1] - shell_t); }
            dbox([-face[0] + face[1], face[0] - face[1]], [top_joint[0], 100], [-100, 0]);           // open below behind the floor
        }
        slab([0, 4]) difference() { outline(-1, -1, face[1]); outline(edge_t, edge_t, face[1] - edge_t); }
        intersection() {
            slab([0, 1.4]) difference() { outline(-1, -1, face[1]); outline(slot_wall + slot_in[0], slot_wall + slot_in[1], face[1] - slot_wall - slot_in[1]); }
            union() { dbox([-200, rim_x()[0]], [-1, 2], [-100, 100]); dbox([rim_x()[1], 200], [-1, 2], [-100, 100]); }
        }
        dbox([-200, -face[0] + slot_wall + slot_in[0]], [0, tablet_t - 0.3], [-100, 100]);            // left column: slot and slide stop
        dbox([tablet_w / 2 + bezel_ledge, 200], [0, 2.2], [-66, 66]);
        dbox([-face[0], face[0]], [0, top_joint[0]], [-100, -half_h() + edge_t]);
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
    difference() { front(); above_seam(0); }
    intersection() { face_block(); both_ends() joint_sockets(); }
}
module top_cover(barbs = true) {
    difference() { intersection() { front(); above_seam(0.1); } key_cut(); }
    dbox([key_open[0][0] - 10, -8], [key_open[1][1] + 1, key_open[1][1] + 2.6], [half_h() - 8, half_h() - 1]);   // stiffens the top behind the opening
    intersection() { union() { face_block(); dbox([-150, 150], [0, 50], [40, 80]); } both_ends() joint_tongues(barbs); }
}
