#!/usr/bin/env python3
"""Stress and stiffness of the whole dock under the loads in docs/validation.md ("Structural analysis").

    <venv>/bin/python fea_dock.py [--height 0] [--pitch 0] [--mesh 3] [--envelope 0.2] [--weights 500] [--prop] [-D name=value ...]

Needs the packages listed in fea.py and OpenSCAD. Writes build/fea/h<height>p<pitch>/ and prints a table.

1. Exports part="fea": cradle, shoe, base and feet as one bonded solid, as if all four bolts were
   tight, in the given pose. The three pads' tape faces are fixed; with --prop so is the floor plate's
   rear edge at the two rear support blocks (required when the tablet hangs 20 mm or more below the pads).
2. The tablet is rigid and not bonded: it can only press on the cradle's contact faces (floor, rear
   contact, lip, hooks, roofs, stops). A first FEA run pushes each face with 1 N, which gives the
   cradle's compliance between faces. For every load case a small quadratic program then finds the
   face forces >= 0 that hold the tablet in equilibrium (least elastic energy, free gaps included).
3. A second FEA run applies those forces together with the dock's own inertia and the weights.

Limits: p99.5 von Mises against ALLOW (hot ABS across the layers, safety factor 2); the dock at rest
against CREEP. Joints are bonded, so bolt preload, tooth contact and tape are not analysed.
"""
import argparse
import json
import os
import re
import subprocess
import sys

import numpy as np
from scipy.optimize import minimize, nnls

import fea

ROOT = os.path.dirname(os.path.abspath(__file__))
MAT = {"E": 1500, "nu": 0.38, "density": 1.04}  # ABS near 70 C; printed ABS at room temperature is about 2000 MPa
ALLOW, CREEP = 5.0, 2.0                           # MPa: hot yield across layers about 10, safety factor 2; sustained load
PUSH, TAP = 20.0, 5.0                             # N: firm hand load on a screen corner; a tap, for the stiffness figure
GN = 9.81e-3                                      # N per gram at 1 g


def rot_x(deg):
    c, s = np.cos(np.radians(deg)), np.sin(np.radians(deg))
    return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])


def export(out, defines):
    stl = os.path.join(out, "fea.stl")
    cmd = ["openscad", "--hardwarnings", "--export-format", "binstl", "-o", stl, "-D", 'part="fea"']
    for d in defines:
        cmd += ["-D", d]
    log = subprocess.run(cmd + [os.path.join(ROOT, "cad", "dock.scad")], capture_output=True, text=True)
    data = re.search(r'ECHO: "FEA (.*)"$', log.stderr, re.M)
    if log.returncode or not data:
        sys.exit(log.stderr[-2000:])
    return stl, dict(json.loads(data.group(1)))


