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


if __name__ == "__main__":
    unittest.main()
