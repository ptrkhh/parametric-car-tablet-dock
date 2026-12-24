// Parametric dashboard tablet dock.
// Tablet frame (unpitched): X occupant-right, Y inward toward the windshield, Z up.
// Occupants are at -Y, so OpenSCAD's Front view is the occupant view.
// The tablet origin is its centre when docked.
include <parameters.scad>

parts = ["reference", "assembly", "cradle", "motion_sample", "surrogate", "insert", "cover", "fit_sample",
         "end_cap", "top_cover", "fork", "shoe", "slide_sample", "bridge", "tape_foot", "fea"];
connectors = ["essager", "cd0700"];

function member(x, list) = len([for (v = list) if (v == x) v]) > 0;

module validate() {
    assert(tablet_w > 0 && tablet_t > 0 && tablet_h > 0, "tablet dimensions must be positive");
    assert(corner_r > 0 && 2 * corner_r < min(tablet_w, tablet_h), "corner_r must fit the tablet outline");
    // "none" loads the modules without geometry (tests/geometry_checks.scad).
    assert(part == "none" || member(part, parts), str("unknown part: ", part));
    assert(member(connector, connectors), str("unknown connector: ", connector));
    assert(clearance > 0, "clearance must be positive");
    assert(release_travel > plug_engagement + clearance, "release_travel must exceed plug_engagement + clearance");
    assert(yaw_relief > release_yaw, "yaw_relief must exceed release_yaw");
    assert(control_x[0] - key_hole[0] >= -tablet_w / 2 + roof_len + 3 && control_x[1] + key_hole[0] <= rail[0] / 2,
           "the key opening must lie in the top cover, left of its rib on the rear rail");
    assert(0 < detent_preload && detent_preload < detent_rise && detent_rise < corner_r,
           "detent needs 0 < preload < rise < corner_r");
    assert(insert_clearance > 0 && insert_clearance <= 1, "insert_clearance must be in (0, 1]");
    assert(connector_gap - clearance - insert_clearance >= 0.4,
           "insert wall between tablet and connector body too thin");
    assert(height_mm >= 0 && height_mm <= height_travel, "height_mm out of range");
    assert(height_mm % rack[0] == 0, "height_mm must be a multiple of the rack pitch");
    assert(rack[0] >= 2 * ridge_w(), "rack ridges overlap");
    assert(abs(pitch_deg) <= pitch_range, "pitch_deg out of range");
    assert(pitch_deg % pitch_step == 0 && nominal_pitch % pitch_step == 0,
           "pitch_deg must be a multiple of pitch_step");
    // The -X cheek stands behind the left half, which swings inward by yaw_relief when the tablet comes out.
    assert(pivot[0] - head_reach() >= tablet_t / 2 - fork_x()[0] * tan(yaw_relief) + clearance,
           "fork cheeks must clear the tablet's removal path");
    // The cheeks' front edge rises from the foot at the printable overhang; the nut needs material below it.
    assert(pivot_z() - 8 >= base_z() + (fork_foot[0] - pivot[0]) / tan(overhang), "fork too short for the pivot height");
    assert(max([for (a = concat(foot_pitch, foot_roll)) abs(a)]) <= foot_range, "foot angles out of range");
    assert(len(foot_pitch) == 3 && len(foot_roll) == 3, "foot_pitch and foot_roll take [left, right, rear]");
    assert(rear_reach >= pad[1] / 2 + ballast[1] / 2 + 10, "rear_reach too short: the shelf would meet the front pads");
    // One bolt size: under a washer, the tip must pass the 4 mm nut seated on its pocket floor.
    assert(max(fork_x()[1] - fork_x()[0], pinch[0]) <= m5_len - washer5[1] + m5[2] - 4,
           "a clamped joint is too wide for the standard M5 bolt");
}

// Bare-tablet collision solid: nominal box with rounded outline corners.
// No camera island or edge profile is modelled until measured.
module tablet_envelope(w = tablet_w, t = tablet_t, h = tablet_h, r = corner_r) {
    hull() for (sx = [-1, 1], sz = [-1, 1])
        translate([sx * (w / 2 - r), 0, sz * (h / 2 - r)])
            rotate([90, 0, 0]) cylinder(r = r, h = t, center = true);
}

// Removal sequence: slide left, yaw clockwise from above about the rear contact, pull out along
// the tablet's own plane toward the occupant's right. The closed top blocks a lift.
module tablet_pose(slide_mm, release_yaw_deg, pull_mm) {
    translate(yaw_pivot) rotate([0, 0, -release_yaw_deg]) translate(-yaw_pivot)
        translate([pull_mm - slide_mm, 0, 0]) children();
}

// Port recess deep enough for the plug shell.
module usb_port() {
    translate([tablet_w / 2, 0, usb_z]) cube([2 * plug_engagement + 2, usb_marker[1], usb_marker[0]], center = true);
}

module tablet_reference() {
    difference() {
        tablet_envelope();
        usb_port();
    }
}

// ---- Cradle: tablet frame, docked tablet centred at the origin ----
// Contact faces (floor, rear contact, right stop) sit exactly on the tablet faces;
// faces the tablet must move past (lips, roofs, hooks) keep `clearance`.
function front_y() = -tablet_t / 2 - clearance;                 // rear face of lips and hooks
function stop_x(w) = -w / 2 - release_travel - clearance;        // left wall: stop after release travel
function end_x(w) = stop_x(w) - end_wall;                         // left wall's outer face
function hook_x(w) = w / 2 - (release_travel - clearance);       // right hooks release beyond this slide
// Detent bump apex: `detent_rise` above the floor, `detent_preload` inside the docked corner arc.
function detent_x(w) = -w / 2 + corner_r
    - sqrt(pow(corner_r - detent_preload, 2) - pow(corner_r - detent_rise, 2));

// Vertical prism the left half sweeps while yawing inward about the rear contact.
module yaw_pocket(w, h) {
    x0 = stop_x(w);
    translate([0, 0, -h / 2]) linear_extrude(h + 50) polygon([
        [0, front_y()], [0, tablet_t / 2], [x0, tablet_t / 2 - x0 * tan(yaw_relief)], [x0, front_y()]]);
}

// Docked tablet outline raised through `clearance`, from the hook faces to the rear contact.
module seat(w, h) {
    d = tablet_t / 2 - front_y();
    translate([0, tablet_t / 2 - d / 2, 0])
        hull() for (z = [0, clearance]) translate([0, 0, z]) tablet_envelope(w, d, h);
}

