"""Replace character assets in the open campus. Coordinates use Roblox axes and studs."""
import bpy, json, math
from mathutils import Matrix, Vector
from math import pi, sin, cos
from pathlib import Path

root = Path(__file__).resolve().parents[2]
scene = bpy.context.scene
B = Matrix(((1,0,0),(0,0,-1),(0,1,0)))
I = Matrix.Identity(3)
def rot(a, axis='Z'): return Matrix.Rotation(a,3,axis)
def V(*a): return Vector(a)
ink, plum, brown, gold, white, red, jade, aqua = '1B203D','512A44','763F35','FFC44C','FFF4D9','E94158','087466','6FF6EC'
skin = 'FFBB8B'
templates, meshes, groups = {}, {}, {}
for ob in list(scene.objects):
    if 'roblox' not in ob: continue
    row=json.loads(ob['roblox'])
    path=row['path']
    templates.setdefault(row['shape'],ob.data)
def group(path):
    if not path: return scene.collection
    if path not in groups:
        col=bpy.data.collections.get(path)
        if not col:
            col=bpy.data.collections.new(path)
            group(path.rpartition('/')[0]).children.link(col)
        groups[path]=col
    return groups[path]

def use(path,origin=(0,0,0),rotation=I):
    global target, offset, basis, parent
    target,offset,basis,parent=path,Vector(origin),rotation,None
    if path.startswith('Library/'):
        name='/'.join(path.split('/')[:2])
        parent=next((o for o in group(name).objects if o.type=='EMPTY'),None)
        if not parent:
            parent=bpy.data.objects.new(name+' pivot',None)
            group(name).objects.link(parent)
            parent.location=(210,90,0)

def part(n,p,size,c,shape='Block',r=I,primary=False,labels=None,lit=False):
    mat='Neon' if lit else 'SmoothPlastic'
    key=(shape,c,mat)
    if key not in meshes:
        mesh=templates[shape].copy()
        mesh.materials.clear()
        m=bpy.data.materials.get('Film '+c) or bpy.data.materials.new('Film '+c)
        m.diffuse_color=tuple(((i/255+.055)/1.055)**2.4 if i>10 else i/3294.6 for i in bytes.fromhex(c))+(1,)
        m.use_nodes=True
        shader=m.node_tree.nodes.get('Principled BSDF')
        shader.inputs['Base Color'].default_value=m.diffuse_color
        shader.inputs['Roughness'].default_value=.46
        mesh.materials.append(m)
        meshes[key]=mesh
    ob=bpy.data.objects.new(n,meshes[key])
    group(target).objects.link(ob)
    ob.parent=parent
    ob.location=B@(offset+basis@Vector(p))
    ob.rotation_mode='QUATERNION'
    ob.rotation_quaternion=(B@basis@r).to_quaternion()
    ob.scale=size
    ob['roblox']=json.dumps(dict(name=n,path=target,shape=shape,material=mat,
        labels=labels or [],solid=False,primary=primary,alpha=0))
    return ob
