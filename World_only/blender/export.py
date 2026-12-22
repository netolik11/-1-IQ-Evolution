"""Convert Blender object transforms to Roblox primitives, keeping gameplay metadata."""
import bpy,json
from pathlib import Path
from mathutils import Matrix
B=Matrix(((1,0,0),(0,0,-1),(0,1,0)))
def srgb(x):return round(max(0,min(1,12.92*x if x<=.0031308 else 1.055*x**(1/2.4)-.055))*255)
items=[]
for ob in bpy.context.scene.objects:
    if 'roblox' not in ob:continue
    r=json.loads(ob['roblox'])
    p,q,scale=ob.matrix_basis.decompose()
    assert min(scale)>0,ob.name
    r['size']=[round(v,5) for v in scale]
    r['cf']=[*[round(v,5) for v in B.transposed()@p],*[round(v,8) for row in B.transposed()@q.to_matrix() for v in row]]
    r['color']=''.join('%02X'%srgb(c) for c in ob.active_material.diffuse_color[:3])
    items.append(r)
assert len(items)>1500
print('Export',len(items),'parts')
Path(__file__).with_name('models.json').write_text(json.dumps(items,separators=(',',':'),ensure_ascii=False))
