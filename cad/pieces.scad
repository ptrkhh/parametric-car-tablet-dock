// What is not a part of the dock: the acrylic outlines (2D, for the laser) and the test pieces, chosen by `piece`.
include <cradle.scad>
piece = "panels";
validate_cradle();

sample_x = [-92, 100];   // the test pieces are what lies outside these X
sample_z = 38;           // top of the USB side's piece

// Two outlines side by side, 5 apart, seen from the front, centred for the PDF's page.
module panel_pair() {
    move = (tablet_w - overlap[0] - overlap[2] - 5) / 2;
    translate([move, 0]) children(0);
    translate([-move, 0]) children(1);
}
module on_bed(z = -half_h()) translate([0, 0, -z]) children();
module left_end() intersection() { children(); box([-200, sample_x[0]], [-100, 200], [-200, 200]); }
// Stands in for the cradle's back: a strut from the clamp shelf's free end to the floor, and a lip on the cut side wall.
module sample_tie() {
    b = -half_h();
    d = [clamp_bolt_at[1] - clamp_shelf[1] / 2, clamp_bolt_at[1] - clamp_shelf[1] / 2 + clamp_shelf[2]];
    x = bolt_x()[0] - m5[0] / 2 - 3.3;     // the shelf's free end
    z = clamp_z[0] - clamp_shelf[0];
    difference() {
        plate_xz([dy(d[0]), dy(d[1])]) polygon([[sample_x[1], b], [sample_x[1] + 14, b], [x + 1.5, z - 2], [x + 1.5, z + clamp_shelf[0]], [x - 14, z + clamp_shelf[0]]]);
        // Way in for the washer, with a sloped roof.
        w = clamp_bolt_at[1] - washer5[0] / 2 - 0.2;
        dbox([x - 20, x + 5], [w, w + 9], [z - washer5[1] - 0.3, z]);
        plate_yz([x - 20, x]) polygon([[dy(w), z - 0.1], [dy(w), z], [dy(d[1] + 1), z + (d[1] + 1 - w) / tan(overhang)], [dy(d[1] + 1), z - 0.1]]);
    }
    dbox([sample_x[1], sample_x[1] + 14], [rear_d, d[1]], [b, b + 2.4]);
    s = side_x();
    plate_xz([dy(3), dy(face[2] - 1.5)]) polygon([[s + 0.5, sample_z], [s - 5, sample_z], [s - 5, sample_z - 1.5], [s + 0.5, sample_z - 1.5 - 5.5 / tan(overhang)]]);
}

if (piece == "panels") panel_pair() { panel_2d("left"); panel_2d("right"); }
else if (piece == "sample_panels") panel_pair() {
    panel_2d("left");
    intersection() { panel_2d("right"); translate([0, sample_z - 500]) square(500); }
}
else if (piece == "usb_sample") on_bed() {
    intersection() { body_print(); box([sample_x[1], 200], [-100, 200], [-200, sample_z]); }
    sample_tie();
}
else if (piece == "left_sample") on_bed() left_end() { body_print(); detent_bump(); }
else if (piece == "left_sample_top") rotate([180, 0, 0]) translate([0, 0, -half_h()]) left_end() {
    top_cover();
    dbox([sample_x[0] - 3, sample_x[0] + 1], [key_open[1][0] - 1, key_open[1][1] + 1.5], [half_h() - edge_t, half_h()]);   // closes the cut key opening
}
else if (piece == "clamp") on_bed(clamp_z[0]) clamp();
else assert(false, str("unknown piece: ", piece));
