"""
Khazana launch film: the card cascade, built and rendered in Blender.

The app's real cards (public/cards-light/*.png, captured from the light theme)
become thick glossy slabs that sweep in on the beat, settle into a fan, then
roll through a turn while the camera drifts. Colours come only from Khazana's
Zentra light tokens (packages/domain-ts/tokens.css); the view transform is
Standard so they land on screen exactly.

  blender -b --factory-startup --python blender/cascade.py -- [--portrait|--landscape] [--frames A-B] [--still N] [--out DIR]
"""
import math
import os
import sys

import bmesh
import bpy
from mathutils import Vector

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)

args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
PORTRAIT = "--landscape" not in args
OUT = args[args.index("--out") + 1] if "--out" in args else os.path.join(ROOT, "public", "blender", "cascade-" + ("9x16" if PORTRAIT else "16x9"))
STILL = int(args[args.index("--still") + 1]) if "--still" in args else None
FRAMES = args[args.index("--frames") + 1] if "--frames" in args else None

FPS = 60
BAR = 0.54546 * 4 * FPS  # 130.9 frames, the music's bar (110 BPM)
DROP = round(2 * BAR)
END = round(7 * BAR) + 60


def bar(n):
    return round(n * BAR)


def beat(n):
    return round(n * 0.54546 * FPS)


# ------------------------------------------------------------------ palette

def srgb(hex_):
    """Zentra token (sRGB hex) -> linear RGBA for Blender."""
    h = hex_.lstrip("#")
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    lin = [v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c]
    return (*lin, 1.0)


CANVAS = srgb("#F2F2F2")
SURFACE = srgb("#FFFFFF")
LINE = srgb("#E6E6E8")
ACCENT = srgb("#1C6FFB")   # accent-glow
GOLD = srgb("#EBCB7C")     # brand mark gold

# ------------------------------------------------------------------- scene

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.render.engine = "BLENDER_EEVEE"
scene.render.fps = FPS
scene.render.resolution_x, scene.render.resolution_y = (1080, 1920) if PORTRAIT else (1920, 1080)
scene.render.resolution_percentage = 100
scene.frame_start, scene.frame_end = 0, END
scene.view_settings.view_transform = "Standard"
scene.view_settings.look = "None"
scene.render.film_transparent = False
scene.render.use_motion_blur = True
scene.render.motion_blur_shutter = 0.5
ee = scene.eevee
ee.taa_render_samples = 64
ee.use_raytracing = True
ee.ray_tracing_options.resolution_scale = "1"
ee.use_shadows = True
ee.shadow_ray_count = 2
ee.shadow_step_count = 8
ee.use_fast_gi = True

world = bpy.data.worlds.new("Canvas")
scene.world = world
world.use_nodes = True
# The camera sees the canvas token exactly; everything else is lit by the
# world at a lower level, so the lamps give real shape and shadows.
wnt = world.node_tree
bg = wnt.nodes["Background"]
bg.inputs["Color"].default_value = CANVAS
bg.inputs["Strength"].default_value = 0.45
seen = wnt.nodes.new("ShaderNodeBackground")
seen.inputs["Color"].default_value = CANVAS
seen.inputs["Strength"].default_value = 1.0
lp = wnt.nodes.new("ShaderNodeLightPath")
wmix = wnt.nodes.new("ShaderNodeMixShader")
wnt.links.new(lp.outputs["Is Camera Ray"], wmix.inputs["Fac"])
wnt.links.new(bg.outputs[0], wmix.inputs[1])
wnt.links.new(seen.outputs[0], wmix.inputs[2])
wnt.links.new(wmix.outputs[0], wnt.nodes["World Output"].inputs["Surface"])

# ------------------------------------------------------------------ helpers


def ease_keys(obj, path, mode="EASE_OUT", interp="EXPO"):
    if obj.animation_data and obj.animation_data.action:
        for fc in obj.animation_data.action.fcurves if hasattr(obj.animation_data.action, "fcurves") else []:
            if fc.data_path == path:
                for k in fc.keyframe_points:
                    k.interpolation = interp
                    k.easing = mode


def key(obj, frame, loc=None, rot=None, scale=None):
    if loc is not None:
        obj.location = loc
        obj.keyframe_insert("location", frame=frame)
    if rot is not None:
        obj.rotation_euler = rot
        obj.keyframe_insert("rotation_euler", frame=frame)
    if scale is not None:
        obj.scale = scale
        obj.keyframe_insert("scale", frame=frame)


