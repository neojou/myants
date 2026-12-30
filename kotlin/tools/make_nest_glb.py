#!/usr/bin/env python3
"""Outdoor nest entrance mound and right-side dynamic cutaway glTF modules (#149).

Pure Python, deterministic, original meshes:
- nature/nest_entrance.glb: world-unit outdoor soil mound (+Y up, origin at ground centre y=0),
  average outer radius 46 (irregular +-6..10%), hole radius 22, rim crest <= 2.4,
  hole depth -1.5, underground skirt -2.5. Single material (nest_entrance), <= 400 tris.
- nest/chamber_rim.glb: XY plane (+Z toward camera), normalized outer diameter 1, <= 96 tris.
- nest/chamber_floor.glb: XY plane (+Z toward camera), normalized outer diameter 1,
  surface normals within 15 deg of +Z, <= 72 tris.
- nest/tunnel_seg.glb: XY plane (+Z toward camera), normalized outer diameter 1, <= 36 tris.

Run from anywhere:  python3 tools/make_nest_glb.py
The .glb files land in koolApp/assets/models/.
"""

import importlib.util
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
_ant_spec = importlib.util.spec_from_file_location("make_black_ant_glb", HERE / "make_black_ant_glb.py")
ant = importlib.util.module_from_spec(_ant_spec)
_ant_spec.loader.exec_module(ant)
_palette_spec = importlib.util.spec_from_file_location("glb_palette", HERE / "glb_palette.py")
palette = importlib.util.module_from_spec(_palette_spec)
_palette_spec.loader.exec_module(palette)

MODELS = HERE.parents[0] / "koolApp" / "assets" / "models"
TAU = math.pi * 2.0


def _vnorm(v):
    m = math.sqrt(v[0] * v[0] + v[1] * v[1] + v[2] * v[2])
    if m < 1e-12:
        return (0.0, 0.0, 1.0)
    return (v[0] / m, v[1] / m, v[2] / m)


def _compute_smooth_normals(pos, idx, flip_check_fn=None):
    n = [[0.0, 0.0, 0.0] for _ in pos]
    for t in range(0, len(idx), 3):
        a, b, c = idx[t:t + 3]
        fn = ant.cross(ant.sub(pos[b], pos[a]), ant.sub(pos[c], pos[a]))
        for v in (a, b, c):
            n[v][0] += fn[0]
            n[v][1] += fn[1]
            n[v][2] += fn[2]
    flip = False
    if flip_check_fn is not None:
        score = sum(flip_check_fn(pos[i], n[i]) for i in range(len(pos)))
        flip = score < 0.0
    out_idx = list(idx)
    if flip:
        for t in range(0, len(out_idx), 3):
            out_idx[t + 1], out_idx[t + 2] = out_idx[t + 2], out_idx[t + 1]
    normals = []
    for v in n:
        u = _vnorm(v)
        normals.append((-u[0], -u[1], -u[2]) if flip else u)
    return normals, out_idx


def _add_crumb(pos, idx, cx, cy, cz, rx, ry, rz):
    """Low-poly soil crumb bump (12 triangles): 4-sided dome sitting on the rim."""
    base = len(pos)
    top = base
    pos.append((cx, cy + ry, cz))
    mid = []
    bot = []
    for j in range(4):
        th = TAU * j / 4.0 + 0.35
        ct, st = math.cos(th), math.sin(th)
        mid.append(len(pos))
        pos.append((cx + rx * 0.65 * ct, cy + ry * 0.55, cz + rz * 0.65 * st))
        bot.append(len(pos))
        pos.append((cx + rx * ct, cy - 0.15, cz + rz * st))
    for j in range(4):
        j1 = (j + 1) % 4
        # Winding for +Y outward normals
        idx.extend((top, mid[j1], mid[j]))
        idx.extend((mid[j], mid[j1], bot[j1]))
        idx.extend((mid[j], bot[j1], bot[j]))


