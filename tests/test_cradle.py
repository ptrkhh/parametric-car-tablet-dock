"""Checks of the v2 cradle alone: tablet with its cover, acrylic front, guides, adapter bay and back."""

import re
import subprocess
import tempfile
import unittest
from pathlib import Path

from test_geometry import ROOT, RenderAsserts, render_stl, scad_names, solid_count, stl_bounds

CAD = ROOT / "cad"
CHECKS2 = ROOT / "tests" / "cradle_checks.scad"
ADAPTERS = ("thinnest", "thin", "tee", "big", "thick", "long_neck")      # as in parameters.scad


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
        self.assertEqual(scad_names(CHECKS2) & cad, {"teeth"})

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
        self.assertEqual(self.outline_size("left"), (42.7, 168.7))
        self.assertEqual(self.outline_size("right"), (42.7, 168.7))
        self.assert_all_empty("mirrored", [{"side": s} for s in ("left", "right")])
        self.assert_rejected("inside corners of the acrylic need a radius of 3", tab_r=2)

    def test_picture_stays_visible(self):
        # Seen from 40 degrees to any side past the panels' front edge, 2.3 before the glass.
        self.assert_all_empty("picture", [{"by": 2.3 * 0.84}])
        self.assert_all_blocked("picture", [{"by": 5}])      # negative control

    def test_curve_runs_into_the_printed_edge(self):
        # No lip in sight: the panels' last 2, up to X 113, show by less than 1.5 below the printed edge.
        self.assert_all_empty("tip", [{"by": 1.5}])
        self.assert_all_blocked("tip", [{"by": 1}])          # negative control

    def test_front_size(self):
        self.assertEqual(self.size("front"), (311.8, 173.3))
        self.assert_all_empty("outside", [{}])       # nothing sticks out past the rounded corners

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
        # With the widest and the thickest adapter in its clamp and strap.
        self.assert_all_empty("removal", [{"probe": 1, "kind": k, **v} for k in ("big", "thick")
                                          for v in ({"stage": "slide"}, {"stage": "pull"}, *({"stage": "swing", "fraction": f / 4} for f in range(5)))])
        self.assert_all_empty("removal", [{"stage": "pull", "swing": 6.1}])      # the hand need not find the angle: 6.1 to 7.5 will do
        self.assert_all_blocked("removal", [{"stage": "pull", "swing": 3}])      # negative control

    def test_docked_tablet_is_held(self):
        # Every direction but left, which is the detent's job.
        self.assert_all_blocked("held", [{"side": s, "probe": p} for s in ("left", "right") for p in (0, 1, 4, 5)])
        self.assert_all_blocked("held", [{"side": "right", "probe": 2}])
        self.assert_all_empty("held", [{"side": s, "probe": 2, "by": 0} for s in ("left", "right")])      # touches nothing where it rests

    def test_captive_while_plugged(self):
        # Turned by 2 degrees or lifted by 2 mm, the tablet meets the panels' corners or the pads, until well after the plug is out.
        self.assert_all_blocked("captive", [{"slide_at": s, "probe": p} for s in (0, 3.5, 7, 12) for p in (0, 1)])

    def test_located_before_the_plug(self):
        # 8.6 before the seat, 1.9 before the plug touches: the right end is already guided up, down, forward and back.
        # The cover has 1 of air behind it until the user adds the shims, hence 1.5 back.
        self.assert_all_blocked("held", [{"side": "right", "slide_at": 8.6, "by": b, "probe": p}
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
        self.assert_all_empty("detent_free", [{}])       # nothing but its root touches the tongue

    # ---- Adapter bay and clamp ----
    def each_adapter(self, **more):
        return [{"kind": a, **more} for a in ADAPTERS]

    def test_adapter_goes_in_from_behind(self):
        # Adapter strapped to its clamp, swept 60 straight in, the tablet slid to the left; then in its seat against the docked tablet and cover.
        self.assert_all_empty("adapter_in", self.each_adapter())
        self.assert_all_empty("adapter_docked", self.each_adapter())

    def test_cables_have_room(self):
        self.assert_all_empty("cables_clear", self.each_adapter())

    def test_clamp_reaches_every_adapter(self):
        # Set clamp with print, panels, docked tablet, adapter and cables; its bolt, nut, washers and key likewise.
        self.assert_all_empty("clamp_clear", self.each_adapter())
        self.assert_all_empty("clamp_bolt_clear", self.each_adapter())
        self.assert_all_blocked("clamp_bolt_bears", self.each_adapter(probe=0) + self.each_adapter(probe=1))   # under the head, at the nut

    def test_clamp_nut_goes_in_and_holds(self):
        # No spanner reaches the nut: it and the washer slide in from the shelf's free end, and the slot keeps the nut from turning.
        self.assert_all_empty("clamp_nut_way", self.each_adapter(probe=0) + self.each_adapter(probe=1))
        self.assert_all_blocked("clamp_nut_turns", self.each_adapter(by=0.3) + self.each_adapter(by=-0.3))

    def test_adapter_held(self):
        # 1.5 right and 1.5 back meet the clamp. Left and forward, the strap round body and clamp holds; it needs room.
        self.assert_all_blocked("adapter_held", self.each_adapter(probe=2, by=1.5) + self.each_adapter(probe=5, by=1.5))
        self.assert_all_empty("strap_clear", self.each_adapter())
        self.assert_all_blocked("strap_clear", [{"sizes": [17, 9, 50, 0, 2.5]}])      # negative control: too thick in front

    def test_right_stop_prints_without_support(self):
        # The upper stop hangs from the top cover; the body has nothing in the air beside the tablet there.
        self.assert_all_empty("bay_open", [{}])

    # ---- Back ----
    def test_rear_contacts(self):
        # 1.5 back, the docked tablet's cover meets print below and above the hinge, at the top right and at both lower ends.
        self.assert_all_blocked("rear_contact", [{"probe": p} for p in range(5)])

    def test_hinge_and_pen_clear(self):
        self.assert_all_empty("hinge_pen", [{}])

    def test_rear_camera_view(self):
        self.assert_all_empty("rear_camera", [{}])

    def test_top_cover_ties_to_the_rail(self):
        # The top cover's plate carries the upper corners' push and pull to the rail.
        self.assert_all_blocked("top_at_rail", [{"probe": p, "by": 0.4} for p in (2, 3, 4, 5)])

    def test_cradle_is_one_solid(self):
        stl = render_stl(CHECKS2, check="cradle", teeth=True)[1]
        self.assertEqual(solid_count(stl), 1)
        self.assertEqual([round(v, 2) for v in (stl_bounds(stl)[0][2], stl_bounds(stl)[1][2])], [-86.65, 85.15])

    # ---- Test pieces ----
    def test_samples_export(self):
        for piece in ("usb_sample", "left_sample", "left_sample_top", "clamp"):
            stl = render_stl(CAD / "pieces.scad", piece=piece)[1]
            self.assertEqual(solid_count(stl), 1, piece)
            self.assertAlmostEqual(stl_bounds(stl)[0][2], 0, 2, piece)
        with tempfile.TemporaryDirectory() as tmp:
            for kind, magic in (("dxf", b"  0"), ("pdf", b"%PDF")):
                out = Path(tmp) / f"panels.{kind}"
                run = subprocess.run(["openscad", "--hardwarnings", "-D", 'piece="sample_panels"', "-o", out, CAD / "pieces.scad"], capture_output=True, text=True)
                self.assertEqual(run.returncode, 0, run.stderr)
                self.assertTrue(out.read_bytes().startswith(magic), kind)
            # OpenSCAD puts the origin in the middle of the PDF's A4 page: both outlines must fit on it.
            pairs = re.findall(r"^ *1([01])\n(-?[\d.]+)\n *2\1\n(-?[\d.]+)$", (Path(tmp) / "panels.dxf").read_text(), re.M)
            self.assertGreater(len(pairs), 50)
            self.assertLess(max(abs(float(x)) for _, x, _ in pairs), 100)
            self.assertLess(max(abs(float(y)) for _, _, y in pairs), 140)

    def test_usb_sample_takes_every_adapter(self):
        # Its lip leaves the way in, the cables, the bolt and the tablet free.
        self.assert_all_empty("sample_clear", self.each_adapter())


if __name__ == "__main__":
    unittest.main()