def all_fcurves(obj):
    ad = obj.animation_data
    if not ad or not ad.action:
        return []
    act = ad.action
    if hasattr(act, "fcurves"):
        return list(act.fcurves)
    # Blender 5 layered actions: channel bags per slot.
    out = []
    for layer in act.layers:
        for strip in layer.strips:
            for bag in strip.channelbags:
                out.extend(bag.fcurves)
    return out


def set_interp(obj, interp, easing):
    for fc in all_fcurves(obj):
        for k in fc.keyframe_points:
            k.interpolation = interp
            k.easing = easing


def principled(name, base, rough=0.2, coat=0.0, transmission=0.0, ior=1.45, metallic=0.0):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    p = m.node_tree.nodes["Principled BSDF"]
    p.inputs["Base Color"].default_value = base
    p.inputs["Roughness"].default_value = rough
    p.inputs["Metallic"].default_value = metallic
    p.inputs["Coat Weight"].default_value = coat
    p.inputs["Coat Roughness"].default_value = 0.05
    p.inputs["Transmission Weight"].default_value = transmission
    p.inputs["IOR"].default_value = ior
    return m


def card_face_material(path):
    """The app card, shown at its true colours (emission), with a clear coat on top for gloss."""
    m = bpy.data.materials.new(os.path.basename(path))
    m.use_nodes = True
    nt = m.node_tree
    p = nt.nodes["Principled BSDF"]
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = bpy.data.images.load(path)
    tex.image.colorspace_settings.name = "sRGB"
    tex.interpolation = "Cubic"
    # Base black + full emission: the face shows the capture's exact colours,
    # unaffected by the lights; only the clear coat reacts, for gloss.
    p.inputs["Base Color"].default_value = (0, 0, 0, 1)
    nt.links.new(tex.outputs["Color"], p.inputs["Emission Color"])
    p.inputs["Emission Strength"].default_value = 1.0
    p.inputs["Roughness"].default_value = 0.5
    p.inputs["Coat Weight"].default_value = 0.35
    p.inputs["Coat Roughness"].default_value = 0.04
    p.inputs["Specular IOR Level"].default_value = 0.3
    return m


BODY = principled("Card body", SURFACE, rough=0.12, coat=1.0)
EDGE_GLASS = principled("Card edge", SURFACE, rough=0.05, coat=1.0, transmission=0.35)


def slab(name, png, width, depth=0.07, radius_px=72):
    """A rounded card slab with the PNG on its front face (+Y faces the camera after rotation)."""
    img = bpy.data.images.load(png)
    w_px, h_px = img.size
    h = width * h_px / w_px
    r = width * radius_px / w_px
    bm = bmesh.new()
    # Rounded rectangle outline in XZ (front faces -Y, toward the camera).
    seg = 12
    pts = []
    for cx, cz, a0 in ((width / 2 - r, h / 2 - r, 0), (-width / 2 + r, h / 2 - r, 90), (-width / 2 + r, -h / 2 + r, 180), (width / 2 - r, -h / 2 + r, 270)):
        for i in range(seg + 1):
            a = math.radians(a0 + 90 * i / seg)
            pts.append((cx + r * math.cos(a), cz + r * math.sin(a)))
    front = [bm.verts.new((x, -depth / 2, z)) for x, z in pts]
    back = [bm.verts.new((x, depth / 2, z)) for x, z in pts]
    ff = bm.faces.new(list(reversed(front)))
    bf = bm.faces.new(back)
    n = len(pts)
    sides = [bm.faces.new((front[i], front[(i + 1) % n], back[(i + 1) % n], back[i])) for i in range(n)]
    bm.normal_update()
    uv = bm.loops.layers.uv.new()
    for loop in ff.loops:
        x, _, z = loop.vert.co
        loop[uv].uv = ((x + width / 2) / width, (z + h / 2) / h)
    ff.material_index = 0
    bf.material_index = 1
    for f in sides:
        f.material_index = 2
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(ob)
    me.materials.append(card_face_material(png))
    me.materials.append(BODY)
    me.materials.append(EDGE_GLASS)
    # Soften the slab's edges so they catch light like the reference's cards.
    bev = ob.modifiers.new("edge", "BEVEL")
    bev.width = 0.012
    bev.segments = 4
    bev.limit_method = "ANGLE"
    bev.harden_normals = True
    me.shade_smooth() if hasattr(me, "shade_smooth") else None
    return ob, h


def bead(name, loc, size, mat):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=64, ring_count=32, radius=size, location=loc)
    ob = bpy.context.active_object
    ob.name = name
    bpy.ops.object.shade_smooth()
    ob.data.materials.append(mat)
    return ob


