"""Blender 5.3 authoring pass. Open the tracked campus, then run this file once.
Re-running replaces only the generated collection. Coordinates below are Roblox studs.
"""
import bpy, json, math, random
from mathutils import Matrix, Vector
from math import sin, cos, pi
from pathlib import Path

scene = bpy.context.scene
root = Path(__file__).resolve().parents[2]
B = Matrix(((1,0,0),(0,0,-1),(0,1,0)))
I = Matrix.Identity(3)
def rot(a,axis='Z'): return Matrix.Rotation(a,3,axis)
navy,blue,teal,ice,gold,cream,red = '182F56','35599C','138F90','77E8ED','FFB641','FFF0CB','ED5653'
rng = random.Random(515)
old = bpy.data.collections.get('Sky Academy')
if old:
    for ob in list(old.all_objects): bpy.data.objects.remove(ob,do_unlink=True)
    for sub in list(old.children): bpy.data.collections.remove(sub)
    bpy.data.collections.remove(old)
top = bpy.data.collections.new('Sky Academy')
scene.collection.children.link(top)
groups,cache,templates = {},{},{}
for obj in list(scene.objects):
    if 'roblox' not in obj: continue
    row=json.loads(obj['roblox'])
    templates.setdefault(row['shape'],obj.data)
    # The old retaining walls cut the plaza off from the landscape.
    if row['path']=='Map/Gardens' and row['name'] in ('Terrace','Sod'):
        bpy.data.objects.remove(obj,do_unlink=True)
    elif row['name'].startswith('SideWall'):
        row['alpha']=.89
        obj['roblox']=json.dumps(row)
        obj.hide_render=True
    elif row['name']=='Campus' and obj.scale.x>220:
        obj.scale=(228,3.8,672)
        obj.location.y=266
    elif row['name']=='Lawn':
        obj.location.z=-.27
        obj.scale.z=100
    elif row['name']=='Campus' and row['color'].upper()=='69BBD8':
        obj.scale.x=31

def part(n,p,size,c,shape='Block',r=I,mat='SmoothPlastic',solid=False):
    if section not in groups:
        col=bpy.data.collections.new(section)
        top.children.link(col)
        groups[section]=col
    key=(shape,c,mat)
    if key not in cache:
        mesh=templates[shape].copy()
        mesh.materials.clear()
        m=bpy.data.materials.get('Sky '+c+mat) or bpy.data.materials.new('Sky '+c+mat)
        linear=[((v/255+.055)/1.055)**2.4 if v>10 else v/3294.6 for v in bytes.fromhex(c)]
        m.use_nodes=True
        m.diffuse_color=(*linear,1)
        m.roughness=.52
        if m.node_tree:
            bsdf=m.node_tree.nodes.get("Principled BSDF")
            if bsdf: bsdf.inputs['Base Color'].default_value=(*linear,1)
        mesh.materials.append(m)
        cache[key]=mesh
    ob=bpy.data.objects.new(n,cache[key])
    groups[section].objects.link(ob)
    ob.location=B@Vector(p)
    ob.rotation_mode='QUATERNION'
    ob.rotation_quaternion=(B@r).to_quaternion()
    ob.scale=size
    ob['roblox']=json.dumps(dict(name=n,path='Map/Sky Academy/'+section,shape=shape,
        solid=solid,material=mat,alpha=0,primary=False,labels=[]))
    return ob

def orb(n,x,y,z,d,c):
    return part(n,(x,y,z),(d,d,d) if isinstance(d,(int,float)) else d,c,'Ball')
def disk(x,y,z,d,h,c,axis='Y',mat='SmoothPlastic'):
    return part('Band',(x,y,z),(h,d,d),c,'Cylinder',rot(pi/2) if axis=='Y' else rot(pi/2,'Y'),mat)
def arc(x,y,z,radius,thick,depth,c,start=0,end=pi,count=16,tilt=I,mat='SmoothPlastic'):
    step=(end-start)/count
    for i in range(count):
        a=start+(i+.5)*step
        pos=Vector((x,y,z))+tilt@Vector((radius*cos(a),radius*sin(a),0))
        part('Arc',pos,(thick,2*(radius+thick*.5)*math.tan(step/2)+.015,depth),c,r=tilt@rot(a),mat=mat)