// Left wall (slide stop), lip (outward capture) and roof (upward capture).
// The yawed left end swings in behind the roof. Its underside rises from the
// lip toward the rear at the printable overhang and passes `clearance` above the tablet's front
// top edge, so the corner is held down as closely as under a flat roof (the detent needs that)
// and only the part past the lip's edge needs support; ztop is where it ends.
function roof_dip() = clearance / tan(overhang);                 // the underside's start below h / 2 + clearance, at the lip
function roof_y(ztop, h) = front_y() + (ztop - h / 2 - clearance + roof_dip()) * tan(overhang);   // rear edge of the left roof
module left_end(w, h, ztop) {
    x0 = stop_x(w);
    y0 = front_y() - wall;
    z0 = -h / 2 - floor_t;
    z1 = h / 2 + clearance + wall;
    zr = h / 2 + clearance;
    box([end_x(w), x0], [y0, tablet_t / 2 + end_depth], [z0, z1]);
    box([end_x(w), -w / 2 + lip_overlap], [y0, front_y()], [z0, z1]);
    plate_yz([end_x(w), -w / 2 + roof_len]) polygon([[y0, zr], [front_y(), zr - roof_dip()], [roof_y(ztop, h), ztop], [y0, ztop]]);
}

// Corner hooks: right stop and front overlap that blocks yaw until the slide passes hook_x; they
// are open above the tablet's corner (the right roof beside them captures the top edge). With
// the connector bay they deepen to a rear beam that carries the bay's rails and the end cap's
// snap windows, lose their outer corners to the end cap's rounded corners, and are joined by a
// lip along the whole right edge and a wall behind the tablet's edge. Every underside of the top
// hook either stands on those or leans out at the printable overhang, so it needs no support.
module right_hooks(w, h, bay) {
    x0 = hook_x(w);
    x1 = w / 2 + (bay ? bay_w : wall);
    y0 = front_y() - wall;
    y1 = bay ? bay_y()[1] + mount_t : tablet_t / 2 + back_t;
    zt = h / 2 - hook_h;                       // top hook's underside
    k = 1 / tan(overhang);
    difference() {
        union() {
            for (top = [true, false]) {
                z0 = top ? zt : -h / 2 - floor_t;
                z1 = top ? h / 2 + clearance + wall : -h / 2 + hook_h;
                translate([x0, y0, z0]) cube([x1 - x0, y1 - y0, z1 - z0]);
            }
            if (bay) {
                box([x0, w / 2], [y0, front_y()], [-zt - 1, zt + 1]);
                box([x0, bay_x()[0] + wall], [y1 - 1.6, y1], [-zt - 1, zt + 1]);
                box([x0, x0 + 1.6], [tablet_t / 2 + 1, y1], [-zt - 1, zt + 1]);
            }
        }
        hull() { seat(w, h); translate([0, 0, 2 * wall]) seat(w, h); }
        if (bay) {
            for (z = [h / 2 + clearance + wall, -h / 2 - floor_t]) translate([x1, 0, z]) rotate([0, 45, 0])
                cube([hook_chamfer * sqrt(2), 100, hook_chamfer * sqrt(2)], center = true);
            for (s = [-1, 1]) translate(cap_snap_at(s)) snap_window(y0 - 1, y1 + 1, s);
            // Right of the tablet's edge only the stop wall and the rear beam remain.
            box([w / 2 + wall, x1 + 1], [y0 - 1, bay_y()[1]], [-h, h]);
            box([w / 2 + 0.8, x1 + 1], [y0 - 1, front_y()], [-h, h]);
            // Top hook: the stop wall's underside rises toward the front, the rear beam's toward the wall.
            plate_yz([w / 2, w / 2 + wall + 1]) polygon([[tablet_t / 2, zt - 1], [front_y(), zt - 1], [front_y(), zt + (tablet_t / 2 - front_y()) * k]]);
            plate_xz([bay_y()[1], y1 + 1]) let(xa = bay_x()[0] + wall, xb = x1 - 4.5)
                polygon([[xa, zt - 1], [xb, zt - 1], [xa, zt + (xb - xa) * k]]);
        }
    }
}

// Roof over the top edge just left of the hooks: upward capture while the plug is still in,
// where the corner arc has slid out from under the hook roof. It has no front overlap, so the
// right end swings out beneath it; the yawed tablet pulls out in front of it.
function right_roof_x(w) = w / 2 - corner_r - plug_engagement - 2;
// Its underside rises from the rear rail toward the front at the printable overhang and passes
// `clearance` above the tablet's rear top edge.
module right_roof(w, h, ztop) {
    zr = h / 2 + clearance - roof_dip();
    yr = tablet_t / 2 + clearance;
    plate_yz([right_roof_x(w), hook_x(w) + 1]) polygon([[yr, zr], [yr - (ztop - zr) * tan(overhang), ztop],
        [tablet_t / 2 + back_t, ztop], [tablet_t / 2 + back_t, h / 2 - 0.1], [yr, h / 2 - 0.1]]);
}

// Rear contact: the box rail's front wall at X=0 (the yaw pivot) and the top-right rear rail, cut by
// the yaw pocket. The motion sample has a plain block in place of the rail.
module back_frame(w, h, full) {
    difference() {
        union() {
            if (full) rail(h);
            else translate([-rail[0] / 2, tablet_t / 2, -h / 2 - floor_t]) cube([rail[0], 12, h + floor_t]);
            // Rail stays below the tablet top edge, hidden from the occupant view.
            translate([full ? rail[0] / 2 - 0.5 : 0, tablet_t / 2, h / 2 - rail_h])
                cube([w / 2 + wall - (full ? rail[0] / 2 - 0.5 : 0), back_t, rail_h]);
        }
        yaw_pocket(w, h);
    }
}

// Floor tongue rooted toward the centre; its free end carries the detent bump.
function tongue_x(w) = detent_x(w) - detent_rise - 1;
function floor_y() = tablet_t / 2 + 2;                          // rear edge of the full-thickness floor

module bottom_rail(w, h, full) {
    x0 = end_x(w);
    x1 = w / 2 + wall;
    y0 = front_y() - wall;
    zf = -h / 2 - floor_t;
    difference() {
        union() {
            box([x0, x1], [y0, full ? floor_y() : tablet_t / 2 + 12], [zf, -h / 2]);
            // Thin plate behind the tablet, deepest at the rail: a flat beam that takes fore/aft
            // loads from both ends to the rail.
            if (full) translate([0, 0, zf]) linear_extrude(floor_web[0]) polygon([
                [x0, y0], [x0, tablet_t / 2 + floor_web[2]], [-rail[0] / 2 - 20, tablet_t / 2 + floor_web[1]],
                [rail[0] / 2 + 20, tablet_t / 2 + floor_web[1]], [x1, tablet_t / 2 + floor_web[2]], [x1, y0]]);
        }
        translate([tongue_x(w) - detent_gap, -detent_tongue[1] / 2 - detent_gap, zf - 1])
            cube([detent_tongue[0] + detent_gap, detent_tongue[1] + 2 * detent_gap, floor_t + 2]);
    }
    translate([tongue_x(w), -detent_tongue[1] / 2, -h / 2 - detent_tongue[2]])
        cube([detent_tongue[0] + 1, detent_tongue[1], detent_tongue[2]]);
}

