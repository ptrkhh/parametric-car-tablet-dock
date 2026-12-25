"""Geometry checks run through OpenSCAD in temporary directories.

Each render must finish without ERROR/WARNING diagnostics. A render either
produces a binary STL with at least one facet, or OpenSCAD's exact
empty-top-level diagnostic with no STL; anything else is a failure.
"""

import functools
import json
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import threading
import unittest
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
import grams  # noqa: E402

DOCK = ROOT / "cad" / "dock.scad"
CHECKS = ROOT / "tests" / "geometry_checks.scad"
EMPTY = "Current top level object is empty."
# Height and pitch extremes plus midpoints.
POSES = [(hh, pp) for hh in (0, 57.5, 115) for pp in (-15, 0, 15)]
# Foot (pitch, roll): neutral and the four corners; the other foot takes the opposite corner.
FOOT_COMBOS = [(0, 0), (15, 15), (-15, -15), (15, -15), (-15, 15)]
# Every printed piece, in its bed orientation: dock parts and fit/mechanism samples.
PRINTABLE = [{"part": p} for p in ("cradle", "top_cover", "clamp", "shoe", "bridge", "tape_foot", "slide_sample", "fork")]
# Sheet acrylic, and the tablet with its cover and pen, g; adapter and cables, g; stick-on steel weights on the shelf, g/cm3.
ACRYLIC, DOCKED, ADAPTER, WEIGHTS = 1.19e-3, 700, 40, 4.7


class RenderError(AssertionError):
    pass


def scad_value(value):
    if isinstance(value, bool):
        return "true" if value else "false"
    return json.dumps(value)


def workers():
    # A CGAL render can take several hundred MB; stay inside available memory, not just cores.
    try:
        with open("/proc/meminfo") as meminfo:
            avail_mb = next(int(line.split()[1]) for line in meminfo if line.startswith("MemAvailable")) // 1024
    except (OSError, StopIteration):
        avail_mb = 4000
    return max(1, min(os.cpu_count() or 1, avail_mb // 400))


# Renders running at once, also when tests/run.py runs several tests side by side.
SLOTS = threading.BoundedSemaphore(workers())


def openscad(path, defines):
    """Return (exit code, combined log, STL bytes or None)."""
    with tempfile.TemporaryDirectory() as tmp:
        out = Path(tmp) / "out.stl"
        cmd = ["openscad", "--hardwarnings", "--export-format", "binstl", "-o", str(out)]
        for key, value in defines.items():
            cmd += ["-D", f"{key}={scad_value(value)}"]
        with SLOTS:
            proc = subprocess.run(cmd + [str(path)], capture_output=True, text=True, timeout=900)
        stl = out.read_bytes() if out.exists() else None
    return proc.returncode, proc.stdout + proc.stderr, stl


def diagnostics(log):
    return [line for line in log.splitlines()
            if line.lstrip().startswith(("ERROR", "WARNING", "EXPORT-WARNING"))]


def facet_count(stl):
    if len(stl) < 84:
        raise RenderError(f"STL too short: {len(stl)} bytes")
    (count,) = struct.unpack_from("<I", stl, 80)
    if len(stl) != 84 + 50 * count:
        raise RenderError(f"STL size {len(stl)} does not match {count} facets")
    return count


def render_stl(path, **defines):
    """(facet count, STL bytes, log) of a clean render; 0 facets means an empty result."""
    rc, log, stl = openscad(path, defines)
    bad = diagnostics(log)
    if bad:
        raise RenderError(f"{path.name} {defines}: {bad[:5]}")
    if rc == 0 and stl is not None:
        count = facet_count(stl)
        if count > 0:
            return count, stl, log
    if rc == 1 and stl is None and EMPTY in log:
        return 0, None, log
    raise RenderError(f"{path.name} {defines}: exit {rc}\n{log[-2000:]}")


def render(path, **defines):
    return render_stl(path, **defines)[0]


def stl_bounds(stl):
    """([min x, y, z], [max x, y, z]) of a binary STL."""
    count = facet_count(stl)
    pts = [struct.unpack_from("<3f", stl, 84 + 50 * i + 12 + 12 * k) for i in range(count) for k in range(3)]
    return [min(p[a] for p in pts) for a in range(3)], [max(p[a] for p in pts) for a in range(3)]


def solid_count(stl):
    """Connected solids in a binary STL: shells with positive volume. Closed cavities (the hollow
    rail and girders) are shells with negative volume and do not count."""
    count = facet_count(stl)
    parent, volume = {}, {}

    def find(v):
        while parent.setdefault(v, v) != v:
            parent[v] = v = parent[parent[v]]
        return v

    facets = [[struct.unpack_from("<3f", stl, 84 + 50 * i + 12 + 12 * k) for k in range(3)] for i in range(count)]
    for a, b, c in facets:
        parent[find(b)] = parent[find(c)] = find(a)
    for a, b, c in facets:
        six = (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0]))
        volume[find(a)] = volume.get(find(a), 0) + six
    return sum(1 for v in volume.values() if v > 0)


