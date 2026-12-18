from pathlib import Path
import sys, json, re
from lxml import etree as E
h=Path(sys.argv[1])
title='Mass bounds and competing effects of joint stiffness on elastic stability in lattice wind turbine supports'
canvas=json.loads((h/'svg_canvas.json').read_text(encoding='utf-8-sig'));sw,sh=canvas['Width'],canvas['Height']
sns='http://www.w3.org/2000/svg';out=E.Element('{'+sns+'}svg',nsmap={None:sns},width=f'{sw:g}',height=f'{sh:g}',viewBox=f'0 0 {sw:g} {sh:g}')
E.SubElement(out,'{'+sns+'}title').text=title
for rec in json.loads((h/'svg_elements.json').read_text(encoding='utf-8-sig')):
    root=E.fromstring(Path(rec['File']).read_bytes());assert not root.xpath('//*[local-name()="image"]')
    prefix='e'+str(rec['Index'])+'_';ids=root.xpath('//@id')
    for el in root.iter():
        for k,v in list(el.attrib.items()):
            if k=='id':el.set(k,prefix+v)
            else:
                for old in ids:v=v.replace('url(#'+old+')','url(#'+prefix+old+')').replace('#'+old,'#'+prefix+old)
                el.set(k,v)
    group=E.SubElement(out,'{'+sns+'}g',id='object_'+str(rec['Index']),**{'data-object-name':rec['Name']})
    for child in list(root):
        if E.QName(child).localname=='g' and re.fullmatch(r'translate\([-+0-9.e ]+\)',child.get('transform','')):child.attrib.pop('transform')
        group.append(child)
for transparent in out.xpath('//*[local-name()="text" and @fill-opacity="0"]'):transparent.getparent().remove(transparent)
E.ElementTree(out).write(h/'rendered.svg',encoding='UTF-8',xml_declaration=True)
