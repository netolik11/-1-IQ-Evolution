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
    if (path.startswith(('Library/Look','Library/Uniform','Library/MsGreen','Map/MsGreen','Library/Classroom','Library/Stamp'))
        or (path.startswith('Map/Honor stands/Look ') and row['name']!='Pedestal')):
        bpy.data.objects.remove(ob,do_unlink=True)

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

def ball(n,p,d,c,**kw): return part(n,p,(d,)*3 if isinstance(d,(float,int)) else d,c,'Ball',**kw)
def disc(n,p,d,h,c,r=I,**kw): return part(n,p,(h,d,d),c,'Cylinder',r@rot(pi/2),**kw)
def rod(n,a,b,w,c):
    v=Vector(b)-Vector(a)
    part(n,(Vector(a)+Vector(b))/2,(v.length,w,w),c,'Cylinder',V(1,0,0).rotation_difference(v).to_matrix())
def face(y,tone,hair,style,teacher=False):
    # Faces point towards -Z. Ms Green faces the opposite way.
    def at(x,h,z): return (x,y+h,-z)
    labels=[dict(text='Show me what you learned!',color='FFFFFF',w=208,h=42,y=2.65)] if target=='Map/MsGreen' else []
    ball('Head',at(0,0,0),(2.16,2.06,1.86),tone,labels=labels)
    ball('Hair',at(0,.37,-.25),(2.31,1.87,1.93),hair)
    for s in (-1,1):
        ball('Ear',at(s*1.03,-.075,0),(.34,.49,.31),tone)
        ball('Eye',at(s*.397,.035,.872),(.35,.455,.12),white)
        ball('Iris',at(s*.39,.03,.936),(.236,.322,.074),ink)
        ball('Gleam',at(s*.39-.043,.109,.98),.083,'FFFFFF')
        ball('Blush',at(s*.616,-.235,.729),(.32,.133,.06),'FA8974',r=rot(-s*.54,'Y'))
        ball('Brow',at(s*.41,.365,.821),(.49,.102,.117),hair,r=rot(s*(.25 if teacher else .08)))
        if teacher:
            ball('Pearl',at(s*1.072,-.31,.07),.18,gold)
            for k in range(12):
                a=k*pi/6
                part('Frames',at(s*.422+.39*cos(a),.044+.32*sin(a),1.025),(.069,.221,.08),plum,r=rot(a))
        ball('Lock',at(s*.92,.43,.28),(.39,.86,.58),hair,r=rot(s*.24))
    if teacher:
        part('Bridge',at(0,.096,1.032),(.17,.069,.09),gold)
        ball('Bun',at(0,1.45,-.4),(1.22,1.01,1.24),hair)
        disc('Scrunchie',at(0,1.13,-.4),1.04,.14,gold)
        ball('Mouth',at(0,-.405,.854),(.45,.106,.09),plum)
        ball('Lip',at(0,-.474,.81),(.32,.09,.072),'BF4955')
    else:
        ball('Mouth',at(0,-.38,.854),(.455,.276,.095),plum)
        ball('Smile',at(0,-.326,.899),(.374,.105,.056),white)
        ball('Tongue',at(0,-.449,.891),(.21,.09,.052),red)
    for i in range(4):
        x=(i-1.5)*.405
        ball('Fringe',at(x,.83-.135*abs(x),.56-abs(x)*.14),(.68,.55+.07*((style+i)%3),.56),hair,r=rot(.51 if style%2 else -.51))
    if style%3==1:
        for s in (-1,1): ball('Curl',at(s*1.06,.6,-.56),.78,hair)

