// v2 cradle, in the frame of the docked tablet: X occupant-right, Y toward the windshield, Z up,
// origin at the tablet's centre. Depths `d` run backward from the glass. Renders nothing by itself.
include <parameters.scad>
include <shapes.scad>

function dy(d) = d - tablet_t / 2;
module dbox(x, d, z) box(x, [dy(d[0]), dy(d[1])], z);

module validate_cradle() {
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