def build_nest_entrance():
    """Outdoor nest entrance soil mound (+Y up, world units, origin at ground centre)."""
    slices = 24
    pos = []
    idx = []

    def r_outer(th):
        return 47.5 * (
            1.0
            + 0.045 * math.sin(2.0 * th + 0.4)
            + 0.030 * math.cos(3.0 * th - 0.8)
            + 0.018 * math.cos(4.0 * th + 0.7)
        )

    def r_hole(th):
        return 17.5 * (
            1.0
            + 0.030 * math.cos(2.0 * th - 0.5)
            + 0.020 * math.sin(3.0 * th + 1.1)
        )

    def r_crest(th):
        return 26.5 * (
            1.0
            + 0.032 * math.sin(2.0 * th + 0.2)
            + 0.022 * math.cos(3.0 * th - 0.6)
        )

    def y_crest(th):
        return 1.95 + 0.14 * math.sin(3.0 * th + 0.7) + 0.08 * math.cos(5.0 * th - 0.4)

    # 6 concentric rings from underground skirt inward to deep funnel wall, plus centre pit.
    rings = [[] for _ in range(6)]
    for j in range(slices):
        th = TAU * j / slices
        ct, st = math.cos(th), math.sin(th)
        ro = r_outer(th)
        rc = r_crest(th)
        rh = r_hole(th)
        yc = y_crest(th)

        specs = [
            (ro * 1.03, -2.50),                         # Ring 0: underground skirt (prevents terrain gaps)
            (ro, 0.00),                                 # Ring 1: ground edge
            (0.5 * (ro + rc), 0.95 + 0.08 * math.cos(4.0 * th + 0.3)),  # Ring 2: outer slope
            (rc, yc),                                   # Ring 3: rim crest (~2.0)
            (rh, 0.55),                                 # Ring 4: funnel lip
            (rh * 0.55, 0.25),                          # Ring 5: deep funnel wall (above terrain)
        ]
        for k, (r, y) in enumerate(specs):
            rings[k].append(len(pos))
            pos.append((r * ct, y, r * st))

    center = len(pos)
    pos.append((0.0, 0.20, 0.0))

    # Connect rings with outward (+Y) winding.
    for k in range(5):
        for j in range(slices):
            j1 = (j + 1) % slices
            a, b = rings[k][j], rings[k][j1]
            c, d = rings[k + 1][j1], rings[k + 1][j]
            idx.extend((a, c, b, a, d, c))

    # Connect innermost ring to pit centre.
    for j in range(slices):
        j1 = (j + 1) % slices
        idx.extend((rings[5][j], center, rings[5][j1]))

    mound_verts = len(pos)

    # Add 5 subtle soil-crumb lumps along the rim (height <= 0.38 above rim, total <= 2.38).
    crumb_angles = [2.15, 2.75, 3.35, 3.95, 4.55]
    for k, th in enumerate(crumb_angles):
        rc = r_crest(th) + (1.8 if k % 2 == 0 else -1.2)
        yc = y_crest(th)
        cx = rc * math.cos(th)
        cz = rc * math.sin(th)
        ry = min(0.32 + 0.02 * (k % 3), 2.36 - yc)
        _add_crumb(pos, idx, cx, yc - 0.05, cz, 2.4 + 0.3 * (k % 2), ry, 2.1 + 0.3 * ((k + 1) % 2))

    normals, idx = _compute_smooth_normals(pos, idx, flip_check_fn=lambda p, n: n[1])

    # Deepen cavity shading inside the funnel (rings 4, 5 and centre) so the hole stays clearly
    # darker than the rim crest both at noon and at night without needing a second material.
    for j in range(slices):
        th = TAU * j / slices
        ct, st = math.cos(th), math.sin(th)
        # Ring 4 & 5 & center: shadow-facing normal (N.V > 0.5 avoids grazing Fresnel at night,
        # while N.L <= 0 blocks direct noon sun and night moon).
        i4 = rings[4][j]
        normals[i4] = _vnorm((-0.25 * ct, 0.30, 0.92))
        i5 = rings[5][j]
        normals[i5] = _vnorm((0.0, 0.25, 0.97))
    normals[center] = _vnorm((0.0, 0.25, 0.97))

    # Ensure outer rim crest normals point cleanly upward for strong contrast against the hole.
    for j in range(slices):
        i3 = rings[3][j]
        nx, ny, nz = normals[i3]
        normals[i3] = _vnorm((nx * 0.45, max(ny, 0.90), nz * 0.45))

    return ant.Mesh(pos, normals, idx)


