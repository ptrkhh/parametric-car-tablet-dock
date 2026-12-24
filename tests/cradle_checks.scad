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
pull_out = 320;   // mm, takes the tablet clear of the dock

validate_cradle();

if (check == "docked") docked();
else if (check == "removed") removal(travel, swing, fraction * pull_out) docked();
else assert(false, str("unknown check: ", check));
