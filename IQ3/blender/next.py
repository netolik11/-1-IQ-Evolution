"""Additive studio pass. Run on a saved copy before exporting through export.py."""
from pathlib import Path
exec(Path(__file__).with_name("atelier.py").read_text(encoding="utf8"))
import re
navy,cream,brick,teal,purple="233958","FFF2D3","CC5B43","3ECBBF","7954BF"
copper,glass,grass="D18740","395D82","70BF59"
worlds=["Elementary","University","Laboratory","Future","Cosmic"]
colors=["F79540","E6AF43","45D5B3","46BCFF","CDA0FA"]
labels=["SCHOOLYARD","UNIVERSITY","LABORATORY","FUTURE","COSMIC"]
base="Map/Discovery/"
assert not bpy.data.collections.get(base+"Elementary"), "Use the saved scene directly for repeat exports"
def obj(n,p,d,c,r=I,shape='Block',mat=None,hero=False):
    o=part(n,p,d,c,shape,r,primary=hero)
    if mat:
        info=json.loads(o["roblox"])
        info['material']=mat
        o["roblox"]=json.dumps(info)
    if shape=="Block" and min(d)>.45:
        bevel=o.modifiers.new('Enamel edges','BEVEL')
        bevel.width=.038
        bevel.segments=2
        normal=o.modifiers.new('Panel normals','WEIGHTED_NORMAL')
        normal.keep_sharp=True
    return o
def beam(n,a,b,t,c):
    a,b=Vector(a),Vector(b)
    return obj(n,(a+b)/2,((b-a).length,t,t),c,V(1,0,0).rotation_difference(b-a).to_matrix())
def drum(n,p,h,w,c,axis='Y'):
    return obj(n,p,(h,w,w),c,rot(pi/2,'Z') if axis=='Y' else rot(pi/2,'Y') if axis=='Z' else I,'Cylinder')
def sign(n,p,d,string,col,c=cream):
    return part(n,p,d,col,labels=[dict(text=string,face='Back',w=600,h=118,color=c)])
def ring(name,x,y,z,r,w,c):
    for k in range(10):
        a=k*pi/5
        obj(name,(x+cos(a)*r,y+sin(a)*r,z),(w,.66*r,w),c,rot(a))
# Preserve all old solid geometry. Redistribute the existing welcome signs.
for ob in list(scene.objects):
    if 'roblox' not in ob: continue
    data=json.loads(ob['roblox'])
    if not data['path'].startswith('Map/'):continue
    x,y,z=B.transposed()@ob.location
    if data['name']=='Pennant' and data['path'].startswith('Map/Sky Academy/') and data['labels']:
        k=min(2,round((-z-56)/160))
        ob.location=B@V(x,y,-56-k*96)
        data['labels'][0].update(text=labels[k],color=colors[k])
        ob['roblox']=json.dumps(data)
# Coach. +Z forward. Wheel recesses and an angled two piece windscreen.
for j,(x,z,turn) in enumerate([(24,23,-.26),(-37,-70,.16)]):
    use(base+("Coach" if j==0 else "Elementary/Coach"),(x,0,z),rot(turn,'Y'))
    obj("Chassis",(0,1.85,0),(6.7,1.2,15.4),navy,hero=True)
    obj("Coachwork",(0,3.56,-1.15),(6.58,3.46,13.31),"FFAE16")
    obj("Roof",(0,6.75,-1.2),(6.98,.53,13.62),gold)
    obj("Bonnet",(0,3.18,6.57),(6.42,2.14,3.05),gold)
    obj("Grille",(0,2.92,8.16),(3.47,1.85,.22),navy)
    for y in (2.4,2.91,3.42): obj("Chrome",(0,y,8.31),(3.11,.13,.15),cream)
    for s in (-1,1):
        obj("Driver glass",(s*1.53,5.32,5.41),(2.84,2.27,.24),"274761",rot(-.18,'X'))
        obj("Headlight",(s*2.51,3.19,8.18),(1.01,.83,.26),cream,mat='Neon')
        obj("Stripe",(s*3.31,3.14,-1.15),(.14,.38,13.41),navy)
        for a in range(5):
            obj("Tint",(s*3.26,5.34,-6.25+2.59*a),(.21,2.26,2.33),glass)
            obj("Stanchion",(s*3.31,5.34,-7.52+2.59*a),(.29,2.52,.24),gold)
        for dz in (-5.05,5.45):
            drum("Tyre",(s*3.26,1.37,dz),.94,2.76,"1A263B",'X')
            drum("Hub",(s*3.75,1.37,dz),.15,1.56,cream,'X')
            drum("Axle",(s*3.87,1.37,dz),.19,.72,navy,'X')
        obj("Mirror",(s*3.68,5.77,5.7),(.62,1.24,.49),navy)
    sign("Destination",(0,6.95,5.68),(5.85,1.21,.29),"IQ  •  SCHOOL",navy,gold)
