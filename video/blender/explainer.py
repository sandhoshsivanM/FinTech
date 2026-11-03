"""
Khazana explainer film (16:9): every part of the app, one feature at a time,
as real animated app cards floating in 3D.

The camera glides along a route of stations, one per feature, never cutting.
At each station a cluster of the app's own cards (60fps clips of their real
draw-in, from scripts/cut-cards.py, or captured flows) flies in as thick
glossy slabs. A soft accent-blue and gold light drifts behind everything and
white shapes float at different depths. Colours: Zentra light tokens and the
brand mark only (see common.py). Type is added in Remotion (src/film3d/Explainer.tsx).

  blender -b --factory-startup --python blender/explainer.py -- [--still N] [--frames A-B] [--draft]
"""
import math
import os
import random
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from common import (  # noqa: E402
    ACCENT, EMERALD, GOLD, SURFACE, area, bar, beat, drift, glow_material, interp, key, principled, render, setup_scene, slab,
)

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
PUB = os.path.join(ROOT, "public")
args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
STILL = int(args[args.index("--still") + 1]) if "--still" in args else None
FRAMES = args[args.index("--frames") + 1] if "--frames" in args else None
DRAFT = "--draft" in args

END = bar(23) + 60
scene = setup_scene(1920, 1080, END, samples=16 if DRAFT else 32)

CLIP = lambda n: os.path.join(PUB, "anim", "clips", n + ".mp4")  # noqa: E731
STILLP = lambda n: os.path.join(PUB, "explainer", n + ".png")  # noqa: E731
FLOW = lambda n: os.path.join(PUB, "flows", n + ".mp4")  # noqa: E731

# ------------------------------------------------------------------- route
# Station k sits at x = k * GAP. Clusters live in local x in [-2, 2], z in
# [-1.8, 1.8], depth y in [-0.4, 2]; the camera frames them on the right two
# thirds, leaving the left third for the type.
GAP = 9.5
SPANS = [  # (name, first bar, last bar)
    ("hook", 0, 2), ("logo", 2, 3), ("dashboard", 3, 5), ("transactions", 5, 7), ("budgets", 7, 9),
    ("import", 9, 11), ("portfolio", 11, 13), ("liabilities", 13, 15), ("recurring", 15, 17),
    ("notifications", 17, 19), ("reports", 19, 21), ("end", 21, 23),
]
STATION = {name: i for i, (name, _, _) in enumerate(SPANS)}
START = {name: bar(a) for name, a, _ in SPANS}
CENTERED = {"hook", "logo", "end"}


def at(name, x=0.0, y=0.0, z=0.0):
    return Vector((STATION[name] * GAP + x, y, z))