// Compliant region: the 45-degree bump deflects the tongue down during removal and
// installation. Rigid collision checks exclude it; its force is a physical test.
module detent_bump(w, h) {
    xb = detent_x(w);
    s = detent_rise + 0.2;
    translate([0, detent_tongue[1] / 2, -h / 2]) rotate([90, 0, 0])
        linear_extrude(detent_tongue[1]) polygon([[xb - s, -0.2], [xb, detent_rise], [xb + s, -0.2]]);
}

// ---- Connector bay: tablet frame, right of the docked tablet ----
// Both bodies are centred on the port in Y. The bay is sized for the CD0700, the longer body.
// Inserts take the body from the right. The common cover pushes on from the front: its side
// plate closes the right side and its boss stops the body against plug insertion. Outlets open
// to the front so cables lay in.
function bay_x() = [tablet_w / 2 + clearance, tablet_w / 2 + bay_w];
function span(c, r) = [c - r, c + r];
function bay_y() = span(0, cd0700_body[1] / 2 + 1 + insert_wall);
function snap_z() = cd0700_body[2] / 2 + snap_end[0];
function bay_z() = span(usb_z, snap_z() + snap_end[1]);
function body_size(kind) = kind == "cd0700" ? cd0700_body : essager_body;
function body_top(kind) = kind == "cd0700" ? usb_z + cd0700_body[2] / 2 : usb_z + essager_plug_drop;
function body_x() = tablet_w / 2 + connector_gap;
function boss_x() = body_x() + max(cd0700_body[0], essager_body[0]) + insert_clearance;

module box(x, y, z) translate([x[0], y[0], z[0]]) cube([x[1] - x[0], y[1] - y[0], z[1] - z[0]]);

// Purchased connector with its plug shell, as seated with the tablet docked (reference only).
module connector_body(kind) {
    b = body_size(kind);
    box([body_x(), body_x() + b[0]], span(0, b[1] / 2), [body_top(kind) - b[2], body_top(kind)]);
    box([tablet_w / 2 - plug_engagement, body_x()], span(0, plug_tip[1] / 2),
        span(usb_z, plug_tip[0] / 2));
}

// Snap tongue: a flat spring along +Y from y0 that passes through a window and hooks behind the
// far face at y1 with a barb toward dir (Z). It bends in Z, inside the print layers of the cover
// and end cap. The window leaves room on the other side for the barb to pass. Two tongues with
// opposite barbs locate a part within the clearance and cannot both let go without being pressed.
module snap_tongue(y0, y1, dir) mirror([0, 0, dir < 0 ? 1 : 0]) {
    yc = y1 + 0.2;                             // catch face, just behind the far face
    box(span(0, snap[1] / 2), [y0, yc + 3 * snap[2]], span(0, snap[0] / 2));
    hull() {
        box(span(0, snap[1] / 2), [yc, yc + 0.5], [0, snap[0] / 2 + snap[2]]);
        box(span(0, snap[1] / 2), [yc, yc + 3 * snap[2]], [0, snap[0] / 2]);
    }
}
module snap_window(y0, y1, dir) mirror([0, 0, dir < 0 ? 1 : 0])
    box(span(0, snap[1] / 2 + snap[3]), [y0, y1], [-snap[0] / 2 - snap[2] - snap[3], snap[0] / 2 + snap[3]]);
module at_cover_snap(s) translate([tablet_w / 2 + snap_x, 0, usb_z + s * snap_z()]) children();
module cover_windows() for (s = [-1, 1]) at_cover_snap(s) snap_window(-50, 50, s);

module connector_insert(kind) {
    b = body_size(kind);
    ic = insert_clearance;
    xc = body_x() + b[0] / 2;
    difference() {
        box(bay_x(), bay_y(), bay_z());
        // Exact pocket, a prism to the right face so the body slides in from the right.
        box([body_x() - ic, bay_x()[1] + 1], [-b[1] / 2 - ic, b[1] / 2 + ic],
            [body_top(kind) - b[2] - ic, body_top(kind) + ic]);
        // Common entry channel the cover boss fills, open to the front for the boss to enter.
        box([boss_x(), bay_x()[1] + 1], [bay_y()[0] - 1, cd0700_body[1] / 2 + ic],
            span(usb_z, cd0700_body[2] / 2 + ic));
        // Plug hole through the wall facing the tablet.
        box([bay_x()[0] - 1, body_x()], span(0, plug_tip[1] / 2 + ic), span(usb_z, plug_tip[0] / 2 + ic));
        if (kind == "cd0700") for (top = [true, false]) {
            end = usb_z + (top ? 1 : -1) * cd0700_body[2] / 2;
            box([xc - downstream_plug[0] / 2 - ic, xc + downstream_plug[0] / 2 + ic],
                [bay_y()[0] - 1, downstream_plug[1] / 2 + ic],
                top ? [end - 0.1, bay_z()[1] + 1] : [bay_z()[0] - 1, end + 0.1]);
        } else
            box([xc - essager_relief[0] / 2 - ic, xc + essager_relief[0] / 2 + ic],
                [bay_y()[0] - 1, essager_relief[1] / 2 + ic],
                [bay_z()[0] - 1, body_top(kind) - b[2] + 0.1]);
        cover_windows();
    }
}

// Common right-side cover: side plate, front flange, and a boss that fills the entry channel to
// within insert_clearance of the body. Two tongues from the flange pass through the insert and
// the rear mount and hook behind the mount, so the cover holds the insert without screws.
module connector_cover() {
    x1 = bay_x()[1];
    y0 = bay_y()[0] - wall;
    box([x1, x1 + wall], [y0, bay_y()[1]], bay_z());
    box([x1 - 7, x1 + wall], [y0, bay_y()[0]], bay_z());
    box([boss_x(), x1 + 0.5], [bay_y()[0] - 0.5, cd0700_body[1] / 2], span(usb_z, cd0700_body[2] / 2));
    for (s = [-1, 1]) at_cover_snap(s) snap_tongue(y0, bay_y()[1] + mount_t, s);
}

