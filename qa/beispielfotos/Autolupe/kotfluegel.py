"""Beispielbild „Kotflügel vorn rechts“ für Autolupe: selbst gerechnet (Blender, Cycles), kein Foto eines echten Autos.
Aufruf: python kotfluegel.py <ziel.png> [breite] [proben]   (braucht das Paket bpy)
Zeigt eine Delle über dem Radlauf und Kratzer dahinter, ohne Marke, ohne Kennzeichen, ohne Personen."""
import sys, math
import numpy as np
import bpy
from mathutils import Vector

out = sys.argv[1]
width = int(sys.argv[2]) if len(sys.argv) > 2 else 900
samples = int(sys.argv[3]) if len(sys.argv) > 3 else 64

bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
rng = np.random.default_rng(4)

WHEEL = (0.0, 0.335)   # Mitte des Rades (x, z)
R_ARCH = 0.372
DENT = (0.20, 0.775)
AXIS_Y = -0.115


def catmull(points, n):
    pts = np.array(points, float)
    pts = np.vstack([2 * pts[0] - pts[1], pts, 2 * pts[-1] - pts[-2]])
    res = []
    for i in range(1, len(pts) - 2):
        t = np.linspace(0, 1, 60, endpoint=False)[:, None]
        p0, p1, p2, p3 = pts[i - 1], pts[i], pts[i + 1], pts[i + 2]
        res.append(0.5 * ((2 * p1) + (-p0 + p2) * t + (2 * p0 - 5 * p1 + 4 * p2 - p3) * t**2 + (-p0 + 3 * p1 - 3 * p2 + p3) * t**3))
    c = np.vstack(res + [pts[-2][None]])
    s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(c, axis=0), axis=1))]
    u = np.linspace(0, s[-1], n)
    return np.c_[np.interp(u, s, c[:, 0]), np.interp(u, s, c[:, 1])]


def material(name, color, rough=0.5, metal=0.0, coat=0.0, spec=0.5):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    b = m.node_tree.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (*color, 1)
    b.inputs["Roughness"].default_value = rough
    b.inputs["Metallic"].default_value = metal
    b.inputs["Coat Weight"].default_value = coat
    b.inputs["Coat Roughness"].default_value = 0.03
    b.inputs["Specular IOR Level"].default_value = spec
    return m


def mesh_object(name, verts, faces, mat, smooth=True):
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(v) for v in verts], [], [tuple(f) for f in faces])
    me.materials.append(mat)
    if smooth:
        me.polygons.foreach_set("use_smooth", [True] * len(me.polygons))
    ob = bpy.data.objects.new(name, me)
    scene.collection.objects.link(ob)
    return ob


# ---------------------------------------------------------------- Karosserie
NX, NT = 1050, 620
profile = catmull([(-0.12, 0.15), (-0.05, 0.24), (-0.012, 0.38), (0.0, 0.52), (-0.004, 0.64), (-0.022, 0.735), (-0.055, 0.82),
                   (-0.125, 0.895), (-0.27, 0.950), (-0.55, 0.995), (-0.95, 1.03)], NT)
xs = np.linspace(-1.05, 1.12, NX)
X, T = np.meshgrid(xs, np.arange(NT), indexing="ij")
Y = profile[T, 0].copy()
Z = profile[T, 1].copy()
f = np.clip((X - 0.42) / 0.7, 0, None)
Y -= 0.42 * f**2.4                       # Front zieht nach innen
Z -= 0.13 * f**1.8 * (Z / 0.9)**2        # Haube fällt nach vorn
Y -= 0.03 * np.clip((-X - 0.5) / 0.6, 0, None)**2


def g(d, w):
    return np.exp(-(d / w)**2)