def volume_centroid(stl):
    """(mm3, [x, y, z]) of a binary STL."""
    vol, first = 0, [0, 0, 0]
    for i in range(facet_count(stl)):
        a, b, c = [struct.unpack_from("<3f", stl, 84 + 50 * i + 12 + 12 * k) for k in range(3)]
        v = (a[0] * (b[1] * c[2] - b[2] * c[1]) - a[1] * (b[0] * c[2] - b[2] * c[0]) + a[2] * (b[0] * c[1] - b[1] * c[0])) / 6
        vol += v
        first = [f + v * (p + q + r) / 4 for f, p, q, r in zip(first, a, b, c)]
    return vol, [f / vol for f in first]


def parameter(name):
    """A number or list from parameters.scad."""
    text = (ROOT / "cad" / "parameters.scad").read_text()
    return json.loads(re.search(rf"^{name} = ([^;]*);", text, re.M).group(1))


@functools.cache
def sliced_once(part):
    return sliced(part)


def sliced(part):
    """Grams of one printed part without its supports."""
    with tempfile.TemporaryDirectory() as tmp:
        stl = Path(tmp) / f"{part}.stl"
        stl.write_bytes(render_stl(DOCK, part=part)[1])
        return grams.sliced_g(str(stl), grams.options(infill=100 if part == "tape_foot" else 15), [], tmp)      # the feet print solid


def dock_masses(height, pitch):
    """Name -> (g, centre of mass) of everything that stands on the pads but the weights."""
    parts = {"cradle": 1, "top_cover": 1, "clamp": 1, "shoe": 1, "bridge": 1, "feet": 3}

    def one(stage):
        vol, centre = volume_centroid(render_stl(CHECKS, check="mass", stage=stage, height=height, pitch=pitch)[1])
        mass = {"panels": vol * ACRYLIC, "tablet": DOCKED, "adapter": ADAPTER}.get(stage)
        if mass is None:
            mass = parts[stage] * sliced_once("tape_foot" if stage == "feet" else stage)
        return stage, (mass, centre)
    with ThreadPoolExecutor(max_workers=workers()) as pool:
        return dict(pool.map(one, [*parts, "panels", "tablet", "adapter"]))


def pad_forces(masses, feet):
    """What each of three pads carries (g, down is plus) under these (g, centre) pairs."""
    (x0, y0), (x1, y1), (x2, y2) = feet
    det = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
    out = [0, 0, 0]
    for m, c in masses:
        b = ((c[0] - x0) * (y2 - y0) - (x2 - x0) * (c[1] - y0)) / det
        r = ((x1 - x0) * (c[1] - y0) - (c[0] - x0) * (y1 - y0)) / det
        out = [o + m * f for o, f in zip(out, (1 - b - r, b, r))]
    return out


def shelf_capacity():
    return volume_centroid(render_stl(CHECKS, check="mass", stage="weights")[1])[0] / 1000 * WEIGHTS


def checks(name, variants, path=CHECKS):
    """Facet counts of one fixture rendered for each define dict, in parallel."""
    with ThreadPoolExecutor(max_workers=workers()) as pool:
        return list(pool.map(lambda d: render(path, check=name, **d), variants))