# Each card: (clip or still, width, local (x, depth, z), yaw°, delay in beats, kind)
# kind: "clip" = animated card clip, "flow" = captured interaction, "still" = png.
CLUSTERS = {
    "dashboard": [
        ("dashboard-0", 1.55, (-0.55, 0.0, 0.85), 8, 0.0, "clip"),
        ("dashboard-12", 1.25, (1.2, 0.5, 0.35), -10, 0.5, "clip"),
        ("dashboard-1", 1.45, (-0.9, 0.35, -0.9), 6, 1.0, "clip"),
        ("dashboard-5", 1.4, (0.95, 1.1, -1.25), -8, 1.5, "clip"),
        ("dashboard-6", 1.35, (-1.4, 1.6, 1.55), 10, 2.0, "clip"),
        ("dashboard-10", 1.2, (1.55, 1.7, 1.55), -12, 2.5, "clip"),
    ],
    "transactions": [
        ("phone-add-light", 0.95, (0.95, -0.1, 0.0), -12, 0.0, "flow"),
        ("calendar-0", 1.35, (-0.75, 0.4, 0.95), 10, 1.0, "clip"),
        ("transactions-top", 1.9, (-0.6, 0.9, -0.85), 8, 1.5, "still"),
    ],
    "budgets": [
        ("dashboard-14", 1.35, (0.95, 0.0, 0.1), -10, 0.0, "clip"),
        ("budget-1", 2.0, (-0.75, 0.7, 1.05), 8, 0.75, "clip"),
        ("calendar-1", 1.45, (-0.85, 0.5, -0.95), 8, 1.5, "clip"),
        ("budget-7", 2.0, (0.45, 1.3, -1.45), -6, 2.0, "clip"),
    ],
    "import": [
        ("phone-import-light", 0.95, (1.25, -0.1, 0.0), -12, 0.0, "flow"),
        ("import-preview", 2.2, (-0.55, 0.6, 0.55), 8, 1.0, "still"),
        ("import-done", 2.2, (-0.45, 1.0, -1.15), 8, 2.0, "still"),
    ],
    "portfolio": [
        ("investments-0", 1.2, (0.9, 0.0, 0.2), -10, 0.0, "clip"),
        ("holdings-0", 1.25, (-0.9, 0.3, 1.3), 10, 0.5, "clip"),
        ("holdings-2", 1.25, (-0.85, 0.5, 0.45), 10, 1.0, "clip"),
        ("investments-4", 1.15, (-0.95, 0.9, -0.85), 8, 1.5, "clip"),
        ("investments-10", 1.2, (2.0, 1.1, 1.25), -14, 2.0, "clip"),
        ("investments-8", 1.6, (1.8, 1.6, -1.25), -12, 2.5, "clip"),
    ],
    "liabilities": [
        ("liabilities-2", 1.35, (-0.55, 0.0, 0.75), 8, 0.0, "clip"),
        ("liabilities-1", 1.35, (1.05, 0.4, 0.95), -8, 0.5, "clip"),
        ("liabilities-3", 1.35, (0.75, 0.2, -0.75), -6, 1.0, "clip"),
        ("dashboard-11", 1.3, (-0.85, 0.8, -0.95), 10, 1.5, "clip"),
    ],
    "recurring": [
        ("desk-recurring-light", 3.0, (0.15, 0.2, -0.15), -6, 0.0, "flow"),
        ("recurring-0", 2.6, (0.1, 0.9, 1.45), -4, 1.0, "clip"),
    ],
    "notifications": [
        ("alerts-5", 2.2, (0.35, 1.2, -1.3), -6, 0.0, "clip"),
        ("alerts-2", 1.15, (-1.25, 0.9, 1.2), 10, 0.5, "clip"),
    ],
    "reports": [
        ("reports-1", 1.05, (-1.05, 0.3, 1.25), 10, 0.0, "clip"),
        ("reports-2", 1.05, (0.15, 0.3, 1.25), 0, 0.25, "clip"),
        ("reports-3", 1.05, (-1.05, 0.3, 0.45), 10, 0.5, "clip"),
        ("reports-4", 1.05, (0.15, 0.3, 0.45), 0, 0.75, "clip"),
        ("reports-9", 2.2, (-0.45, 0.6, -0.75), 6, 1.25, "clip"),
        ("reports-8", 1.55, (1.65, -0.3, -0.05), -16, 2.25, "clip"),
    ],
}

# Where cards fly in from, per station, so each feature arrives differently.
ENTRY = {
    "dashboard": Vector((3.0, -1.5, -2.2)), "transactions": Vector((0.0, -1.0, -3.2)), "budgets": Vector((3.2, -0.5, 1.5)),
    "import": Vector((-3.0, -1.5, 2.0)), "portfolio": Vector((2.5, -2.0, 2.5)), "liabilities": Vector((-2.8, -1.0, -2.2)),
    "recurring": Vector((0.0, -2.5, 2.8)), "notifications": Vector((0.0, -0.5, 3.0)), "reports": Vector((3.0, -2.0, -1.5)),
}


