#!/usr/bin/env python3
"""Queen and brood (egg, larva, pupa) glTF models for the nest cutaway (#148).

Pure Python, original meshes. Side view conventions of the cutaway:
local +X is the head (screen right), +Y is the back (screen up), +Z faces the camera.

- ants/queen.glb: origin = queen sim position = vertical midline of the side outline.
  Bounding box X from -19/34 to +15/34, Y from -7/34 to +7/34, length 1.
- brood/egg.glb, brood/larva.glb, brood/pupa.glb: origin = bounding-box centre,
  long axis +X = 1 (larva head tip toward +X).

Run from anywhere:  python3 tools/make_queen_brood_glb.py
The .glb files land in koolApp/assets/models/.
"""

import importlib.util
import math
from pathlib import Path

HERE = Path(__file__).resolve().parent
_spec = importlib.util.spec_from_file_location("make_black_ant_glb", HERE / "make_black_ant_glb.py")
ant = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(ant)
_palette_spec = importlib.util.spec_from_file_location("glb_palette", HERE / "glb_palette.py")
palette = importlib.util.module_from_spec(_palette_spec)
_palette_spec.loader.exec_module(palette)

MODELS = HERE.parents[0] / "koolApp" / "assets" / "models"
TAU = math.pi * 2.0


class Acc(object):
    """Triangle soup with smooth normals computed afterwards."""

    def __init__(self):
        self.pos = []
        self.idx = []

    def vertex(self, p):
        self.pos.append(tuple(float(v) for v in p))
        return len(self.pos) - 1

    def tri(self, a, b, c):
        if a == b or b == c or a == c:
            return
        self.idx.extend((a, b, c))

    def quad(self, a, b, c, d):
        self.tri(a, b, c)
        self.tri(a, c, d)

    def merge(self, other):
        base = len(self.pos)
        self.pos.extend(other.pos)
        self.idx.extend(i + base for i in other.idx)

    def map(self, fn):
        self.pos = [fn(p) for p in self.pos]

    def finish(self, centre_hint=None):
        """Area-weighted smooth normals, flipped so the surface faces outward."""
        n = [[0.0, 0.0, 0.0] for _ in self.pos]
        for t in range(0, len(self.idx), 3):
            a, b, c = self.idx[t:t + 3]
            fn = ant.cross(ant.sub(self.pos[b], self.pos[a]), ant.sub(self.pos[c], self.pos[a]))
            for v in (a, b, c):
                for k in range(3):
                    n[v][k] += fn[k]
        if centre_hint is None:
            centre_hint = lambda p: tuple(
                (min(q[k] for q in self.pos) + max(q[k] for q in self.pos)) * 0.5 for k in range(3)
            )
        score = 0.0
        for i, p in enumerate(self.pos):
            score += ant.dot(n[i], ant.sub(p, centre_hint(p)))
        flip = score < 0.0
        normals = []
        for v in n:
            m = ant.norm(tuple(v))
            normals.append((-m[0], -m[1], -m[2]) if flip else m)
        idx = list(self.idx)
        if flip:
            for t in range(0, len(idx), 3):
                idx[t + 1], idx[t + 2] = idx[t + 2], idx[t + 1]
        return ant.Mesh(list(self.pos), normals, idx)


def ellipsoid(centre, radii, stacks, slices, radial=None):
    """UV ellipsoid. radial(u, theta) optionally scales the radius (u in 0..1 from +Y pole)."""
    acc = Acc()
    cx, cy, cz = centre
    rx, ry, rz = radii
    top = acc.vertex((cx, cy + ry, cz))
    rings = []
    for i in range(1, stacks):
        phi = math.pi * i / stacks
        u = i / stacks
        ring = []
        for j in range(slices):
            th = TAU * j / slices
            s = 1.0 if radial is None else radial(u, th)
            ring.append(acc.vertex((
                cx + rx * math.sin(phi) * math.cos(th) * s,
                cy + ry * math.cos(phi) * s,
                cz + rz * math.sin(phi) * math.sin(th) * s,
            )))
        rings.append(ring)
    bottom = acc.vertex((cx, cy - ry, cz))
    for j in range(slices):
        j1 = (j + 1) % slices
        acc.tri(top, rings[0][j], rings[0][j1])
        acc.tri(bottom, rings[-1][j1], rings[-1][j])
    for r in range(len(rings) - 1):
        for j in range(slices):
            j1 = (j + 1) % slices
            acc.quad(rings[r][j], rings[r + 1][j], rings[r + 1][j1], rings[r][j1])
    return acc