side = Y > -0.35
# Sicke auf Höhe der Türgriffe, zur Front auslaufend
crease = 0.70 + 0.035 * np.clip(X + 0.6, 0, 2)
fade = np.clip((0.55 - X) / 0.4, 0, 1)
Y += 0.010 * fade * (1 / (1 + np.exp(-(crease - Z) / 0.006))) * np.exp(-np.clip(crease - Z, 0, None) / 0.12)
# Radlauf mit Kante
D = np.hypot(X - WHEEL[0], Z - WHEEL[1])
flare = np.clip((Z - 0.2) / 0.1, 0, 1)
Y += 0.016 * np.exp(-np.clip(D - R_ARCH, 0, None) / 0.035) * side
# Delle: weich eingedrückt mit leichtem Wulst
rd = np.hypot((X - DENT[0]) / 1.35, Z - DENT[1])
Y += (-0.017 * g(rd, 0.047) + 0.0022 * g(rd - 0.075, 0.022)) * side
rd2 = np.hypot((X - DENT[0] - 0.06) / 1.0, Z - DENT[1] - 0.022)
Y += -0.006 * g(rd2, 0.022) * side


def seg_dist(px, pz, a, b):
    ax, az = a; bx, bz = b
    t = np.clip(((px - ax) * (bx - ax) + (pz - az) * (bz - az)) / ((bx - ax)**2 + (bz - az)**2), 0, 1)
    return np.hypot(px - ax - t * (bx - ax), pz - az - t * (bz - az))


def poly(px, pz, pts):
    return np.min([seg_dist(px, pz, a, b) for a, b in zip(pts, pts[1:])], axis=0)


# Spalten: Tür, Haube, Stoßfänger
door = poly(X, Z, [(-0.60, 0.10), (-0.585, 0.5), (-0.56, 0.80), (-0.57, 0.93)])
hood = np.abs(Y + 0.165 + 0.42 * f**2.4 + 0.02 * np.clip(X, 0, 1))
hood = np.where(Z > 0.8 - 0.13 * f**1.8, hood, 9)
bumper = poly(X, Z, [(0.355, 0.44), (0.43, 0.475), (0.50, 0.53), (0.56, 0.61), (0.592, 0.665)])
bumper = np.where(side, bumper, 9)
gapdist = np.minimum(np.minimum(np.where(side, door, 9), hood), bumper)
gap = np.clip(1.25 - gapdist / 0.0032, 0, 1)
Y -= 0.012 * g(gapdist, 0.0042) * side
Z -= 0.010 * g(hood, 0.0042)
# Scheinwerfer
lamp_poly = [(0.60, 0.665), (0.66, 0.775), (0.80, 0.80), (1.12, 0.76), (1.12, 0.62), (0.80, 0.625)]


def inside(px, pz, pts):
    r = np.zeros(px.shape, bool)
    j = len(pts) - 1
    for i in range(len(pts)):
        (xi, zi), (xj, zj) = pts[i], pts[j]
        r ^= ((zi > pz) != (zj > pz)) & (px < (xj - xi) * (pz - zi) / (zj - zi + 1e-12) + xi)
        j = i
    return r


edge = poly(X, Z, lamp_poly + lamp_poly[:1])
sd = np.where(inside(X, Z, lamp_poly), -edge, edge)
lamp = np.where(side, np.clip(0.5 - sd / 0.004, 0, 1), 0)
gap = np.maximum(gap, np.where(side, np.clip(1.2 - np.abs(sd) / 0.0032, 0, 1), 0))
# Kratzer hinter dem Radlauf: drei flache Züge, unterbrochen
scr = np.zeros_like(X)
for pts, w, s in [([(-0.52, 0.595), (-0.40, 0.612), (-0.27, 0.640)], 0.0024, 1.0), ([(-0.50, 0.577), (-0.38, 0.596), (-0.31, 0.611)], 0.0015, .9),
                  ([(-0.45, 0.622), (-0.36, 0.634), (-0.25, 0.662)], 0.0013, .75)]:
    d = poly(X, Z, pts)
    wob = w * (0.95 + 0.45 * np.sin(X * 61 + s * 5) * np.sin(X * 23) + 0.15 * np.sin(X * 310))
    scr = np.maximum(scr, s * np.clip(1.4 - d / np.clip(wob, 0.0005, 1), 0, 1))
scr *= side
Y -= 0.0008 * scr