def teacher():
    # The jacket is the rig origin. Segments use distinct names for pose animation.
    ball('Jacket',(0,3.22,0),(2.26,2.58,1.38),jade,primary=True)
    ball('Skirt',(0,2.23,0),(2.38,1.79,1.49),'115858')
    ball('Belt',(0,2.78,0),(2.29,.32,1.4),ink)
    part('Buckle',(0,2.78,.722),(.38,.27,.09),gold)
    disc('Neck',(0,4.34,0),.67,.78,skin)
    for s in (-1,1):
        ball('Collar',(s*.315,4,.524),(.78,.42,.23),white,r=rot(s*.5))
        ball('Ribbon',(s*.223,3.785,.67),(.48,.323,.22),red,r=rot(s*.27))
        for n,y,d,c in [('Leg',1.12,(.61,1.78,.63),ink),('Shoe',.26,(.79,.52,1.19),plum)]:
            ball(n if s==1 else 'Other'+n,(s*.54,y,.17 if n=='Shoe' else 0),d,c)
        ball('ShoePin',(s*.54,.38,.61),.17,gold)
        side='R' if s==1 else 'L'
        ball(side+'Sleeve',(s*1.16,3.445,0),(.71,1.24,.74),jade,r=rot(s*.14))
        ball(side+'Forearm',(s*1.25,2.66,.165),(.59,1.21,.63),'118871')
        disc(side+'Cuff',(s*1.25,2.22,.165),.59,.17,white)
        ball(side+'Palm',(s*1.25,1.955,.19),.57,skin)
    for y in (3.15,3.43,3.8): ball('Button',(0,y,.71),.154,gold)
    use(target,offset,rot(pi,'Y'))
    face(5.38,skin,'613043',0,True)

for path,p in [('Library/MsGreen',(0,0,0)),('Map/MsGreen',(-6,0,-538))]:
    use(path,p)
    teacher()
# The same costume definitions feed the shop, physical displays and wearable parts.
palettes=[('4399DD',white),('277E77','FFBE50'),('2457AC','67E6FD'),('AD204F',gold),
          ('AE5633','FFE4A2'),('3C3985','7BEAD6'),('E1F5F7','17BDAC'),
          ('5D3056','FFB950'),('163A6B','23EBF2'),('382075','F896FA')]