// Rear mount behind the insert with windows for the cover's tongues, tied to both corner hooks by
// a rail at each side; the space between the rails stays open for cables and speaker sound.
module connector_mount(h) {
    y = [bay_y()[1], bay_y()[1] + mount_t];
    x1 = bay_x()[1];
    difference() {
        union() {
            box(bay_x(), y, bay_z());
            for (x = [[x1 - 5, x1], [bay_x()[0], bay_x()[0] + wall]]) {
                box(x, y, [bay_z()[1] - 1, h / 2 - hook_h + 1]);
                box(x, y, [-h / 2 + hook_h - 1, bay_z()[0] + 1]);
            }
        }
        cover_windows();
        // The mount's lower edge rises from the outer rail at the printable overhang.
        plate_xz([y[0] - 1, y[1] + 1]) let(xa = bay_x()[0] + wall, xb = x1 - 4.5)
            polygon([[xa, bay_z()[0] - 0.01], [xb, bay_z()[0] - 0.01], [xa, bay_z()[0] + (xb - xa) / tan(overhang)]]);
    }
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
function rail_y() = [tablet_t / 2, pivot[0] + joint_w / 2];
function rail_z() = [pivot[1] - height_travel - cheek_r, pivot[1] + cheek_r];  // rack zone, cradle frame

module pitched(pp) translate([0, pivot[0], pivot_z()]) rotate([-(nominal_pitch + pp), 0, 0])
    translate([0, -pivot[0], -pivot_z()]) children();
module installed(hh, pp) pitched(pp) translate([0, 0, lift0() + hh]) children();
module at_pivot() translate([0, pivot[0], pivot_z()]) children();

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

// Ring of face teeth about the X axis, every flank through [mid, 0, 0] (Hirth form).
// Material lies on the -X side of the toothed surface, down to x = base; `odd` selects tips.
// The ring's inner and outer rims slope away to the base at the printable overhang, so the
// ring prints on a wall without support.
module face_teeth(mid, base, odd) if (part != "fea") {   // the analysis body is bonded at the joint; teeth only slow its mesher
    n = 2 * round(360 / pitch_step);
    k = teeth_k();
    d = [for (r = teeth_r) (mid + k * r - base) * tan(overhang)];
    pts = [for (j = [0 : n - 1], p = [0 : 3]) let(
        a = j * 360 / n, r = teeth_r[p % 2] + (p < 2 ? 0 : p == 2 ? -d[0] : d[1]),
        x = p < 2 ? mid + ((j % 2 == 1) == odd ? k : -k) * teeth_r[p % 2] : base)
        [x, r * cos(a), r * sin(a)]];
    faces = [for (j = [0 : n - 1], f = [0 : 3]) let(i = 4 * j, m = 4 * ((j + 1) % n))
        f == 0 ? [i, m, m + 1, i + 1] : f == 1 ? [i, i + 2, m + 2, m] :
        f == 2 ? [i + 1, m + 1, m + 3, i + 3] : [i + 2, i + 3, m + 3, m + 2]];
    polyhedron(pts, faces);
}

// Rack ridge along Y at height z on a face normal to X at x: flanks at `overhang`, flat crest,
// rising toward dir (+1 or -1).
function ridge_w() = rack[1] / tan(overhang) + rack[2] / 2;      // half width at the root
module ridge(x, dir, y, z) if (part != "fea") translate([x, y[1], z]) rotate([90, 0, 0]) linear_extrude(y[1] - y[0])
    polygon([[-0.01 * dir, -ridge_w()], [dir * rack[1], -rack[2] / 2], [dir * rack[1], rack[2] / 2], [-0.01 * dir, ridge_w()]]);

// Head shared by the shoe and both cheeks, seen along X: a disc with flat front and rear sides.
module head_2d() intersection() { circle(r = cheek_r, $fn = 64); square([joint_w, 2 * cheek_r], center = true); }

// Box rail on the cradle (cradle frame): a hollow extrusion from the floor to the top edge whose
// front wall is the tablet's rear contact. Closed cells give it the twisting stiffness a solid
// bar would need three times the plastic for. The bolt's slot runs between two cross webs; the
// +X side carries the rack. The rear of its foot is cut back so it clears the dashboard nose.
function rail_cells() = let(t = rail[3], a = rail_y()[0] + rail[2], s = pivot[0] - m5[0] / 2, e = pivot[0] + m5[0] / 2,
    m = (a + s - t) / 2) [[a, m - t / 2], [m + t / 2, s - t], [s, e], [e + t, rail_y()[1] - rail[1]]];
module rail(h) {
    zf = -h / 2 - floor_t;
    ry = rail_y();
    rz = rail_z();
    p = rack[0];
    zc = rz[0] + cheek_r - sqrt(pow(cheek_r, 2) - pow(joint_w / 2, 2));   // the shoe's lowest rear corner
    module side() polygon([[ry[0], zf], [tablet_t / 2 + floor_web[1], zf], [ry[1], zc], [ry[1], h / 2], [ry[0], h / 2]]);
    difference() {
        union() {
            difference() {
                intersection() { box(span(0, rail[0] / 2), ry, [zf, h / 2]); plate_yz(span(0, rail[0])) side(); }
                intersection() {
                    for (c = rail_cells()) box(span(0, rail[0] / 2 - rail[1]), c, [zf, h / 2]);
                    plate_yz(span(0, rail[0])) offset(delta = -rail[1]) { side(); translate([ry[0], h / 2 - 1]) square([ry[1] - ry[0], 10]); }
                }
            }
            intersection() {
                for (n = [-floor(cheek_r / p) : floor((height_travel + cheek_r) / p)])
                    ridge(rail[0] / 2, 1, span(pivot[0], joint_w / 2), pivot[1] - n * p);
                plate_yz([0, rail[0]]) side();
            }
        }
        // Slot with a pointed top, so it prints without support.
        plate_yz(span(0, rail[0])) let(r = m5[0] / 2, z0 = pivot[1] - height_travel - r, z1 = pivot[1] + r)
            polygon([[pivot[0] - r, z0], [pivot[0] + r, z0], [pivot[0] + r, z1], [pivot[0], z1 + r / tan(overhang)], [pivot[0] - r, z1]]);
    }
}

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

// Open cable clip on the floor plate (cradle frame): the cable comes along the floor's back edge,
// turns backward in a 6 mm channel whose lips (4 mm opening) hold a 5 mm cable laid in from
// above, and leaves toward the base beside the fork.
function clip_x() = fork_x()[1] + 8;
function clip_y() = tablet_t / 2 + 12;
module cable_clip() {
    c = cable_d;
    xc = clip_x();
    zc = -tablet_h / 2 + 8;                    // cable underside, level with the route along the floor
    y0 = clip_y();
    box(span(xc, c / 2 + 2), [y0, y0 + 13], [-tablet_h / 2 - floor_t, zc - 0.5]);
    for (s = [-1, 1]) {
        box(s > 0 ? [xc + c / 2 + 0.5, xc + c / 2 + 2] : [xc - c / 2 - 2, xc - c / 2 - 0.5], [y0 + 3, y0 + 13], [zc - 1, zc + c + 2]);
        box(s > 0 ? [xc + c / 2 - 0.5, xc + c / 2 + 0.5] : [xc - c / 2 - 0.5, xc - c / 2 + 0.5], [y0 + 3, y0 + 13], [zc + c + 0.5, zc + c + 2]);
    }
}

// Top-right corner brace (cradle frame). Pulling the tablet's top outward loads the top-right hook;
// the rear rail alone would bend like a ruler. A rear tie from the hook to the rail's rear corner
// makes the pair a triangle seen from above. The rail stands on a diagonal lattice web behind the
// tablet's back and the tie on a thin solid web; both grow from the right-hand column at the
// printable overhang. The lattice web also carries the top hook. Only the tie's last stretch
// beside the rail, over the joint's path, bridges unsupported.
// Web in the vertical plane from a (right) to b (left), both [x, y] at the web's rear face:
// a strip `strip` wide at a, a free lower edge rising from zb to the top zt, diagonal bars between.
module lattice_web(a, b, strip, zb, zt) {
    len = norm(a - b);
    run = (zt - zb) * tan(overhang);
    module outline() polygon([[0, zb], [strip, zb], [strip, zt], [-len, zt], [-len, zt - 1], [-min(run, len), zt - 1]]);
    module bars(ang) rotate(ang) for (i = [-30 : 30]) translate([i * lattice[2], 0]) square([lattice[1], 800], center = true);
    translate([a[0], a[1], 0]) rotate([0, 0, atan2(a[1] - b[1], a[0] - b[0])]) {
        plate_xz([-lattice[0], 0]) {
            difference() { outline(); offset(delta = -lattice[1]) outline(); }
            intersection() { outline(); union() { bars(overhang); bars(-overhang); translate([0, -500]) square([strip, 1000]); } }
        }
        plate_xz([-lattice[0], 0]) gusset_2d(len, zt, lattice[3]);
    }
}
// Gusset growing out of the rail under a web's top edge ([x, z] in the web's frame, the rail at
// -len): without it a pull on the top hook peaks in the corner where the web lands on the rail.
// It meets the web's own edge in a pointed arch and stays in the lattice's plane, because a bulge
// there draws supports. The tie has none: the joint's heads pass under it.
module gusset_2d(len, zt, g) polygon([[-len, zt], [-len, zt - 1 - g / tan(overhang)], [-len + g, zt - 1], [-len + g, zt]]);
// Rear tie on a thin solid web in the vertical plane from the top hook's rear to the rail's rear corner;
// the tie thickens out of the web over a slope, so the web carries it without a ledge.
function crest_z(h) = h / 2 + clearance + wall + shell_out;      // the housing's top
module rear_tie(w, h) {
    a = [hook_x(w) + 3, bay_y()[1] + mount_t - 1];
    b = [rail[0] / 2 - 0.5, rail_y()[1] - 0.2];
    len = norm(a - b);
    zb = -h / 2 + hook_h - 1;
    zt = h / 2 - tie[1];
    // The joint's heads travel the rail right up to the tie, so beside the rail (as far as the +X cheek
    // reaches, plus 2 mm) only the tie itself may stand: the web's free edge reaches the tie before that.
    run = min(len - (fork_x()[1] + 2 - b[0]) * len / (a[0] - b[0]), (zt - zb) * tan(overhang));
    zw = zt - run / tan(overhang);
    // Fillet, seen from above, between the tie's front face and the rail's side, as deep as the tie:
    // it passes just over the joint's heads and widens the tie past the end of its web.
    u = (a - b) / len;
    f = b + (tie[2] / 2 + tie[0] / 2 - 0.3) * [u[1], -u[0]];
    translate([0, 0, zt]) linear_extrude(tie[1]) polygon([[b[0], f[1]], f + tie[3] * u, [b[0], f[1] - tie[5]]]);
    translate([a[0], a[1], 0]) rotate([0, 0, atan2(a[1] - b[1], a[0] - b[0])]) {
        plate_xz([-tie[2], 0]) {
            polygon([[0, zw], [lattice[1], zw], [lattice[1], zt], [-len, zt], [-len, zt - 1], [-run, zt - 1]]);
        }
        // Crest: nothing may hang under the tie there, so it deepens upward instead, behind the housing
        // and no higher than it.
        plate_xz(span(-tie[2] / 2, tie[0] / 2)) polygon([[-len, h / 2 - 0.01], [-len, crest_z(h)], [-len + tie[3], h / 2 - 0.01]]);
        hull() {
            translate([-len, -tie[2], zt - (tie[0] - tie[2]) / 2 / tan(overhang)]) cube([len, tie[2], 0.01]);
            translate([-len, -tie[2] / 2 - tie[0] / 2, zt]) cube([len, tie[0], tie[1]]);
        }
    }
}
module corner_brace(w, h) {
    zb = -h / 2 + hook_h - 1;                  // just inside the bottom hook's top
    lattice_web([hook_x(w), tablet_t / 2 + 1 + lattice[0]], [rail[0] / 2 - 1, tablet_t / 2 + 1 + lattice[0]],
                w / 2 - hook_x(w), zb, h / 2 - rail_h + 1);
    if (tie[0] > 0) {
        rear_tie(w, h);
        // Horn: the rail's rear wall rises with the crest, which lands on its end.
        box(span(0, rail[0] / 2), [rail_y()[1] - rail[1], rail_y()[1]], [h / 2 - 0.01, crest_z(h)]);
    }
    if (tie[4] > 0) rail_haunch(w, h);
}
// Haunch behind the rear rail, from ahead of the right roof to the hook's rear beam: the rail's
// stiffness no longer jumps where the roof starts. Its underside leans out at the printable overhang.
module rail_haunch(w, h) {
    y0 = tablet_t / 2 + back_t - 0.01;
    y1 = bay_y()[1] + mount_t;
    z0 = h / 2 - rail_h + 3;                   // off the rail's lower lip, which overhangs the lattice
    hull() {
        translate([right_roof_x(w) - tie[4], y0, z0]) cube([0.01, 0.01, h / 2 - z0]);
        plate_yz([hook_x(w), hook_x(w) + 0.01]) polygon([[y0, z0], [y1, z0 + (y1 - y0) / tan(overhang)], [y1, h / 2], [y0, h / 2]]);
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
function shelf_x() = let(x1 = mean(hub_x()) - tail_w(shelf_y()[0]) / 2) [x1 - ballast[0], x1];
// The rear pad lies beside the tail with room for its tilted edge.
function foot_xf(s) = s == 0 ? mean(hub_x()) + tail_w(foot_y + rear_reach - pad[1] / 2) / 2 + 5 + pad[0] / 2 : s * foot_spacing / 2;
function foot_yf(s) = s == 0 ? foot_y + rear_reach : foot_y;
function socket_r() = rb() + socket[0] + socket[1];

// Pad frame: tape face on Z=0, ball centre above the origin. Below `overhang` degrees of latitude
// the ball runs into a cone, so it prints pad down without support.
module tape_foot() {
    c = rb() * sin(overhang);
    rc = rb() * cos(overhang);
    hc = (rc - ball[2] / 2) / tan(overhang);
    linear_extrude(pad[2]) offset(r = pad_r) square([pad[0] - 2 * pad_r, pad[1] - 2 * pad_r], center = true);
    for (sx = [-1, 0, 1], sy = [-1, 0, 1]) if (sx != 0 || sy != 0) hull() {
        cylinder(d = pad_rib[0], h = pad[2] + pad_rib[1], $fn = 8);
        translate([sx * (pad[0] / 2 - pad_r / 2), sy * (pad[1] / 2 - pad_r / 2), 0]) cylinder(d = pad_rib[0], h = pad[2], $fn = 8);
    }
    cylinder(d = ball[2], h = ball[1] - c - hc + 0.01, $fn = 48);
    translate([0, 0, ball[1]]) {
        intersection() { sphere(r = rb(), $fn = 48); translate([0, 0, rb() - c]) cube(2 * rb(), center = true); }
        translate([0, 0, -c - hc]) cylinder(r1 = ball[2] / 2, r2 = rc, h = hc + 0.01, $fn = 48);
    }
}

// Split socket, ball centre at the origin, clamp bar on the +X side: bolt along Y, head at the front.
function pinch_z() = -rb() * sin(socket[2]) + pinch[5] + (pinch[4] - pinch[5]) / 2;  // bolt axis above the ball centre
module socket_body() {
    zb = -rb() * sin(socket[2]);
    translate([0, 0, zb]) cylinder(r = socket_r(), h = rb() * sin(socket[3]) - zb, $fn = 48);
    hull() {
        box([pinch[2] - pinch[1] / 2, pinch[2] + pinch[1] / 2 - pinch[5] * tan(overhang)],
            span(0, pinch[0] / 2 - pinch[5] * tan(overhang)), [zb, zb + 0.01]);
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
module at_socket(s) translate([foot_xf(s), foot_yf(s), ball[1]]) mirror([s < 0 ? 1 : 0, 0, 0]) children();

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
    x1 = s * (foot_spacing / 2 - socket_r() + 1);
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
    girder_y(tail_station(tail_y()[0]), tail_station(tail_y()[1]), void);
    cross_beam(void);
    // Short arm to the rear socket.
    let(y = foot_yf(0), d = void ? tube[0] : 0)
        box([mean(hx) + d, foot_xf(0) - socket_r() + 1 - d], span(y, tube[1] / 2 - d), [base_z() + d, base_z() + girder_h[2] - d]);
}

// Open shelf for stick-on weights beside the tail: a plate on the bridge's underside plane with a
// tapered rib along its front and rear edges and a low rim outside.
module shelf_plate() {
    sx = shelf_x();
    sy = shelf_y();
    z0 = base_z();
    box([sx[0] - shelf[1], mean(hub_x())], [sy[0] - shelf[1], sy[1] + shelf[1]], [z0, z0 + shelf[0]]);
    // The ribs carry the weights: tallest at the tail, which they cross to its far wall.
    for (y = [[sy[0] - shelf[1], sy[0]], [sy[1], sy[1] + shelf[1]]]) plate_xz(y) let(x1 = mean(hub_x()) + tail_w(y[0]) / 2)
        polygon([[sx[0] - shelf[1], z0], [x1, z0], [x1, z0 + shelf[3]], [sx[1], z0 + shelf[3]], [sx[0] - shelf[1], z0 + shelf[2]]]);
    box([sx[0] - shelf[1], sx[0]], [sy[0] - shelf[1], sy[1] + shelf[1]], [z0, z0 + shelf[2]]);
}

module bridge() {
    hx = hub_x();
    difference() {
        union() {
            difference() { girders(false); girders(true); }
            // Centre web under the wide roofs of the hub and the tail's first part.
            intersection() {
                girders(false);
                box(span(mean(hx), tube[0] / 2), [fork_foot[0], mean(tail_y())], [0, 100]);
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

// ---- Housing: OEM-style surround on the front and sides; the back stays open ----
// One rounded shell, open at the back and bottom, cut by the tablet window (no front overlap
// beyond the lip and hooks) and by the opening over the keys. Its left end and chin are part of
// the cradle. The right end cap comes off for connector access. The top between the corner
// roofs is the top cover: the yawed tablet passes under its front edge and cannot lift.
function shell_x() = bay_x()[1] + wall + shell_out;             // half width, set by the cover and mirrored
function shell_y() = [bay_y()[0] - wall - shell_out, tablet_t / 2 + end_depth];
function shell_z() = [-tablet_h / 2 - floor_t, tablet_h / 2 + clearance + wall + shell_out];
function cap_snap_at(s) = [tablet_w / 2 + cap_snap[0], 0, s * cap_snap[1]];

// Box with corners of radius R seen from the front and its front and back edges rounded by r.
module rounded_box(x, y, z, R, r) hull()
    for (px = [x[0] + R, x[1] - R], py = [y[0] + r, y[1] - r], pz = [z[0] + R, z[1] - R])
        translate([px, py, pz]) rotate([90, 0, 0]) rotate_extrude() translate([R - r, 0]) circle(r, $fn = 12);

module housing_shell() {
    w = tablet_w;
    h = tablet_h;
    x = shell_x();
    y = shell_y();
    z = shell_z();
    t = shell_t;
    difference() {
        rounded_box([-x, x], y, z, shell_r[0], shell_r[1]);
        // Inside, run out past the back and below the bottom so both stay open.
        rounded_box([-x + t, x - t], [y[0] + t, y[1] + 10], [z[0] - shell_r[0] - 1, z[1] - t], shell_r[0] - t, shell_r[1] - t);
        box([-w / 2 + lip_overlap, hook_x(w)], [y[0] - 1, y[1] + 1], [-h / 2, h / 2 + clearance]);
        translate([control_x[0] - key_hole[0], -key_hole[1] / 2, h / 2 + 1]) linear_extrude(100)
            offset(r = key_hole[2]) offset(delta = -key_hole[2]) square([control_x[1] - control_x[0] + 2 * key_hole[0], key_hole[1]]);
        // Relief in the top front edge for the front camera's view cone, 2 degrees wider.
        translate([front_camera[0], -tablet_t / 2, front_camera[1]]) rotate([90, 0, 0])
            cylinder(h = 30, r1 = 0, r2 = 30 * tan(camera_half_angle + 2));
    }
}

// The top cover's share of the shell: over the tablet between the corner roofs, and behind the
// left roof, where the yawed left end swings in. Shrunk by d at the cradle, by dr at the end cap.
module top_region(d, dr) {
    w = tablet_w;
    h = tablet_h;
    box([-w / 2 + roof_len + d, right_roof_x(w) - dr], span(mean(shell_y()), 50), [h / 2, h]);
    box([stop_x(w) + d, -w / 2 + roof_len + d + 1], [roof_y(shell_z()[1] - shell_t, h) + d, 100], [h / 2, h]);
}
function cover_tab_y() = [12, 27];                              // left tab along the left wall

// The end cap's share of the shell, grown by d.
module cap_region(d) {
    y = span(mean(shell_y()), 50);
    box([hook_x(tablet_w) + d, shell_x() + 1], y, span(0, 100));
    box([right_roof_x(tablet_w) + d, shell_x() + 1], y, [tablet_h / 2, 100]);
}

// Left cap and chin, part of the cradle. Fillers tie the shell to the lip, floor, roof and left wall.
module housing_fixed() {
    w = tablet_w;
    h = tablet_h;
    yi = shell_y()[0] + shell_t;
    zi = shell_z()[1] - shell_t;
    zr = h / 2 + clearance + wall;
    difference() { housing_shell(); cap_region(-shell_gap / 2); top_region(0, 0); }
    box([end_x(w), -w / 2 + lip_overlap], [yi - 0.1, front_y() - wall + 0.1], [-h / 2 - floor_t, zr]);
    box([end_x(w), hook_x(w) - shell_gap / 2], [yi - 0.1, front_y() - wall + 0.1], [-h / 2 - floor_t, -h / 2]);
    box([end_x(w), -w / 2 + roof_len], [yi - 0.1, front_y() - wall + 0.1], [zr - 0.1, zi + 0.1]);
    difference() {
        box([end_x(w), stop_x(w)], [yi - 0.1, shell_y()[1]], [zr - 0.1, zi + 0.1]);
        // Pocket for the top cover's tab, under the top skin.
        box([stop_x(w) - cover_tab[0] - 0.3, stop_x(w) + 1], [cover_tab_y()[0] - 0.3, cover_tab_y()[1] + 0.3], [zr, zi + 1]);
    }
    // Under the top skin between the shell's side and the left wall: a fill that leans out from
    // the left wall at the printable overhang, so the skin prints without support.
    intersection() {
        hull() housing_shell();
        let(xa = -shell_x() + shell_t / 2, xb = end_x(w))
            plate_xz([yi - 0.1, shell_y()[1]]) polygon([[xa, zi], [xb, zi - (xb - xa) / tan(overhang)], [xb, zi + 0.1], [xa, zi + 0.1]]);
    }
}

// Right end cap: hides the hooks, bay, cover, plugs and cable turn. Two pads seat on the right
// lip; a tongue beside each passes through the hook's rear beam and hooks behind it. Press both
// barbs toward the middle from behind to take the cap off.
module end_cap() {
    yi = shell_y()[0] + shell_t;
    yh = front_y() - wall;
    intersection() { housing_shell(); cap_region(shell_gap / 2); }
    for (s = [-1, 1]) {
        box([hook_x(tablet_w) + 1, tablet_w / 2 - 1], [yi - 0.5, yh], span(s * cap_snap[1], 4.5));
        translate(cap_snap_at(s)) {
            box(span(0, 4.5), [yi - 0.5, yi + 2.5], span(0, 4.5));
            snap_tongue(yi - 0.5, bay_y()[1] + mount_t, s);
        }
    }
}

// Top cover: closes the top between the corner roofs, so the tilted tablet cannot lift and
// leaves toward the occupant's right. It is a separate part, printed top face down: a skin over
// the open cradle would stand on supports from the floor. It goes on with the end cap off: laid
// 2.5 mm right of its seat and pushed left, so its left tab enters the pocket in the left wall.
// The end cap's top skin then covers its right tabs, which straddle the right roof, and stops it
// sliding back. One rib rests on the top-right rear rail, one stiffens the rear edge.
module top_cover() {
    w = tablet_w;
    h = tablet_h;
    g = shell_gap;
    c = cover_tab[1];
    yi = shell_y()[0] + shell_t;
    zi = shell_z()[1] - shell_t;
    zr = h / 2 + clearance + wall;                 // top of the left wall and of the top hook
    xr = right_roof_x(w) - g / 2;
    yb = tablet_t / 2 + back_t;
    // Front edge of the right roof's top, which the end cap covers.
    yf = tablet_t / 2 + clearance - (zi - shell_gap - h / 2 - clearance + roof_dip()) * tan(overhang);
    intersection() { housing_shell(); top_region(g, g / 2); }
    box([stop_x(w) + g, xr], [shell_y()[1] - 0.8 - shell_t, shell_y()[1] - 0.8], [h / 2 + clearance, zi + 0.1]);
    box([rail[0] / 2 + 4, xr - 3.5], [tablet_t / 2 + 0.8, yb - 0.8], [h / 2 + 0.1, zi + 0.1]);
    box([stop_x(w) - cover_tab[0], stop_x(w) + g + 3], cover_tab_y(), [zr + c, zi - c]);
    box([stop_x(w) + g, stop_x(w) + g + 3], cover_tab_y(), [zr + c, zi + 0.1]);
    // The front tab starts behind the end cap's inner edge round.
    for (y = [[yi + shell_r[1] - shell_t + 0.3, yf - 0.3], [yb + 0.3, yb + 13]]) {
        box([xr - 3, xr + 3.5], y, [zr, zi - c]);
        box([xr - 3, xr], y, [zr, zi + 0.1]);
    }
}

module cradle_core(w = tablet_w, h = tablet_h, full = true) {
    // Roofs end under the housing's top skin (left) and under the end cap (right).
    left_end(w, h, full ? shell_z()[1] - shell_t : h / 2 + clearance + wall);
    right_hooks(w, h, full);
    right_roof(w, h, full ? shell_z()[1] - shell_t - shell_gap : h / 2 + clearance + wall);
    back_frame(w, h, full);
    bottom_rail(w, h, full);
    if (full) {
        connector_mount(h);
        corner_brace(w, h);
        cable_clip();
    }
}

module cradle_rigid(w = tablet_w, h = tablet_h, full = true) {
    cradle_core(w, h, full);
    if (full) housing_fixed();
}

module cradle(w = tablet_w, h = tablet_h, full = true) {
    cradle_rigid(w, h, full);
    detent_bump(w, h);
}

// Right side of the cradle around the bay, including the top hook as the tablet stop,
// for fitting a real tablet edge, insert, cover and connector.
module fit_sample() {
    intersection() {
        cradle();
        box([hook_x(tablet_w) - 2, bay_x()[1] + 1], [-50, 50], [bay_z()[0], tablet_h / 2 + clearance + wall + 1]);
    }
}

// One bonded solid for stress analysis (fea.py): cradle, shoe, base and feet in the installed pose
// with every joint gap filled, as if all four bolts were tight. Not a printed part.
module fea_body() {
    installed(height_mm, pitch_deg) cradle_rigid();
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

// What fea_dock.py needs to load fea_body(): where the tablet can press on the cradle (cradle frame;
// each patch is [name, box, direction of the cradle's push on the tablet, free gap]), the pose,
// the pads to fix and the shelf for the weights.
function fea_data() = let(w = tablet_w, h = tablet_h, t = tablet_t / 2, c = clearance, e = 0.3, fy = front_y(), hx = hook_x(w),
    zs = [-65, -25, 15, 55], zc = [[-h / 2 + 4, -h / 2 + 20], [h / 2 - 20, h / 2 - 4]]) [
    ["tablet", [w, tablet_t, h, tablet_mass]],
    ["pose", [lift0() + height_mm, nominal_pitch + pitch_deg, pivot[0], pivot_z()]],
    ["pads", [for (s = [-1, 1, 0]) [foot_xf(s), foot_yf(s), pad[0] / 2, pad[1] / 2]]],
    ["base", [fork_foot[0], base_z() + girder_h[0], cheek_r]],
    // Rear support (fea_dock.py --prop): two 40 mm blocks behind the floor plate's rear edge, bonded to the dashboard.
    ["prop", [for (s = [-1, 1]) [[s * 80 - 20, t + floor_web[2] - 1, -h / 2 - floor_web[0] - e], [s * 80 + 20, t + floor_web[1] + e, -h / 2 + e]]]],
    ["shelf", [[shelf_x()[0], shelf_y()[0], base_z() + shelf[0] - e], [shelf_x()[1], shelf_y()[1], base_z() + shelf[0] + e]]],
    ["bay", [[bay_x()[0], bay_y()[1] - e, bay_z()[0]], [bay_x()[1], bay_y()[1] + mount_t + e, bay_z()[1]]]],
    ["patches", concat(
        [for (x = [-80, -30, 30, 110]) [str("floor", x), [[x - 10, -t, -h / 2 - e], [x + 10, t, -h / 2 + e]], [0, 0, 1], 0]],
        [for (z = zs) [str("spine", z), [[0.3, t - e, z - 8], [rail[0] / 2, t + e, z + 8]], [0, -1, 0], 0]],
        [for (x = [35, 75, 110]) [str("rail", x), [[x - 8, t - e, h / 2 - rail_h], [x + 8, t + e, h / 2]], [0, -1, 0], 0]],
        [for (i = [0, 1]) [str("hookrear", i), [[hx, t - e, zc[i][0]], [w / 2, t + e, zc[i][1]]], [0, -1, 0], 0]],
        [for (z = zs) [str("lip", z), [[-w / 2, fy - e, z - 8], [-w / 2 + lip_overlap, fy + e, z + 8]], [0, 1, 0], c]],
        [for (i = [0, 1]) [str("hookfront", i), [[hx, fy - e, zc[i][0]], [w / 2, fy + e, zc[i][1]]], [0, 1, 0], c]],
        // The roofs slope: the tablet's top edge meets the first 2 mm of each.
        [["roofleft", [[-w / 2, -t, h / 2 + c - e], [-w / 2 + roof_len, -t + 2, h / 2 + c + 2 / tan(overhang) + e]], [0, 0, -1], c],
         ["roofright", [[right_roof_x(w), t - 2, h / 2 + c - e], [hx, t, h / 2 + c + 2 / tan(overhang) + e]], [0, 0, -1], c]],
        [for (i = [0, 1]) [str("stop", i), [[w / 2 - e, -t, zc[i][0] + 6], [w / 2 + e, t, zc[i][1] - 6]], [-1, 0, 0], 0]],
        [for (z = [-50, 0, 50]) [str("wall", z), [[stop_x(w) - e, -t, z - 8], [stop_x(w) + e, t, z + 8]], [1, 0, 0], release_travel + c]])]];

module assembly() {
    installed(height_mm, pitch_deg) {
        color("orange") { cradle_core(); detent_bump(tablet_w, tablet_h); }
        color("#2e2e30") { housing_fixed(); end_cap(); top_cover(); }
        color("peru") connector_insert(connector);
        color("sienna") connector_cover();
        color("red") connector_body(connector);
        tablet_pose(slide_mm, release_yaw_deg, pull_mm) color("dimgray") tablet_reference();
    }
    pitched(pitch_deg) at_pivot() color("gold") shoe();
    color("darkslategray") base();
}

// Candidate bed orientation: turn, then lift the lowest face to Z=0. Agree with the print service.
module on_bed(rot, lift) translate([0, 0, lift]) rotate(rot) children();
front_down = [90, 0, 0];      // -Y face on the bed
right_down = [0, 90, 0];      // +X face on the bed
left_down = [0, -90, 0];      // -X face on the bed

validate();
if (part == "reference") tablet_reference();
else if (part == "assembly") assembly();
// Floor down: rear contacts, insert seat and the rack print as walls; the detent tongue
// overhangs its slot, which is open to the bed so its support comes out from below. The
// roofs over the tablet need support.
else if (part == "cradle") on_bed([0, 0, 0], tablet_h / 2 + floor_t) cradle();
else if (part == "motion_sample") on_bed([0, 0, 0], sample_h / 2 + floor_t) cradle(sample_w, sample_h, false);
else if (part == "fit_sample") on_bed([0, 0, 0], -bay_z()[0]) fit_sample();
else if (part == "surrogate") on_bed(front_down, tablet_t / 2) tablet_envelope(sample_w, tablet_t, sample_h);
// Entry side down: pocket, plug hole and outlets print as vertical shafts and slots.
else if (part == "insert") on_bed(right_down, bay_x()[1]) connector_insert(connector);
else if (part == "cover") on_bed(right_down, bay_x()[1] + wall) connector_cover();
// Outer side down: front, top and the cover-side wall print as walls; the rounded edges at the
// bed and the boss tops need light support.
else if (part == "end_cap") on_bed(right_down, shell_x()) end_cap();
// Top face down: the skin lies on the bed, the front edge and the ribs rise from it as walls.
else if (part == "top_cover") on_bed([180, 0, 0], shell_z()[1]) top_cover();
// The fork alone is a trial piece for the joint; the dock's fork prints with the bridge.
else if (part == "fork") on_bed([0, 0, 0], -base_z()) { fork(); box(hub_x(), fork_foot, [base_z(), base_z() + 3]); }
// On a flat side: the rack and the face teeth print as walls.
else if (part == "shoe") on_bed(front_down, joint_w / 2) shoe();
// Rail coupon: the cradle's rail over the whole slot, on a piece of the floor, for the fork and shoe.
else if (part == "slide_sample") on_bed([0, 0, 0], tablet_h / 2 + floor_t)
    intersection() { cradle_core(); box(span(0, rail[0] / 2 + 3), [tablet_t / 2 - 1, 60], [-100, rail_z()[1] + 3]); }
// Underside down: girders, sockets, shelf and fork all rise from the bed without support.
else if (part == "bridge") on_bed([0, 0, 0], -base_z()) bridge();
else if (part == "tape_foot") tape_foot();
else if (part == "fea") { echo(str("FEA ", fea_data())); fea_body(); }