def place_card(station, src, width, local, yaw, delay, kind):
    if kind == "clip":
        path, movie = CLIP(src), True
    elif kind == "flow":
        path, movie = FLOW(src), True
    else:
        path, movie = STILLP(src), False
    crop = (0, 0, 3384, 1240) if src == "transactions-top" else None
    start = START[station] - 24 + beat(delay)
    frames = None
    if movie:
        img = bpy.data.images.load(path, check_existing=True)
        img.source = "MOVIE"
        frames = img.frame_duration
    ob, h = slab(f"{station}-{src}", path, width, crop=crop, movie=(frames, start) if movie else None)
    width *= 1.12
    p = at(station, local[0] * 1.02 - 0.3, local[1], local[2] * 0.86)
    rot = (math.radians(4), 0.0, math.radians(yaw))
    off = ENTRY[station]
    hidden = (0.001, 0.001, 0.001)
    key(ob, 0, loc=p + off, rot=(rot[0] + 0.5, rot[1] - 0.4, rot[2] + 0.7), scale=hidden)
    key(ob, start - 1, loc=p + off, rot=(rot[0] + 0.5, rot[1] - 0.4, rot[2] + 0.7), scale=hidden)
    key(ob, start, scale=(1, 1, 1))
    key(ob, start + 58, loc=p, rot=rot)
    interp(ob, "EXPO", "EASE_OUT")
    drift(ob, "location", 2, 0.035, 80, random.uniform(0, 50), start + 58)
    drift(ob, "rotation_euler", 2, 0.02, 110, random.uniform(0, 50), start + 58)
    return ob


random.seed(11)
for station, cards in CLUSTERS.items():
    for c in cards:
        place_card(station, *c)

# Notifications: the panel header, then each alert drops in on its own beat.
y_top = 1.55
w = 1.75
for i, name in enumerate(["notif-head", "notif-1", "notif-2", "notif-3", "notif-4"]):
    ob, h = slab(f"notif-{i}", STILLP(name), w, radius_px=30, depth=0.05)
    p = at("notifications", 0.75, -0.2 - i * 0.04, y_top - h / 2)
    y_top -= h + 0.05
    start = START["notifications"] - 10 + beat(0.75 * i)
    key(ob, 0, loc=p + Vector((0, -0.6, 2.6)), rot=(math.radians(-25), 0, math.radians(-8)), scale=(0.001, 0.001, 0.001))
    key(ob, start - 1, loc=p + Vector((0, -0.6, 2.6)), rot=(math.radians(-25), 0, math.radians(-8)), scale=(0.001, 0.001, 0.001))
    key(ob, start, scale=(1, 1, 1))
    key(ob, start + 40, loc=p, rot=(math.radians(3), 0, math.radians(-8)))
    interp(ob, "BACK", "EASE_OUT")

# ------------------------------------------------------------------- logos


