def fit_scene(scene):
    width, height = scene['width'], scene['height']
    names = set()
    assert min(width,height)>0
    for item in scene['elements']:
        key = item['name']
        assert key not in names,key
        names.add(key)
        if item['kind']=='text':
            assert 0 <= item['x'] + item['w']/2 < width and 0 <= item['y'] + item['h']/2 < height, key
        if 'points' in item:
            assert all(-1<=x<=width+1 and -1<=y<=height+1 for x,y in item['points']),key
    return scene
