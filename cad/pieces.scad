// What is not a part of the dock: the acrylic outlines (2D, for the laser) and the test pieces, chosen by `piece`.
include <cradle.scad>
piece = "panels";
validate_cradle();

sample_x = [-92, 78];   // the test pieces are what lies outside these X
sample_z = 38;           // top of the USB side's piece

// Two outlines side by side, 5 apart, seen from the front, centred for the PDF's page.
module panel_pair() {
    move = (tablet_w - overlap[0] - overlap[2] - 5) / 2;
    translate([move, 0]) children(0);
    translate([-move, 0]) children(1);
}
module on_bed(z = -half_h()) translate([0, 0, -z]) children();
module left_end() intersection() { children(); box([-200, sample_x[0]], [-100, 200], [-200, 200]); }
// A lip that stiffens the cut side wall, which in the dock runs on to the top.
module sample_lip() {
    s = side_x();
    plate_xz([dy(3), dy(face[2] - 1.5)]) polygon([[s + 0.5, sample_z], [s - 5, sample_z], [s - 5, sample_z - 1.5], [s + 0.5, sample_z - 1.5 - 5.5 / tan(overhang)]]);
}
module usb_sample() {
    intersection() { cradle_rigid(); box([sample_x[1], 200], [-100, 200], [-200, sample_z]); }
    sample_lip();
}

if (piece == "panels") panel_pair() { panel_2d("left"); panel_2d("right"); }
else if (piece == "sample_panels") panel_pair() {
    panel_2d("left");
    intersection() { panel_2d("right"); translate([0, sample_z - 500]) square(500); }
}
else if (piece == "usb_sample") on_bed() usb_sample();
else if (piece == "left_sample") on_bed() left_end() cradle();
else if (piece == "left_sample_top") rotate([180, 0, 0]) translate([0, 0, -half_h()]) left_end() {
    top_cover();
    dbox([sample_x[0] - 3, sample_x[0] + 1], [key_open[1][0] - 1, key_open[1][1] + 1.5], [half_h() - edge_t, half_h()]);   // closes the cut key opening
}
else if (piece == "clamp") on_bed(clamp_z[0]) clamp();
else assert(false, str("unknown piece: ", piece));
