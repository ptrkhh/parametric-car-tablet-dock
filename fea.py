#!/usr/bin/env python3
"""Linear static FEA of one STL: fTetWild tets -> quadratic (P2) elasticity -> PARDISO.

    <venv>/bin/python fea.py case.json [--out DIR]     # JSON to stdout, also <case file>.result.json + <case name>.png in DIR
    <venv>/bin/python fea.py --selftest [--out DIR]    # cantilever plate against beam theory

Installed with (Python 3.11; pyvista is only there because pytetwild 0.4.2 imports it):
    pip install numpy==2.4.6 scipy==1.17.1 scikit-fem==12.0.2 pytetwild==0.4.2 pyvista==0.49.2 pypardiso==0.4.7 matplotlib==3.11.2

Case file (mm, N, MPa, g/cm3, accelerations in g = 9.81 m/s2); boxes are [[x0,y0,z0],[x1,y1,z1]], or
{"box": [...], "frame": 4x4 matrix} for a box given in a local frame (matrix maps local to global):
    {"stl": "body.stl",                 binary or ASCII; relative to the cwd or to the case file
     "mesh_size": 2.5,                  target tet edge length
     "envelope": 0.1,                   optional, default 0.1: max distance mesh surface <-> STL surface
                                        (fTetWild epsilon); smaller = truer thin walls, slower meshing
     "E": 1500, "nu": 0.38, "density": 1.04,
     "fix": [box, ...],                 every node (corner or mid-edge) inside any box is fully fixed
     "regions": {"name": box},          optional reporting regions; "all" is always reported
     "probes": {"name": [x, y, z]},     displacement at the nearest mesh node
     "masses": {"name": {"box": box, "mass_g": 500}},   unmeshed mass; mass x accel spread area-weighted
                                        over the boundary facets whose centroid is in the box
     "cases": {"name": {"accel": [ax, ay, az],          direction of the inertial force per unit mass, in g
                                                         ([0,0,-1] = gravity toward -Z); acts on body + masses
                        "loads": [{"box": box, "force": [fx, fy, fz]}],     total force, area-weighted
                        "plot": false}}}                    optional: skip this case's PNG
A box that catches nothing is an error. Mesh nodes sit up to `envelope` off the STL surface, so let boxes
overshoot the faces they select by more than that. The mesh is cached in DIR, keyed by STL hash, mesh_size, envelope.

Stress is evaluated UNAVERAGED at the 4 corner nodes of every element (stress is linear inside a P2 tet,
so the element's von Mises maximum is at a corner; centroids would miss the surface bending stress of a
wall one element thick). p99.5 is volume-weighted, each corner value carrying a quarter of its element.
PNGs show the nodal average of those values on the boundary surface, colour scale capped at the body p99.5.
"""
import argparse
import contextlib
import hashlib
import json
import os
import resource
import sys
import tempfile
import time

import numpy as np
import scipy.sparse as sp
from scipy.sparse.csgraph import connected_components

GN = 9.81e-3  # N per gram at 1 g
VIEWS = [(1, -1, 0.8), (-1, 1, 0.8), (-1, -1, -0.8)]  # directions toward the viewer


def read_stl(path):
    raw = open(path, "rb").read()
    if raw[:5] == b"solid" and b"facet" in raw[:2000]:
        tri = np.array([ln.split()[1:] for ln in raw.decode().splitlines() if ln.strip().startswith("vertex")], float)
    else:
        tri = np.frombuffer(raw, np.dtype([("n", "<f4", 3), ("v", "<f4", (3, 3)), ("a", "<u2")]), offset=84)["v"]
    tri = tri.astype(float).reshape(-1, 3, 3)
    v, inv = np.unique(tri.reshape(-1, 3), axis=0, return_inverse=True)
    vol = np.einsum("ij,ij", tri[:, 0], np.cross(tri[:, 1], tri[:, 2])) / 6
    f = inv.reshape(-1, 3).astype(np.int32)
    f = np.take_along_axis(f, (f.argmin(1)[:, None] + np.arange(3)) % 3, 1)   # OpenSCAD writes the facets in another order every time
    f = f[np.lexsort(f.T[::-1])]
    return v, f, vol, hashlib.sha1(v.tobytes() + f.tobytes()).hexdigest()[:12]


