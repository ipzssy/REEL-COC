"""Vérifie les sources 3D d'une sauvegarde extraite (CQ phase 1, point 6).
blender -b --factory-startup --python tools/sauvegarde/verifier_sources_3d.py -- <dossier_extrait> <rapport.csv>
- chaque .blend : ouverture réelle, objets, maillages, squelettes, os, actions, images (manquantes ?)
- chaque .fbx : en-tête binaire valide ; 1 FBX sur 20 réellement importé (maillages, os)
- chaque .png : en-tête et dimensions lisibles
- chaque animation .rbxmx : XML lisible, nombre de poses (Keyframe)"""
import bpy, os, sys, struct, re, xml.etree.ElementTree as ET
root, out = sys.argv[sys.argv.index('--') + 1:][:2]
rows = ['type,fichier,etat,detail']
def rel(p): return os.path.relpath(p, root).replace('\\', '/')
files = {'.blend': [], '.fbx': [], '.png': [], '.rbxmx': []}
for dp, _, fs in os.walk(root):
    for f in fs:
        e = os.path.splitext(f)[1].lower()
        if e in files: files[e].append(os.path.join(dp, f))
for k in files: files[k].sort()
tot = {k: [0, 0] for k in files}
for p in files['.blend']:
    try:
        bpy.ops.wm.open_mainfile(filepath=p, load_ui=False)
        arms = [o for o in bpy.data.objects if o.type == 'ARMATURE']
        bones = sum(len(a.data.bones) for a in arms)
        missing = [i.name for i in bpy.data.images if i.source == 'FILE' and not i.packed_file and not os.path.exists(bpy.path.abspath(i.filepath))]
        d = 'objets %d maillages %d squelettes %d os %d actions %d images %d manquantes %d' % (len(bpy.data.objects), len(bpy.data.meshes), len(arms), bones, len(bpy.data.actions), len(bpy.data.images), len(missing))
        rows.append('blend,%s,ok,%s' % (rel(p), d)); tot['.blend'][0] += 1
    except Exception as ex:
        rows.append('blend,%s,ERREUR,%s' % (rel(p), str(ex).replace(',', ';')[:120])); tot['.blend'][1] += 1
bpy.ops.wm.read_factory_settings(use_empty=True)
for i, p in enumerate(files['.fbx']):
    head = open(p, 'rb').read(23)
    ok = head.startswith(b'Kaydara FBX Binary') or head.lstrip().startswith(b';')
    d = 'en-tête valide' if ok else 'en-tête invalide'
    if ok and i % 20 == 0:
        try:
            bpy.ops.wm.read_factory_settings(use_empty=True)
            bpy.ops.import_scene.fbx(filepath=p)
            ms = sum(1 for o in bpy.data.objects if o.type == 'MESH'); bs = sum(len(o.data.bones) for o in bpy.data.objects if o.type == 'ARMATURE')
            d += ' ; importé : maillages %d os %d' % (ms, bs)
        except Exception as ex:
            ok = False; d += ' ; IMPORT ÉCHOUÉ ' + str(ex).replace(',', ';')[:80]
    rows.append('fbx,%s,%s,%s' % (rel(p), 'ok' if ok else 'ERREUR', d)); tot['.fbx'][0 if ok else 1] += 1
for p in files['.png']:
    h = open(p, 'rb').read(24)
    ok = h[:8] == b'\x89PNG\r\n\x1a\n' and h[12:16] == b'IHDR'
    w, hh = struct.unpack('>II', h[16:24]) if ok else (0, 0)
    rows.append('png,%s,%s,%dx%d' % (rel(p), 'ok' if ok else 'ERREUR', w, hh)); tot['.png'][0 if ok else 1] += 1
for p in files['.rbxmx']:
    try:
        t = ET.parse(p); n = sum(1 for e in t.iter('Item') if e.get('class') == 'Keyframe')
        rows.append('rbxmx,%s,ok,poses %d' % (rel(p), n)); tot['.rbxmx'][0] += 1
    except Exception as ex:
        rows.append('rbxmx,%s,ERREUR,%s' % (rel(p), str(ex)[:80])); tot['.rbxmx'][1] += 1
open(out, 'w', encoding='utf-8').write('\n'.join(rows) + '\n')
for k, (a, b) in tot.items(): print('RESULTAT', k, 'ok', a, 'erreurs', b)