def contact(K, G, g0, wrench):
    """Face forces l >= 0 with G.T l + wrench = 0 minimising 1/2 l K l + g0 l; also the tablet's motion."""
    x0, miss = nnls(G.T, -wrench)
    if miss > 1e-6 * max(1, np.linalg.norm(wrench)):
        return None, None
    r = minimize(lambda l: 0.5 * l @ K @ l + g0 @ l, x0, jac=lambda l: K @ l + g0, method="SLSQP",
                 bounds=[(0, None)] * len(g0), options={"maxiter": 1000, "ftol": 1e-14},
                 constraints=[{"type": "eq", "fun": lambda l: G.T @ l + wrench, "jac": lambda l: G.T}])
    lam = np.where(r.x > 1e-6, r.x, 0)
    act = lam > 0
    q = np.linalg.lstsq(G[act], -(K @ lam + g0)[act], rcond=None)[0]  # tablet translation and rotation
    return lam, q


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("--height", type=float, default=0)
    ap.add_argument("--pitch", type=float, default=0)
    ap.add_argument("--mesh", type=float, default=3, help="target element edge, mm")
    ap.add_argument("--envelope", type=float, default=0.2, help="mesh surface tolerance, mm")
    ap.add_argument("--weights", type=float, default=500, help="grams on the shelf")
    ap.add_argument("-D", action="append", default=[], help="OpenSCAD override, e.g. -D 'rail=[14,1.2,3.5,0.8]'")
    ap.add_argument("--prop", action="store_true", help="add the rear support: the floor plate's rear edge held at two blocks")
    ap.add_argument("--tag", default="", help="suffix for the output directory, to keep variants apart")
    a = ap.parse_args()
    out = os.path.join(ROOT, "build", "fea", f"h{a.height:g}p{a.pitch:g}{a.tag}")
    os.makedirs(out, exist_ok=True)
    stl, d = export(out, [f"height_mm={a.height:g}", f"pitch_deg={a.pitch:g}", *a.D])

    # Cradle frame -> installed frame: x = R (xc + lift - piv) + piv.
    lift, pitch, py, pz = d["pose"]
    R, piv = rot_x(-pitch), np.array([0, py, pz])
    origin = R @ (np.array([0, 0, lift]) - piv) + piv
    M = np.eye(4)
    M[:3, :3], M[:3, 3] = R, origin
    w, _, h, tablet_g = d["tablet"]
    names = [p[0] for p in d["patches"]]
    boxes = [{"box": p[1], "frame": M.tolist()} for p in d["patches"]]
    nrm = np.array([p[2] for p in d["patches"]], float)                       # cradle frame
    ctr = np.array([np.mean(p[1], axis=0) for p in d["patches"]])             # cradle frame
    gap = np.array([p[3] for p in d["patches"]], float)
    n = len(names)
    base = {**MAT, "stl": stl, "mesh_size": a.mesh, "envelope": a.envelope,
            "fix": [[[x - rx - 1, y - ry - 1, -0.3], [x + rx + 1, y + ry + 1, 0.3]] for x, y, rx, ry in d["pads"]],
            "masses": {"weights": {"box": d["shelf"], "mass_g": a.weights},
                       "connector": {"box": {"box": d["bay"], "frame": M.tolist()}, "mass_g": 40}}}

    if a.prop:
        base["fix"] += [{"box": b, "frame": M.tolist()} for b in d["prop"]]

    # Pass 1: 1 N on each face, against the direction it pushes the tablet.
    unit = {**base, "probes": {nm: (R @ c + origin).tolist() for nm, c in zip(names, ctr)},
            "cases": {nm: {"loads": [{"box": b, "force": (-R @ v).tolist()}], "plot": False}
                      for nm, b, v in zip(names, boxes, nrm)}}
    r1 = fea.run(unit, out, out)
    U = np.array([[r1["cases"][j]["probes"][i]["u_mm"] for j in names] for i in names])   # U[i, j] = u at i for load j
    K = -np.einsum("ijk,ik->ij", U, nrm @ R.T)
    K = (K + K.T) / 2
    G = np.hstack([nrm, np.cross(ctr, nrm)])                                  # tablet frame = cradle frame

    # Load cases: inertia in g (installed frame), hand force and its point (cradle frame), limit, free gaps.
    W = tablet_g * GN
    cases = {"rest 1 g": ([0, 0, -1], None, None, CREEP), "bump 4 g": ([0, 0, -4], None, None, ALLOW),
             "brake 1 g": ([0, 1, -1], None, None, ALLOW), "accelerate 1 g": ([0, -1, -1], None, None, ALLOW),
             "corner 1 g left": ([-1, 0, -1], None, None, ALLOW), "corner 1 g right": ([1, 0, -1], None, None, ALLOW)}
    corners = {"top left": (-1, 1), "top right": (1, 1), "bottom left": (-1, -1), "bottom right": (1, -1)}
    for cn, (sx, sz) in corners.items():
        pt = np.array([sx * w / 2, 0, sz * h / 2])
        cases[f"push {cn}"] = ([0, 0, -1], [0, PUSH, 0], pt, ALLOW)
        cases[f"pull {cn}"] = ([0, 0, -1], [0, -PUSH, 0], pt, ALLOW)
    cases["press down top left"] = ([0, 0, -1], [0, 0, -PUSH], np.array([-w / 2, 0, h / 2]), ALLOW)
    cases["press down top right"] = ([0, 0, -1], [0, 0, -PUSH], np.array([w / 2, 0, h / 2]), ALLOW)
    cases["slide left"] = ([0, 0, -1], [-PUSH, 0, 0], np.array([w / 2, 0, 0]), ALLOW)
    cases["slide right"] = ([0, 0, -1], [PUSH, 0, 0], np.array([-w / 2, 0, 0]), ALLOW)

    def solve(acc, force, pt, gaps):
        fw = R.T @ (np.array(acc, float) * W)                                 # tablet inertia, cradle frame
        wrench = np.concatenate([fw, [0, 0, 0]])
        if force is not None:
            wrench += np.concatenate([force, np.cross(pt, force)])
        # A leftward load first slides the tablet to the left wall; analyse it there.
        g0 = np.where((nrm[:, 0] > 0) & (wrench[0] < 0), 0, gap) if gaps else np.zeros(n)
        return contact(K, G, g0, wrench)

    final, skipped = {**base, "cases": {}}, []
    final["regions"] = regions(d, M)
    for cn, (acc, force, pt, _) in cases.items():
        lam, q = solve(acc, force, pt, True)
        if lam is None:
            skipped.append(cn)
            continue
        final["cases"][cn] = {"accel": acc, "loads": [{"box": boxes[i], "force": (-lam[i] * (R @ nrm[i])).tolist()}
                                                      for i in np.flatnonzero(lam)]}
        cases[cn] += (lam, q)
    r2 = fea.run(final, out, out)

    print(f"\npose: height {a.height:g} mm, pitch {a.pitch:g} deg; {r2['tets']} tets, {r2['dofs']} dofs, "
          f"dock {r2['mass_g']:.0f} g solid; weights {a.weights:g} g; limit {ALLOW} MPa ({CREEP} MPa at rest)")
    regs = list(final["regions"])
    print(f"{'case':<22}{'limit':>6}{'worst':>7}  " + "".join(f"{x:>10}" for x in regs) + "   main contacts (N)")
    worst = 0
    for cn, res in r2["cases"].items():
        lim, lam = cases[cn][3], cases[cn][4]
        p = [res["regions"][x]["vm_p995"] for x in regs]
        worst = max(worst, max(p) / lim)
        top = ", ".join(f"{names[i]} {lam[i]:.0f}" for i in np.argsort(-lam)[:4] if lam[i] >= 0.5)
        print(f"{cn:<22}{lim:>6.1f}{max(p) / lim:>6.0%}   " + "".join(f"{x:>10.2f}" for x in p) + "   " + top)
    for cn in skipped:
        print(f"{cn:<22} no set of contact faces can hold the tablet against this load")
    print(f"\nhighest stress / limit: {worst:.0%} (p99.5 von Mises per region, MPa)")
    print(f"\ntap of {TAP:g} N on a screen corner, tablet seated (gaps closed): movement of that corner, mm")
    for cn, (sx, sz) in corners.items():
        pt = np.array([sx * w / 2, 0, sz * h / 2])
        lam, q = solve([0, 0, 0], [0, TAP, 0], pt, False)
        print(f"  {cn:<14}" + ("no equilibrium" if lam is None else f"{np.linalg.norm(q[:3] + np.cross(q[3:], pt)):.2f}"))
    rnd = lambda x: np.round(np.asarray(x, float), 2).tolist()
    json.dump({cn: {"faces_N": dict(zip(names, rnd(v[4]))), "max_disp_mm": rnd(r2["cases"][cn]["max_disp_mm"]),
                    "max_disp_at": rnd(r2["cases"][cn]["max_disp_at"]),      # installed frame, like the peaks below
                    "peaks": {x: [rnd(g["vm_p995"]), rnd(g["vm_max_at"])] for x, g in r2["cases"][cn]["regions"].items()}}
               for cn, v in cases.items() if len(v) > 4}, open(os.path.join(out, "contacts.json"), "w"), indent=1)