# A bronze scholar above a three-step pool. Centre path and spawn are clear.
use(base+"Laureate",(25,0,-11),rot(-.95,'Y'))
for k,(w,h,c) in enumerate(((13,.65,navy),(12.38,.84,cream),(11.46,.95,"51CAEB"),(5,1.45,navy),(4.32,2.4,gold))):
    drum("Pool",(0,h/2,0),h,w,c)
for s in (-1,1):
    obj("Boot",(s*.69,3.61,0),(1.25,2.54,1.41),copper)
    beam("Sleeve",(s*1.21,6.75,0),(s*2.65,8.27,.44),1.02,gold)
    obj("Book",(s*1.39,8.38,.62),(2.85,.45,2.17),cream,rot(s*.32))
    for k in range(3):
        obj("Hemisphere",(s*.88,10+.37*(k%2),-.77+.82*k),(1.64,2,1.19),gold,rot(s*.29),'Ball','Metal')
    for k in range(4):
        a=pi*(k+.5)/4
        beam("Jet",(s*5*cos(a),1,5*sin(a)),(s*3.95*cos(a),2.02,3.95*sin(a)),.18,"A8F7FF")
obj("Gown",(0,5.86,0),(3.02,3.26,1.72),gold,mat="Metal")
drum("Scholar",(0,8.11,0),2.04,2.33,copper)
sign("Legacy",(0,2.03,2.21),(5.65,1.32,.23),"∞   IQ",navy)
# Basketball paint, student supplies and entry plaza seats.
use(base+"Elementary/Court",(36,0,-104))
obj("Court",(0,.15,0),(14,.2,23),"BF7042",mat='WoodPlanks')
for s in (-1,1):
    obj("Sideline",(6.67*s,.28,0),(.18,.06,22),cream)
    obj("Baseline",(0,.28,10.8*s),(13.43,.07,.17),cream)
obj("Half",(0,.28,0),(13.43,.07,.18),cream)
for idx,x in enumerate((-31,-55,33)):
    use(base+"Commons/Bench"+str(idx),(x,.1,34))
    for s in (-1,1):
        obj("Bracket",(s*3.24,.86,0),(.48,1.73,2.34),navy)
        obj("Rest",(s*3.24,2.63,1.02),(.31,2.6,.31),navy)
    for i in range(3):
        obj("Slat",(0,1.82,i*.77-.77),(8.23,.32,.68),copper)
        obj("Backrest",(0,2.4+i*.59,1),(8.23,.51,.28),copper)
    obj("Rucksack",(-2.11,2.93,0),(1.94,2.03,1.12),colors[idx])
    obj("Pocket",(-2.11,2.62,-.64),(1.61,.93,.4),navy)
    for j in range(3):obj("Notebook",(2.1,2.1+j*.26,0),(2.1,.23,1.38),[brick,teal,gold][j],rot(j*.22,'Y'))
