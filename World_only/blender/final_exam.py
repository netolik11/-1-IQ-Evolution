"""Finish the campus after fellows.py. Work from Blender transforms, in studs."""
from pathlib import Path
exec(Path(__file__).with_name("atelier.py").read_text(encoding="utf8"))
room="Library/Classroom"
tower="Map/Sky Academy/Observatory"
hall="Map/CampusEnclosure"
navy,brass,ivory,teal="1A334A","DCAD5F","FFF0D0","177376"
removed=0
def remove(ob):
    global removed
    bpy.data.objects.remove(ob,do_unlink=True)
    removed+=1

# All 30 display cases have opaque back walls at |x| = 47.5.
# Keep dioramas, not the former street behind them.
for ob in list(scene.objects):
    if "roblox" not in ob: continue
    row=json.loads(ob["roblox"])
    path,n=row["path"],row["name"]
    x,y,z=B.transposed() @ ob.location
    if n.startswith("Final_") or path=="Map/Collegiate":
        remove(ob)
    elif path in ("Map/Sky Academy/Science Hall","Map/Sky Academy/Schoolyard") and abs(x)>60:
        remove(ob)
    elif path=="Map/Discovery/Elementary/Coach":
        remove(ob)
    elif path=="Map/Discovery/Elementary/Court" and x>44:
        ob.location=B@V(32.8+(x-53)*.72,y+.075,z+33.6)
        ob.scale.x*=.72
    elif path=="Map/Discovery/University" and abs(x)>47.5:
        if n in ("Clock","Minute","Hour"):
            ob.location+=B@V(-math.copysign(2.21,x),-17.15,0)
        else: remove(ob)
    elif path=="Map/Discovery/Laboratory" and abs(x)>47.5:
        if n in ("Rotor","Fan hub"):
            ob.location+=B@V(-math.copysign(3.6,x),8,0)
        else: remove(ob)
    elif path=="Map/Discovery/Future" and z>-374 and abs(x)>28:
        remove(ob)
    elif path==tower and n=="HourHand":
        ob.location=B@V(1.42,27,-544.64)
        ob.rotation_quaternion=B.to_quaternion()
    elif path==room and n=="Decor" and abs(x)<.1 and abs(y-9.9)<.22 and z<-11:
        remove(ob)

def block(n,p,d,c,a=0,lit=False):
    return part("Final_"+n,p,d,c,r=rot(a),lit=lit)

# Brass casing, enamel dial indexes and a counterbalanced sweep hand.
use(room,(0,10.63,-11.06))
part("Final_Bezel",(0,0,-.472),(.18,2.39,2.39),brass,"Cylinder",r=rot(pi/2,"Y"))
for i in range(60):
    if i%5==0: continue
    a=i*pi/30
    block("Index",(.986*sin(a),.986*cos(a),-.225),(.019,.065,.027),"547377",-a)
block("Sweep",(0,.365,0),(.035,1.11,.035),"C03932")
block("Balance",(0,-.17,0),(.098,.13,.04),"C03932")
for side in (-1,1):
    for j in range(2):
        block("Dash",(side*(2.55+.17*j),.14-.28*j,-.29),(1.68-.34*j,.078,.055),brass)
    block("Lozenge",(side*1.52,0,-.29),(.21,.21,.08),teal,pi/4)
use(tower,(0,27,-545.21))
for side in (-1,1):
    block("Beading",(side*6.1,0,0),(.34,12.54,.47),brass)
    block("Beading",(0,side*6.1,0),(11.86,.34,.47),brass)
    for y in (-4.95,4.95):
        block("Inlay",(side*4.95,y,.21),(.78,.78,.12),teal,pi/4)
for i in range(12):
    a=(i+.5)*pi/6
    block("Index",(5.18*sin(a),5.18*cos(a),.155),(.1,.32,.08),"AA7845",-a)

# Insets and parapets make a common architectural outline around the plaza.
for ob in list(group(hall).objects):
    if "roblox" not in ob: continue
    meta=json.loads(ob["roblox"])
    n=meta["name"]
    if n not in ("Window","Wall"): continue
    p=B.transposed()@ob.location
    r=B.transposed()@ob.rotation_quaternion.to_matrix()
    use(hall,p,r)
    if n=="Wall":
        w,h,d=ob.scale
        block("Coping",(0,h/2+.26,0),(w,.52,2.28),"C8C1AC")
        block("Fascia",(0,h/2-1.05,1.055),(w,2.1,.18),navy)
        block("Reveal",(0,h/2-2.18,1.07),(w,.15,.21),brass)
    else:
        block("Sill",(0,-2.8,.12),(3.82,.24,.64),"C8C1AC")

# Beside the exam, along the left edge of the player's desktop.
use(room,(-.92,2.746,-2.27),rot(-.09,"Y"))
block("Rule",(0,0,0),(.38,.055,1.8),"E4AF59")
for j in range(9):
    block("Measure",(.11 if j%4 else .06,.033,-.76+.19*j),(.13 if j%4 else .23,.018,.025),navy)
use(room,(-.97,2.79,-1.06),rot(.22,"Y"))
block("Rubber",(0,0,0),(.73,.15,.33),"E57965")
block("Wrapper",(.06,0,0),(.32,.164,.346),"486991")
# Wall-mounted PA speakers flank the clock. Slats stay flush with the cabinet.
for side in (-1,1):
    use(room,(side*7.45,10.51,-11.42))
    block("Cabinet",(0,0,0),(2.26,1.35,.57),navy)
    for j in range(4):
        block("Slat",(0,.33-.22*j,.32),(1.83,.083,.09),"8BABA9")
    block("Led",(.85,-.54,.306),(.14,.072,.05),"FFCB75",lit=True)
bpy.context.view_layer.update()
print("Pruned",removed,"backstage components")
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root/"IQ-Campus.blend"),compress=True)