def regions(d, M):
    """Reporting regions; cradle parts in the cradle frame, the base in the installed frame."""
    cr = lambda lo, hi: {"box": [lo, hi], "frame": M.tolist()}
    w, t, h, _ = d["tablet"]
    y0, top, r = d["base"]                           # hub front, hub top, head radius
    return {"rail": cr([-7.05, t / 2 - 0.1, -h / 2 - 7], [7.05, 60, h / 2 + 1]),
            "floor": cr([-200, -20, -h / 2 - 7], [200, 60, -h / 2 + 0.05]),
            "left end": cr([-200, -20, -h / 2 + 0.05], [-w / 2 + 6, 60, h / 2 + 10]),
            "right end": cr([w / 2 - 8, -20, -h / 2 + 0.05], [200, 60, h / 2 + 10]),
            "brace": cr([8.5, t / 2 - 0.1, 42], [w / 2 - 8, 60, h / 2 + 1]),
            "joint": [[-14, d["pose"][2] - r - 2, d["pose"][3] - r - 2], [22, 105, d["pose"][3] + r + 2]],   # fork, shoe, clamped rail
            "base": [[-200, y0, 10], [400, 400, top + 0.5]],
            "feet": [[-200, -100, -1], [400, 400, 10]]}


if __name__ == "__main__":
    main()
