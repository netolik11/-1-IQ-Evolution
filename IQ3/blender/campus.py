"""Author the modular campus in Blender. Studio units are studs. +Y in Blender is forward."""
import bpy,bmesh,math,json,random
from pathlib import Path
from mathutils import Matrix,Vector
from math import pi,sin,cos
D=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.name="Honor Roll | Academy plaza"
scene.unit_settings.system='NONE'
scene.view_settings.view_transform="Standard"
seed=json.loads((D/'seed.json').read_text())
B=Matrix(((1,0,0),(0,0,-1),(0,1,0)))
M=Matrix.Identity(3)
collections={'':scene.collection}
def collection(path):
    if path not in collections:
        col=bpy.data.collections.new(path)
        collection(path.rpartition('/')[0]).children.link(col)
        collections[path]=col
    return collections[path]
def linear(c):
    return tuple((x/255/12.92 if x<11 else ((x/255+.055)/1.055)**2.4) for x in bytes.fromhex(c))
def rot(a,axis='Y'):return Matrix.Rotation(a,3,axis)
templates={}
for shape in ('Block','Ball','Cylinder'):
    mesh=bpy.data.meshes.new(shape)
    bm=bmesh.new()
    if shape=='Block':bmesh.ops.create_cube(bm,size=1)
    elif shape=='Ball':bmesh.ops.create_uvsphere(bm,u_segments=20,v_segments=12,radius=.5)
    else:bmesh.ops.create_cone(bm,cap_ends=True,cap_tris=False,segments=40,radius1=.5,radius2=.5,depth=1,matrix=Matrix.Rotation(pi/2,4,'Y'))
    bm.to_mesh(mesh);bm.free()
    if shape=='Ball':
        for f in mesh.polygons:f.use_smooth=True
    templates[shape]=mesh
meshes={}
def draw(row,group=None):
    path=row['path']; n=row['name']; shape=row['shape']
    c=row['color'].upper()
    key=(shape,c,row.get('material'),row.get('alpha',0))
    if key not in meshes:
        mesh=templates[shape].copy()
        mat=bpy.data.materials.new(c+' '+key[2])
        mat.diffuse_color=(*linear(c),1-key[3])
        mat.roughness=.55
        mesh.materials.append(mat);meshes[key]=mesh
    ob=bpy.data.objects.new(n,meshes[key]); collection(group or path).objects.link(ob)
    ob['roblox']=json.dumps({k:v for k,v in row.items() if k not in ['size','cf']})
    cf=row['cf']
    ob.location=B@Vector(cf[:3])
    ob.rotation_mode='QUATERNION';ob.rotation_quaternion=(B@Matrix((cf[3:6],cf[6:9],cf[9:12]))).to_quaternion()
    ob.scale=row['size']
    if row.get('alpha',0)>.7:
        ob.display_type='WIRE';ob.hide_render=True
    return ob
for r in seed['items']:
    group=r['path']
    if group=='Map':
        x,y,z=r['cf'][:3]
        if z<-535:group='Map/School facade'
        elif z<-46:group='Map/Exam avenue'
        else:group='Map/Training and spawn'
    if r['name'].startswith('Zone'):r['labels'][0]['dist']=31
    draw(r,group)
navy='243560'; gold='FFBD38'; mint='5BE7C2'; cream='FFF4CD'; white='FFFDF9'; blue='4789E5'; pink='FA7196'
palette=['57CEF5','62EDAC','57ABFF','BF8AFF','FFCE47','FF799B','35D7CF','FE904C','7983FF','D888FF']
def part(n,p,size,c,shape='Block',R=M,solid=False,lit=False,path=None,label=None,alpha=0,primary=False):
    row=dict(name=n,path=path or group,color=c,size=size,cf=[*p,*[a for v in R for a in v]],shape=shape,solid=solid,material='Neon' if lit else 'SmoothPlastic',alpha=alpha,primary=primary,labels=[label] if label else [])
    return draw(row,group)
