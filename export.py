"""Regenerate build/prototype/: every printable STL, the acrylic panels (DXF for the laser, PDF at 1:1), previews and manifest.json.

Run from the repository root with `python3 export.py` (WSL; previews need xvfb-run).
Each STL must render without diagnostics, form one connected solid and rest on Z=0,
the same gates as test_all_printable_parts_export. build/ is git-ignored.
"""
import hashlib
import json
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parent
sys.path.insert(0, str(ROOT / "tests"))
from test_geometry import DOCK, PRINTABLE, parameter, render_stl, solid_count, stl_bounds, workers  # noqa: E402

OUT = ROOT / "build" / "prototype"
PIECES = ROOT / "cad" / "pieces.scad"
SOURCES = ["README.md", *(f"cad/{n}.scad" for n in ("dock", "cradle", "pieces", "shapes", "parameters")), "tests/geometry_checks.scad", "tests/cradle_checks.scad",
           "tests/test_geometry.py", "tests/test_cradle.py", "docs/measurements.md", "docs/validation.md", "docs/test-pieces.md", "grams.py", "fea.py", "fea_dock.py"]
# name, OpenSCAD eye and centre, overrides. docs/images/ holds copies of these.
VIEWS = [
    ("front", "0,-700,60,0,0,0", {}),
    ("iso", "330,-560,400,20,50,10", {}),
    ("rear", "460,640,520,0,85,5", {}),
    ("adapter", "300,300,170,95,10,-20", {}),
    ("low-down", "600,-190,110,0,115,0", {"pitch_deg": -15}),
    ("high-up", "820,-260,190,0,115,85", {"height_mm": 115, "pitch_deg": 15}),
    ("removal-1", "260,-600,430,20,50,25", {"slide_mm": 23}),
    ("removal-2", "260,-600,430,20,50,25", {"slide_mm": 23, "release_yaw_deg": 7.5}),
    ("removal-3", "300,-680,480,60,40,10", {"slide_mm": 23, "release_yaw_deg": 7.5, "pull_mm": 150}),
    ("feet-angles", "560,780,330,0,95,5", {"foot_roll": [15, -15, 10.6], "foot_pitch": [-15, 15, -10.6]}),
]


def build(defines):
    name = defines["part"]
    count, stl, log = render_stl(DOCK, **defines)
    assert count and stl, f"{name}: empty render"
    lo, hi = stl_bounds(stl)
    assert abs(lo[2]) < 0.01, f"{name}: not on the bed, min Z {lo[2]}"
    assert solid_count(stl) == 1, f"{name}: not one connected solid"
    (OUT / f"{name}.stl").write_bytes(stl)
    return {"file": f"{name}.stl", "overrides": defines, "sha256": hashlib.sha256(stl).hexdigest(),
            "bounds_mm": [lo, hi], "size_mm": [round(b - a, 3) for a, b in zip(lo, hi)]}


def panels(kind):
    path = OUT / f"panels.{kind}"
    run = subprocess.run(["openscad", "--hardwarnings", "-D", 'piece="panels"', "-o", str(path), str(PIECES)], capture_output=True, text=True)
    assert run.returncode == 0 and "WARNING" not in run.stderr, run.stderr
    return {"file": path.name, "sha256": hashlib.sha256(path.read_bytes()).hexdigest()}


def view(name, camera, defines):
    path = OUT / f"{name}.png"
    cmd = ["xvfb-run", "-a", "openscad", "--hardwarnings", "-o", str(path), f"--camera={camera}",
           "--projection=o", "--imgsize=1200,850"]
    for key, value in defines.items():
        cmd += ["-D", f"{key}={json.dumps(value)}"]
    run = subprocess.run(cmd + [str(DOCK)], capture_output=True, text=True, timeout=300)
    log = run.stdout + run.stderr
    assert run.returncode == 0 and "WARNING" not in log and "ERROR" not in log, f"{name}: {log}"
    return {"file": path.name, "overrides": {"part": "assembly", **defines}, "camera": camera,
            "sha256": hashlib.sha256(path.read_bytes()).hexdigest()}


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    with ThreadPoolExecutor(max_workers=workers()) as pool:
        stls = list(pool.map(build, PRINTABLE))
        pngs = list(pool.map(lambda v: view(*v), VIEWS))
    for a in stls:
        print(a["file"], a["size_mm"])
    sheets = [panels(k) for k in ("dxf", "pdf")]
    volume = parameter("build_volume")
    git = lambda *a: subprocess.check_output(["git", *a], cwd=ROOT, text=True).strip()
    cad = subprocess.run(["openscad", "--version"], capture_output=True, text=True)
    manifest = {
        # ponytail: no revision when the tree is dirty; the hashes below still identify the sources.
        "source_revision": None if git("status", "--porcelain") else git("rev-parse", "HEAD"),
        "created_utc": datetime.now(timezone.utc).isoformat(),
        "cad_version": (cad.stdout + cad.stderr).strip(),
        "qualification": "Geometric prototype only; physical and print-service gates unrun.",
        "units": "mm",
        "defaults": "cad/parameters.scad",
        "build_volume_mm": volume if min(volume) > 0 else None,
        "source_hashes": {n: hashlib.sha256((ROOT / n).read_bytes()).hexdigest() for n in SOURCES},
        "artifacts": stls + sheets + pngs,
    }
    (OUT / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")
    print(f"Exported {len(stls)} STLs, the panels and {len(pngs)} views to {OUT.relative_to(ROOT)}.")


if __name__ == "__main__":
    main()