def tube(points, radii, sides, cap_start=True, cap_end=True, flatten_z=1.0):
    """Tube through a polyline in the XY plane; radius may be a scalar per point or (ry, rz)."""
    acc = Acc()
    rings = []
    n = len(points)
    for i, p in enumerate(points):
        prev = points[max(i - 1, 0)]
        nxt = points[min(i + 1, n - 1)]
        tx, ty = nxt[0] - prev[0], nxt[1] - prev[1]
        length = math.hypot(tx, ty) or 1.0
        tx, ty = tx / length, ty / length
        nx, ny = -ty, tx
        r = radii[i]
        ry, rz = (r, r) if isinstance(r, (int, float)) else r
        rz *= flatten_z
        ring = []
        for j in range(sides):
            a = TAU * j / sides
            c, s = math.cos(a), math.sin(a)
            ring.append(acc.vertex((p[0] + nx * c * ry, p[1] + ny * c * ry, p[2] + s * rz)))
        rings.append(ring)
    for r in range(n - 1):
        for j in range(sides):
            j1 = (j + 1) % sides
            acc.quad(rings[r][j], rings[r + 1][j], rings[r + 1][j1], rings[r][j1])
    if cap_start:
        c0 = acc.vertex(points[0])
        for j in range(sides):
            acc.tri(c0, rings[0][(j + 1) % sides], rings[0][j])
    if cap_end:
        c1 = acc.vertex(points[-1])
        for j in range(sides):
            acc.tri(c1, rings[-1][j], rings[-1][(j + 1) % sides])
    return acc


def bounds(points):
    return [(min(p[k] for p in points), max(p[k] for p in points)) for k in range(3)]


# ---------------------------------------------------------------- queen

def queen_parts():
    """Parts in nest units: x -19..15, y -7..7 (the two current queen marks)."""
    parts = []

    # Gaster: swollen, the tallest part. Built with poles along X so rings align with
    # the three transverse segment grooves (four abdominal segments). Each groove has
    # dedicated slope rings so smooth vertex normals tilt strongly along X for clear
    # light/dark bands at 1600x900 without cutting the outer silhouette.
    def gaster_x_ellipsoid(centre, radii, x_rings, slices):
        acc = Acc()
        cx, cy, cz = centre
        rx, ry, rz = radii
        rear = acc.vertex((cx - rx, cy, cz))
        rings = []
        grooves = (-0.46, 0.0, 0.46)
        for xn in x_rings:
            base = math.sqrt(max(0.0, 1.0 - xn * xn))
            g = 0.0
            for gx in grooves:
                g += math.exp(-((xn - gx) / 0.075) ** 2)
            sy = 1.0 - 0.09 * g
            sz = 1.0 - 0.30 * g
            ring = []
            for j in range(slices):
                th = TAU * j / slices
                ring.append(acc.vertex((
                    cx + rx * xn,
                    cy + ry * base * math.cos(th) * sy,
                    cz + rz * base * math.sin(th) * sz,
                )))
            rings.append(ring)
        front = acc.vertex((cx + rx, cy, cz))
        for j in range(slices):
            j1 = (j + 1) % slices
            acc.tri(rear, rings[0][j1], rings[0][j])
            acc.tri(front, rings[-1][j], rings[-1][j1])
        for r in range(len(rings) - 1):
            for j in range(slices):
                j1 = (j + 1) % slices
                acc.quad(rings[r][j], rings[r][j1], rings[r + 1][j1], rings[r + 1][j])
        return acc

    gaster_rings = (
        -0.88, -0.70, -0.57, -0.46, -0.35,
        -0.23, -0.11,  0.00,  0.11,  0.23,
         0.35,  0.46,  0.57,  0.70,  0.88,
    )
    parts.append(gaster_x_ellipsoid((-11.0, 0.0, 0.0), (8.0, 7.0, 5.6), gaster_rings, 8))  # 240 tris
    # Petiole node between gaster and mesosoma.
    parts.append(ellipsoid((-2.6, -0.6, 0.0), (1.3, 1.6, 1.2), 4, 6))
    # Mesosoma: thick winged-queen thorax with a raised back (no wings).
    parts.append(ellipsoid((2.2, 0.6, 0.0), (5.2, 4.6, 3.6), 7, 10))
    parts.append(ellipsoid((0.4, 2.6, 0.0), (3.2, 2.6, 2.8), 5, 8))
    # Neck and head: the head is smaller than the thorax.
    parts.append(ellipsoid((7.4, -0.2, 0.0), (1.2, 1.1, 1.0), 4, 6))
    parts.append(ellipsoid((11.6, -0.3, 0.0), (3.4, 3.0, 2.7), 6, 8))

    # Six legs: thick, short lines from the thorax down to the bottom of the box.
    leg_r = 0.55
    for k, (sx, ex, bend) in enumerate((
        (5.0, 9.2, 7.4),    # front leg reaches forward
        (2.4, 2.0, 2.2),    # middle leg
        (-0.4, -4.2, -2.4),  # hind leg reaches back
    )):
        for side, zoff in ((1, 1.6), (-1, -1.6)):
            pts = [
                (sx, -1.6, zoff * 0.6),
                (bend, -4.4, zoff),
                (ex, -7.0 + leg_r, zoff * 1.1),
            ]
            parts.append(tube(pts, [leg_r * 1.1, leg_r, leg_r * 0.85], 4))

    # Two antennae: elbowed, from the head forward and up.
    ant_r = 0.5
    for side, zoff in ((1, 1.2), (-1, -1.2)):
        pts = [
            (13.4, 1.2, zoff * 0.5),
            (14.6, 3.6, zoff),
            (14.2, 6.2, zoff * 1.2),
        ]
        parts.append(tube(pts, [ant_r, ant_r, ant_r * 0.9], 4))
    return parts


