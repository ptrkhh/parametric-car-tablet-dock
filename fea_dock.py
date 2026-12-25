#!/usr/bin/env python3
"""Stress and stiffness of the whole dock under the loads in docs/validation.md ("Structural analysis").

    <venv>/bin/python fea_dock.py [--height 0] [--pitch 0] [--mesh 3] [--envelope 0.2] [--weights 1590] [--prop] [--plots] [-D name=value ...]

Needs the packages listed in fea.py and OpenSCAD. Writes build/fea/h<height>p<pitch>/ and prints a table.

1. Exports part="fea": cradle, top cover, acrylic panels, clamp, shoe, base and feet as one bonded solid,
   as if all bolts were tight, in the given pose. The three pads' tape faces are fixed; with --prop so is the
   floor plate's two straight rear edges, where the rear support's blocks are stuck on (required when the tablet hangs 20 mm or more below the pads).
2. The tablet with its cover is rigid and not bonded: it can only press on the dock's contact faces (pads, rear
   contacts, back of the acrylic, stops). A first FEA run pushes each face with 1 N, which gives the
   dock's compliance between faces. For every load case a small quadratic program then finds the
   face forces >= 0 that hold the tablet in equilibrium (least elastic energy, free gaps included).
3. A second FEA run applies those forces together with the dock's own inertia and the weights.

Limits: p99.5 von Mises against ALLOW (hot ABS across the layers, safety factor 2); the dock at rest
against CREEP. The acrylic's limit is twice ALLOW. Thick or flat members print partly hollow; their regions carry a
factor for that. Joints are bonded, so bolt preload, tooth contact, snaps and tape are not analysed. The tablet's pull
to the left is taken by catch and plug while docked ("undock"), or by the slide stop at the end of its travel.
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
UNDOCK, CATCH, PLUG, BEZEL = 32.0, 7.0, 20.0, 10.0  # N: hand's pull to undock: catch, plug, and the rest as friction on the lower pads; push or pull on the right bezel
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
    ap.add_argument("--weights", type=float, default=1590, help="grams on the shelf")
    ap.add_argument("-D", action="append", default=[], help="OpenSCAD override, e.g. -D 'rail=[14,1.2,3.5,0.8]'")
    ap.add_argument("--energy", type=int, default=10, help="mesh quality to stop at; 100 meshes about four times faster")
    ap.add_argument("--plots", action="store_true", help="a picture of every load case; takes minutes")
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
    base = {**MAT, "stl": stl, "mesh_size": a.mesh, "envelope": a.envelope, "stop_energy": a.energy,
            "fix": [[[x - rx - 1, y - ry - 1, -0.3], [x + rx + 1, y + ry + 1, 0.3]] for x, y, rx, ry in d["pads"]],
            "masses": {**{f"weights {i}": {"box": b, "mass_g": a.weights / 2} for i, b in enumerate(d["shelf"])},
                       "adapter": {"box": {"box": d["strap"], "frame": M.tolist()}, "mass_g": 40}}}

    if a.prop:
        base["fix"] += [{"box": b, "frame": M.tolist()} for b in d["prop"]]

    # Pass 1: 1 N on each face, against the direction it pushes the tablet.
    unit = {**base, "probes": {nm: (R @ c + origin).tolist() for nm, c in zip(names, ctr)},
            "cases": {nm: {"loads": [{"box": b, "force": (-R @ v).tolist()}], "plot": False}
                      for nm, b, v in zip(names, boxes, nrm)}}
    # Loads that do not come through the tablet: name -> (where, force on the dock); cradle frame.
    extra = {"unplug": ("strap", [-PLUG, 0, 0]), "plug in": ("clamp", [PLUG, 0, 0]), "bezel pushed": ("bezel", [0, BEZEL, 0]),
             "bezel pulled": ("bezel", [0, -BEZEL, 0]), "undock": ("strap", [-PLUG, 0, 0])}
    ext = {nm: [{"box": {"box": d[where], "frame": M.tolist()}, "force": (R @ np.array(f, float)).tolist()}] for nm, (where, f) in extra.items()}
    rub = (CATCH + PLUG - UNDOCK) / 2
    ext["undock"] += [{"box": boxes[names.index(p)], "force": (R @ np.array([rub, 0, 0])).tolist()} for p in ("pad left", "pad right")]
    unit["cases"].update({"+" + nm: {"loads": ld, "plot": False} for nm, ld in ext.items()})
    r1 = fea.run(unit, out, out)
    moved = {nm: np.array([R.T @ r1["cases"]["+" + nm]["probes"][i]["u_mm"] for i in names]) for nm in ext}   # faces' own movement, cradle frame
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
    cases["slide left, end of travel"] = ([0, 0, -1], [-UNDOCK, 0, 0], np.array([w / 2, 0, 0]), ALLOW)
    cases["slide right"] = ([0, 0, -1], [PUSH, 0, 0], np.array([-w / 2, 0, 0]), ALLOW)
    cases["bounce 4 g"] = ([0, 0, 4], None, None, ALLOW)
    cases["tablet out, at rest"] = ([0, 0, -1], None, None, CREEP)
    cases["tablet out, 4 g"] = ([0, 0, -4], None, None, ALLOW)
    cases["undock"] = ([0, 0, -1], [-CATCH, 0, 0], np.array([w / 2, 0, 0]), ALLOW)      # plug and friction are in `ext`
    cases |= {nm: ([0, 0, -1], None, None, ALLOW) for nm in extra if nm != "undock"}
    closed = {"slide left, end of travel": "slide stop", "corner 1 g left": "catch", "undock": "catch"}      # what holds the tablet to the right

    def solve(acc, force, pt, gaps, nm=""):
        fw = R.T @ (np.array(acc, float) * W)                                 # tablet inertia, cradle frame
        wrench = np.concatenate([fw, [0, 0, 0]])
        if force is not None:
            wrench += np.concatenate([force, np.cross(pt, force)])
        g0 = np.where(nrm[:, 0] > 0, [0 if closed.get(nm, "none") in x else 99 for x in names], gap if gaps else 0)
        if nm in moved:
            g0 = g0 - np.einsum("ij,ij->i", moved[nm], nrm)
        lam, q = contact(K, G, g0, wrench)
        if lam is not None and np.abs(G.T @ lam + wrench)[:3].max() > 0.01 * np.linalg.norm(wrench[:3]):
            sys.exit(f"{nm}: contact forces do not add up to the load")
        return lam, q

    final, skipped = {**base, "cases": {}}, []
    final["regions"], hollow = regions(d, M)
    final["probes"] = {"bezel": (R @ np.mean(d["bezel"], axis=0) + origin).tolist()}
    for cn, (acc, force, pt, _) in cases.items():
        lam, q = solve(acc, force, pt, True, cn) if not cn.startswith("tablet out") else (np.zeros(n), np.zeros(6))
        if lam is None:
            skipped.append(cn)
            continue
        final["cases"][cn] = {"plot": a.plots, "accel": acc, "loads": [{"box": boxes[i], "force": (-lam[i] * (R @ nrm[i])).tolist()}
                                                      for i in np.flatnonzero(lam)] + ext.get(cn, [])}
        cases[cn] += (lam, q)
    r2 = fea.run(final, out, out)

    print(f"\npose: height {a.height:g} mm, pitch {a.pitch:g} deg; {r2['tets']} tets, {r2['dofs']} dofs, "
          f"dock {r2['mass_g']:.0f} g solid; weights {a.weights:g} g; limit {ALLOW} MPa ({CREEP} MPa at rest)")
    regs = list(final["regions"])
    print(f"{'case':<26}{'limit':>6}{'worst':>7}  " + "".join(f"{x:>9}" for x in regs) + "   main contacts (N)")
    worst = 0
    for cn, res in r2["cases"].items():
        lim, lam = cases[cn][3], cases[cn][4]
        p = [res["regions"][x]["vm_p995"] / hollow[x] for x in regs]
        worst = max(worst, max(p) / lim)
        top = ", ".join(f"{names[i]} {lam[i]:.0f}" for i in np.argsort(-lam)[:4] if lam[i] >= 0.5)
        print(f"{cn:<26}{lim:>6.1f}{max(p) / lim:>6.0%}   " + "".join(f"{x:>9.2f}" for x in p) + "   " + top)
    for cn in skipped:
        print(f"{cn:<26} no set of contact faces can hold the tablet against this load")
    print(f"\nhighest stress / limit: {worst:.0%} (p99.5 von Mises per region, MPa)")
    print(f"\ntap of {TAP:g} N on a screen corner, tablet seated (gaps closed): movement of that corner, mm")
    for cn, (sx, sz) in corners.items():
        pt = np.array([sx * w / 2, 0, sz * h / 2])
        lam, q = solve([0, 0, 0], [0, TAP, 0], pt, False)
        print(f"  {cn:<14}" + ("no equilibrium" if lam is None else f"{np.linalg.norm(q[:3] + np.cross(q[3:], pt)):.2f}"))
    print(f"\n{BEZEL:g} N on the right bezel at mid height: its movement, mm, against the tablet's centre and against the tablet beside it")
    at = np.mean(d["bezel"], axis=0)
    u = {cn: R.T @ r2["cases"][cn]["probes"]["bezel"]["u_mm"] for cn in ("rest 1 g", "bezel pushed", "bezel pulled")}
    for cn in ("bezel pushed", "bezel pulled"):
        dq = cases[cn][5] - cases["rest 1 g"][5]
        print(f"  {cn:<14}{np.linalg.norm(u[cn] - u['rest 1 g'] - dq[:3]):.2f}   {np.linalg.norm(u[cn] - u['rest 1 g'] - dq[:3] - np.cross(dq[3:], at)):.2f}")
    rnd = lambda x: np.round(np.asarray(x, float), 2).tolist()
    json.dump({cn: {"faces_N": dict(zip(names, rnd(v[4]))), "max_disp_mm": rnd(r2["cases"][cn]["max_disp_mm"]),
                    "max_disp_at": rnd(r2["cases"][cn]["max_disp_at"]),      # installed frame, like the peaks below
                    "peaks": {x: [rnd(g["vm_p995"]), rnd(g["vm_max_at"])] for x, g in r2["cases"][cn]["regions"].items()}}
               for cn, v in cases.items() if len(v) > 4}, open(os.path.join(out, "contacts.json"), "w"), indent=1)


def regions(d, M):
    """Reporting regions, the dock's in the cradle frame and the base's in the installed frame; and by how much a region's
    analysed stress is to be divided: 4 walls of 0.4 and 4 layers of 0.2 leave the middle of thicker members to the infill."""
    r = d["base"][2]                                 # head radius
    box = {nm: {"box": b, "frame": M.tolist()} for nm, b, _ in d["regions"]}
    box |= {"joint": [[-14, d["pose"][2] - r - 2, d["pose"][3] - r - 2], [22, 115, d["pose"][3] + r + 2]],   # fork, shoe, clamped rail
            "feet": [[-200, d["pads"][0][1] - d["pads"][0][3] - 5, -1], [400, 400, 10]]}
    nr, z0, z1 = d["neck"]                           # each neck on its own: in one region with its pad its stress would drown
    necks = {f"neck {nm}": [[x - nr - 1, y - nr - 1, z0], [x + nr + 1, y + nr + 1, z1]] for nm, (x, y, *_) in zip("LRB", d["pads"])}
    members = dict(d["members"])
    return box | members | necks, {nm: f for nm, _, f in d["regions"]} | {"joint": 0.95, "feet": 1} | dict.fromkeys(members, 0.88) | dict.fromkeys(necks, 1)      # the feet print solid


if __name__ == "__main__":
    main()
