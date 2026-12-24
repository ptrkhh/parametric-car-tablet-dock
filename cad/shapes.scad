// Shapes shared by the dock and its cradle. Needs `overhang` from parameters.scad.
function span(c, r) = [c - r, c + r];
module box(x, y, z) translate([x[0], y[0], z[0]]) cube([x[1] - x[0], y[1] - y[0], z[1] - z[0]]);
module along_y(y0, y1, r) translate([0, y0, 0]) rotate([-90, 0, 0]) cylinder(r = r, h = y1 - y0);
// Bolt hole along X whose roof (toward +Z, or +Y with up_y) rises to a narrow flat at the printable
// overhang, so it prints lying down without support.
module bore_2d(r) hull() { circle(r); let(t = r + 0.05) translate([0, t]) square([2 * (r / sin(overhang) - t) * tan(overhang), 0.01], center = true); }
module bore_x(x0, x1, r, up_y = false) rotate([up_y ? -90 : 0, 0, 0]) plate_yz([x0, x1]) bore_2d(r);
module bore_y(y0, y1, r) rotate([0, 0, 90]) bore_x(y0, y1, r);
module nut_pocket(x_out, af, depth) // hex pocket entering from the +X face at x_out, a flat toward +Z
    translate([x_out - depth, 0, 0]) rotate([0, 90, 0]) rotate([0, 0, 30]) cylinder(d = af / cos(30), h = depth + 1, $fn = 6);
// 2D (a, b) to a plate normal to X: a along Y, b along Z.
module plate_yz(x) translate([x[0], 0, 0]) rotate([90, 0, 90]) linear_extrude(x[1] - x[0]) children();
// 2D (a, b) to a plate normal to Y: a along X, b along Z.
module plate_xz(y) translate([0, y[1], 0]) rotate([90, 0, 0]) linear_extrude(y[1] - y[0]) children();