keep = ~((D < R_ARCH) & side)
snap = (D < R_ARCH) & (D > R_ARCH - 0.005) & side
ang = np.arctan2(Z - WHEEL[1], X - WHEEL[0])
Xs = np.where(snap, WHEEL[0] + R_ARCH * np.cos(ang), X)
Zs = np.where(snap, WHEEL[1] + R_ARCH * np.sin(ang), Z)
keep |= snap
idx = -np.ones(X.shape, int)
idx[keep] = np.arange(keep.sum())
verts = np.c_[Xs[keep], Y[keep], Zs[keep]]
a, b, c, d = idx[:-1, :-1], idx[1:, :-1], idx[1:, 1:], idx[:-1, 1:]
ok = (a >= 0) & (b >= 0) & (c >= 0) & (d >= 0)
faces = np.c_[a[ok], b[ok], c[ok], d[ok]]

paint = bpy.data.materials.new("lack")
paint.use_nodes = True
nt = paint.node_tree
pb = nt.nodes["Principled BSDF"]
pb.inputs["Metallic"].default_value = 0.65
pb.inputs["Coat Weight"].default_value = 1.0
pb.inputs["Coat Roughness"].default_value = 0.025


def attr(name):
    n = nt.nodes.new("ShaderNodeAttribute"); n.attribute_name = name; return n.outputs["Fac"]


def mix(fac, a_, b_, kind="RGBA"):
    n = nt.nodes.new("ShaderNodeMix"); n.data_type = kind
    i = (6, 7, 2) if kind == "RGBA" else (2, 3, 0)
    nt.links.new(fac, n.inputs[0])
    for v, k in ((a_, i[0]), (b_, i[1])):
        if hasattr(v, "is_output") or isinstance(v, bpy.types.NodeSocket): nt.links.new(v, n.inputs[k])
        else: n.inputs[k].default_value = v
    return n.outputs[i[2]]


noise = nt.nodes.new("ShaderNodeTexNoise"); noise.inputs["Scale"].default_value = 900
base = mix(noise.outputs["Fac"], (0.040, 0.062, 0.088, 1), (0.062, 0.090, 0.120, 1))
base = mix(attr("dust"), base, (0.20, 0.19, 0.17, 1))
base = mix(attr("lamp"), base, (0.025, 0.028, 0.032, 1))
base = mix(attr("scratch"), base, (0.62, 0.63, 0.63, 1))
base = mix(attr("gap"), base, (0.002, 0.002, 0.002, 1))
nt.links.new(base, pb.inputs["Base Color"])
rough = mix(attr("scratch"), 0.34, 0.8, "FLOAT")
rough = mix(attr("gap"), rough, 0.9, "FLOAT")
nt.links.new(rough, pb.inputs["Roughness"])
coat = mix(attr("scratch"), 1.0, 0.0, "FLOAT")
coat = mix(attr("dust"), coat, 0.35, "FLOAT")
coat = mix(attr("gap"), coat, 0.0, "FLOAT")
nt.links.new(coat, pb.inputs["Coat Weight"])
metal = mix(attr("scratch"), 0.65, 0.0, "FLOAT")
nt.links.new(metal, pb.inputs["Metallic"])

body = mesh_object("karosserie", verts, faces, paint)
dust = np.clip((0.42 - Z) / 0.26, 0, 1)**1.6 * 0.42
for name, val in (("gap", gap), ("lamp", lamp), ("scratch", scr), ("dust", dust)):
    at = body.data.attributes.new(name, "FLOAT", "POINT")
    at.data.foreach_set("value", val[keep].astype(np.float32))

black = material("schwarz", (0.006, 0.006, 0.007), 0.85)
rubber = material("gummi", (0.013, 0.013, 0.014), 0.72, spec=0.35)
alloy = material("alu", (0.55, 0.56, 0.58), 0.24, 1.0, 0.4)
disc = material("scheibe", (0.33, 0.32, 0.31), 0.35, 1.0)
chrome = material("chrom", (0.85, 0.86, 0.88), 0.08, 1.0)