def tag(t,y=3,dist=32,w=142,h=34):return dict(text=t,y=y,dist=dist,w=w,h=h,color='FFFFFF')
def disc(name,x,y,z,width,depth,col,**kw):
    return part(name,(x,y,z),(depth,width,width),col,'Cylinder',rot(pi/2,'Z'),**kw)
def anchor(n,p,label=None):
    return part(n,p,(.5,.5,.5),white,path='Map',label=label,alpha=1)
# Compass plaza and the four promenades
group='Map/Compass court'
part('Lawn',(0,-.27,4),(207,.5,100),'77DB92',solid=True)
for x,z,w,d in [(0,4,176,16),(0,-22,17,50),(0,28,17,38)]:
    part('Sandstone',(x,.006,z),(w,.085,d),'FFDBA6',solid=True)
for i in range(-10,11):
    if abs(i)>1:part('Paver',(8*i,.063,4),(7.82,.055,14.6),'E6F0FF')
for i in range(-6,6):
    if abs(i)>1:part('Paver',(0,.066,4+8*i),(15.6,.06,7.82),'E6F0FF')
for i,(w,c) in enumerate([(29,navy),(28,gold),(26,cream),(24,'AFDDF6'),(21,white)]):
    disc('Courtyard',0,.067+i*.019,4,w,.065,c,solid=True)
for i in range(8):
    a=i*pi/4
    for s in (-1,1):
        v=rot(a)@Vector((s*.8,.19,-4.4))
        part('Rose',v+Vector((0,0,4)),(.93,.035,8 if i%2==0 else 5.7),navy if s<0 else blue,R=rot(a)@rot(s*.18))
disc('Seal',0,.212,4,5,.054,navy)
disc('Seal',0,.25,4,4,.056,gold)
for i in range(4):
    for s in (-1,1):
        part('Next',(1.4*s,.133,-15-7*i),(3.35,.05,.78),blue,R=rot(-s*.45))
# School grounds. Soft treetops and terraces, keeping the school's original materials.
random.seed(42)
group='Map/Gardens'
for s in (-1,1):
    for i in range(7):
        x=s*(103+random.uniform(0,2));z=-39+14*i
        h=random.randint(13,23)
        part('Terrace',(x,h/2,z),(10,h,15),'69BBD8',solid=True)
        part('Sod',(x,h,z),(10.25,1.65,15.1),'7DDE9F')
    for z in [-49,57]:
        for i in range(6):
            x=s*(34+12*i) if z<0 else s*(8+16*i)
            h=random.randint(12,21) if z<0 else random.randint(9,12)
            part('Terrace',(x,h/2,z),(11.99 if z<0 else 15.99,h,8),'69BBD8',solid=True)
            part('Sod',(x,h,z),(11.99 if z<0 else 15.99,1.45,8.2),'7DDE9F')
    for i,(x,z) in enumerate([(91,-35),(93,4),(90,34),(27,44),(79,-34),(28,-41)]):
        x*=s
        part('Elm',(x,4,z),(1.9,8,1.9),'995A43',solid=True)
        part('Crown',(x,10,z),(10,12,10),'FFAFC7' if i%3==0 else '29BD87','Ball')
        part('Crown',(x-3,9,z+2),(7,8,7),'FFD2D8' if i%3==0 else '90DA60','Ball')
        for k in range(3):part('Hedge',(x+3*k-3,1,z+4),(4,3,4),'38B37B','Ball')
    for k in range(11):
        x,z=s*(11+random.random()*7),random.choice([1,-1])*random.uniform(16,35)+4
        part('Stem',(x,.65,z),(.18,1.3,.18),'32875D')
        part('Blossom',(x,1.35,z),(1.24,.85,1.24),[pink,gold,cream][k%3],'Ball')
# Two facing rows of training bays
for i,(_,req,mul,x,z) in enumerate(seed['zones']):
    group='Map/Study courts/Bay %02d'%(i+1)
    c=palette[i];side=1 if z>4 else -1
    part('Apron',(x,.04,z),(16,.1,16),cream,solid=True)
    for s in [-1,1]:
        for t in [-1,1]:
            part('Pin',(x+7.6*s,.78,z+7.5*t),(.62,1.56,.62),navy)
            part('Cap',(x+7.6*s,1.6,z+7.5*t),(.82,.38,.82),c)
        part('Rail',(x+7.6*s,.86,z),(.26,.44,15),c)
    part('Rail',(x,.86,z+7.6*side),(15,.44,.26),c)