tones=[skin,'C78358','F9B788','965038','FFC293','B96C47','F3AD7D','BD754F','F7B788','A95D43']
hairs=['6C3730','332A3D','B64D25','37243A','814039','272854','703F31','CED5EC','264472','512975']
palettes += [('126B74','6BFFCA'),('AC3B1F','FFD052'),('613DB5','F8A2FF'),('183F8E','60DEFF'),('241A43','FFCB56')]
tones += ['AB6844','F5A878','864635','E49B76','BD7846']
hairs += ['20384A','833730','D6B9FB','242545','5D2E48']
def costume(i,wear):
    c,a=palettes[i]
    h=0 if wear else 1.96
    # Slim blazer, satin lapels, collar and a distinct backpack on every tier.
    if wear: part('Jacket',(0,0,0),(2.065,2.03,1.094),c)
    else: disc('Jacket',(0,-.04,0),1.97,1.82,c,r=rot(0)).scale=(1.82,1.97,1.11)
    part('Shirt',(0,.57,-.56),(.65,.87,.056),white)
    for s in (-1,1):
        part('Lapel',(s*.39,.54,-.61),(.238,1.09,.109),ink if i!=7 else gold,r=rot(-s*.44))
        part('Strap',(s*.808,.29,-.573),(.16,1.42,.174),a)
        ball('Clasp',(s*.81,.29,-.648),(.16,.17,.055),gold)
    part('Tie',(0,.35,-.655),(.214,.85,.079),a)
    part('TiePin',(0,.72,-.717),(.274,.274,.084),red if i==1 else gold,r=rot(pi/4))
    part('Hem',(0,-.806,0),(2.1,.158,1.125),ink)
    ball('Pack',(0,.055,.88),(1.859,2.036,.974),ink)
    ball('Pocket',(0,-.22,1.212),(1.46,1.11,.584),c)
    part('Zip',(0,.074,1.475),(1.08,.082,.095),a)
    for y in (-.15,-.48): ball('Button',(0,y,-.577),.116,gold)
    def H(n,x,y,z,d,color,r=I,shape='Ball',lit=False):
        part('H_'+n,(x,h+y,z),d,color,shape,r,lit=lit)
    def hat(y,w,t,color):
        disc('H_Brim',(0,h+y,0),w,t,color)
    if i==1:
        for s in (-1,1):
            H('Specs',s*.455,.022,-1.044,(.775,.56,.11),ink,shape='Block')
            H('Glass',s*.455,.022,-1.11,(.61,.41,.043),'548EB1',shape='Block')
            H('Glint',s*.39,.08,-1.15,(.09,.34,.035),white,rot(-.59),'Block')
            ball('Bow',(s*.23,.566,-.73),(.52,.32,.19),red,r=rot(.29*s))
        H('Bridge',0,.04,-1.06,(.23,.108,.1),ink,shape='Block')
    elif i==2:
        H('Cap',0,.92,0,(2.48,1.11,2.33),c)
        H('Bill',0,.709,-1,(2.19,.17,1.51),a)
        H('Badge',0,1.04,-1.14,(.49,.49,.099),white)
        for s in (-1,1): H('Phone',s*1.137,.04,0,(.5,.91,.91),ink)
    elif i==3:
        hat(.94,2.39,.46,ink)
        H('Mortarboard',0,1.24,0,(2.49,.16,2.49),c,rot(pi/4,'Y'),'Block')
        H('Tassel',1.28,.78,-.47,(.109,1.01,.109),gold,shape='Block')
        H('Silk',1.28,.18,-.47,(.28,.48,.28),gold)
        ball('Medal',(.5,.07,-.699),(.46,.46,.12),gold)
    elif i==4:
        H('Beret',0,1.04,.02,(2.65,.824,2.28),red,rot(.19))
        H('Knot',-.16,1.45,0,(.26,.28,.26),plum)
        for j in range(3):
            part('Binding',(0,j*.34-.42,1.48),(1.65,.316,.55),[red,jade,gold][j])
            part('Pages',(0,j*.34-.42,1.766),(1.46,.18,.035),white)
        ball('Scarf',(0,.88,0),(2.25,.57,1.74),a)
        part('Tail',(.6,.15,-.689),(.334,1.44,.18),a,r=rot(.19))
    elif i==5:
        for s in (-1,1):
            H('Compass',s*.923,1.135,0,(.164,1.21,.198),a,rot(-s*.47),'Block')
            H('Node',s*1.215,1.68,0,(.32,.32,.32),gold)
        hat(.805,2.42,.174,a)
        for x in (-.34,.34): part('Pi',(x,-.24,1.52),(.123,.82,.088),a)
        part('Pi',(0,.175,1.52),(1.16,.139,.092),a)
    elif i==6:
        hat(.766,2.39,.22,ink)
        for s in (-1,1):
            H('Lens',s*.476,.81,-.992,(.97,.91,.396),ink)
            H('Lens',s*.476,.81,-1.115,(.775,.741,.32),a)
            H('Flash',s*.476-.13,.94,-1.263,(.237,.119,.053),white,rot(.53))
            disc('Tank',(s*.6,0,1.196),.501,1.59,a)
            disc('Valve',(s*.6,.88,1.196),.34,.28,ink)
    elif i==7:
        hat(.816,2.83,.17,ink)
        hat(1.264,1.995,.823,c)
        hat(1.065,2.03,.19,gold)
        H('Monocle',-.471,.05,-1.097,(.694,.694,.125),gold)
        H('Crystal',-.471,.05,-1.16,(.534,.534,.057),'67B4CA')
        for s in (-1,1):
            H('Whisker',s*.231,-.27,-.981,(.679,.218,.13),white,rot(s*.36))
            ball('Epaulette',(s*.92,.87,0),(.65,.37,1.26),gold)
    elif i>=10:
        hat(.84,2.39,.225,gold if i in (11,14) else ink)
        for s in (-1,1):
            part('Mantle',(s*.59,-.32,1.58),(1.12,2.46,.15),c,r=rot(s*.16))
            part('Braid',(s*.75,-1.26,1.68),(1.13,.13,.07),a,r=rot(s*.16))
            for j in range(3):
                part('Pauldron',(s*(.94+j*.115),.78-j*.16,0),(.47,.19,1.29),
                     a if j==0 else c,r=rot(-s*.24))
            if i==10:
                for j in range(4):
                    H('Feather',s*(1.08+.12*j),.52+.23*j,0,(1.13,.254,.293),[a,white][j%2],rot(s*.63))
                    ball('Plume',(s*(1+.35*j),.26+.34*j,1.09),(.57,1.92,.24),a if j%2 else jade,r=rot(-s*.48))
            if i==13:
                H('Headset',s*1.15,0,0,(.45,1.16,1.16),a)
                H('Antenna',s*1.21,.79,0,(.11,1.35,.1),gold,rot(-s*.21),'Block')
                disc('Thruster',(s*.69,.02,1.48),.64,1.86,ink)
                disc('Ion',(s*.69,-.97,1.48),.55,.18,a,lit=True)
        if i==11:
            for k in range(13):
                t=(k-6)*.294
                H('Ray',1.52*sin(t),.38+1.52*cos(t),.44,(.19,1.03 if k%2==0 else .64,.22),a,rot(-t),'Block',True)
            H('Helm',0,.83,-.03,(2.35,1.39,2.32),c)
        if i==12:
            for k in range(5):
                H('Shard',(k-2)*.512,1.51-.23*abs(k-2),0,(.56,.56,.54),a if k%2 else white,rot(pi/4),'Block',True)
        if i==13:
            H('Canopy',0,.02,-.878,(2.32,.87,.76),ink)
            H('Scanner',0,.03,-1.159,(2.12,.39,.23),a,lit=True)
        if i==14:
            hat(1.18,2.14,.64,c)
            for k in range(10):
                t=k*pi/5
                H('Spire',1.09*sin(t),1.52,-1.09*cos(t),(.22,1.22 if k%2==0 else .82,.22),gold,rot(t,'Y'),'Block')
                H('Star',1.09*sin(t),2.17 if k%2==0 else 1.97,-1.09*cos(t),(.276,)*3,white,lit=True)
        if i!=13:H('Jewel',0,.81,-1.19,(.427,.427,.145),a,rot(pi/4),'Block',True)
    else:
        for s in (-1,1):
            for j in range(3):
                ball('Wing',(s*(1.01+.316*j),.12+.28*j,.937),(.405,1.49-.12*j,.25),[a,white,gold][j],r=rot(-s*.62))
        if i==8:
            H('Visor',0,.083,-.88,(2.346,.716,.797),ink)
            H('Laser',0,.108,-1.247,(1.953,.169,.139),a,lit=True)
            for s in (-1,1):
                H('Fin',1.155*s,.672,.07,(.303,1.526,.431),gold,rot(-s*.24))
        else:
            hat(.93,2.456,.219,gold)
            for k in range(7):
                t=k*2*pi/7
                H('Nova',1.033*sin(t),1.342,-1.033*cos(t),(.353,.932,.351),a if k%2 else gold,lit=k%2==1)
            H('Planet',0,1.895,0,(.915,.915,.915),'834AF7')
            disc('H_Orbit',(0,h+1.89,0),1.56,.099,a,rot(.36),lit=True)
            for k in range(5):
                t=k*2*pi/5
                ball('Satellite',(.517*cos(t),.53*sin(t),1.527),.17,white,lit=True)