def build_logo(name, center, assemble_at, size=2.4):
    """The Khazana mark from its SVG, extruded: emerald body, gold wedge and keyhole."""
    before = set(bpy.data.objects)
    bpy.ops.import_curve.svg(filepath=os.path.join(PUB, "brand", "khazana-mark.svg"))
    parts = [o for o in bpy.data.objects if o not in before and o.type == "CURVE"]
    parts.sort(key=lambda o: o.name)
    emerald = principled(f"{name}-emerald", EMERALD, rough=0.28, coat=1.0)
    gold = principled(f"{name}-gold", GOLD, rough=0.22, metallic=0.85, coat=0.5)
    rig = bpy.data.objects.new(name, None)
    bpy.context.collection.objects.link(rig)
    # Normalise: the SVG imports in XY, tiny; stand it up in XZ facing -Y.
    xs, ys = [], []
    for o in parts:
        for s in o.data.splines:
            for pt in list(s.bezier_points) + list(s.points):
                v = o.matrix_world @ Vector(pt.co[:3])
                xs.append(v.x)
                ys.append(v.y)
    cx, cy = (min(xs) + max(xs)) / 2, (min(ys) + max(ys)) / 2
    k = size / (max(ys) - min(ys))
    for i, o in enumerate(parts):
        o.data.extrude = 0.07 / k
        o.data.bevel_depth = 0.012 / k
        o.data.bevel_resolution = 4
        o.data.materials.clear()
        o.data.materials.append(gold if i in (1, 4, 5) else emerald)
        o.parent = rig
        o.matrix_parent_inverse.identity()
        # The keyhole (pieces 4, 5) sits in the body's plane; lift it forward so
        # it reads as an inlay instead of fighting the green for the same pixels.
        o.location = ((o.location.x - cx) * k, (o.location.y - cy) * k, 0.09 if i in (4, 5) else 0)
        o.scale = (k, k, k)
    rig.rotation_euler = (math.radians(90), 0, 0)
    rig.location = center
    # Assembly: each piece slides in from its own side; the keyhole last.
    for i, o in enumerate(parts):
        home = o.location.copy()
        offs = [Vector((-1.6, 0, 0)), Vector((1.4, 1.2, 0)), Vector((1.8, 0, 0)), Vector((1.4, -1.2, 0)), Vector((0, 0, -1.2)), Vector((0, 0, -1.2))][i % 6]
        t0 = assemble_at + [0, 8, 14, 20, 30, 30][i % 6]
        key(o, 0, loc=home + offs, scale=(0.0001, 0.0001, 0.0001))
        key(o, t0 - 1, loc=home + offs, scale=(0.0001, 0.0001, 0.0001))
        key(o, t0, scale=(k, k, k))
        key(o, t0 + 44, loc=home)
        interp(o, "EXPO", "EASE_OUT")
    key(rig, 0, rot=(math.radians(90), 0, math.radians(-28)))
    key(rig, assemble_at, rot=(math.radians(90), 0, math.radians(-28)))
    key(rig, assemble_at + bar(2), rot=(math.radians(90), 0, math.radians(14)))
    interp(rig, "SINE", "EASE_IN_OUT")
    return rig


build_logo("logo-reveal", at("logo", 0, 0.4, 0.35), START["logo"])
build_logo("logo-end", at("end", 0, 0.4, 0.75), START["end"] - 20, size=1.7)

# --------------------------------------------------------------- background
# Floating shapes along the whole route, behind the clusters, slowly turning.
white = principled("Shape white", SURFACE, rough=0.15, coat=1.0)
# A little self-light so white shapes read white, not grey, against the canvas.
_p = white.node_tree.nodes["Principled BSDF"]
_p.inputs["Emission Color"].default_value = SURFACE
_p.inputs["Emission Strength"].default_value = 0.55
gold_m = principled("Shape gold", GOLD, rough=0.25, metallic=0.9)
blue_glass = principled("Shape blue", ACCENT, rough=0.05, transmission=1.0, coat=1.0)
random.seed(4)
for i in range(44):
    x = random.uniform(-6, len(SPANS) * GAP + 4)
    y = random.uniform(5.0, 12.0)
    z = random.uniform(-3.6, 3.6)
    kind = random.random()
    if kind < 0.4:
        bpy.ops.mesh.primitive_cube_add(size=1, location=(x, y, z))
        ob = bpy.context.active_object
        ob.scale = (random.uniform(0.6, 1.4), 0.12, random.uniform(0.25, 0.5))
        bev = ob.modifiers.new("round", "BEVEL")
        bev.width = 0.12
        bev.segments = 8
        ob.data.materials.append(white)
    elif kind < 0.7:
        bpy.ops.mesh.primitive_torus_add(major_radius=random.uniform(0.25, 0.6), minor_radius=0.025, location=(x, y, z))
        ob = bpy.context.active_object
        ob.data.materials.append(white)
    elif kind < 0.88:
        bpy.ops.mesh.primitive_uv_sphere_add(radius=random.uniform(0.05, 0.12), location=(x, y, z))
        ob = bpy.context.active_object
        ob.data.materials.append(gold_m)
    else:
        bpy.ops.mesh.primitive_uv_sphere_add(radius=random.uniform(0.12, 0.22), location=(x, y, z))
        ob = bpy.context.active_object
        ob.data.materials.append(blue_glass)
    bpy.ops.object.shade_smooth()
    ob.rotation_euler = (random.uniform(0, 3), random.uniform(0, 3), random.uniform(0, 3))
    ob.keyframe_insert("rotation_euler", frame=0)
    ob.rotation_euler.z += random.uniform(-1.2, 1.2)
    ob.rotation_euler.x += random.uniform(-0.8, 0.8)
    ob.keyframe_insert("rotation_euler", frame=END)
    interp(ob, "LINEAR", "AUTO")
    drift(ob, "location", 2, 0.25, 140, random.uniform(0, 100))