# Gold-bound handheld field book. Spine is its rigid pivot.
group='Library/StudyBook'
part('Spine',(0,0,0),(.14,.22,1.28),navy,primary=True)
for s in (-1,1):
    R=rot(s*.19,'Z')
    def leaf(n,x,y,z,size,c):part(n,R@Vector((s*x,y,z)),size,c,R=R)
    leaf('Linen',.46,-.055,0,(.94,.105,1.31),blue)
    leaf('Gilding',.46,.015,0,(.92,.05,1.27),gold)
    leaf('Ivory',.46,.095,0,(.86,.136,1.205),cream)
    for k in range(4):leaf('Ink',.445,.169,-.34+.19*k,(.56 if k!=3 else .39,.014,.042),navy if k else pink)
part('Bookmark',(.13,.19,.51),(.105,.038,.58),pink)
# Oversized leaves for the rebirth animation
group='Library/Atlas'
for s in (-1,1):
    R=rot(s*.27,'Z')
    part('Cover',R@Vector((s*1.55,-.25,0)),(3.2,.24,4.6),blue,R=R)
    part('Pages',R@Vector((s*1.55,0,0)),(3,.45,4.35),cream,R=R)
    for k in range(-2,3):
        part('Ink',R@Vector((s*1.55,.24,k*.62)),(2,.03,.105),'84A6D6',R=R)
# Physical wardrobe gallery with two tiers and walkable stair aisles
group='Map/Honor stands'
for row in range(2):
    x=46+row*17
    part('Terrace',(x,.25+row*1.6,4),(17,.5+3.2*row,59),'BFD5F6',solid=True)
    if row: continue
    for s in [-1,1]:
        for j in range(6):
            h=.95+j*.53
            part('Steps',(46.25+j*1.5,h/2,4+s*26),(1.52,h,6),'EBF4FF',solid=True)