def _normalize_xy(pos):
    """Normalizes XY bounding box to exact [-0.5, +0.5] in both X and Y, keeping Z unchanged."""
    xs = [p[0] for p in pos]
    ys = [p[1] for p in pos]
    min_x, max_x = min(xs), max(xs)
    min_y, max_y = min(ys), max(ys)
    cx = 0.5 * (min_x + max_x)
    cy = 0.5 * (min_y + max_y)
    sx = max_x - min_x
    sy = max_y - min_y
    return [((p[0] - cx) / sx, (p[1] - cy) / sy, p[2]) for p in pos]


def build_chamber_rim():
    """Irregular dug-earth chamber rim disc in XY (+Z toward camera), <= 96 tris.

    Higher in centre, bevelled down toward outer edge so top-left catches the §6 key light
    and bottom-right falls into shadow.
    """
    slices = 24
    pos = []
    idx = []

    def r_edge(th):
        return 0.5 * (
            1.0
            + 0.022 * math.sin(2.0 * th + 0.6)
            + 0.016 * math.cos(3.0 * th - 0.9)
            + 0.009 * math.sin(5.0 * th + 0.4)
        )

    outer = []
    ridge = []
    for j in range(slices):
        th = TAU * j / slices
        ct, st = math.cos(th), math.sin(th)
        re = r_edge(th)
        outer.append(len(pos))
        pos.append((re * ct, re * st, 0.0))
        ridge.append(len(pos))
        pos.append((re * 0.84 * ct, re * 0.84 * st, 0.032))

    center = len(pos)
    pos.append((0.0, 0.0, 0.038))

    for j in range(slices):
        j1 = (j + 1) % slices
        # Counter-clockwise in XY (+Z normal)
        idx.extend((outer[j], outer[j1], ridge[j1]))
        idx.extend((outer[j], ridge[j1], ridge[j]))
        idx.extend((ridge[j], ridge[j1], center))

    pos = _normalize_xy(pos)

    # Author crisp bevel normals on the outer earth rim (top-left bright, bottom-right dark).
    normals = [(0.0, 0.0, 1.0)] * len(pos)
    for j in range(slices):
        th = TAU * j / slices
        ct, st = math.cos(th), math.sin(th)
        # Outer edge tilts ~38 deg outward for clear directional rim shading.
        normals[outer[j]] = _vnorm((0.62 * ct, 0.62 * st, 0.78))
        # Inner ridge tilts ~16 deg outward so the whole visible rim band shows curvature.
        normals[ridge[j]] = _vnorm((0.28 * ct, 0.28 * st, 0.96))
    normals[center] = (0.0, 0.0, 1.0)
    return ant.Mesh(pos, normals, idx)


