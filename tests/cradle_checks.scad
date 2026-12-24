// Spatial fixtures for tests/test_cradle.py, selected by `check`. As in geometry_checks.scad, an
// allowed motion exports an intersection that must be empty, a forbidden one an intersection
// that must not be.
include <../cad/cradle.scad>

check = "";
stage = "";       // removal stage: "slide", "swing" or "pull"
fraction = 0;     // position within a stage or an assembly step, 0..1
probe = 0;        // direction: 0 up, 1 down, 2 right, 3 left, 4 forward (to the occupant), 5 back
side = "";        // "left" or "right"
kind = "";        // adapter
barbs = true;     // the top cover's snap barbs
pull_out = 320;   // mm, takes the tablet clear of the dock
eps = 0.01;       // parts are moved or shrunk by this where faces touch

validate_cradle();

directions = [[0, 0, 1], [0, 0, -1], [1, 0, 0], [-1, 0, 0], [0, -1, 0], [0, 1, 0]];
module moved(by) translate(by * directions[probe]) children();
module on_side() if (side == "") children(); else intersection() { children(); translate([side == "left" ? -500 : 0, -250, -250]) cube(500); }
module sheets() translate([0, eps, 0]) panels();             // off the rim's back face, on which they rest
module body_part() front_body();
module printed() { body_part(); top_cover(); }

if (check == "values") {
    echo("top_snap_stress", top_snap_stress());
    echo("top_snap_strain", top_snap_strain());
    cube(1);
}
else if (check == "panel") panel(side);
else if (check == "front") { printed(); sheets(); }
else if (check == "panels_clear") intersection() { sheets(); printed(); }
else if (check == "panels_slide_in") intersection() { translate([0, 0, 180 * fraction]) sheets(); body_part(); }
else if (check == "panel_held") intersection() { moved(1) panel(side); printed(); }
else if (check == "top_goes_on") intersection() { translate([0, 0, 40 * fraction]) top_cover(false); union() { body_part(); sheets(); } }
else if (check == "top_held") on_side() intersection() { moved(1) top_cover(barbs); body_part(); }
else if (check == "level_front") intersection() { printed(); dbox([-100, 100], [-50, -eps], [-100, 100]); }
else if (check == "rim_front") intersection() { printed(); let(f = front_gap + acrylic_t + rim_t) dbox([-200, 200], probe == 0 ? [-50, -f - 0.05] : [-f, -f + 0.1], [-100, 100]); }
else if (check == "camera_view") intersection() {
    printed();
    translate([front_camera[0], dy(0), front_camera[1]]) rotate([90, 0, 0]) cylinder(h = 150, r1 = 0, r2 = 150 * tan(camera_half_angle));
}
else if (check == "key_access") intersection() { printed(); dbox([-100, -30], [2 + eps, 18 - eps], [83, 100]); }
else if (check == "docked") docked();
else if (check == "removed") removal(travel, swing, fraction * pull_out) docked();
else assert(false, str("unknown check: ", check));
