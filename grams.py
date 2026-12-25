#!/usr/bin/env python3
"""Sliced filament weight of STLs, split into model and support material.

    python3 grams.py [--infill 15] [--perimeters 4] a.stl [b.stl ...]

Runs a real slicer headless (PrusaSlicer CLI) twice per STL, without and with supports, and
reads `total filament used [g]` from the G-code; support g = difference. Settings: 0.4 mm
nozzle, 0.2 mm layers, 4 perimeters, 4 top / 4 bottom solid layers, 15 % gyroid infill,
supports wherever an overhang passes 45 deg (bridges unsupported; --plate-only: from the bed only), ABS 1.04 g/cm3, 1.75 mm filament, no
skirt/brim, STL orientation kept, bed 350 x 350 x 300 mm. "solid" = STL volume x density.

Slicer: PrusaSlicer, found through the environment variable SLICER (default: prusa-slicer on the PATH). The figures in
docs/validation.md are from Debian's 2.5.0. A newer one, without root:
    curl -LO https://github.com/prusa3d/PrusaSlicer/releases/download/version_2.8.1/PrusaSlicer-2.8.1%2Blinux-x64-older-distros-GTK3-202409181354.AppImage
    chmod +x PrusaSlicer*.AppImage && ./PrusaSlicer*.AppImage --appimage-extract   # no FUSE
    # the binary links libwebkit2gtk-4.0 / libjavascriptcoregtk-4.0, absent here and never
    # called by the CLI; two empty stub libraries next to the binary satisfy the loader:
    echo > stub.c
    for n in libwebkit2gtk-4.0.so.37 libjavascriptcoregtk-4.0.so.18; do
        gcc -shared -Wl,-soname,$n -o squashfs-root/usr/bin/bin/$n stub.c; done
SLICER must then point at squashfs-root/usr/bin/prusa-slicer (the wrapper that sets LD_LIBRARY_PATH).
"""
import argparse
import os
import re
import shutil
import subprocess
import sys
import tempfile
from concurrent.futures import ThreadPoolExecutor

SLICER = os.environ.get("SLICER", "prusa-slicer")
DENSITY = 1.04
SETTINGS = {
    "nozzle-diameter": 0.4, "layer-height": 0.2, "first-layer-height": 0.2, "filament-diameter": 1.75,
    "filament-density": DENSITY, "top-solid-layers": 4, "bottom-solid-layers": 4,
    "top-solid-min-thickness": 0, "bottom-solid-min-thickness": 0,
    "support-material-threshold": 45, "skirts": 0, "brim-width": 0,
    "bed-shape": "0x0,350x0,350x350,0x350", "max-print-height": 300, "center": "175,175",
}


def run(*args):
    p = subprocess.run([SLICER, *map(str, args)], capture_output=True, text=True)
    if p.returncode:
        sys.exit(f"slicer failed ({p.returncode}): {' '.join(map(str, args))}\n{p.stdout}{p.stderr}")
    return p.stdout


def sliced_g(stl, opts, supports, tmp):
    out = os.path.join(tmp, f"{os.path.basename(stl)}.{int(bool(supports))}.gcode")
    extra = ["--support-material", *supports] if supports else []
    run("--export-gcode", *opts, *extra, "-o", out, stl)
    with open(out) as f:
        return float(re.search(r"^; total filament used \[g\] = ([\d.]+)", f.read(), re.M).group(1))


def options(infill=15, perimeters=4):
    return [f"--{k}={v}" for k, v in SETTINGS.items()] + [
        f"--fill-density={infill}%", f"--perimeters={perimeters}",
        "--fill-pattern=" + ("rectilinear" if infill >= 100 else "gyroid")]  # gyroid is rejected at 100 %


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("stl", nargs="+")
    ap.add_argument("--infill", type=float, default=15, help="percent (default 15)")
    ap.add_argument("--perimeters", type=int, default=4)
    ap.add_argument("--plate-only", action="store_true", help="supports from the build plate only, none standing on the part")
    a = ap.parse_args()
    if not shutil.which(SLICER):
        sys.exit(f"slicer not found: {SLICER}; set SLICER (see docstring)")
    opts = options(a.infill, a.perimeters)
    print(f"{'stl':<28}{'solid g':>10}{'model g':>10}{'support g':>11}")
    with tempfile.TemporaryDirectory() as tmp, ThreadPoolExecutor(2) as ex:
        for stl in a.stl:
            solid = float(re.search(r"^volume = ([\d.]+)", run("--info", stl), re.M).group(1)) / 1000 * DENSITY
            plate = ["--support-material-buildplate-only"] if a.plate_only else ["--dont-support-bridges"]
            model, both = ex.map(lambda s: sliced_g(stl, opts, s, tmp), ([], plate))
            print(f"{os.path.basename(stl):<28}{solid:>10.1f}{model:>10.1f}{both - model:>11.1f}")


if __name__ == "__main__":
    main()