def outfit(i,x,y,z,R,path,display):
    c=palette[i]
    def piece(n,p,d,col,sh='Block',**kw):part(n,Vector((x,y,z))+R@Vector(p),d,col,sh,R,path=path,**kw)
    piece('Torso',(0,0,0),(2,2,1),c,primary=True)
    piece('Head',(0,1.84,0),(1.77,1.63,1.29),'FFC998')
    for s in [-1,1]:
        piece('Eye',(.36*s,1.9,-.65),(.16,.25,.09),navy,'Ball')
        piece('Arm',(1.47*s,0,0),(.86,1.84,.91),c)
        piece('Hand',(1.47*s,-.87,0),(.85,.38,.9),'FFC998')
        piece('Leg',(.52*s,-2,0),(.92,2,1),navy)
        piece('Shoe',(.52*s,-2.86,-.15),(.96,.28,1.32),white)
    piece('Tie',(0,0,-.55),(.25,1.83,.1),cream)
    piece('Grin',(0,1.51,-.67),(.34,.065,.045),navy)
    if i:
        piece('Mortarboard',(0,2.67,0),(2.45,.17,2.23),c)
        piece('Cap',(0,2.95,0),(1.7,.41,1.56),navy)
        for j in range((i+2)//2):
            piece('Honor',((j-((i+2)//2-1)/2)*.32,3.26,0),(.2,.25,.22),gold)
    else:piece('Hair',(0,2.58,0),(1.86,.42,1.4),'713E39')
for i,(name,cost,bonus) in enumerate(seed['skins']):
    row=i//5;x=46+row*17;z=-16+(i%5)*10;y=.52+3.2*row
    group='Map/Honor stands/Look %02d'%(i+1)
    disc('Pedestal',x,y+.13,z,7,.25,palette[i],solid=True)
    outfit(i,x,y+3.25,z,rot(pi/2),group,True)
    anchor('Look'+str(i+1),(x-2,y+3,z),tag(name+'  ×'+str(bonus),5,24,138,26))
    group='Library/Look'+str(i+1)
    outfit(i,0,0,0,M,group,False)
    if i:
        group='Library/Uniform'+str(i+1)
        part('Jacket',(0,0,0),(2.13,2.08,1.14),palette[i])
        part('Tie',(0,0,-.61),(.29,2,.1),cream)
        part('Pack',(0,0,.9),(1.58,1.75,.82),navy)
        part('Brim',(0,.68,0),(2.38,.14,2.25),palette[i])
        part('Cap',(0,.85,0),(1.56,.4,1.56),navy)
        for j in range((i+2)//2):
            part('Pin',((j-((i+2)//2-1)/2)*.3,1.14,0),(.21,.22,.21),gold)
group='Map/Honor stands'
anchor('Skins',(37,3,4),tag('UNIFORMS',7,47,155))
# Treasure and mail, opposite the equipment station
group='Map/Student services'
for x,c in [(-39,gold),(39,mint)]:
    disc('Dais',x,.14,-35,14,.29,navy,solid=True)
    disc('Rim',x,.3,-35,13,.08,c,lit=True)
    for j in range(3):part('Path',(x,.05,-27+j*2.6),(4.4,.13,2.1),cream)
part('Chest',(-39,2.65,-35),(9,4.5,6),'D64B49',solid=True)
part('Lid',(-39,5,-35),(9.2,4.7,6.12),pink,'Cylinder')
part('Lip',(-39,4.3,-35),(9.4,.56,6.6),gold)
for s in [-1,1]:
    part('Strap',(-39+s*3.1,4.95,-35),(.82,5,6.41),gold,'Cylinder')
    part('Strap',(-39+s*3.1,2.48,-35),(.82,4.2,6.4),gold)
part('Lock',(-39,4,-31.48),(2.2,2,.4),gold)
part('Keyhole',(-39,4,-31.24),(.72,.88,.2),navy,'Ball')
anchor('Rewards',(-39,3,-30),tag('DAILY REWARDS',6,50))
part('Post',(-51,2,-35),(.8,4,.8),'8C5B42',solid=True)
part('Mailbox',(-51,5,-35),(4,3,3),pink,solid=True)
part('Slot',(-51,5.45,-33.46),(3,.38,.16),navy)
part('Envelope',(-51,5.15,-33.27),(2,.67,.15),white)
anchor('Mail',(-51,3,-32),tag('QUESTS',5))
for s in [-1,1]:
    part('Power cell',(39+4*s,4.4,-35),(2,8,2),navy,solid=True)
    part('Charge',(39+4*s,4.6,-33.87),(1.3,6,.25),mint,lit=True)
part('Companion console',(39,3.4,-35),(7,6,6),blue,solid=True)
part('Display',(39,3.8,-31.86),(5,3.8,.44),navy)
part('Face',(39,8,-35),(5,4.7,4.4),mint)
for s in [-1,1]:
    part('Eye',(39+s,8,-32.78),(.55,.85,.26),navy,'Ball')
    part('Ear',(39+1.8*s,10.37,-35),(.95,1.15,1.2),gold)
anchor('Pets',(39,3,-30),tag('PET LAB',10,50))
# Three hatching stations across the back promenade
for i,(name,cost) in enumerate(seed['eggs']):
    x=(i-1)*15;c=[mint,pink,gold][i]
    group='Map/Hatchery/'+name
    disc('Plinth',x,.5,42,12,1,navy,solid=True)
    disc('Halo',x,1.1,42,10,.25,c,lit=True)
    disc('Foot',x,1.65,42,7,1,blue,solid=True)
    anchor('Egg'+str(i+1),(x,3,37),tag(name+' Egg  •  '+str(cost),9,45))
    for live in (True,False):
        if not live:group='Library/Egg'+str(i+1)
        f=2 if live else 1
        pos=Vector((x,6,42)) if live else Vector((0,0,0))
        part('Shell',pos,(3*f,4*f,3*f),c,'Ball',primary=True)
        disc('Band',pos.x,pos.y,pos.z,3.12*f,.21*f,white)
        for j in range(5):
            a=2*pi*j/5
            part('Dot',pos+Vector((1.31*sin(a),.7,1.31*cos(a)))*f,(.44*f,)*3,cream,'Ball')
group='Map/Graduation arch'
for j in range(3):part('Path',(44,.05,29+j*2.65),(6.5,.13,2.1),cream)
for s in [-1,1]:
    part('Column',(44+s*7,9,43),(3,18,4),'534698',solid=True)
    part('Neon',(44+s*7,9,40.91),(.8,15,.21),'DDA5FF',lit=True)
    for j in [1,17]:part('Capital',(44+s*7,j,43),(4.8,2,5),navy)
part('Lintel',(44,19,43),(21,3,5),navy)
part('Ribbon',(44,17.35,43),(18,.6,5.2),gold)
part('Portal',(44,8.6,43),(11,17,1),'B962EF',lit=True,alpha=.23,solid=True)
for j in range(3):
    for s in (-1,1):
        part('Chevron',(44+s*1.2,5+j*3,42.4),(3.1,.5,.26),cream,R=rot(s*.53,'Z'),lit=True)
anchor('Rebirth',(44,3,39),tag('REBIRTH',18,63,190,42))
group='Map/School records'
for j,key in enumerate(['peak','lifetime','r','correct','best']):
    x=-88+13.8*j;c=[pink,gold,blue,mint,'BF8AFF'][j]
    part('Frame',(x,9,45),(13.3,16.4,2),c,solid=True)
    part('Crown',(x,17.7,45),(13.65,1,2.5),c)
    part('Base',(x,1,45),(13,2,4),navy,solid=True)
    part(key,(x,9,43.92),(12.2,15.25,.24),navy,path='Map',label=dict(text='Campus ranks',face='Front',w=500,h=600,color=white))
# The character library is stored on isolated shelves, outside the playfield.
shelves={}
for ob in list(scene.objects):
    r=json.loads(ob['roblox'])
    if not r['path'].startswith('Library/'):continue
    k=r['path'].split('/')[1]
    if k not in shelves:
        p=bpy.data.objects.new(k+' • reference',None)
        collection('Library/'+k).objects.link(p)
        n=len(shelves)
        p.location=(155+12*(n%6),12*(n//6),4) if k!='Classroom' else (165,115,0)
        shelves[k]=p
    ob.parent=shelves[k]
collection('Library').hide_render=True
# Saved overhead camera
cam=bpy.data.cameras.new('Campus overview')
eye=bpy.data.objects.new('Campus overview',cam);scene.collection.objects.link(eye)
eye.location=(0,-61,216)
eye.rotation_euler=(Vector((0,-4,0))-eye.location).to_track_quat('-Z','Y').to_euler()
scene.camera=eye;cam.type='ORTHO';cam.ortho_scale=227
scene.render.resolution_x=1600;scene.render.resolution_y=1010
scene.render.resolution_percentage=100
scene.world=bpy.data.worlds.new('Daylight');scene.world.color=(.52,.61,.79)
scene.render.engine='CYCLES';scene.cycles.samples=32;scene.cycles.max_bounces=2;scene.cycles.use_adaptive_sampling=True
scene.cycles.use_denoising=False
sun=bpy.data.lights.new('Afternoon','SUN');sun.energy=1.48;sun.angle=.14
obj=bpy.data.objects.new('Afternoon',sun);scene.collection.objects.link(obj);obj.rotation_euler=(.42,-.41,-.47)
for scr in bpy.data.screens:
    for area in scr.areas:
        if area.type=='VIEW_3D':
            space=area.spaces.active
            space.overlay.show_overlays=False
            space.shading.color_type='MATERIAL'
            space.shading.show_cavity=True
            space.clip_end=2200
            space.region_3d.view_location=(0,-4,0)
            space.region_3d.view_distance=138
            space.region_3d.view_rotation=eye.rotation_euler.to_quaternion()
bpy.context.view_layer.update()
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(D.parent.parent/'IQ-Campus.blend'),compress=True)
