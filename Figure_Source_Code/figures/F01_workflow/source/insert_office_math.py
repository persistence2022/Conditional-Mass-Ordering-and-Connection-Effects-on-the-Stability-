from pathlib import Path
import json,zipfile
from lxml import etree as E
import sys
HERE=Path(sys.argv[1]).resolve()
scene=json.loads((HERE/'scene.json').read_text(encoding='utf-8'))
A='http://schemas.openxmlformats.org/drawingml/2006/main';M='http://schemas.openxmlformats.org/officeDocument/2006/math';A14='http://schemas.microsoft.com/office/drawing/2010/main';P='http://schemas.openxmlformats.org/presentationml/2006/main'
ns={'a':A,'p':P,'m':M}
with zipfile.ZipFile(HERE/'native.pptx') as z:
    files={n:z.read(n) for n in z.namelist()}
root=E.fromstring(files['ppt/slides/slide1.xml'])
count=0
for e in scene['elements']:
    if 'math' not in e:continue
    ss=root.xpath('.//p:sp[p:nvSpPr/p:cNvPr[@name=$n]]',namespaces=ns,n=e['name'])
    assert len(ss)==1,e['name']
    body=ss[0].find('p:txBody',ns)
    for old in body.findall('a:p',ns):body.remove(old)
    p=E.SubElement(body,'{'+A+'}p')
    E.SubElement(p,'{'+A+'}pPr',algn='ctr' if e['align']=='center' else 'l')
    math=E.fromstring(f'<a14:m xmlns:a14="{A14}" xmlns:m="{M}" xmlns:a="{A}"><m:oMathPara><m:oMath>{e["math"]}</m:oMath></m:oMathPara></a14:m>'.encode())
    for r in math.findall('.//{'+M+'}r'):
        rp=E.Element('{'+A+'}rPr',lang='en-US',sz=str(round(e['size']*.75*100)))
        E.SubElement(E.SubElement(rp,'{'+A+'}solidFill'),'{'+A+'}srgbClr',val=e['color'])
        E.SubElement(rp,'{'+A+'}latin',typeface='Cambria Math')
        r.insert(0,rp)
    p.append(math)
    count+=1
files['ppt/slides/slide1.xml']=E.tostring(root,xml_declaration=True,encoding='UTF-8',standalone=True)
core=E.fromstring(files['docProps/core.xml'])
for tag in ['{http://purl.org/dc/elements/1.1/}creator','{http://schemas.openxmlformats.org/package/2006/metadata/core-properties}lastModifiedBy','{http://schemas.openxmlformats.org/package/2006/metadata/core-properties}revision','{http://purl.org/dc/terms/}created','{http://purl.org/dc/terms/}modified']:
    for node in core.findall(tag):core.remove(node)
title=core.find('{http://purl.org/dc/elements/1.1/}title')
if title is None:title=E.SubElement(core,'{http://purl.org/dc/elements/1.1/}title')
title.text='Mass bounds and competing effects of joint stiffness on elastic stability in lattice wind turbine supports'
files['docProps/core.xml']=E.tostring(core,xml_declaration=True,encoding='UTF-8',standalone=True)
with zipfile.ZipFile(HERE/'rendered.pptx','w',zipfile.ZIP_DEFLATED) as z:
    for name,data in files.items():z.writestr(name,data)
print('Native Office Math objects:',count)
