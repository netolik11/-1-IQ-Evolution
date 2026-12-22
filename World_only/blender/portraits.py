"""Render actual exported costumes and classroom actors in a disposable Blender session."""
import bpy,json
from mathutils import Vector,Matrix
from math import pi
scene=bpy.context.scene
B=Matrix(((1,0,0),(0,0,-1),(0,1,0)))
scene.cycles.samples=4
scene.render.resolution_percentage=100
cam=scene.camera
cam.data.type='ORTHO'
scene.world.color=(.7,.77,.88)
scene.view_settings.view_transform='Standard'
for c in bpy.data.collections: c.hide_render=False
parts=[]
for o in scene.objects:
    if 'roblox' not in o: continue
    parts.append((o,json.loads(o['roblox'])['path']))
    o.parent=None
def shot(name,w,h,width,eye,aim):
    cam.location=B@Vector(eye)
    cam.rotation_euler=(B@Vector(aim)-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.ortho_scale=width
    scene.render.resolution_x=w
    scene.render.resolution_y=h
    scene.render.filepath='//'+name+'.png'
    bpy.ops.render.render(write_still=True)
for o,path in parts:
    o.hide_render=not path.startswith('Library/Look')
    if o.hide_render:continue
    i=int(path[12:])-1
    o.location+=B@Vector(((2-i%5)*5.79,(1-i//5)*8.44,0))
scene.world.color=(.46,.57,.8)
sun=bpy.data.objects['Afternoon']
sun.rotation_euler=(.65,-.4,2.7)
sun.data.energy=2.3
shot('Wardrobe',1440,1260,30.5,(0,1,-30),(0,.51,0))
shot('Equipment',1440,1260,30.5,(0,4,45),(0,.51,0))
for o,path in parts:
    o.hide_render=not path.startswith('Library/Expression')
    if o.hide_render:continue
    i=int(path.split('Expression')[1])-1
    o.location+=B@Vector(((3-i)*1.96,0,0))
shot('IQ',1540,280,13.9,(0,.12,-24),(0,0,0))
for o,path in parts:
    o.hide_render=not (path.startswith('Library/Classroom') or path=='Library/MsGreen')
    if path=='Library/MsGreen':o.location+=B@Vector((-.72,0,-5.21))
for o,path in parts:
    o.hide_render=not (path.startswith('Library/Egg') or path.startswith('Library/Pet'))
    if o.hide_render:continue
    if 'Egg' in path:
        i=int(path[11:])-1
        o.location+=B@Vector(((2-i)*4.28,5.45,0))
    else:
        i=int(path[11:])-1
        o.location+=B@Vector(((2.5-i%6)*3.68,-(i//6)*3.07+1.45,0))
shot('Companions',1440,978,23.6,(-9.6,9.2,-42),(0,.76,0))
for o,path in parts:
    o.hide_render=not (path.startswith('Library/Classroom') or path=='Library/MsGreen')
scene.cycles.samples=4
sun.rotation_euler=(.65,-.4,2.7)
for x,y,z in [(2,8,0),(-6,5,-6)]:
    l=bpy.data.lights.new('Softbox','POINT')
    l.energy=1300 if x==2 else 525
    l.shadow_soft_size=3
    p=bpy.data.objects.new('Key',l)
    scene.collection.objects.link(p)
    p.location=B@Vector((x,y,z))
cam.data.type='PERSP'
cam.data.lens=32
shot('Classroom',1152,720,12,(2.57,5.65,5),(-.45,4.52,-5))
