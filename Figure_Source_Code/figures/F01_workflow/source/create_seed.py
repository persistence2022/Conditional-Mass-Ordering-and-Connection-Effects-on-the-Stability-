from pathlib import Path
import sys, json, zipfile
from lxml import etree as ET
from compact_layout import fit_scene
from apply_visual_style import apply_style

master, source, out = map(Path, sys.argv[1:4])
assert master.is_file() and source.is_file()
assert not (out/'native.pptx').exists() and not (out/'scene.json').exists()
scene = json.loads(source.read_text(encoding='utf-8-sig'))
scene = apply_style(fit_scene(scene))
out.mkdir(parents=True, exist_ok=True)
(out/'scene.json').write_text(json.dumps(scene, ensure_ascii=False, indent=1), encoding='utf8')
with zipfile.ZipFile(master) as z:
    parts = {k:z.read(k) for k in z.namelist() if not k.startswith('ppt/media/')}
slide = 'ppt/slides/slide1.xml'
tree = ET.fromstring(parts[slide])
group = tree.xpath('//*[local-name()="spTree"]')[0]
for item in list(group):
    if ET.QName(item).localname not in ['grpSpPr', 'nvGrpSpPr']:
        group.remove(item)
parts[slide] = ET.tostring(tree,encoding='UTF-8',xml_declaration=True,standalone=True)
for k in list(parts):
    if k.endswith('.rels'):
        node = ET.fromstring(parts[k])
        for rel in list(node):
            if rel.get('Type','').endswith('/image') and 'media' in rel.get('Target',''):
                node.remove(rel)
        parts[k] = ET.tostring(node, encoding='UTF-8', xml_declaration=True, standalone=True)
with zipfile.ZipFile(out/'native.pptx','x',zipfile.ZIP_DEFLATED) as z:
    for key, val in parts.items():
        z.writestr(key,val)