def tet_mesh(v, f, h, eps, cache, energy=10):
    if os.path.exists(cache):
        d = np.load(cache)
        return d["p"], d["t"]
    import pytetwild
    p, t = pytetwild.tetrahedralize(v, f, edge_length_abs=h, epsilon=eps / np.linalg.norm(np.ptp(v, axis=0)), stop_energy=energy, quiet=True)
    with contextlib.suppress(FileNotFoundError):  # fTetWild litters the cwd; a run beside this one may have cleaned up
        os.remove("__tracked_surface.stl")
    used, t = np.unique(t, return_inverse=True)  # drop vertices no tet uses
    p, t = p[used], t.reshape(-1, 4)
    np.savez(cache, p=p, t=t)
    return p, t


def inbox(x, box):
    if isinstance(box, dict):  # box given in a local frame: 4x4 matrix local -> global
        m = np.asarray(box["frame"], float)
        x, box = (x - m[:3, 3]) @ m[:3, :3], box["box"]
    lo, hi = np.sort(np.asarray(box, float), axis=0)
    return np.all((x >= lo) & (x <= hi), axis=-1)


def plot(path, title, p, tri, nrm, val, vmax):
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    from matplotlib.collections import PolyCollection
    from matplotlib.colors import LinearSegmentedColormap
    cmap = LinearSegmentedColormap.from_list("vm", ["#e3ecf5", "#6fa3d0", "#08306b"])  # one hue, light -> dark
    fig, axs = plt.subplots(1, len(VIEWS), figsize=(6.5 * len(VIEWS), 6.5), layout="constrained")
    for ax, view in zip(axs, VIEWS):
        d = np.array(view) / np.linalg.norm(view)
        r = np.cross([0, 0, 1], d)
        r /= np.linalg.norm(r)
        up = np.cross(d, r)
        vis = np.flatnonzero(nrm @ d > 0)  # back-face cull, then painter's sort far -> near
        vis = vis[np.argsort(p[tri[vis]].mean(1) @ d)]
        pc = PolyCollection(np.stack([p[tri[vis]] @ r, p[tri[vis]] @ up], -1), array=val[vis], cmap=cmap,
                            clim=(0, vmax), edgecolors="face", linewidths=0.3)
        ax.add_collection(pc)
        ax.autoscale()
        ax.set_aspect("equal")
        ax.axis("off")
        ax.set_title("seen from (%g, %g, %g)" % view, fontsize=10)
    fig.colorbar(pc, ax=axs, shrink=0.7, extend="max", label="von Mises [MPa], scale capped at body p99.5")
    fig.suptitle(title)
    fig.savefig(path, dpi=110)
    plt.close(fig)