# ------------------------------------------------------------------- lights

def area(name, loc, rot, size, energy, color=(1, 1, 1)):
    l = bpy.data.lights.new(name, "AREA")
    l.size = size
    l.energy = energy
    l.color = color
    l.use_shadow = True
    ob = bpy.data.objects.new(name, l)
    ob.location = loc
    ob.rotation_euler = rot
    bpy.context.collection.objects.link(ob)
    return ob


area("Key", (-4.0, -5.0, 6.0), (math.radians(55), 0, math.radians(-35)), 5.0, 1400)
area("Fill", (5.0, -4.0, 1.0), (math.radians(80), 0, math.radians(50)), 6.0, 260)
area("Rim", (2.0, 5.0, 4.0), (math.radians(-60), 0, math.radians(160)), 4.0, 500)

# A soft pool of the app's accent blue behind the cards, low and wide.
glow_mat = bpy.data.materials.new("Accent glow")
glow_mat.use_nodes = True
nt = glow_mat.node_tree
nt.nodes.clear()
out = nt.nodes.new("ShaderNodeOutputMaterial")
mix = nt.nodes.new("ShaderNodeMixShader")
transp = nt.nodes.new("ShaderNodeBsdfTransparent")
em = nt.nodes.new("ShaderNodeEmission")
em.inputs["Color"].default_value = ACCENT
em.inputs["Strength"].default_value = 1.0
grad = nt.nodes.new("ShaderNodeTexGradient")
grad.gradient_type = "SPHERICAL"
tc = nt.nodes.new("ShaderNodeTexCoord")
mp = nt.nodes.new("ShaderNodeMapping")
ramp = nt.nodes.new("ShaderNodeValToRGB")
ramp.color_ramp.elements[0].color = (0, 0, 0, 1)
ramp.color_ramp.elements[1].position = 1.0
ramp.color_ramp.elements[1].color = (0.07, 0.07, 0.07, 1)
nt.links.new(tc.outputs["Object"], mp.inputs["Vector"])
nt.links.new(mp.outputs["Vector"], grad.inputs["Vector"])
nt.links.new(grad.outputs["Fac"], ramp.inputs["Fac"])
nt.links.new(ramp.outputs["Color"], mix.inputs["Fac"])
nt.links.new(transp.outputs[0], mix.inputs[1])
nt.links.new(em.outputs[0], mix.inputs[2])
nt.links.new(mix.outputs[0], out.inputs["Surface"])
glow_mat.surface_render_method = "BLENDED"
bpy.ops.mesh.primitive_plane_add(size=1, location=(0.6, 5.5, 0.8), rotation=(math.radians(90), 0, 0))
glow = bpy.context.active_object
glow.scale = (40, 40, 1)  # far wider than the frame, so its edge never shows
glow.data.materials.append(glow_mat)
glow.visible_shadow = False

# -------------------------------------------------------------------- cards

CARDS = ["category", "wallet", "goalsaved", "budgets", "inout", "balance"]
WIDTH = 1.5
rig = bpy.data.objects.new("Fan", None)
bpy.context.collection.objects.link(rig)


def slot(i):
    """Settled place of card i (0 = front): down-left in front, up-right behind."""
    if PORTRAIT:
        x, y, z = -0.42 + i * 0.27, i * 0.5, -2.05 + i * 0.74
    else:
        x, y, z = -1.9 + i * 0.68, i * 0.5, -1.0 + i * 0.36
    return Vector((x, y, z)), (math.radians(10), 0.0, math.radians(-34 + i * 1.8))