def star(x,y,z,size):
    disk(x,y,z,size*1.06,.55,gold,'Z')
    disk(x,y,z,size*.94,.62,navy,'Z')
    for a in (0,):
        part('North star',(x,y,z+.38),(size*.36,size*.36,.22),gold,r=rot(pi/4+a))
    for i in range(4):
        a=i*pi/2
        part('Ray',(x+cos(a)*size*.23,y+sin(a)*size*.23,z+.5),(size*.32,size*.12,.15),cream,r=rot(a),mat='Neon')
def pillar(x,z,h,w):
    part('Fluted ivory',(x,h/2,z),(w,h,w),cream)
    for y,s,t,c in [(1,1.48,2,navy),(2,1.36,.4,gold),(h-1,1.25,.6,gold),(h,1.43,1.3,navy)]:
        part('Capital',(x,y,z),(w*s,t,w*s),c)
    part('Inlay',(x,h/2+.6,z+w*.51),(w*.48,h-4,.13),teal)
def spire(x,y,z,w):
    for dh,f,h,c in [(0,1,.13,navy),(.11,.93,.1,gold),(.26,.82,.24,teal),(.49,.63,.25,blue),(.76,.39,.32,navy),(1.12,.1,.54,gold)]:
        disk(x,y+dh*w,z,w*f,h*w,c)
    orb('Finial',x,y+w*1.42,z,w*.23,gold)

section='Meridian gate'
for s in (-1,1):
    pillar(s*21,-41,17,3.8)
    spire(s*21,18,-41,6)
    for j in range(3):
        part('Pinion',(s*(8+j*2.6),27.8+j*1.4,-37),(9-j*1.6,1.22,.65),gold if j!=1 else cream,r=rot(s*.31))
    # Open atlas on the keystone
    for y,w,c in [(0,7.6,navy),(.48,7.3,gold),(.92,6.85,cream)]:
        part('Atlas',(s*3.51,33+y,-39),(w,.55,4.7),c,r=rot(s*.29))
    for j in range(3):
        part('Page',(s*3.4,33.2+j*.28,-36.58),(6.65,.14,.18),cream,r=rot(s*.29))
for radius,w,depth,c in [(21,3.6,4,navy),(23,.48,4.25,gold),(19,.55,4.25,gold),(20,.26,4.4,ice)]:
    arc(0,15,-41,radius,w,depth,c,0,pi,24)
star(0,29,-36,7.8)
for i in range(13):
    a=(i+1)*pi/14
    part('Sun dial',(21.5*cos(a),15+21.5*sin(a),-38.86),(1,.67,.26),cream,r=rot(a+pi/4))
# Flat brass compass inlay and a segmented boulevard
for ob in groups[section].objects:
    ob.location.z+=10
for s in (-1,1): pillar(21*s,-41,11,4.2)
section='Promenade'
for i in range(32):
    a=2*pi*i/32
    part('Minute',(12.56*sin(a),.218,4+12.56*cos(a)),(.25,.055,.95 if i%4==0 else .45),navy,r=rot(a,'Y'))
for s in (-1,1):
    for j in range(6):
        z=-14-j*5
        part('Marquetry',(s*7.62,.143,z),(.44,.06,4.87),teal)
        part('Gilding',(s*7.14,.143,z),(.18,.06,4.87),gold)
    for z in (-16,-31,23):
        x=s*10.9
        disk(x,.6,z,3.2,1.2,navy)
        disk(x,1.22,z,3.4,.22,gold)
        disk(x,4,z,.52,5.6,teal)
        disk(x,6.55,z,2,.46,navy)
        orb('Pearl',x,7.6,z,2.05,'FFF6BF')
        disk(x,8.61,z,1.72,.35,gold)
        orb('Tip',x,9,z,.53,navy)
    for z in (-26,30):
        x=s*15
        disk(x,.5,z,7.6,1,cream)
        disk(x,1,z,7.75,.24,gold)
        for i in range(9):
            a=i*2*pi/9
            orb('Hedge',x+2.2*cos(a),1.58,z+2.2*sin(a),2.65,'249873')
            orb('Flowers',x+2.4*cos(a),2.75,z+2.4*sin(a),1.05,[red,cream,gold][i%3])
        orb('Topiary',x,3.6,z,(3.6,7.8,3.6),'37BD86')

