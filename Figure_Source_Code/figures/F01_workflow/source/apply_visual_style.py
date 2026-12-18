from pathlib import Path
import json,re
def apply_style(scene):
    defaults = json.loads(Path(__file__).with_name('unified_visual_style.json').read_text(encoding='utf-8-sig'))
    panel = defaults['palette']['ink'].lstrip('#')
    for item in scene['elements']:
        if item['kind']=='text' and re.fullmatch(r'\([a-z]\)', item['text']):
            item['bold']=True
            item['color']=panel
        for field in ['color','stroke','fill']:
            value=item.get(field)
            if value and value!='none':
                assert re.fullmatch('[0-9A-Fa-f]{6}',value),item['name']
        if item['kind']=='text':
            assert item.get('size',0)>0
    return scene
