// Spatial fixtures for tests/test_cradle.py, selected by `check`. As in geometry_checks.scad, an
// allowed motion exports an intersection that must be empty, a forbidden one an intersection
// that must not be.
include <../cad/cradle.scad>
use <../cad/pieces.scad>

check = "";
teeth = false;    // the rack's ridges
stage = "";       // removal stage: "slide", "swing" or "pull"
fraction = 0;     // position within a stage or an assembly step, 0..1
probe = 0;        // direction: 0 up, 1 down, 2 right, 3 left, 4 forward (to the occupant), 5 back
side = "";        // "left" or "right"
kind = "tee";     // adapter, see `adapters` in parameters.scad
sizes = [for (a = adapters) if (a[0] == kind) a[1]][0];
slide_at = 0;     // mm the tablet stands left of its seat
by = 2;           // mm a probe moves the tablet
E = 1500;         // MPa, for the detent
barbs = true;     // the top cover's snap barbs
pull_out = 320;   // mm, takes the tablet clear of the dock
picture = [236.9, 148.1];     // the tablet's picture: 11 inch, 16:10
eps = 0.01;       // parts are moved or shrunk by this where faces touch

validate_cradle();

directions = [[0, 0, 1], [0, 0, -1], [1, 0, 0], [-1, 0, 0], [0, -1, 0], [0, 1, 0]];
module moved(by) translate(by * directions[probe]) children();
module on_side() if (side == "") children(); else intersection() { children(); translate([side == "left" ? -500 : 0, -250, -250]) cube(500); }
module sheets() translate([0, eps, 0]) panels();             // off the rim's back face, on which they rest
module body_part() cradle_rigid(-0.1);    // the skin under the clamp's slot is cut away
module fixed() { printed(); sheets(); }
module resting() translate([-eps, 0, eps]) children();       // off the pads and the right stop, which the tablet touches
// Each part of the tablet and its cover is convex, so a hull of two poses is an exact straight sweep.
module docked_part(i) if (i == 0) rounded(tablet_w / 2, tablet_h / 2, corner_r, [0, tablet_t]); else if (i < 5) cover_part(i - 1); else key(i - 5);
module at_slide(s) removal(s, 0, 0) children();
module set_clamp() translate([0, 0, eps]) clamp_at(sizes);     // off the shelf
module adapter_part(i) if (i == 0) adapter_box(sizes); else if (i == 1) adapter_neck(sizes); else adapter_plug();
module printed() { body_part(); top_cover(); }