section='Hall of scholars'
for j in range(6):
    z=-26+12*j
    pillar(74,z,17,2.45)
    if j<5:
        arc(74,11,z+6,6,1.4,2.3,cream,count=10,tilt=rot(pi/2,'Y'))
        part('Banner',(73,11,z+6),(.4,10,7),[teal,blue,red,blue,teal][j])
        part('Emblem',(72.7,11,z+6),(.4,3,3),gold,r=rot(pi/4,'X'))
for y,d,h,c in [(17.5,6,1.3,navy),(18.4,6.5,.6,gold),(19.7,5,2.1,teal)]:
    part('Eaves',(74,y,4),(d,h,64),c)
for z in (-26,34): spire(74,20,z,8)
# A monumental bookcase facing the training mats
section='Library walk'
for z in (-43,51):
    for y in (1,7,13):
        part('Shelf',(-53,y,z),(63,.72,3.6),navy)
        part('Shelf lip',(-53,y+.39,z),(63,.18,3.75),gold)
    for j in range(22):
        for y in (1.5,7.5):
            h=rng.uniform(3.3,5)
            x=-82+j*2.75
            part('Volume',(x,y+h/2,z),(2.5,h,3),rng.choice([blue,red,teal,'824995','36A3B3']))
            part('Foil',(x,y+h-.82,z),(2.52,.32,3.13),cream)
    for x in (-85,-53,-21): pillar(x,z,14,2)

section='Observatory'
for s in (-1,1):
    for x,y,z,w in [(55,31,-552,21),(23,38,-556,18)]:
        for j in range(4):
            part('Mansard',(x*s,y+1.6*j,z),(34-j*3,1.8,22-j*2),blue if j else navy)
        spire(x*s,y+6,z,w*.68)
    for k in range(4):
        part('Buttress',(s*(7.35+k*10),18,-545.25),(1.1,36,1.6),cream)
    for k in range(3):
        part('Frieze',(s*22,9.5+9*k,-545.12),(33,.66,1.75),gold)
    pillar(s*17.5,-540,19,2.2)
    spire(s*17.5,20,-540,5)
    for j in range(3):
        part('Laurel',(s*(26+j*2.8),42.5+j,-551),(7,1.7,1.6),gold,r=rot(s*.38))
disk(0,48,-557,23,3,navy)
disk(0,49.5,-557,24,.7,gold)
orb('Copper dome',0,49,-557,(22,22,22),teal)
for a in (0,pi/3,-pi/3):
    arc(0,49,-557,11.1,.58,.58,gold,count=14,tilt=rot(a,'Y'))
spire(0,60,-557,6)
orb('Celestial sphere',0,73,-557,8,ice)
for a in (-.4,.4):
    arc(0,73,-557,8,.68,.67,gold,0,2*pi,22,rot(a)@rot(.97,'X'))
for j in range(12):
    a=j*pi/6
    part('Hour',(3.8*sin(a),29+3.8*cos(a),-545.16),(.26,.7,.18),navy,r=rot(-a))