for j in range(15):
    k=j//3
    z=-56-32*j
    c=colors[k]
    for s in (-1,1):
        use(base+worlds[k],(s*16.25,0,z))
        if j in (9,12):sign("Pennant",(0,15,0),(10.46,4.85,.53),labels[k],navy,c)
        # Recognisable keystones above the two shoulders of each portal
        if k==0:
            obj("Pencil",(0,19.32,0),(6.7,1.19,1.4),gold,rot(s*.15))
            obj("Rubber",(s*3.36,19.83,0),(1.22,1.21,1.44),red,rot(s*.15))
        elif k==1:
            for d in (-1,1):
                obj("Folio",(d*1.93,19.58,0),(4.15,1.04,2.2),cream,rot(.26*d))
                obj("Binding",(d*1.93,19.02,0),(4.45,.36,2.25),brick,rot(.26*d))
        elif k==2:
            for t in range(3):drum("Cell",((t-1)*2,19.34,0),1.69+t%2,1.28,c if t!=1 else gold)
        elif k==3:
            for t in range(3):obj("Blade",((t-1)*2,19.58,0),(1.12,3.51,1.2),c,rot(-s*.61))
        else:obj("Star",(0,20.33,0),(3.43,3.43,1.34),gold,rot(pi/4))
        use(base+worlds[k],(s*39,0,z-13),rot(-s*pi/2,'Y'))
        if k==1:
            obj("Library",(0,10,0),(26,20,6),brick,mat='Brick')
            for u in range(-10,11,5):
                drum("Column",(u,9.76,4.62),18.52,1.63,cream)
                obj("Capital",(u,18.81,4.62),(2.57,1,2.57),gold)
            obj("Architrave",(0,20,4),(28,2,5),cream)
            for d in (-1,1):
                obj("Pediment",(d*6.83,23.2,4),(13.72,5,4),navy,rot(-d*pi/2,"Y"),"Wedge")
            if j==4:
                obj("Bell tower",(0,27,0),(10,19,9),brick)
                drum("Clock",(0,30.4,4.61),.58,8,cream,'Z')
                beam("Hour",(0,30.4,5.12),(0,33.46,5.12),.38,navy)
                beam("Minute",(0,30.4,5.12),(2.4,29,5.12),.38,navy)
                obj("Copestone",(0,36.5,0),(11.51,1.55,10.71),gold)
        if k==2:
            obj("Console",(0,4.43,0),(16.2,8.86,6.3),navy)
            for d in (-1,1):
                drum("Tank",(d*5.66,14,0),11,5.6,teal if d<0 else "289EC5")
                for h in (10,18.5):drum("Clasp",(d*5.66,h,0),1.3,6.24,cream)
                obj("Bubble",(d*5.66,14,2.84),(.91,.91,.91),cream,shape="Ball")
            drum("Fan hub",(0,5,3.3),.71,5.3,"112741",'Z')
            for d in range(2):obj("Rotor",(0,5,3.86),(4.58,.65,.39),cream,rot(pi/2*d))
            beam("Robot arm",(-2,9,0),(1,17,0),1.21,gold)
            beam("Servo",(1,17,0),(2.2,17,4.1),.97,navy)
        if k==3:
            for t in range(3):
                h=17+9*(t%2)
                x=(t-1)*8
                obj("Spire",(x,h/2,0),(6.5,h,6),navy,rot(.09*s))
                obj("Circuit",(x-.6*s,h*.54,3.13),(1.05,h*.83,.48),c,rot(.09*s),mat="Neon")
                obj("Landing pad",(x,h+1,0),(7.72,1.32,7.72),cream)
                obj("Hologram",(x,h+5,0),(3,3,3),c,rot(.785)@rot(.77,"X"))
            obj("Skywalk",(0,14,4.99),(27,1.1,4.11),cream)
        if k==4:
            obj("Planet",(0,20,0),(13,13,13),[purple,brick,teal][j-12],shape="Ball")
            drum("Belt",(0,20,0),.54,19.27,gold if j==14 else cream).rotation_quaternion=(B@basis@rot(.39*s)@rot(pi/2)).to_quaternion()
            for t in range(5):
                obj("Meteor",(9*cos(t),10+8*sin(t),4),(2,2.7,2.13),glass,rot(t)@rot(t,'X'))
            if j==14:ring("Stargate",0,21,1,12,.97,gold)
# Mechanical lever with shear pin, ram, two pivot arms and an upholstered pad.
use("Library/Launcher")
parent.location=(245,90,0)
obj("Pivot",(0,.7,-1.86),(4,.62,.65),navy,hero=True)
for s in (-1,1):
    drum("Bearing",(s*1.83,.7,-1.86),.48,1.14,gold,"X")
    beam("Arm",(s*1.64,.7,-1.86),(s*1.64,1.11,.22),.31,brick)
    obj("Piston",(s*1.66,.56,.23),(.39,.98,.39),glass)
obj("Seat",(0,1.19,.01),(3.68,.29,1.49),navy)
obj("Console",(-2.65,2.61,-3.53),(1.32,.74,1.24),navy)
drum("Button",(-2.65,3.12,-3.53),.41,1.06,"FF3934")
obj("Switch",(-2.65,1.34,-3.53),(.56,2.57,.66),copper)
# Airships and windswept trails above the campus
for j in range(4):
    use(base+"Sky/Drift"+str(j),(-60+39*j,45+j*3,-24-67*j))
    for t in range(3):obj("Cloud",((t-1)*7,t%2*2,0),(15,4+t%2*4,8),"F1FAFF",shape="Ball")
bpy.context.view_layer.update()
bpy.ops.wm.save_as_mainfile(filepath=str(root/"IQ-Campus.blend"),compress=True)
