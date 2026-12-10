# Ajoute les animations de transition Décollage / Atterrissage à un dragon ailé (.blend) à partir de ses
# actions Repos, Plane et Vol (échantillonnées par os puis interpolées), puis enregistre le .blend.
# Usage : blender -b <dragon.blend> -P add_transitions.py
import bpy
from mathutils import Vector

arm = next(o for o in bpy.data.objects if o.type == "ARMATURE")
acts = bpy.data.actions
if "Vol" not in acts or "Repos" not in acts:
    print("[transitions] pas d'action Vol/Repos : rien à faire")
    raise SystemExit
for pb in arm.pose.bones:
    pb.rotation_mode = "QUATERNION"

def sample(act, f):
    arm.animation_data.action = act
    bpy.context.scene.frame_set(int(f))
    return {pb.name: (pb.location.copy(), pb.rotation_quaternion.copy()) for pb in arm.pose.bones}

def crouch(p, k):
    """Accroupi : corps abaissé, ailes repliées vers le haut, prêt à bondir (k = 0..1)."""
    out = dict(p)
    root = arm.pose.bones[0].name
    loc, q = out[root]
    out[root] = (loc + Vector((0, 0, -0.25 * k)), q)
    return out

def mix(a, b, t):
    return {n: (a[n][0].lerp(b[n][0], t), a[n][1].slerp(b[n][1], t)) for n in a}

def build(name, keys):
    if name in acts:
        acts.remove(acts[name])
    act = acts.new(name)
    act.use_fake_user = True
    arm.animation_data.action = act
    for f, pose in keys:
        for pb in arm.pose.bones:
            pb.location, pb.rotation_quaternion = pose[pb.name]
            pb.keyframe_insert("location", frame=f)
            pb.keyframe_insert("rotation_quaternion", frame=f)
    return act

rest = sample(acts["Repos"], acts["Repos"].frame_range[0])
glide = sample(acts["Plane"], acts["Plane"].frame_range[0]) if "Plane" in acts else rest
v0, v1 = acts["Vol"].frame_range
up = sample(acts["Vol"], v0)
down = sample(acts["Vol"], v0 + (v1 - v0) / 2)

# Décollage (1,5 s à 24 i/s) : repos -> accroupi ailes levées -> bond, battements puissants -> vol
build("Decollage", [
    (0, rest), (8, crouch(mix(rest, up, 0.6), 1.0)), (12, mix(up, glide, 0.2)),
    (18, down), (24, up), (30, down), (36, up)])
# Atterrissage (1,25 s) : vol -> plané freiné (ailes en avant) -> pattes tendues, amorti -> repos
build("Atterrissage", [
    (0, up), (6, glide), (12, mix(glide, up, 0.5)), (18, crouch(mix(rest, up, 0.4), 0.8)),
    (24, crouch(rest, 0.4)), (30, rest)])
arm.animation_data.action = acts["Repos"]
bpy.ops.wm.save_mainfile()
print("[transitions] ajoutées :", [a.name for a in acts])
