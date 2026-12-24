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

    # ---- Guides, stops, detent, removal ----
    def test_removal_path(self):
        for c in (9.5, 10, 10.5):
            self.assert_all_empty("removal", [{"cover_d": c, "stage": "slide"}, {"cover_d": c, "stage": "pull"}]
                                  + [{"cover_d": c, "stage": "swing", "fraction": f / 24} for f in range(25)])
        self.assert_all_blocked("removal", [{"stage": "pull", "swing": 3}])      # negative control

    def test_docked_tablet_is_held(self):
        # Every direction but left, which is the detent's job.
        self.assert_all_blocked("held", [{"side": s, "probe": p} for s in ("left", "right") for p in (0, 1, 4, 5)])
        self.assert_all_blocked("held", [{"side": "right", "probe": 2}])
        self.assert_all_empty("held", [{"side": s, "probe": 2, "by": 0} for s in ("left", "right")])      # touches nothing where it rests

    def test_captive_while_plugged(self):
        # Turned by 2 degrees or lifted by 2 mm at any slide up to 17, the tablet meets the corner tabs or the pads.
        self.assert_all_blocked("captive", [{"slide_at": s, "probe": p} for s in (0, 3.5, 7, 17) for p in (0, 1)])

    def test_located_before_the_plug(self):
        # 9.7 before the seat, 3 before the plug touches: the right end is already guided up, down, forward and back.
        # The cover has 1 of air behind it until the user adds the shims, hence 1.5 back.
        self.assert_all_blocked("held", [{"side": "right", "slide_at": 9.7, "by": b, "probe": p}
                                         for b, p in ((1, 0), (1, 1), (1, 4), (1.5, 5))])
        self.assert_rejected("the plug must be clear before the swing", travel=7)

    def test_crooked_entry(self):
        # Right half, swept from 20 to 17 of slide: the bare tablet 1 low, or tablet and cover 1 back, meets nothing blunt.
        # (1 low with the cover on, its soft edge may brush the floor.)
        self.assert_all_empty("crooked", [{"side": "right", "probe": 1}, {"side": "right", "probe": 5}])

    def test_openings(self):
        self.assert_all_empty("speakers", [{}])

    def test_detent(self):
        # Holds 4 N at 70 C (E 1500) and lets go by 7 N when cold (E 2000); the plug does the rest.
        self.assertGreaterEqual(self.value("detent_force", E=1500), 4)
        self.assertLessEqual(self.value("detent_force", E=2000), 7)
        self.assertLessEqual(self.value("detent_strain"), 0.012)
        self.assert_all_blocked("detent_engages", [{}])


if __name__ == "__main__":
    unittest.main()
