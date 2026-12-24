// What is not a part of the dock: the acrylic outlines (2D, for the laser), chosen by `piece`.
include <cradle.scad>
piece = "panels";
validate_cradle();

if (piece == "panels") {
    translate([-5, 0]) panel_2d("left");
    translate([-tablet_w / 2 + overlap[0] - (tablet_w / 2 - overlap[2]), 0]) panel_2d("right");
}
else assert(false, str("unknown piece: ", piece));