def scad_names(*paths):
    """Modules, functions and variables that the files define at top level."""
    return {n for p in paths for pair in re.findall(r"^(?:module|function)\s+(\w+)|^(\w+)\s*=", p.read_text(), re.M) for n in pair if n}


class RenderAsserts:
    fixture = CHECKS   # file whose `check` selects an intersection
    model = DOCK       # file that must reject bad parameters

    def assert_all_empty(self, name, variants):
        for variant, count in zip(variants, checks(name, variants, self.fixture)):
            self.assertEqual(count, 0, f"{name} {variant}: geometry intersects")

    def assert_all_blocked(self, name, variants):
        for variant, count in zip(variants, checks(name, variants, self.fixture)):
            self.assertGreater(count, 0, f"{name} {variant}: motion not blocked")

    def assert_rejected(self, message, **defines):
        rc, log, stl = openscad(self.model, defines)
        self.assertNotEqual(rc, 0, f"{defines} rendered successfully")
        self.assertIsNone(stl)
        self.assertIn(message, log)


class GeometryTest(RenderAsserts, unittest.TestCase):
    def test_runner_solid_fixture(self):
        self.assertGreater(render(CHECKS, check="runner_solid"), 0)

    def test_runner_empty_fixture(self):
        self.assertEqual(render(CHECKS, check="runner_empty"), 0)

    def test_fixture_does_not_shadow_cad(self):
        # The fixture includes dock.scad, so a same-named module, function or variable would
        # silently replace the CAD definition inside every check. Only `part` and `teeth` are overridden.
        cad = scad_names(*(ROOT / "cad" / f"{n}.scad" for n in ("dock", "cradle", "shapes", "parameters")))
        self.assertEqual(scad_names(CHECKS) & cad, {"part", "teeth"})

    def test_runner_broken_fixture(self):
        with tempfile.TemporaryDirectory() as tmp:
            broken = Path(tmp) / "broken.scad"
            broken.write_text("cube(1)\n")  # missing semicolon: parse error
            with self.assertRaises(RenderError):
                render(broken)
        with self.assertRaises(RenderError):
            render(CHECKS, check="no_such_check")

    def test_height_and_pitch_limits(self):
        cases = [("height_mm out of range", {"height_mm": -1}), ("height_mm out of range", {"height_mm": 117.5}),
                 ("height_mm must be a multiple of the rack pitch", {"height_mm": 3}),
                 ("pitch_deg out of range", {"pitch_deg": -20}), ("pitch_deg out of range", {"pitch_deg": 20}),
                 ("pitch_deg must be a multiple of pitch_step", {"pitch_deg": 7})]
        for message, defines in cases:
            with self.subTest(**defines):
                self.assert_rejected(message, **defines)
        # Every index from -15 to +15 meshes with axial play; 1 degree off an index locks.
        self.assert_all_empty("pitch_teeth_lock", [{"height": hh, "pitch": pp, "teeth": True} for hh in (0, 115)
                                                   for pp in range(-15, 16, 5)])
        self.assert_all_blocked("pitch_teeth_lock", [{"pitch": pp + d, "teeth": True} for pp in (-15, 0, 15) for d in (-1, 1)])
        # Every 2.5 mm height index meshes; half a pitch off, the shoe's ridges meet the rail's.
        self.assert_all_empty("height_rack_lock", [{"height": hh, "pitch": pp, "teeth": True} for hh in (0, 2.5, 57.5, 115) for pp in (-15, 15)])
        self.assert_all_blocked("height_rack_lock", [{"height": hh, "teeth": True} for hh in (1.25, 58.75, 113.75)])

    def test_rack_engagement(self):
        # The rail's rack side backs both ends of the shoe at zero and full height.
        self.assert_all_blocked("rack_engagement", [{"height": hh, "probe": p} for hh in (0, 115) for p in (0, 1)])
        self.assert_rejected("fork too short for the pivot height", tablet_bottom_z=-84)

    def test_tablet_below_pads(self):
        # At the lowest height the tablet reaches pad_drop below the tape faces at every pitch index.
        self.assert_all_blocked("tablet_below_pads", [{"pitch": pp} for pp in range(-15, 16, 5)])
        # Negative control: 69 mm higher, the screen-up extreme no longer reaches below the tape.
        self.assert_all_empty("tablet_below_pads", [{"pitch": 15, "tablet_bottom_z": -14}])

    def test_dashboard_nose_keepout(self):
        variants = [{"height": hh, "pitch": pp, "kind": "tee"} for hh, pp in POSES]
        self.assert_all_empty("dashboard_nose_keepout", variants)
        # Negative control: feet further forward put the swept cradle into the keep-out.
        self.assert_all_blocked("dashboard_nose_keepout", [{"pitch": -15, "foot_y": 110}])

    def test_mechanism_hidden_front(self):
        # Occupant view at the lowest height: fork, shoe and base hide behind the tablet and the front.
        self.assert_all_empty("mechanism_hidden_front", [{"pitch": pp} for pp in (-15, 0, 15)])
        # Negative controls: at full height the base shows below the front; a pivot 24 mm
        # higher puts the fork above the tablet's top edge.
        self.assert_all_blocked("mechanism_hidden_front", [{"height": 115}, {"pivot": [37.5, 80]}])

    def test_support_clear_of_dock_and_tablet(self):
        base = [{"height": hh, "pitch": pp} for hh, pp in POSES]
        variants = [dict(v, stage=s) for v in base for s in ("slide", "pull", "parts", "camera")]
        variants += [dict(v, stage="swing", fraction=i / 4) for v in base for i in range(5)]
        self.assert_all_empty("support_clear", variants)

    def test_cables_at_extremes(self):
        # Plugs 24 long with a 12 bend at both ends, then the way to the base: past clamp, struts and clip, clear of the support.
        self.assert_all_empty("cables_at_extremes", [{"height": h, "pitch": p, "kind": k} for h, p in POSES for k in ("tee", "big")])

    def test_every_pad_stays_pressed(self):
        # Without the rear support, tablet docked or out, with the weights this pose needs or the worst pose's, 30 g added as
        # the README says: no pad may hang on its tape.
        if not shutil.which(grams.SLICER):
            self.skipTest("no slicer")
        feet = [volume_centroid(render_stl(CHECKS, check="mass", stage="foot", foot_side=s)[1])[1][:2] for s in (-1, 1, 0)]
        at = volume_centroid(render_stl(CHECKS, check="mass", stage="weights")[1])[1]
        poses = {hp: dock_masses(*hp) for hp in ((0, 0), (115, -15), (115, 15))}
        need = {hp: -pad_forces(m.values(), feet)[2] / pad_forces([(1, at)], feet)[2] for hp, m in poses.items()}
        self.assertLessEqual(max(need.values()) + 30, shelf_capacity())
        for hp, masses in poses.items():
            for grams_on in (need[hp] + 30, max(need.values()) + 30):
                for out in ((), ("tablet",)):
                    with self.subTest(pose=hp, weights=round(grams_on), out=out):
                        load = [m for name, m in masses.items() if name not in out] + [(grams_on, at)]
                        self.assertGreater(min(pad_forces(load, feet)), 0)

    def test_support_fasteners_clear(self):
        variants = [{"height": hh, "pitch": pp} for hh, pp in POSES]
        self.assert_all_empty("support_fasteners_clear", variants)
        self.assert_all_empty("support_fasteners_bearing", [{"height": hh} for hh in (0, 115)])
        # One bolt size: a 10 mm cheek makes the fork wider than an M5 x 35 reaches.
        self.assert_rejected("too wide for the standard M5 bolt", cheek_t=[5, 10, 3])

    def test_support_parts_export(self):
        for name in ("fork", "shoe", "slide_sample"):
            with self.subTest(part=name):
                self.assertGreater(render(DOCK, part=name), 0)

    def test_two_axis_foot_adjustment(self):
        for defines in ({"foot_pitch": [16, 0, 0]}, {"foot_roll": [0, 0, -16]}):
            with self.subTest(**defines):
                self.assert_rejected("foot angles out of range", **defines)
        self.assert_rejected("take [left, right, rear]", foot_pitch=[0, 0])
        contact = [{"foot_side": s, "fpitch": p, "froll": r} for s in (-1, 1, 0) for p, r in FOOT_COMBOS]
        self.assert_all_empty("foot_contact", contact)
        self.assert_all_empty("foot_joints_clear", [{"fpitch": p, "froll": r} for p, r in FOOT_COMBOS])

    def test_curved_dashboard_breaks_flat_contact(self):
        # Tangency is not contact: a flat pad on a 250 mm radius leaves a gap at its ends.
        self.assert_all_blocked("curved_dashboard_gap", [{"foot_side": 1}])

    def test_foot_clamps_have_tool_access(self):
        self.assert_all_empty("foot_clamps_tool_access", [{"fpitch": p, "froll": r} for p, r in FOOT_COMBOS])
        self.assert_all_empty("foot_clamps_bearing", [{"fpitch": p, "froll": r} for p, r in FOOT_COMBOS[:2]])

    def test_weights_fit(self):
        # Weights filling the stated envelope clear the bridge and every tilted pad, and the
        # shelf plate lies under all of it.
        self.assert_all_empty("weights_fit", [{"fpitch": p, "froll": r} for p, r in FOOT_COMBOS] + [{"probe": 1}])
        # Negative control: weights 1 mm larger per face than the stated envelope meet the ribs.
        self.assert_all_blocked("weights_fit", [{"grow": 1}])
        # A tail too short would put the shelf over the front pads.
        self.assert_rejected("rear_reach too short", rear_reach=80)

    def test_base_clears_removal_envelope(self):
        base = [{"height": hh, "pitch": pp} for hh, pp in POSES]
        variants = [dict(v, stage=s) for v in base for s in ("slide", "pull")]
        variants += [dict(v, stage="swing", fraction=i / 3) for v in base for i in range(4)]
        # Height only lifts the cradle away from the base, so parts are checked at height 0.
        variants += [{"height": 0, "pitch": pp, "kind": k, "stage": "parts", "fpitch": p, "froll": r}
                     for pp in (-15, 0, 15) for (p, r), k in zip(FOOT_COMBOS, ("tee", "big", "thick", "thinnest", "long_neck"))]
        self.assert_all_empty("base_clear", variants)

    def test_base_parts_export(self):
        for name in ("bridge", "tape_foot"):
            with self.subTest(part=name):
                self.assertGreater(render(DOCK, part=name), 0)

    def printable_exports(self):
        with ThreadPoolExecutor(max_workers=workers()) as pool:
            return list(pool.map(lambda d: (d, render_stl(DOCK, **d)), PRINTABLE))

    def test_all_printable_parts_export(self):
        for defines, (count, stl, log) in self.printable_exports():
            with self.subTest(**defines):
                self.assertGreater(count, 0)
                self.assertEqual(solid_count(stl), 1, "not one connected solid")
                lo, hi = stl_bounds(stl)
                self.assertAlmostEqual(lo[2], 0, places=2, msg="not on the bed")

    def test_declared_build_volume(self):
        volume = parameter("build_volume")
        if min(volume) <= 0:
            self.skipTest("print service build volume unknown: part fit UNVERIFIED")
        for defines, (count, stl, log) in self.printable_exports():
            lo, hi = stl_bounds(stl)
            size = [b - a for a, b in zip(lo, hi)]
            with self.subTest(**defines, size=[round(s, 1) for s in size]):
                # The part may turn 90 degrees on the bed; its height is fixed by the orientation.
                fits_xy = all(s <= v for s, v in zip(sorted(size[:2]), sorted(volume[:2])))
                self.assertTrue(fits_xy and size[2] <= volume[2])

    def test_reference_compiles(self):
        self.assertGreater(render(DOCK, part="reference"), 0)
        self.assertGreater(render(DOCK, part="assembly"), 0)

    def test_invalid_dimensions_rejected(self):
        for name in ("tablet_w", "tablet_t", "tablet_h"):
            for bad in (0, -1):
                with self.subTest(name=name, value=bad):
                    self.assert_rejected("tablet dimensions must be positive", **{name: bad})

    def test_unknown_part_rejected(self):
        self.assert_rejected("unknown part", part="cradel")

    def test_unknown_adapter_rejected(self):
        self.assert_rejected("unknown adapter", adapter_kind="usb-a")


if __name__ == "__main__":
    unittest.main()