slabs = []
for i, name in enumerate(CARDS):
    ob, h = slab(name, os.path.join(ROOT, "public", "cards-light", f"{name}.png"), WIDTH)
    ob.parent = rig
    ob.rotation_mode = "XYZ"
    p, r = slot(i)
    # Back cards are dealt first, so each new card lands in front, every half beat.
    order = len(CARDS) - 1 - i
    start = DROP + round(order * beat(0.5))
    land = start + 56
    off = Vector((2.6, -1.4, -2.4))
    key(ob, 0, loc=p + off, rot=(r[0] - 0.6, r[1] + 0.5, r[2] - 0.9), scale=(0.001, 0.001, 0.001))
    key(ob, start - 1, loc=p + off, rot=(r[0] - 0.6, r[1] + 0.5, r[2] - 0.9), scale=(0.001, 0.001, 0.001))
    key(ob, start, scale=(1, 1, 1))
    key(ob, land, loc=p, rot=r)
    set_interp(ob, "EXPO", "EASE_OUT")
    # The ripple: once the fan is whole, a tilt runs from the back card to the
    # front one and settles, like riffling a deck.
    w0 = bar(5) + 10 + order * 9
    key(ob, w0, rot=r)
    key(ob, w0 + 34, rot=(r[0] + 0.12, r[1], r[2] + 0.42))
    key(ob, w0 + 92, rot=r)
    for fc in all_fcurves(ob):
        if fc.data_path == "rotation_euler":
            for k in fc.keyframe_points:
                if k.co[0] >= w0:
                    k.interpolation = "SINE"
                    k.easing = "EASE_IN_OUT"
    # Constant gentle float once settled.
    for fc in all_fcurves(ob):
        if fc.data_path == "location" and fc.array_index == 2:
            mod = fc.modifiers.new("NOISE")
            mod.scale = 90
            mod.strength = 0.03
            mod.phase = i * 7
            mod.use_restricted_range = True
            mod.frame_start = land
            mod.frame_end = END + 1
            mod.blend_in = 30
    slabs.append(ob)

# The fan rolls once it's whole: a slow turn that shows the slabs' depth.
rig.rotation_mode = "XYZ"
key(rig, 0, rot=(0, 0, 0))
key(rig, bar(5) - 10, rot=(0, 0, 0))
key(rig, END, rot=(math.radians(-4), 0, math.radians(18)))
set_interp(rig, "SINE", "EASE_IN_OUT")

# Glass beads in palette colours: clear, accent blue, brand gold.
clear = principled("Bead clear", SURFACE, rough=0.02, transmission=1.0, ior=1.45)
blue = principled("Bead blue", ACCENT, rough=0.04, transmission=1.0, ior=1.45, coat=1.0)
gold = principled("Bead gold", GOLD, rough=0.18, metallic=1.0)
b1 = bead("bead-clear", (1.05 if PORTRAIT else 2.3, -1.2, 1.25 if PORTRAIT else 1.0), 0.16, clear)
b2 = bead("bead-blue", (-0.8 if PORTRAIT else -2.5, -0.6, -1.7 if PORTRAIT else -1.3), 0.11, blue)
b3 = bead("bead-gold", (0.75 if PORTRAIT else 1.4, 1.6, 2.6 if PORTRAIT else 1.9), 0.07, gold)
for b, ph in ((b1, 0), (b2, 1.7), (b3, 3.1)):
    key(b, 0, loc=b.location.copy())
    key(b, END, loc=b.location + Vector((0, 0, 0.25 if b is not b2 else -0.2)))
    set_interp(b, "SINE", "EASE_IN_OUT")

# ------------------------------------------------------------------- camera

cam_data = bpy.data.cameras.new("Camera")
cam_data.lens_unit = "FOV"
cam_data.angle = math.radians(30)
cam_data.dof.use_dof = False  # everything sharp: the cards must be readable
cam = bpy.data.objects.new("Camera", cam_data)
bpy.context.collection.objects.link(cam)
scene.camera = cam
target = bpy.data.objects.new("Target", None)
bpy.context.collection.objects.link(target)
track = cam.constraints.new("TRACK_TO")
track.target = target
track.track_axis = "TRACK_NEGATIVE_Z"
track.up_axis = "UP_Y"

dist = 9.4 if PORTRAIT else 6.8
key(cam, 0, loc=(0.35, -dist - 0.6, -0.2))
key(cam, bar(5), loc=(0.0, -dist, 0.0))
key(cam, END, loc=(-0.3, -dist + 0.9, 0.35))
set_interp(cam, "SINE", "EASE_IN_OUT")
key(target, 0, loc=(0.1, 1.4, 0.0))
key(target, END, loc=(0.15, 1.4, 0.25))
set_interp(target, "SINE", "EASE_IN_OUT")

# ------------------------------------------------------------------- render

os.makedirs(OUT, exist_ok=True)
scene.render.image_settings.file_format = "PNG"
scene.render.image_settings.color_mode = "RGB"
scene.render.image_settings.color_depth = "8"
if STILL is not None:
    scene.frame_set(STILL)
    scene.render.filepath = os.path.join(OUT, f"still-{STILL:04d}.png")
    bpy.ops.render.render(write_still=True)
else:
    if FRAMES:
        a, b = FRAMES.split("-")
        scene.frame_start, scene.frame_end = int(a), int(b)
    scene.render.filepath = os.path.join(OUT, "")
    bpy.ops.render.render(animation=True)