def build_queen():
    acc = Acc()
    for p in queen_parts():
        acc.merge(p)
    (x0, x1), (y0, y1), (z0, z1) = bounds(acc.pos)
    # Fit exactly to the target box: X length 1, X in [-19/34, 15/34], Y in [-7/34, 7/34].
    sx = 1.0 / (x1 - x0)
    sy = (14.0 / 34.0) / (y1 - y0)
    tx = -19.0 / 34.0 - x0 * sx
    ty = -7.0 / 34.0 - y0 * sy
    sz = sx
    cz = (z0 + z1) * 0.5
    acc.map(lambda p: (p[0] * sx + tx, p[1] * sy + ty, (p[2] - cz) * sz))
    return acc.finish()


# ---------------------------------------------------------------- brood

def build_egg():
    # Slightly long ellipse, long/short = 1.22; depth 0.85 of the height.
    short = 1.0 / 1.22
    acc = ellipsoid((0.0, 0.0, 0.0), (0.5, short / 2, short / 2 * 0.85), 5, 8)
    return normalise_brood(acc)


def build_larva():
    """Comma shape: blunt round tail on the left, pointed head on the right, gently bent."""
    n = 10
    pts = []
    radii = []
    for i in range(n):
        t = i / (n - 1)  # 0 tail .. 1 head
        x = -0.5 + t
        # Gentle bend: the middle rides higher than both ends (a shallow C).
        y = 0.11 * math.sin(math.pi * t) - 0.03 * (1.0 - t)
        pts.append((x, y, 0.0))
        # Radius: blunt tail, fattest behind the middle, tapering to a point at the head.
        if t < 0.12:
            r = 0.17 + 0.04 * (t / 0.12)
        else:
            r = 0.21 * (1.0 - ((t - 0.12) / 0.88) ** 1.8) + 0.008
        # Segment bands: deeper Z-depth ripples for shading, gentle Y ripple to keep the outline intact.
        wave = 0.5 + 0.5 * math.cos(TAU * 3.0 * t)
        ry = r * (1.0 - 0.09 * wave)
        rz = r * (1.0 - 0.26 * wave)
        radii.append((ry, rz))
    # Blunt tail cap: extend the tail backwards by its radius.
    pts[0] = (pts[0][0] + radii[0][0] * 0.6, pts[0][1], 0.0)
    acc = tube(pts, radii, 6, flatten_z=0.9)
    tail = pts[0]
    acc.merge(ellipsoid((tail[0] - radii[0][0] * 0.3, tail[1], 0.0), (radii[0][0] * 0.9, radii[0][0], radii[0][0] * 0.9), 4, 6))
    return normalise_brood(acc)


def build_pupa():
    """Cocoon: straight long ellipse, ends slightly narrowed, shallow middle constriction."""
    def profile(u, th):
        x = math.cos(math.pi * u)
        ends = 1.0 - 0.10 * abs(x) ** 6
        waist = 1.0 - 0.035 * math.exp(-(x / 0.16) ** 2)
        return ends * waist

    acc = ellipsoid((0.0, 0.0, 0.0), (0.5, 0.3095, 0.3095 * 0.85), 7, 10, profile)
    return normalise_brood(acc)


def normalise_brood(acc):
    (x0, x1), (y0, y1), (z0, z1) = bounds(acc.pos)
    s = 1.0 / (x1 - x0)
    cx, cy, cz = (x0 + x1) * 0.5, (y0 + y1) * 0.5, (z0 + z1) * 0.5
    acc.map(lambda p: ((p[0] - cx) * s, (p[1] - cy) * s, (p[2] - cz) * s))
    return acc.finish()


def write(mesh, rel):
    b = ant.Builder()
    name = Path(rel).stem.capitalize()
    b.add_node(name, None, mesh=mesh, material=0)
    data, _ = ant.pack_glb(b, generator="myants make_queen_brood_glb.py", materials=palette.MATERIALS[rel])
    out = MODELS / rel
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_bytes(data)
    (x0, x1), (y0, y1), (z0, z1) = bounds(mesh.positions)
    print("wrote %s verts %d tris %d bytes %d  x %.4f..%.4f y %.4f..%.4f z %.4f..%.4f" % (
        rel, len(mesh.positions), len(mesh.indices) // 3, len(data), x0, x1, y0, y1, z0, z1))


def main():
    write(build_queen(), "ants/queen.glb")
    write(build_egg(), "brood/egg.glb")
    write(build_larva(), "brood/larva.glb")
    write(build_pupa(), "brood/pupa.glb")


if __name__ == "__main__":
    main()