def display(i):
    c,a=palettes[i]
    tone=tones[i]
    ball('Torso',(0,0,0),(2.08,2.21,1.103),c,primary=True)
    face(1.96,tone,hairs[i],i)
    if i==0:
        part('Jersey',(0,-.14,0),(1.89,1.76,1.088),c)
        for s in (-1,1):
            part('Collar',(s*.26,.64,-.587),(.66,.216,.122),white,r=rot(.61*s))
        part('Pocket',(-.52,.012,-.586),(.515,.495,.1),ink)
        part('Badge',(-.52,.048,-.66),(.25,.25,.1),gold,r=rot(.785))
    for s in (-1,1):
        part('Trouser',(.483*s,-1.745,0),(.858,1.91,.874),ink)
        part('Seam',(.91*s,-1.78,0),(.047,1.66,.114),c)
        part('Turnup',(.483*s,-2.429,0),(.898,.154,.91),'373F60')
        for j in range(2):
            part('Lace',(.51*s,-2.53,-.594+j*.13),(.45,.052,.067),white,r=rot(-.4,'X'))
        ball('Shoe',(.51*s,-2.691,-.118),(.955,.627,1.443),c)
        ball('Sole',(.51*s,-2.907,-.118),(.989,.274,1.481),white)
        ball('Sleeve',(1.27*s,.185,0),(.797,1.823,1.014),c,r=rot(s*.147))
        disc('Cuff',(1.386*s,-.498,0),.728,.217,a)
        ball('Hand',(1.41*s,-.921,-.073),(.715,.856,.784),tone)
    if i: costume(i,False)