# ------------------------------------------------------------------- camera

cam_data = bpy.data.cameras.new("Camera")
cam_data.lens_unit = "FOV"
cam_data.sensor_fit = "HORIZONTAL"
cam_data.angle = math.radians(31)
cam_data.dof.use_dof = False  # everything readable
cam = bpy.data.objects.new("Camera", cam_data)
bpy.context.collection.objects.link(cam)
scene.camera = cam
cam.rotation_euler = (math.radians(90), 0, 0)  # looking along +Y


def station_pose(name):
    """Camera position for a station: clusters framed on the right, or centred."""
    dx = 0.0 if name in CENTERED else -1.25
    return at(name, dx, -11.5, 0.15)


# Hold each station with a slow push, then glide to the next with a swoop.
for i, (name, a, b) in enumerate(SPANS):
    p = station_pose(name)
    s, e = bar(a), bar(b)
    arrive = s + (0 if i == 0 else 28)
    leave = e - 40
    key(cam, arrive, loc=p + Vector((0.0, -0.25, 0.0)), rot=(math.radians(90.6), 0, math.radians(1.2)))
    key(cam, leave, loc=p + Vector((0.15, 0.35, 0.05)), rot=(math.radians(89.6), 0, math.radians(-0.8)))
    if i + 1 < len(SPANS):
        nxt = station_pose(SPANS[i + 1][0])
        mid = (p + nxt) / 2 + Vector((0, -3.2, 0.6))
        key(cam, (leave + e + 28) // 2, loc=mid, rot=(math.radians(88), 0, math.radians(-5)))
key(cam, END, loc=station_pose("end") + Vector((0, 0.5, 0)), rot=(math.radians(90), 0, 0))
interp(cam, "SINE", "EASE_IN_OUT")

# Lights and the background light ride with the camera, so every station is lit alike.
area("Key", (-5.0, 3.0, 6.0), (math.radians(-35), math.radians(-25), 0), 6.0, 1600, parent=cam)
area("Fill", (6.0, -1.0, 2.0), (0, math.radians(55), 0), 6.0, 380, parent=cam)
area("Rim", (2.0, 6.0, -12.0), (math.radians(160), 0, 0), 5.0, 700, parent=cam)
for name, color, pos, size, strength in (
    ("glow-blue", ACCENT, (3.5, -1.0, -24.0), 26, 0.05),
    ("glow-gold", GOLD, (-6.0, 3.0, -26.0), 20, 0.07),
    ("glow-blue-2", ACCENT, (-2.0, -5.0, -28.0), 22, 0.035),
):
    bpy.ops.mesh.primitive_plane_add(size=1)
    g = bpy.context.active_object
    g.name = name
    g.data.materials.append(glow_material(name, color, strength))
    g.parent = cam
    g.location = pos
    g.scale = (size, size, 1)
    g.visible_shadow = False
    for idx, amp, sc in ((0, 3.0, 220), (1, 2.0, 260)):
        drift(g, "location", idx, amp, sc, random.uniform(0, 100))

render(scene, os.path.join(PUB, "blender", "explainer-16x9"), still=STILL, frames=FRAMES)