def run(c, base, out):
    from skfem import Basis, ElementTetP2, FacetBasis, LinearForm, MeshTet
    import pypardiso
    os.makedirs(out, exist_ok=True)
    warn, tm, t0 = [], {}, time.time()
    path = c["stl"] if os.path.exists(c["stl"]) else os.path.join(base, c["stl"])
    v, f, stl_vol, sha = read_stl(path)
    h, eps = c["mesh_size"], c.get("envelope", 0.1)
    q = c.get("stop_energy", 10)  # elements' quality; higher is rougher and meshes faster
    p, t = tet_mesh(v, f, h, eps, os.path.join(out, f"mesh-{sha}-{h}-{eps}-{q}.npz"), q)
    tm["mesh_s"], t0 = time.time() - t0, time.time()

    m = MeshTet(np.ascontiguousarray(p.T), np.ascontiguousarray(t.T))
    sb = Basis(m, ElementTetP2(), intorder=2)  # scalar P2; vector dof = 3 * scalar dof + component
    ed, X = sb.element_dofs.T, sb.doflocs.T
    nel, N = len(ed), len(X)
    vol_e = sb.dx.sum(1)
    vol = vol_e.sum()
    if abs(vol / stl_vol - 1) > 0.02:
        warn.append(f"mesh volume {vol:.0f} mm3 differs from STL volume {stl_vol:.0f} mm3 by "
                    f"{100 * (vol / stl_vol - 1):+.1f} %: thin features lost, reduce mesh_size/envelope")
    edge = np.linalg.norm(m.p[:, m.edges[0]] - m.p[:, m.edges[1]], axis=0)
    if np.median(edge) > 1.5 * h:
        warn.append(f"median edge {np.median(edge):.2f} mm is far above mesh_size {h}: the mesher stopped early, delete the cached mesh and rerun")

    # stiffness: G[e,i,a,j,b] = int d_a phi_i d_b phi_j ; Ke = lam G + mu G^T(a<->b) + mu delta_ab tr G
    E, nu = c["E"], c["nu"]
    lam, mu = E * nu / ((1 + nu) * (1 - 2 * nu)), E / (2 * (1 + nu))
    B = np.stack([b[0].grad for b in sb.basis]).transpose(2, 3, 0, 1).reshape(nel, 4, 30)
    G = np.matmul((B * sb.dx[:, :, None]).transpose(0, 2, 1), B).reshape(nel, 10, 3, 10, 3)
    Ke = lam * G + mu * G.transpose(0, 1, 4, 3, 2)
    tr = mu * np.einsum("eicjc->eij", G)
    for a in range(3):
        Ke[:, :, a, :, a] += tr
    idx = (3 * ed[:, :, None] + np.arange(3)).reshape(nel, 30).astype(np.int32)
    K = sp.coo_matrix((Ke.ravel(), (np.repeat(idx, 30, 1).ravel(), np.tile(idx, (1, 30)).ravel())),
                      shape=(3 * N, 3 * N)).tocsr()
    del B, G, Ke, tr

    fixed = np.zeros(N, bool)
    for box in c["fix"]:
        hit = inbox(X, box)
        if not hit.any():
            sys.exit(f"fix box {box} catches no nodes")
        fixed |= hit
    ncomp, lab = connected_components(sp.coo_matrix(  # every separate body needs a support
        (np.ones(9 * nel), (np.repeat(ed[:, :1], 9, 1).ravel(), ed[:, 1:].ravel())), shape=(N, N)), directed=False)
    loose = np.setdiff1d(np.arange(ncomp), lab[fixed])
    if len(loose):
        sys.exit(f"{len(loose)} of {ncomp} disconnected bodies in the mesh have no fixed node, e.g. near {X[lab == loose[0]][0]}")

    one = LinearForm(lambda v, w: v)
    bf = m.boundary_facets()
    bfx = m.p[:, m.facets[:, bf]].mean(1).T

    def surf(box, what):  # nodal weights (sum 1) of a uniform traction on the boundary facets inside box
        sel = bf[inbox(bfx, box)]
        if not len(sel):
            sys.exit(f"{what}: box {box} catches no boundary surface")
        s = one.assemble(FacetBasis(m, ElementTetP2(), facets=sel, intorder=2))
        return s / s.sum()

    body = one.assemble(sb) * c["density"] * 1e-3 * GN  # N per node at 1 g
    lumped = {k: surf(ms["box"], f"mass {k}") * ms["mass_g"] * GN for k, ms in c.get("masses", {}).items()}
    names = list(c["cases"])
    F = np.zeros((3 * N, len(names)))
    for k, name in enumerate(names):
        cs = c["cases"][name]
        fn = np.outer(body + sum(lumped.values()), cs.get("accel", [0, 0, 0]))
        for ld in cs.get("loads", []):
            fn += np.outer(surf(ld["box"], f"case {name} load"), ld["force"])
        F[:, k] = fn.ravel()
    tm["assemble_s"], t0 = time.time() - t0, time.time()

    D = np.repeat(fixed, 3)
    free = np.flatnonzero(~D)
    U = np.zeros_like(F)  # one Cholesky factorisation (PARDISO mtype 2, upper triangle), all cases as RHS
    U[free] = pypardiso.PyPardisoSolver(mtype=2).solve(sp.triu(K[free][:, free], format="csr"), F[free]).reshape(len(free), -1)
    R = (K @ U - F)[D].reshape(-1, 3, len(names)).sum(0)
    tm["solve_s"], t0 = time.time() - t0, time.time()

    corners = np.array([[0., 1, 0, 0], [0, 0, 1, 0], [0, 0, 0, 1]])
    vb = Basis(m, ElementTetP2(), quadrature=(corners, np.full(4, 1 / 24)))
    xe = vb.global_coordinates().value.transpose(1, 2, 0)  # (nel, 4, 3) stress evaluation points
    wts = np.repeat(vol_e[:, None] / 4, 4, 1)
    regions = {"all": None, **c.get("regions", {})}
    tri = np.sort(m.facets[:, bf].T, axis=1)
    nrm = np.cross(m.p.T[tri[:, 1]] - m.p.T[tri[:, 0]], m.p.T[tri[:, 2]] - m.p.T[tri[:, 0]])
    nrm *= np.sign(np.einsum("ij,ij->i", nrm, bfx - m.p.T[m.t[:, m.f2t[0, bf]]].mean(0)))[:, None]  # outward
    res = {}
    for k, name in enumerate(names):
        u = U[:, k].reshape(N, 3)
        H = np.stack([vb.interpolate(u[:, a].copy()).grad for a in range(3)])  # H[a,c,e,q] = du_a/dx_c
        s = mu * (H + H.transpose(1, 0, 2, 3))
        for a in range(3):
            s[a, a] += lam * (H[0, 0] + H[1, 1] + H[2, 2])
        s = np.ascontiguousarray(s.transpose(2, 3, 0, 1))  # (nel, 4, 3, 3)
        dev = s - np.trace(s, axis1=2, axis2=3)[..., None, None] / 3 * np.eye(3)
        vm = np.sqrt(1.5 * np.einsum("eqab,eqab->eq", dev, dev))
        s1 = np.linalg.eigvalsh(s)[..., 2]
        reg = {}
        for rn, box in regions.items():
            mk = np.ones(vm.shape, bool) if box is None else inbox(xe, box)
            if not mk.any():
                sys.exit(f"region {rn}: box {box} contains no stress points")
            o = np.argsort(vm[mk])
            cw = np.cumsum(wts[mk][o])
            jv, js = (np.unravel_index(np.argmax(np.where(mk, a, -np.inf)), a.shape) for a in (vm, s1))
            reg[rn] = {"vm_max": vm[jv], "vm_max_at": xe[jv], "vm_p995": vm[mk][o][np.searchsorted(cw, 0.995 * cw[-1])],
                       "s1_max": s1[js], "s1_max_at": xe[js], "s1_dir": np.linalg.eigh(s[js])[1][:, 2]}
        mag = np.linalg.norm(u, axis=1)
        res[name] = {
            "applied_N": F[:, k].reshape(N, 3).sum(0), "reaction_N": R[:, k],
            "max_disp_mm": mag.max(), "max_disp_at": X[mag.argmax()],
            "probes": {pn: {"node": X[j], "u_mm": u[j]} for pn, pt in c.get("probes", {}).items()
                       for j in [np.argmin(np.linalg.norm(X - pt, axis=1))]},
            "regions": reg}
        nodal = np.bincount(m.t.T.ravel(), vm.ravel(), len(m.p.T)) / np.bincount(m.t.T.ravel(), minlength=len(m.p.T))
        if c["cases"][name].get("plot", True):
            plot(os.path.join(out, f"{name}.png"), f"{name}  ({os.path.basename(path)}, max disp {mag.max():.3g} mm)",
                 m.p.T, tri, nrm, nodal[tri].mean(1), reg["all"]["vm_p995"])
    tm["post_s"] = time.time() - t0
    for w in warn:
        print("WARNING:", w, file=sys.stderr)
    return {"stl": path, "mesh_size": h, "envelope": eps, "tets": nel, "dofs": 3 * N, "volume_mm3": vol,
            "stl_volume_mm3": stl_vol, "mass_g": vol * c["density"] * 1e-3, "edge_min_mm": edge.min(),
            "edge_median_mm": np.median(edge), **tm, "peak_rss_gb": resource.getrusage(resource.RUSAGE_SELF).ru_maxrss / 1e6,
            "stress_eval": "unaveraged at the 4 corner nodes of each P2 tet; p99.5 volume-weighted (element volume / 4 each)",
            "warnings": warn, "cases": res}


