"""Checks of the v2 cradle alone: tablet with its cover, acrylic front, guides, adapter bay and back."""

import re
import unittest

from test_geometry import ROOT, RenderAsserts, render_stl, scad_names, stl_bounds

CAD = ROOT / "cad"
CHECKS2 = ROOT / "tests" / "cradle_checks.scad"


class CradleTest(RenderAsserts, unittest.TestCase):
    fixture = model = CHECKS2

    def size(self, check, **defines):
        """X and Z extents of what a check draws."""
        lo, hi = stl_bounds(render_stl(CHECKS2, check=check, **defines)[1])
        return round(hi[0] - lo[0], 2), round(hi[2] - lo[2], 2)

    def outline_size(self, side):
        return self.size("panel", side=side)

    def value(self, name, **defines):
        """A number the fixture echoes."""
        log = render_stl(CHECKS2, check="values", **defines)[2]
        return float(re.search(rf'ECHO: "{name}", (\S+)', log).group(1))

    def test_fixture_does_not_shadow_cad(self):
        cad = scad_names(CAD / "cradle.scad", CAD / "shapes.scad", CAD / "parameters.scad")
        self.assertEqual(scad_names(CHECKS2) & cad, set())

    def test_docked_size(self):
        # The keys stand 0.8 above the tablet, below the cover's edge.
        lo, hi = stl_bounds(render_stl(CHECKS2, check="docked")[1])
        self.assertEqual([round(v, 2) for v in lo], [-128.4, -3.15, -84.15])
        self.assertEqual([round(v, 2) for v in hi], [128.4, 18.85, 84.15])

    def test_removal_pose_leaves_to_the_front_right(self):
        lo, hi = stl_bounds(render_stl(CHECKS2, check="removed", fraction=1)[1])
        self.assertGreater(lo[0], 155.9)      # past the dock's right side
        self.assertLess(lo[1], -40)           # right end toward the occupant

    # ---- Acrylic panels, front, top cover ----
    def test_panel_sizes(self):
        self.assertEqual(self.outline_size("left"), (31.7, 168.7))
        self.assertEqual(self.outline_size("right"), (44.7, 168.7))
        self.assert_rejected("inside corners of the acrylic need a radius of 3", tab_r=2)

    def test_front_size(self):
        self.assertEqual(self.size("front"), (311.8, 173.3))

    def test_panels_fit_and_slide_in(self):
        self.assert_all_empty("panels_clear", [{}])
        self.assert_all_empty("panels_slide_in", [{"fraction": f / 12} for f in range(1, 13)])

    def test_panels_held(self):
        self.assert_all_blocked("panel_held", [{"side": s, "probe": p} for s in ("left", "right") for p in range(6)])

    def test_other_sheet_thickness(self):
        for t in (1.8, 2.4):
            self.assert_all_empty("panels_clear", [{"acrylic_t": t}])
            self.assert_all_empty("panels_slide_in", [{"acrylic_t": t, "fraction": 0.5}])
            self.assert_all_blocked("panel_held", [{"acrylic_t": t, "side": "right", "probe": 4}])

    def test_top_cover(self):
        self.assert_all_empty("top_goes_on", [{"fraction": f / 8} for f in range(9)])
        self.assert_all_blocked("top_held", [{"side": s, "probe": p} for s in ("left", "right") for p in range(6)])
        # The guide tab's push is not left to the clips: forward stays blocked without barbs.
        self.assert_all_blocked("top_held", [{"side": s, "probe": 4, "barbs": False} for s in ("left", "right")])
        # Negative control: only the barbs stop it lifting.
        self.assert_all_empty("top_held", [{"side": s, "probe": 0, "barbs": False} for s in ("left", "right")])
        # The load includes the factor of two, so the limit is 10 MPa.
        self.assertLessEqual(self.value("top_snap_stress"), 10)
        self.assertLessEqual(self.value("top_snap_strain"), 0.01)

    def test_front_level_with_glass(self):
        self.assert_all_empty("level_front", [{}])
        self.assert_all_empty("rim_front", [{"probe": 0}])
        self.assert_all_blocked("rim_front", [{"probe": 1}])

    def test_views_and_keys_open(self):
        self.assert_all_empty("camera_view", [{}])
        self.assert_all_empty("key_access", [{}])


if __name__ == "__main__":
    unittest.main()