for i in range(15):
    use('Library/Look'+str(i+1))
    display(i)
    if i<10:
        use('Map/Honor stands/Look %02d'%(i+1),(46+17*(i//5),3.77+3.2*(i//5),-16+10*(i%5)),rot(pi/2,'Y'))
        display(i)
    if i:
        use('Library/Uniform'+str(i+1))
        costume(i,True)
room='Library/Classroom'
use(room)
def box(p,d,c,n='Decor',**kw):return part(n,p,d,c,**kw)
box((0,-.13,0),(36,.26,28),'D29665')
box((0,12.3,0),(36,.5,28),'FFE2BB')
for j in range(14):
    box((0,.013,-13+j*2),(36,.026,1.983),['CB895A','DE9F6A','DB965C'][j%3])
for s in (-1,1):
    box((s*18,6,0),(.32,12,28),'F9DCAC')
    box((s*17.78,1.45,0),(.21,2.9,28),'13716E')
    for z in (-8,0,8):
        box((s*17.69,7,z),(.24,7.97,6.66),white)
        box((s*17.53,7,z),(.134,7.37,6.17),'8EDDF8',lit=True)
        for y in (5.97,8.54):box((s*17.412,y,z),(.196,.196,6.21),white)
        box((s*17.42,7,z),(.16,7.38,.18),white)
        box((s*17.15,3,z),(1,.29,7.1),brown)
        for dz in (-3.26,3.26):
            ball('Drape',(s*17.14,7.13,z+dz),(.863,8.48,1.14),'DC7560')
            disc('Band',(s*17.14,6,z+dz),1.18,.22,gold)
        disc('Pendant',(s*8,11.34,z),2.34,.46,jade)
        disc('Glow',(s*8,11.105,z),2.12,.111,white,lit=True)
    box((s*11.06,6,13),(13.92,12,.32),'E6C697')
    box((s*4.06,4.65,12.81),(.44,9.3,.64),brown)
    box((s*6.25,4.36,12.43),(4,8.7,.3),jade)
    box((s*6.25,5.85,12.219),(3,3.68,.15),'85CDE0')
    box((s*6.25,2.22,12.21),(3,2.5,.158),'0B5657')
    ball('Knob',(s*4.94,3.61,11.97),.387,gold)
    # Wall shelves, globes and books either side of the board
    x=s*13.4
    box((x,3.7,-11.4),(6.26,7.4,1.4),brown)
    for y in (1.18,3.42,5.66):
        box((x,y,-10.52),(6.42,.19,1.22),'E9A263')
        for k in range(8):
            h=1.15+((k*5+int(y))%7)*.101
            xx=x-2.54+k*.72
            box((xx,y+h/2+.1,-10.33),(.651,h,.731),[red,ink,jade,gold,'56AAE1'][(k+int(y))%5])
            box((xx,y+.39,-9.95),(.653,.11,.049),white)
    ball('Globe',(x,8.81,-11),2.21,'47BBDC')
    for j in range(3):ball('Island',(x+sin(j*2)*.61,8.81+cos(j*2)*.56,-10.15),(.77,.56,.28),'65B565')
box((0,10.5,13),(8.4,3,.32),brown)
box((0,6,20),(27,22,.45),'B4EEFF',lit=True)
box((0,6,-12.28),(36,12,.4),'F8DEB6')
box((0,5.83,-11.78),(19.52,7.46,.57),brown)
box((0,5.83,-11.44),(18.91,6.88,.2),'164D4A',labels=[dict(text='FINAL   EXAM',face='Back',w=720,h=240,color='FFF4D9')])
box((0,2.29,-11.09),(19.82,.27,.95),'DB9454')
for i in range(4):rod('Chalk',(4+i,2.49,-11),(4.66+i,2.49,-11),.13,[red,white,aqua,gold][i])
for d,col,z in [(2.52,ink,-11.65),(2.22,white,-11.43)]:
    part('Clock',(0,10.63,z),(.23,d,d),col,'Cylinder',rot(pi/2,'Y'))
for k in range(12):
    a=k*pi/6
    part('Minute',(.938*sin(a),10.63+.938*cos(a),-11.27),(.061,.144,.06),ink,r=rot(-a))
rod('Hand',(0,10.63,-11.14),(0,11.4,-11.14),.091,ink)
rod('Hand',(0,10.63,-11.14),(.517,10.63,-11.14),.123,ink)
ball('Pin',(0,10.63,-11.02),.173,red)
for j in range(15):
    x=(j-7)*1.936
    a=.98+.005*x*x
    box((x,8.97+a,-11.36),(1.16,.88,.093),[gold,red,jade][j%3],r=rot(pi/4))
# Preserve the central aisle from the hero's chair all the way to the open doors.
for i,(x,z) in enumerate([(-8,0),(0,0),(8,0),(-8,6.6),(8,6.6)]):
    use(room)
    box((x,2.65,z-1.95),(5.6,.24,2.7),'EBB178','Desktop')
    box((x,2.45,z-1.95),(5.44,.22,2.63),brown)
    box((x,1.726,z),(2.65,.25,2.42),'994F36')
    box((x,2.58,z+1.21),(2.65,1.52,.196),'C67849')
    for side in (-1,1):
        dx=x+side*2.4
        rod('Pipe',(dx,.13,z-2),(dx,2.55,z-2),.203,ink)
        rod('Foot',(dx,.12,z-3),(dx,.12,z-1),.236,ink)
        rod('Chair',(x+side,0,z+1.2),(x+side,3.43,z+1.2),.161,ink)
        rod('Chair',(x+side,0,z-.9),(x+side,1.66,z-.9),.161,ink)
    for j in range(2):
        box((x-2,2.88+j*.24,z-2.35),(1.23,.223,1.37),[jade,red][j])
        box((x-2,2.88+j*.24,z-1.656),(1.07,.121,.046),white)
    if i==1:continue
    box((x,2.806,z-2),(2.14,.046,2.12),white)
    use(room+'/Faculty'+str(i+1),(x,0,z))
    tone=tones[i+1]
    c=palettes[i+1][0]
    ball('Sweater',(0,3.01,0),(2.12,2.44,1.23),c)
    face(4.92,tone,hairs[i+1],i+1)
    for s in (-1,1):
        ball('Knee',(s*.54,2.123,-.741),(.782,.64,1.97),ink)
        ball('Shin',(s*.54,1.176,-1.39),(.676,1.85,.712),ink)
        ball('Shoe',(s*.54,.32,-1.61),(.74,.56,1.17),c)
        ball('Sleeve',(s*1.126,3.42,-.22),(.674,1.31,.715),c,r=rot(.56,'X'))
        ball('Arm' if s==1 else 'Elbow',(s*.979,3.056,-1.01),(.63,.568,1.64),c,r=rot(s*.24,'Y'))
        ball('Writing' if s==1 else 'Hand',(s*.737,3.096,-1.727),.586,tone)
    rod('Pencil',(.57,2.875,-1.944),(1.046,3.914,-1.427),.14,gold)
    ball('Eraser',(1.046,3.914,-1.427),.169,red)
use('Library/Stamp')
box((0,.082,0),(1.88,.164,1.43),red,'Rubber',primary=True)
box((0,.249,0),(1.97,.189,1.52),brown)
disc('Handle',(0,.65,0),.39,.69,ink)
ball('Knob',(0,1,0),(.89,.61,.89),red)
districts=Path(__file__).with_name('districts.py')
exec(compile(districts.read_text(encoding='utf8'),str(districts),'exec'))
bpy.context.view_layer.update()
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root/'IQ-Campus.blend'),compress=True)