def selftest(out):
    L, b, th, Fz, E = 100.0, 20.0, 2.0, 1.0, 1500.0
    c = np.array([[x, y, z] for x in (0, L) for y in (0, b) for z in (0, th)], "<f4")
    quads = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]  # outward
    rec = np.zeros(12, np.dtype([("n", "<f4", 3), ("v", "<f4", (3, 3)), ("a", "<u2")]))
    rec["v"] = [c[[q[i] for i in ix]] for q in quads for ix in ((0, 1, 2), (0, 2, 3))]
    os.makedirs(out, exist_ok=True)
    with open(os.path.join(out, "plate.stl"), "wb") as fh:
        fh.write(b"\0" * 80 + np.uint32(12).tobytes() + rec.tobytes())
    x0, m = 4.0, 0.2  # stress region starts clear of the clamp singularity; boxes overshoot faces by > envelope
    r = run({"stl": os.path.join(out, "plate.stl"), "mesh_size": 2.0, "E": E, "nu": 0.38, "density": 1.04,
             "fix": [[[-1, -1, -1], [m, b + 1, th + 1]]], "probes": {"tip": [L, b / 2, th / 2]},
             "regions": {"near_root": [[x0, 2, -1], [x0 + 4, b - 2, th + 1]]},
             "cases": {"tip_1N": {"loads": [{"box": [[L - m, -1, -1], [L + 1, b + 1, th + 1]], "force": [0, 0, -Fz]}]},
                       "gravity": {"accel": [0, 0, -1]}}}, out, out)
    tip, near = r["cases"]["tip_1N"], r["cases"]["tip_1N"]["regions"]["near_root"]
    sig = 6 * Fz * (L - x0) / (b * th**2)
    checks = [  # (what, relative error, tolerance or None = reported only)
        ("tip deflection vs F L^3/(3 E I)", -tip["probes"]["tip"]["u_mm"][2] / (Fz * L**3 / (3 * E * b * th**3 / 12)) - 1, 0.05),
        ("bending stress x0..x0+4 mm from root, p99.5 von Mises vs 6 F (L-x0)/(b t^2)", near["vm_p995"] / sig - 1, 0.15),
        ("same region, max principal (unaveraged peak)", near["s1_max"] / sig - 1, None),
        ("tip-load reaction Fz vs 1 N", tip["reaction_N"][2] / Fz - 1, 0.01),
        ("gravity reaction Fz vs weight of the exact plate", r["cases"]["gravity"]["reaction_N"][2] / (L * b * th * 1.04e-3 * GN) - 1, 0.01)]
    for what, e, tol in checks:
        print(f"{'INFO' if tol is None else 'PASS' if abs(e) <= tol else 'FAIL'}  {what}: {100 * e:+.2f} %"
              + ("" if tol is None else f"  (tolerance {100 * tol:g} %)"))
    print(f"mesh: {r['tets']} tets, {r['dofs']} dofs, volume {r['volume_mm3']:.1f} mm3 (exact 4000)")
    assert all(tol is None or abs(e) <= tol for _, e, tol in checks), "selftest failed"


def main():
    ap = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    ap.add_argument("case", nargs="?")
    ap.add_argument("--out", help="output directory (default: next to the case file)")
    ap.add_argument("--selftest", action="store_true")
    a = ap.parse_args()
    if a.selftest:
        with tempfile.TemporaryDirectory() as tmp:
            return selftest(a.out or tmp)
    if not a.case:
        ap.error("case file or --selftest required")
    base = os.path.dirname(os.path.abspath(a.case))
    r = run(json.load(open(a.case)), base, a.out or base)
    text = json.dumps(r, indent=1, default=lambda o: [round(float(x), 6) for x in o] if np.ndim(o) else round(float(o), 6))
    with open(os.path.join(a.out or base, os.path.splitext(os.path.basename(a.case))[0] + ".result.json"), "w") as fh:
        fh.write(text)
    print(text)


if __name__ == "__main__":
    main()