# Kante des Radlaufs nach innen und dunkles Radhaus
th = np.linspace(math.radians(-32), math.radians(212), 220)


def y_at(x, z):
    i = int(np.clip(np.searchsorted(xs, x), 1, NX - 2))
    row = np.where(side[i], np.abs(Z[i] - z), 9)
    return Y[i, int(np.argmin(row))]


v, fc = [], []
edge_y = np.array([y_at(WHEEL[0] + (R_ARCH + .003) * math.cos(t), WHEEL[1] + (R_ARCH + .003) * math.sin(t)) for t in th])
edge_y = np.convolve(np.pad(edge_y, 4, mode="edge"), np.ones(9) / 9, "valid")
for k, t in enumerate(th):
    for r, dy in ((R_ARCH, 0.0), (R_ARCH - 0.004, -0.004), (R_ARCH - 0.006, -0.03), (R_ARCH + 0.03, -0.05), (R_ARCH + 0.05, -0.5)):
        v.append((WHEEL[0] + r * math.cos(t), edge_y[k] + dy, WHEEL[1] + r * math.sin(t)))
for k in range(len(th) - 1):
    for j in range(4):
        p = k * 5 + j
        fc.append((p, p + 1, p + 6, p + 5))
lip = mesh_object("lippe", v, fc, material("lippe", (0.045, 0.068, 0.095), 0.4, 0.5, 0.6))
lip.data.materials.append(black)
for i, pl in enumerate(lip.data.polygons):
    pl.material_index = 1 if i % 4 >= 2 else 0
mesh_object("radhaus", [(-0.7, -0.5, 0), (0.7, -0.5, 0), (0.7, -0.5, 0.9), (-0.7, -0.5, 0.9)], [(0, 1, 2, 3)], black)


# ---------------------------------------------------------------- Rad
def lathe(name, prof, mat, n=160):
    vv, ff = [], []
    m = len(prof)
    for i in range(n):
        t = 2 * math.pi * i / n
        for r, y in prof:
            vv.append((WHEEL[0] + r * math.cos(t), AXIS_Y + y, WHEEL[1] + r * math.sin(t)))
    for i in range(n):
        for j in range(m - 1):
            p, q = i * m + j, ((i + 1) % n) * m + j
            ff.append((p, q, q + 1, p + 1))
    return mesh_object(name, vv, ff, mat)


lathe("reifen", [(0.225, 0.045), (0.232, 0.066), (0.243, 0.075), (0.246, 0.073), (0.249, 0.077), (0.268, 0.082), (0.271, 0.080), (0.274, 0.083), (0.290, 0.083), (0.308, 0.078), (0.312, 0.080), (0.322, 0.070), (0.330, 0.052),
                 (0.333, 0.0), (0.330, -0.09), (0.30, -0.12)], rubber, 240)
lathe("felgenhorn", [(0.232, 0.060), (0.229, 0.068), (0.222, 0.066), (0.214, 0.050), (0.208, 0.0), (0.205, -0.10)], alloy, 240)
lathe("scheibe", [(0.0, -0.045), (0.155, -0.045), (0.157, -0.055)], disc)
lathe("nabe", [(0.0, 0.040), (0.026, 0.040), (0.030, 0.035), (0.050, 0.028), (0.060, 0.005)], alloy)
for k in range(5):
    base_t = math.radians(90 + 72 * k)
    for off in (-0.16, 0.16):
        v, fc = [], []
        rr = np.linspace(0.035, 0.222, 14)
        for r in rr:
            u = (r - 0.035) / 0.187
            t = base_t + off * u**0.8
            w = 0.0165 - 0.005 * u
            y = 0.034 + 0.018 * u
            for s, dy in ((-1, -0.022), (-0.8, -0.002), (0, 0.004), (0.8, -0.002), (1, -0.022)):
                v.append((WHEEL[0] + r * math.cos(t) - s * w * math.sin(t), AXIS_Y + y + dy, WHEEL[1] + r * math.sin(t) + s * w * math.cos(t)))
        for i in range(len(rr) - 1):
            for j in range(4):
                p = i * 5 + j
                fc.append((p, p + 1, p + 6, p + 5))
        mesh_object("speiche", v, fc, alloy)
    t = base_t + math.radians(36)
    bpy.ops.mesh.primitive_cylinder_add(radius=0.0085, depth=0.02, location=(WHEEL[0] + 0.041 * math.cos(t), AXIS_Y + 0.030, WHEEL[1] + 0.041 * math.sin(t)),
                                        rotation=(math.pi / 2, 0, 0), vertices=6)
    bpy.context.object.data.materials.append(chrome)

