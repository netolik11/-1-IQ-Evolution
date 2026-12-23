"""Replace the terminal facade and stratify scenery in three independent depth bands."""
from pathlib import Path
exec(Path(__file__).with_name("atelier.py").read_text(encoding="utf8"))
sky="Map/Sky Academy/"
tower=sky+"Observatory"
navy,slate,brick,cream,bronze,teal="1D3353","355477","B3563F","F7DFB4","E3A641","17777D"
for ob in list(scene.objects):
    if 'roblox' not in ob: continue
    d=json.loads(ob['roblox'])
    path,n=d['path'],d['name']
    x,y,z=B.transposed()@ob.location
    if path==tower or n=="Cloud" or (path=="Map" and (n=="Clock" or n=="Campus" and z<=-541 and y>1.1)):
        bpy.data.objects.remove(ob,do_unlink=True)
        continue
    if ob.get("layered"):continue
    side=1 if x>0 else -1
    if path in [sky+"Schoolyard",sky+"Science Hall",sky+"Space Academy"]:
        if n in ("Crag","Ridge","Planet","Moon","Orbit","Prism","Obelisk","Beam","Starfield","Organ","Fire","Laurel"):
            bpy.data.objects.remove(ob,do_unlink=True)
            continue
        if abs(x)>48:
            x+=side*20
        elif abs(x)>28:
            x+=side*1.8
    elif path.startswith("Map/Discovery/") and z<-46 and abs(x)>26 and "Sky/" not in path:
        # Bus and sports court previously shared the lockers' coordinates.
        if path.endswith("/Coach"):x-=16
        elif path.endswith("/Court"):x+=17
        else:x+=side*15
    else:continue
    ob.location=B@V(x,y,z)
    ob["layered"]=True
# Broken banks of stepped, wind-swept cumulus. The near banks drift off the flight path.
import random
rng=random.Random(13)
for k in range(26):
    near=k<4
    s=(-1)**k
    z=-42-123*k if near else 45-64*((k-4)//2)
    x=s*(88+7*k if near else rng.uniform(150,214))
    y=rng.uniform(61,81) if near else rng.uniform(47,104)
    use("Map/Discovery/Sky/Drift"+str(k) if near else sky+"Sky harbour",(x,y,z),rot(rng.uniform(-.28,.28),'Y'))
    f=rng.uniform(.64,1.17)
    for j,(px,h,w,depth,col) in enumerate([(0,0,50,14,"BED7E6"),(-4,3,44,15,"D9EBF3"),(2,6,31,14,"E8F5FA"),(5,9,18,11,"F1FAFD"),(6,12,10,7,"FBFEFF"),(-14,6,7,8,"F6FCFF"),(29,0,6,7,"E8F5FF"),(-27,-2,11,4,"CCE4F1")]):
        part("Cloud",(px*f,h*f,(-2+j%3)*f),(w*f,(3 if j<6 else 1.35)*f,depth*f),col)
    for j in range(3):
        part("Cloud",((-18+17*j)*f,(1+j%2*3)*f,7*f),((8+j*2)*f,1.6*f,3*f),"F5FBFF")
# Complete masonry wings, paired piers, cornices and a roofed clock tower.
use(tower,(0,0,-546))
def q(n,x,y,z,w,h,b,c,a=0,label=None):
    ob=part(n,(x,y,z),(w,h,b),c,r=rot(a),labels=[] if not label else [dict(text=label,face="Back",w=1024,h=round(1024*h/w),color=cream)])
    if n in ("Brick","Tower"):
        d=json.loads(ob["roblox"]);d["material"]="Brick";ob["roblox"]=json.dumps(d)
    return ob
for s in [-1,1]:
    for bay in range(2):
        x=s*(26+32*bay)
        h=33-6*bay
        front=-2-3*bay
        q("Brick",x,h/2,front-8,32,h,16,brick)
        q("Plinth",x,1,front+.25,32,2,.5,navy)
        for level in range(3):
            y=5.6+level*(9.8-2*bay)
            q("Stringcourse",x,y+3.78,front+.36,32,.45,.78,cream)
            for j in [-1,0,1]:
                u=x+9.8*j
                q("Casing",u,y,front+.25,7.34,6.26,.5,cream)
                q("Window",u,y,front+.55,6.68,5.65,.14,"346681" if (level+j+bay)%4 else "FFC87F")
                for t in [-1,1]:
                    q("Mullion",u+t*1.11,y,front+.7,.17,5.65,.18,cream)
                q("Transom",u,y+.97,front+.72,6.68,.18,.19,cream)
                q("Sill",u,y-3.16,front+.46,7.9,.4,1.18,cream)
        q("Cornice",x,h,front-8,32,1.25,18,cream)
        for j in range(4):
            q("Roof",x,h+1.42+j*1.57,front-8,32-j*1.85,1.58,17-j*3.7,slate if j!=0 else navy)
        for j in [-1,1]:
            q("Chimney",x+j*11,h+5,front-9,2.1,7,2.7,brick)
            q("Cap",x+j*11,h+8.7,front-9,2.7,.56,3.3,cream)
    q("Brick",s*7.65,6,-9,4.7,12,18,brick)
    q("Pier",s*6.53,6,.69,2.37,12,1.38,cream)
    q("Door",s*5.16,5.8,2.6,.29,11.6,5.1,teal)
    q("Handle",s*4.94,4.8,4.16,.15,2,.16,bronze)
    q("Trim",s*9.47,22,.28,.78,44,.56,cream)
    q("Banner",s*13.3,12.7,.62,4.7,16,.29,teal)
    q("Rail",s*13.3,20.98,.61,5.2,.56,.58,bronze)
    q("Crest",s*13.3,15,.85,2.53,2.53,.18,bronze,pi/4)
    q("Diamond",s*13.3,15,1,1.7,1.7,.12,navy,pi/4)
    q("Staff",s*9,6,2.9,1.3,12,1.3,cream)
    for y in (1,11):q("Capital",s*9,y,2.9,1.87,1.46,1.87,bronze)
q("Tower",0,28,-9,20,32,18,brick)
q("Lintel",0,12.6,2,23,1.2,5,cream)
q("University",0,15.77,2.2,30,5.14,4.4,navy,label="S K Y   U N I V E R S I T Y")
q("Gold",0,18.56,2.3,31,.44,4.7,bronze)
q("ClockCase",0,27,.34,13,13,.68,navy)
q("ClockFace",0,27,.79,11.7,11.7,.22,cream)
for i in range(12):
    a=i*pi/6
    q("Hour",4.95*sin(a),27+4.95*cos(a),.98,.27,.82,.16,navy,-a)
q("MinuteHand",0,29,1.17,.32,4,.18,navy)
q("HourHand",1.18,27.68,1.36,2.96,.43,.2,teal,pi/6)
q("Pin",0,27,1.55,.9,.9,.2,bronze,pi/4)
q("Motto",0,37.5,.5,17,3.8,1,teal,label="FINAL EXAM")
q("Cornice",0,43.6,-9,22,1.4,20,cream)
for i in range(6):q("Steeple",0,45.3+2*i,-9,21-3*i,2,19-3*i,navy if i%2==0 else slate)
q("Pole",0,60,-9,.48,9,.48,bronze)
q("Flag",4.1,62,-9,7.8,4,.32,teal,label="IQ")
bpy.context.view_layer.update()
bpy.ops.wm.save_as_mainfile(filepath=str(root/"IQ-Campus.blend"),compress=True)