def build_chamber_floor():
    """Irregular chamber floor disc in XY (+Z toward camera), normals <= 15 deg from +Z, <= 72 tris."""
    slices = 20
    pos = []
    idx = []

    def r_edge(th):
        return 0.5 * (
            1.0
            + 0.028 * math.cos(2.0 * th - 0.3)
            + 0.020 * math.sin(3.0 * th + 0.8)
            + 0.010 * math.cos(5.0 * th - 1.1)
        )

    outer = []
    inner = []
    for j in range(slices):
        th = TAU * j / slices
        ct, st = math.cos(th), math.sin(th)
        re = r_edge(th)
        outer.append(len(pos))
        pos.append((re * ct, re * st, 0.0))
        inner.append(len(pos))
        z_in = 0.010 + 0.003 * math.sin(2.0 * th + 0.5)
        pos.append((re * 0.58 * ct, re * 0.58 * st, z_in))

    center = len(pos)
    pos.append((0.0, 0.0, 0.014))

    for j in range(slices):
        j1 = (j + 1) % slices
        idx.extend((outer[j], outer[j1], inner[j1]))
        idx.extend((outer[j], inner[j1], inner[j]))
        idx.extend((inner[j], inner[j1], center))

    pos = _normalize_xy(pos)

    # Very shallow normals (<= 10 deg from +Z, strictly <= 15 deg) to keep brood/queen contrast >= 3.0.
    normals = [(0.0, 0.0, 1.0)] * len(pos)
    for j in range(slices):
        th = TAU * j / slices
        ct, st = math.cos(th), math.sin(th)
        normals[outer[j]] = _vnorm((0.15 * ct, 0.15 * st, 0.988))   # ~8.6 deg
        normals[inner[j]] = _vnorm((0.07 * ct, 0.07 * st, 0.997))   # ~4.0 deg
    normals[center] = (0.0, 0.0, 1.0)
    return ant.Mesh(pos, normals, idx)


def build_tunnel_seg():
    """Irregular tunnel segment disc in XY (+Z toward camera), <= 36 tris."""
    slices = 24
    pos = []
    idx = []

    def r_edge(th):
        return 0.5 * (
            1.0
            + 0.030 * math.sin(2.0 * th - 0.7)
            + 0.022 * math.cos(3.0 * th + 0.5)
            + 0.010 * math.sin(4.0 * th + 1.0)
        )

    outer = []
    for j in range(slices):
        th = TAU * j / slices
        re = r_edge(th)
        outer.append(len(pos))
        pos.append((re * math.cos(th), re * math.sin(th), 0.0))

    center = len(pos)
    pos.append((0.0, 0.0, 0.016))

    for j in range(slices):
        j1 = (j + 1) % slices
        idx.extend((outer[j], outer[j1], center))

    pos = _normalize_xy(pos)

    normals = [(0.0, 0.0, 1.0)] * len(pos)
    for j in range(slices):
        th = TAU * j / slices
        normals[outer[j]] = _vnorm((0.26 * math.cos(th), 0.26 * math.sin(th), 0.965))
    normals[center] = (0.0, 0.0, 1.0)
    return ant.Mesh(pos, normals, idx)


def write_asset(rel_path, node_name, mesh):
    b = ant.Builder()
    root = b.add_node(node_name, None)
    b.add_node(node_name + "Mesh", root, mesh=mesh, material=0)
    data, _ = ant.pack_glb(
        b,
        generator="myants make_nest_glb.py",
        materials=palette.MATERIALS[rel_path],
    )
    out = MODELS / rel_path
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(data)
    xs = [p[0] for p in mesh.positions]
    ys = [p[1] for p in mesh.positions]
    zs = [p[2] for p in mesh.positions]
    print(
        f"wrote {rel_path}: tris={len(mesh.indices) // 3} "
        f"x=[{min(xs):.3f},{max(xs):.3f}] y=[{min(ys):.3f},{max(ys):.3f}] z=[{min(zs):.3f},{max(zs):.3f}] "
        f"bytes={len(data)}"
    )


def main():
    write_asset("nature/nest_entrance.glb", "NestEntrance", build_nest_entrance())
    write_asset("nest/chamber_rim.glb", "ChamberRim", build_chamber_rim())
    write_asset("nest/chamber_floor.glb", "ChamberFloor", build_chamber_floor())
    write_asset("nest/tunnel_seg.glb", "TunnelSeg", build_tunnel_seg())


if __name__ == "__main__":
    main()