# Scheinwerfer-Innenleben: zwei Linsen hinter der Scheibe angedeutet
for lx, lz in ((0.76, 0.715), (0.90, 0.70)):
    bpy.ops.mesh.primitive_uv_sphere_add(radius=0.036, location=(lx, y_at(lx, lz) - 0.024, lz), segments=48, ring_count=24)
    o = bpy.context.object
    o.data.materials.append(chrome)
    bpy.ops.object.shade_smooth()

# ---------------------------------------------------------------- Umgebung
asphalt = material("asphalt", (0.12, 0.12, 0.12), 0.9)
an = asphalt.node_tree
n1 = an.nodes.new("ShaderNodeTexNoise"); n1.inputs["Scale"].default_value = 260; n1.inputs["Detail"].default_value = 6
n2 = an.nodes.new("ShaderNodeTexNoise"); n2.inputs["Scale"].default_value = 1.6
ramp = an.nodes.new("ShaderNodeValToRGB")
ramp.color_ramp.elements[0].position = 0.35; ramp.color_ramp.elements[0].color = (0.055, 0.056, 0.058, 1)
ramp.color_ramp.elements[1].position = 0.70; ramp.color_ramp.elements[1].color = (0.23, 0.23, 0.225, 1)
an.links.new(n1.outputs["Fac"], ramp.inputs[0])
an.links.new(ramp.outputs[0], an.nodes["Principled BSDF"].inputs["Base Color"])
bump = an.nodes.new("ShaderNodeBump"); bump.inputs["Strength"].default_value = 0.5; bump.inputs["Distance"].default_value = 0.004
an.links.new(n1.outputs["Fac"], bump.inputs["Height"])
an.links.new(bump.outputs[0], an.nodes["Principled BSDF"].inputs["Normal"])
bpy.ops.mesh.primitive_plane_add(size=80, location=(0, 0, 0))
bpy.context.object.data.materials.append(asphalt)


def box(loc, size, mat):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    o = bpy.context.object
    o.scale = size
    o.data.materials.append(mat)
    return o


wall = material("wand", (0.55, 0.50, 0.44), 0.9)
brick = material("ziegel", (0.30, 0.13, 0.09), 0.9)
glass = material("fenster", (0.03, 0.04, 0.05), 0.05)
hedge = material("hecke", (0.025, 0.06, 0.018), 0.95)
# hinter dem Auto (im Bild unscharf) und hinter der Kamera (spiegelt sich im Lack)
box((0, -9, 1.6), (40, 0.4, 3.2), wall)
for i in range(-4, 5):
    box((i * 2.6, -8.78, 1.7), (1.1, 0.06, 1.3), glass)
box((-3, -7.6, 0.45), (16, 0.9, 0.9), hedge)
box((-5, 13, 2.6), (12, 4, 5.2), brick)
box((9, 15, 3.5), (9, 4, 7), wall)
for i in range(6):
    box((-10 + i * 2.0, 10.98, 2.6), (1.0, 0.06, 1.3), glass)
for i in range(9):
    bpy.ops.mesh.primitive_ico_sphere_add(radius=1.0 + rng.random() * 0.7, location=(-14 + i * 3.7 + rng.random(), 9.5 + rng.random() * 2, 0.9 + rng.random()), subdivisions=3)
    bpy.context.object.data.materials.append(hedge)
# Rest des Autos als dunkler Körper, damit nichts durchscheint
box((-0.2, -0.95, 0.55), (2.6, 0.7, 0.7), black)

