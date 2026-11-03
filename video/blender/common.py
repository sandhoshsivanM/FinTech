"""
Shared building blocks for the Blender films: Zentra palette, slabs made from
app captures, materials, lights, and keyframe helpers. Blender 5.x.
"""
import math
import os

import bmesh
import bpy
from mathutils import Vector

FPS = 60
BAR = 0.54546 * 4 * FPS  # 130.9 frames: the music's bar (110 BPM)


def bar(n):
    return round(n * BAR)


def beat(n):
    return round(n * 0.54546 * FPS)


# ------------------------------------------------------------------ palette
# Zentra light tokens (packages/domain-ts/tokens.css) and the brand mark only.

def srgb(hex_):
    h = hex_.lstrip("#")
    c = [int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    return (*[v / 12.92 if v <= 0.04045 else ((v + 0.055) / 1.055) ** 2.4 for v in c], 1.0)


CANVAS = srgb("#F2F2F2")
SURFACE = srgb("#FFFFFF")
LINE = srgb("#E6E6E8")
ACCENT = srgb("#1C6FFB")      # accent-glow
GOLD = srgb("#EBCB7C")        # brand gold
GOLD_DEEP = srgb("#CFA552")
EMERALD = srgb("#2E7A5E")     # brand emerald
EMERALD_DEEP = srgb("#1F5C46")

# ------------------------------------------------------------------- scene


def setup_scene(width, height, end, samples=64):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE"
    scene.render.fps = FPS
    scene.render.resolution_x, scene.render.resolution_y = width, height
    scene.render.resolution_percentage = 100
    scene.frame_start, scene.frame_end = 0, end
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    scene.render.use_motion_blur = True
    scene.render.motion_blur_shutter = 0.5
    ee = scene.eevee
    ee.taa_render_samples = samples
    ee.use_raytracing = True
    ee.use_shadows = True
    ee.shadow_ray_count = 2
    ee.shadow_step_count = 8
    ee.use_fast_gi = True

    # The camera sees the canvas token exactly; everything else is lit lower,
    # so the lamps give real shape and shadows.
    world = bpy.data.worlds.new("Canvas")
    scene.world = world
    world.use_nodes = True
    nt = world.node_tree
    bg = nt.nodes["Background"]
    bg.inputs["Color"].default_value = CANVAS
    bg.inputs["Strength"].default_value = 0.45
    seen = nt.nodes.new("ShaderNodeBackground")
    seen.inputs["Color"].default_value = CANVAS
    lp = nt.nodes.new("ShaderNodeLightPath")
    mix = nt.nodes.new("ShaderNodeMixShader")
    nt.links.new(lp.outputs["Is Camera Ray"], mix.inputs["Fac"])
    nt.links.new(bg.outputs[0], mix.inputs[1])
    nt.links.new(seen.outputs[0], mix.inputs[2])
    nt.links.new(mix.outputs[0], nt.nodes["World Output"].inputs["Surface"])
    return scene


# --------------------------------------------------------------- keyframes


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
    out = []
    for layer in act.layers:
        for strip in layer.strips:
            for bag in strip.channelbags:
                out.extend(bag.fcurves)
    return out


def interp(obj, mode="EXPO", easing="EASE_OUT", path=None, after=None):
    for fc in all_fcurves(obj):
        if path and fc.data_path != path:
            continue
        for k in fc.keyframe_points:
            if after is None or k.co[0] >= after:
                k.interpolation = mode
                k.easing = easing


def drift(obj, path, index, strength, scale, phase, start=0, end=100000):
    """Slow organic wobble on one channel, via an F-curve noise modifier."""
    if not all_fcurves(obj):
        obj.keyframe_insert(path, frame=0)
    for fc in all_fcurves(obj):
        if fc.data_path == path and fc.array_index == index:
            m = fc.modifiers.new("NOISE")
            m.scale = scale
            m.strength = strength
            m.phase = phase
            m.use_restricted_range = True
            m.frame_start = start
            m.frame_end = end
            m.blend_in = 30
            return
    obj.keyframe_insert(path, frame=0)
    drift(obj, path, index, strength, scale, phase, start, end)


# ---------------------------------------------------------------- materials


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


def face_material(name, image, movie_frames=None, movie_start=0):
    """App capture at its exact colours (emission), a clear coat for gloss."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    p = nt.nodes["Principled BSDF"]
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = image
    tex.interpolation = "Cubic"
    tex.extension = "EXTEND"
    if movie_frames:
        tex.image_user.frame_duration = movie_frames
        tex.image_user.frame_start = movie_start
        tex.image_user.use_auto_refresh = True
    p.inputs["Base Color"].default_value = (0, 0, 0, 1)
    nt.links.new(tex.outputs["Color"], p.inputs["Emission Color"])
    p.inputs["Emission Strength"].default_value = 1.0
    p.inputs["Roughness"].default_value = 0.5
    p.inputs["Coat Weight"].default_value = 0.35
    p.inputs["Coat Roughness"].default_value = 0.04
    p.inputs["Specular IOR Level"].default_value = 0.3
    return m


_body = {}


def body_materials():
    if not _body:
        _body["body"] = principled("Card body", SURFACE, rough=0.12, coat=1.0)
        _body["edge"] = principled("Card edge", SURFACE, rough=0.05, coat=1.0, transmission=0.35)
    return _body["body"], _body["edge"]


# -------------------------------------------------------------------- slabs


def slab(name, path, width, crop=None, radius_px=72, depth=0.07, movie=None):
    """
    A rounded card slab with an app capture on its front face. Front faces -Y.
    crop = (x0, y0, x1, y1) in image pixels. movie = (frames, start_frame) for
    a video capture that plays from start_frame.
    """
    img = bpy.data.images.load(path, check_existing=True)
    if movie:
        img.source = "MOVIE"
    iw, ih = img.size
    x0, y0, x1, y1 = crop or (0, 0, iw, ih)
    cw, ch = x1 - x0, y1 - y0
    h = width * ch / cw
    r = min(width * radius_px / cw, h / 2.05, width / 2.05)
    bm = bmesh.new()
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
    uv = bm.loops.layers.uv.new()
    for loop in ff.loops:
        x, _, z = loop.vert.co
        u = (x0 + (x + width / 2) / width * cw) / iw
        v = 1 - (y0 + (h / 2 - z) / h * ch) / ih
        loop[uv].uv = (u, v)
    ff.material_index = 0
    bf.material_index = 1
    for f in sides:
        f.material_index = 2
    me = bpy.data.meshes.new(name)
    bm.to_mesh(me)
    bm.free()
    ob = bpy.data.objects.new(name, me)
    bpy.context.collection.objects.link(ob)
    body, edge = body_materials()
    me.materials.append(face_material(name, img, *(movie or (None, 0))))
    me.materials.append(body)
    me.materials.append(edge)
    bev = ob.modifiers.new("edge", "BEVEL")
    bev.width = 0.012
    bev.segments = 4
    bev.limit_method = "ANGLE"
    bev.harden_normals = True
    ob.rotation_mode = "XYZ"
    return ob, h


def bead(name, loc, size, mat):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=64, ring_count=32, radius=size, location=loc)
    ob = bpy.context.active_object
    ob.name = name
    bpy.ops.object.shade_smooth()
    ob.data.materials.append(mat)
    return ob


def area(name, loc, rot, size, energy, color=(1, 1, 1), parent=None):
    l = bpy.data.lights.new(name, "AREA")
    l.size = size
    l.energy = energy
    l.color = color
    ob = bpy.data.objects.new(name, l)
    ob.location = loc
    ob.rotation_euler = rot
    bpy.context.collection.objects.link(ob)
    if parent:
        ob.parent = parent
    return ob


def glow_material(name, color, strength=0.07):
    """A soft radial pool of one palette colour, transparent at its edge."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    out = nt.nodes.new("ShaderNodeOutputMaterial")
    mix = nt.nodes.new("ShaderNodeMixShader")
    transp = nt.nodes.new("ShaderNodeBsdfTransparent")
    em = nt.nodes.new("ShaderNodeEmission")
    em.inputs["Color"].default_value = color
    grad = nt.nodes.new("ShaderNodeTexGradient")
    grad.gradient_type = "SPHERICAL"
    tc = nt.nodes.new("ShaderNodeTexCoord")
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].color = (0, 0, 0, 1)
    ramp.color_ramp.elements[1].color = (strength, strength, strength, 1)
    nt.links.new(tc.outputs["Object"], grad.inputs["Vector"])
    nt.links.new(grad.outputs["Fac"], ramp.inputs["Fac"])
    nt.links.new(ramp.outputs["Color"], mix.inputs["Fac"])
    nt.links.new(transp.outputs[0], mix.inputs[1])
    nt.links.new(em.outputs[0], mix.inputs[2])
    nt.links.new(mix.outputs[0], out.inputs["Surface"])
    m.surface_render_method = "BLENDED"
    return m


def render(scene, out_dir, still=None, frames=None):
    os.makedirs(out_dir, exist_ok=True)
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGB"
    scene.render.image_settings.color_depth = "8"
    if still is not None:
        scene.frame_set(still)
        scene.render.filepath = os.path.join(out_dir, f"still-{still:04d}.png")
        bpy.ops.render.render(write_still=True)
        return
    if frames:
        a, b = frames.split("-")
        scene.frame_start, scene.frame_end = int(a), int(b)
    scene.render.filepath = os.path.join(out_dir, "")
    bpy.ops.render.render(animation=True)