if (check == "values") {
    echo("top_snap_stress", top_snap_stress());
    echo("top_snap_strain", top_snap_strain());
    echo("detent_force", detent_force(E));
    echo("detent_strain", detent_strain());
    cube(1);
}
else if (check == "panel") panel(side);
else if (check == "mirrored") linear_extrude(1) difference() { panel_2d(side); offset(delta = eps) mirror([1, 0]) panel_2d(side == "left" ? "right" : "left"); }
else if (check == "picture") linear_extrude(1) intersection() { union() { panel_2d("left"); panel_2d("right"); } offset(r = by) square(picture, center = true); }
else if (check == "tip") linear_extrude(1) intersection() { union() { panel_2d("left"); panel_2d("right"); } square([226, 2 * (half_h() - slot_wall - slot_in[1] - by)], center = true); }
else if (check == "front") { printed(); sheets(); }
else if (check == "outside") difference() { printed(); slab([-50, 200]) outline(-0.02, -0.02, face[1]); }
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
else if (check == "removal") {
    assert(stage == "slide" || stage == "swing" || stage == "pull", str("unknown stage: ", stage));
    intersection() {
        union() { fixed(); if (probe == 1) translate([3 * eps, -3 * eps, 0]) { adapter_part(0); adapter_part(1); adapter_strap(sizes); set_clamp(); clamp_bolt(sizes); } }      // the port only meets the plug
        resting() {
            if (stage == "swing") removal(travel, fraction * swing, 0) docked();
            else for (i = [0:6]) hull() for (f = [0, 1])
                if (stage == "slide") removal(f * travel, 0, 0) docked_part(i);
                else removal(travel, swing, f * pull_out) docked_part(i);
        }
    }
}
else if (check == "held") on_side() intersection() { fixed(); resting() moved(by) at_slide(slide_at) docked(); }
else if (check == "captive") intersection() { fixed(); resting() if (probe == 0) removal(slide_at, 2, 0) docked(); else translate([0, 0, 2]) at_slide(slide_at) docked(); }
else if (check == "crooked") on_side() intersection() { fixed(); resting() moved(1 - 2 * eps) for (i = probe == 1 ? [0] : [0:6]) hull() for (s = [17, 20]) at_slide(s) docked_part(i); }
else if (check == "speakers") intersection() { fixed(); for (x = [-1, 1], z = [-1, 1]) scale([x, 1, z]) dbox([tablet_w / 2, tablet_w / 2 + 4], [1.7, 4.6], speaker); }
else if (check == "detent_engages") intersection() { docked(); detent_bump(); }
else if (check == "detent_free") intersection() {
    printed();
    difference() {
        dbox([detent_x[0] + eps, detent_x[1] + detent_air[2] - eps], [detent_air[0] - detent_air[1] + eps, detent_air[0] + detent[1] + detent_air[2] - eps], [-90, -78]);
        dbox([-200, detent_x[1] + eps], [detent_air[0] - eps, detent_air[0] + detent[1] + eps], [-90, -78]);
    }
}
else if (check == "adapter_in") intersection() { union() { fixed(); at_slide(travel) docked(); } for (i = [0:3]) hull() for (y = [0, 60]) translate([0, y, 0]) if (i < 3) adapter_part(i); else set_clamp(); }
else if (check == "adapter_docked") intersection() { translate([eps, -eps, 0]) for (i = [0:2]) adapter_part(i); union() { fixed(); docked(); } }
else if (check == "cables_clear") intersection() { adapter_cables(sizes); union() { fixed(); docked(); } }
else if (check == "clamp_clear") intersection() { set_clamp(); union() { fixed(); docked(); adapter(sizes); adapter_cables(sizes); } }
else if (check == "clamp_bolt_clear") intersection() { clamp_bolt(sizes, 2 * eps); union() { fixed(); docked(); set_clamp(); adapter(sizes); adapter_cables(sizes); } }
else if (check == "clamp_bolt_bears") intersection() { translate([0, 0, probe == 0 ? -0.5 : 0.5]) clamp_bolt(sizes); if (probe == 0) clamp_at(sizes); else printed(); }
else if (check == "clamp_nut_way") intersection() {
    // Washer (probe 0) and nut (1) slide in under the shelf from its free end, where they are lowered in between the struts.
    printed();
    let(x = clamp_xy(sizes)[0] - clamp_bolt_at[0], z = clamp_z[0] - clamp_shelf[0] - washer5[1] - 0.1) for (leg = [[[0, 0], [-24, 0]], [[-24, 0], [-24, 30]]])
        hull() for (p = leg) translate([x + p[0], dy(clamp_bolt_at[1]), z + p[1]]) if (probe == 0) cylinder(d = washer5[0], h = washer5[1]); else translate([0, 0, -4]) cylinder(d = 8 / cos(30), h = 4, $fn = 6);
}
else if (check == "clamp_nut_turns") intersection() {
    // In its seat, the bolt pushed 0.3 forward or back in its hole, the nut turned by 15 degrees.
    printed();
    translate([clamp_xy(sizes)[0] - clamp_bolt_at[0], dy(clamp_bolt_at[1]) + by, clamp_z[0] - clamp_shelf[0] - washer5[1] - 4.1]) rotate([0, 0, 15]) cylinder(d = 8 / cos(30), h = 4, $fn = 6);
}
else if (check == "strap_clear") intersection() { adapter_strap(sizes); union() { fixed(); docked(); } }
else if (check == "bay_open") intersection() { body_part(); dbox([tablet_w / 2, tablet_w / 2 + 18], [0, 12], [-60, 80]); }
else if (check == "adapter_held") intersection() { moved(by) adapter(sizes); union() { fixed(); set_clamp(); } }
else if (check == "sample_clear") intersection() {
    sample_lip();
    union() {
        for (i = [0:3]) hull() for (y = [0, 60]) translate([0, y, 0]) if (i < 3) adapter_part(i); else set_clamp();
        adapter_cables(sizes);
        clamp_bolt(sizes);
        for (i = [0:6]) hull() for (s = [0, 1]) at_slide(s * travel) docked_part(i);
        removal(travel, swing, 0) docked();
    }
}
else if (check == "rear_contact") intersection() {
    translate([eps, 1.5 - eps, eps]) docked();
    printed();
    let(b = [[[-7, 7], [-70, -10]], [[-7, 7], [12, 47]], [[76, 125], [60, 86]], [[-125, -90], [-83, -70]], [[90, 127], [-83, -70]]][probe]) dbox(b[0], [5, 30], b[1]);
}
else if (check == "hinge_pen") intersection() {
    printed();
    union() {
        dbox([-128.9, 128.9], [cover_edge[0], hinge[0] + 0.5 - eps], span(0, hinge[1] + 0.5));
        dbox(pen[1] + [-0.5, 0.5], [cover_edge[0], pen[0] + 0.5 - eps], pen[2] + [-0.5, 0.5]);
    }
}
else if (check == "rear_camera") intersection() {
    printed();
    translate([camera[0], dy(tablet_t), camera[1]]) rotate([-90, 0, 0]) cylinder(h = 150, r1 = 0, r2 = 150 * tan(camera_half_angle));
}
else if (check == "top_at_rail") intersection() { moved(by) top_cover(false); body_part(); dbox([-10, 10], [0, 80], [0, 100]); }
else if (check == "cradle") cradle();
else if (check == "docked") docked();
else if (check == "removed") removal(travel, swing, fraction * pull_out) docked();
else assert(false, str("unknown check: ", check));