# Five distinct landscapes, changing every three exams
for k,(title,c,leaf) in enumerate([('Orchard','F06A60','FFACC1'),('Tidal gardens','159DAD','70F9CF'),
    ('Sun court','ED9230','FFCB56'),('Amethyst peaks','8558DA','C694FF'),('Crown walk','255194','FFE083')]):
    section=title
    z=-96*k-90
    for s in (-1,1):
        x=53*s
        for j in range(3):
            zz=z+34*j-34
            disk(x,.14,zz,37,.25,c)
            disk(x,.31,zz,33,.16,'67D4E4' if k==1 else '64C194')
            for i in range(3):
                dx=s*(50+i*6)
                h=rng.uniform(8,23)
                if k in (0,4):
                    part('Trunk',(dx,h*.32,zz+6*i),(1.65,h*.64,1.65),'784451')
                    orb('Canopy',dx,h*.71,zz+6*i,(9,h*.85,9),leaf)
                elif k==1:
                    disk(dx,h/2,zz+5*i,4,h,'43BEDE')
                    orb('Foam',dx,h,zz+5*i,(5,2,5),cream)
                elif k==2:
                    pillar(dx,zz+i*5,h,2.55)
                else:
                    part('Crystal',(dx,h*.55,zz+i*6),(4,h,4),leaf if i==1 else c,r=rot((i-1)*.3)@rot(.75,'Y'))
            gate=-56-k*96-j*32
            for y,w,d,col in [(1,3.7,2,navy),(16,3.2,.6,gold),(19.4,3.9,1.15,c)]:
                part('Pier',(24.65*s,y,gate),(w,d,3.7),col)
            orb('Beacon',24.65*s,21,gate,2.35,gold)
            part('Arch bracket',(s*21,15.65,gate),(8,.68,2),gold,r=rot(-s*.6))
        # Monumental telescopes, planets and orbit rings beyond the boundary
        x=72*s
        disk(x,17,z,14,35,navy)
        disk(x,34,z,16,2,gold)
        orb('Planet',x,48,z,16,leaf)
        arc(x,48,z,13,1,1,gold,0,pi*2,24,rot(.47*s)@rot(.96,'X'))
        orb('Moon',x+10,54,z,4,cream)
        for i in range(4):
            h=rng.uniform(12,32)
            disk(107*s,h/2,z+24*i-32,35,h,'467BA0')
            disk(107*s,h,z+24*i-32,35.4,2,c)
section='Sky harbour'
for s in (-1,1):
    for j in range(10):
        x=s*(108 if j<5 else 12+22*(j-5))
        z=-37+j*21 if j<5 else 62
        h=rng.randint(8,18)
        disk(x,h/2-3,z,26,h,'539ABD')
        disk(x,h-3,z,26.25,1.6,'4DBD8D')
        orb('Pine',x,h+2,z,(8,18,8),'268B80')
        orb('Pine',x+6,h,z+3,(6,13,6),'4FAC78')
    # Perimeter containment behind the playable hub
    part('Garden wall',(s*99,2,4),(2,6,111),teal,solid=True)
    part('Garden wall',(s*50,2,55),(101,6,2),teal,solid=True)
    part('Garden wall',(s*64,2,-45),(72,6,2),teal,solid=True)
for j in range(32):
    x=rng.choice((-1,1))*rng.uniform(125,210)
    z=rng.uniform(-605,90)
    y=rng.uniform(13,65)
    for i in range(3):
        orb('Cloud',x+i*11,y,z,(30,12+11*(i%2),21),'F2FBFF')
for x,y,z,c in [(-64,47,-62,red),(93,64,28,blue),(105,80,-229,red),(-110,87,-428,teal)]:
    orb('Airship',x,y,z,(41,16,16),cream)
    for side in (-1,1):
        orb('Envelope',x+side*11,y,z,(20,13.9,13.9),c)
        part('Rigging',(x+side*6,y-9,z),(.36,7,.36),navy,r=rot(-side*.25))
        part('Tail',(x-19,y+side*4,z),(6,6,1),c,r=rot(-side*.45))
    for i in (-1,0,1):
        part('Rib',(x+8*i,y,z),(.68,16.22-1.22*abs(i),16.22-1.22*abs(i)),gold,'Cylinder')
    part('Gondola',(x,y-12,z),(14,3.2,5),navy)
    part('Rail',(x,y-10.5,z),(15,.55,5.8),gold)
    for i in range(-2,3): orb('Porthole',x+i*2.4,y-12,z,(1.32,1.32,5.7),ice)
scene.name='Sky Academy | Meridian'
cam=scene.camera
cam.data.type='PERSP'
cam.data.lens=26
cam.data.clip_end=2000
cam.location=(26,-62,28)
cam.rotation_euler=(Vector((0,28,19))-cam.location).to_track_quat('-Z','Y').to_euler()
scene.world.color=(.36,.63,.93)
scene.view_settings.view_transform='Khronos PBR Neutral'
scene.render.resolution_x=1600
scene.render.resolution_y=900
scene.cycles.samples=6
scene.cycles.use_denoising=True
scene.cycles.max_bounces=2
scene.render.filepath='//Campus-0001.png'
bpy.context.view_layer.update()
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root/'IQ-Campus.blend'),compress=True)