world = bpy.data.worlds.new("himmel"); scene.world = world
world.use_nodes = True
wn = world.node_tree
bg = wn.nodes["Background"]
tc = wn.nodes.new("ShaderNodeTexCoord")
sep = wn.nodes.new("ShaderNodeSeparateXYZ")
wn.links.new(tc.outputs["Generated"], sep.inputs[0])
sky = wn.nodes.new("ShaderNodeValToRGB")
e = sky.color_ramp.elements
e[0].position = 0.0; e[0].color = (0.62, 0.68, 0.74, 1)
e[1].position = 1.0; e[1].color = (0.16, 0.30, 0.55, 1)
m = e.new(0.25); m.color = (0.50, 0.62, 0.76, 1)
wn.links.new(sep.outputs["Z"], sky.inputs[0])
cl = wn.nodes.new("ShaderNodeTexNoise"); cl.inputs["Scale"].default_value = 2.6; cl.inputs["Detail"].default_value = 8
wn.links.new(tc.outputs["Generated"], cl.inputs["Vector"])
cr = wn.nodes.new("ShaderNodeValToRGB")
cr.color_ramp.elements[0].position = 0.46; cr.color_ramp.elements[1].position = 0.66
wn.links.new(cl.outputs["Fac"], cr.inputs[0])
mx = wn.nodes.new("ShaderNodeMix"); mx.data_type = "RGBA"
wn.links.new(cr.outputs[0], mx.inputs[0]); wn.links.new(sky.outputs[0], mx.inputs[6]); mx.inputs[7].default_value = (1.25, 1.22, 1.18, 1)
wn.links.new(mx.outputs[2], bg.inputs[0])
bg.inputs[1].default_value = 1.0
sun = bpy.data.lights.new("sonne", "SUN"); sun.energy = 3.0; sun.angle = math.radians(1.2); sun.color = (1, 0.94, 0.86)
so = bpy.data.objects.new("sonne", sun); scene.collection.objects.link(so)
so.rotation_euler = Vector((0.55, -0.75, -0.72)).to_track_quat("-Z", "Y").to_euler()

cam = bpy.data.cameras.new("kamera"); co = bpy.data.objects.new("kamera", cam); scene.collection.objects.link(co)
scene.camera = co
co.location = (0.62, 2.0, 1.02)
target = Vector((-0.01, -0.02, 0.60))
co.rotation_euler = (target - co.location).to_track_quat("-Z", "Y").to_euler()
cam.lens = 58
cam.dof.use_dof = True
cam.dof.focus_distance = (Vector((DENT[0], 0, DENT[1])) - co.location).length
cam.dof.aperture_fstop = 3.5

scene.render.engine = "CYCLES"
scene.cycles.device = "CPU"
scene.cycles.samples = samples
scene.cycles.use_denoising = True
scene.render.resolution_x = width
scene.render.resolution_y = int(width * 3 / 4)
scene.view_settings.view_transform = "AgX"
scene.view_settings.look = "AgX - Medium High Contrast"
scene.view_settings.exposure = 0.35
scene.render.filepath = out
scene.render.image_settings.file_format = "PNG"
bpy.ops.render.render(write_still=True)

from bpy_extras.object_utils import world_to_camera_view
for name, (px, pz) in {"delle": DENT, "kratzer": (-0.38, 0.608), "lack": (0.40, 0.70)}.items():
    p = world_to_camera_view(scene, co, Vector((px, y_at(px, pz), pz)))
    print("STELLE", name, round(1 - p.x, 3), round(1 - p.y, 3))   # gespiegelt, siehe unten

# Gerechnet ist die linke Seite; gespiegelt ist es der Kotflügel vorn rechts. Dazu leichtes Bildrauschen wie bei einem Foto.
from PIL import Image, ImageOps
im = ImageOps.mirror(Image.open(out).convert("RGB"))
arr = np.asarray(im).astype(float) + rng.normal(0, 2.2, (im.height, im.width, 1)) + rng.normal(0, 1.2, (im.height, im.width, 3))
Image.fromarray(arr.clip(0, 255).astype("uint8")).save(out)
