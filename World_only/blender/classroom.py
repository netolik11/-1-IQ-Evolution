"""Classroom set and costume pass, after university.py."""
from pathlib import Path
exec(Path(__file__).with_name("atelier.py").read_text(encoding="utf8"))
room="Library/Classroom"
navy,oak,cream,brass="253C58","A26848","FFF1D1","E5AD4E"
colors={1:"AE3941",3:"1B747A",4:"5B488E",5:"DA783A"}
hair={1:"482922",3:"252335",4:"803C22",5:"D18740"}
for ob in list(scene.objects):
    if "roblox" not in ob:continue
    d=json.loads(ob["roblox"])
    path,n=d["path"],d["name"]
    if path not in (room,"Library/MsGreen") and not path.startswith(room+"/Faculty"):continue
    if n.startswith("Studio_") or n in ("Smirk","CampusDetailFrame","CampusDetailPoster","CampusDetailTextbook","CampusDetailBadge","CampusDetailBadgeInk"):
        bpy.data.objects.remove(ob,do_unlink=True)
        continue
    if path==room:
        if any("FINAL" in label['text'] for label in d["labels"]):
            d["labels"]=[]
            ob["roblox"]=json.dumps(d)
        continue
    pupil=path.startswith(room)
    i=int(path[-1]) if pupil else 0
    if (i==1 and n=="Grin") or (i==4 and n=="Fringe"):
        bpy.data.objects.remove(ob,do_unlink=True)
        continue
    if n in ("Blazer","Sleeve","Elbow","Arm","Seam","Bevel","Jacket","LSleeve","RSleeve","LForearm","RForearm"):
        c=colors.get(i,"244661")
    elif n in ("Hair","Fringe","Locks","Sweep","Tied hair"):c=hair.get(i,"512B37")
    elif n in ("Collar","LCuff","RCuff"):c=cream
    elif n=="Skirt":c="1B304B"
    else:continue
    ob.data=ob.data.copy()
    ob.data.materials.clear()
    m=bpy.data.materials.get("School"+c) or bpy.data.materials.new("School"+c)
    m.diffuse_color=tuple(((v/255+.055)/1.055)**2.4 for v in bytes.fromhex(c))+(1,)
    ob.data.materials.append(m)
def block(n,p,d,c,a=0,txt=None):
    labels=[dict(text=txt,face="Back",w=620,h=round(620*d[1]/d[0]),color=cream)] if txt else []
    return part("Studio_"+n,p,d,c,r=rot(a),labels=labels)
use(room)
# Recessed chalk panel, diagrams, and tray
block("Board",(0,5.83,-11.18),(18.8,6.82,.15),"214D4C")
block("Title",(0,8.16,-11.07),(9.4,1.24,.05),"214D4C",txt="F I N A L   E X A M")
block("Underline",(0,7.36,-11.03),(9,.045,.05),cream)
for j,task in enumerate(("01     2 + 2 = ?","02     5 − 3 = ?","03    10 ÷ 2 = ?")):
    block("Problem",(0,6.44-j*1.37,-11.07),(6.35,1.07,.05),"214D4C",txt=task)
for s in [-1,1]:
    block("Margin",(s*4.7,5.08,-11.05),(.045,3.95,.05),"94BEB0")
    block("Rail",(s*9.65,5.8,-11.09),(.26,7.58,.3),oak)
for x,y,w,a in [(-7,4.1,3,0),(-8.5,5.35,2.5,pi/2),(-7,5.35,3.91,-.695)]:
    block("Geometry",(x,y,-11.022),(w,.07,.06),"FFD487",a)
for k in range(4):
    block("Graph",(5.7+k*.82,4.14+k*.36,-11.02),(.54,1.12+.72*k,.06),["79C5B7","FFF1D1","EFB252","E58D78"][k])
block("Eraser",(-5,2.58,-10.97),(1.5,.26,.64),oak)
# Back wall, visible on reverse shots
for s in [-1,1]:
    use(room,(s*12.4,6.7,12.37),rot(pi,"Y"))
    block("Noticeboard",(0,0,0),(7.6,5,.25),oak)
    block("Felt",(0,0,.15),(7.24,4.62,.06),navy)
    block("Heading",(0,1.6,.22),(6.5,.72,.05),navy,txt="CAMPUS NEWS")
    for j in range(3):
        x=(j-1)*2.21
        block("Notice",(x,-.45,.24),(1.85,2.68,.05),[cream,"F3BC67","8BD2CD"][j],.055*(j-1))
        block("Pin",(x,.71,.31),(.17,.17,.1),red)
        for k in range(3):block("Type",(x,-.15-k*.36,.29),(1.3-.13*k,.07,.02),navy)
use(room)
for x in (-8,0,8):
    for z in (-8,0,8):
        block("CeilingBeam",(x,11.9,z),(7.96,.15,.18),navy)
for x,z,i in [(-8,0,1),(8,0,3),(-8,6.6,4),(8,6.6,5)]:
    use(room,(x,0,z))
    c=colors[i]
    # Personal workbooks, stationery and satchels outside the aisle
    side=1 if x>0 else -1
    block("Notebook",(0,2.815,-2),(1.92,.075,2.04),c)
    block("Paper",(0,2.87,-2),(1.77,.035,1.96),cream)
    for j in range(5):block("WritingLine",(-.12,2.895,-2.72+j*.28),(1.02+(j%3)*.17,.012,.039),navy)
    for j in range(2):
        block("Book",(side*1.97,2.9+j*.26,-2.33),(1.28,.25,1.63),[navy,c][j])
        block("Pages",(side*1.97,2.9+j*.26,-1.506),(1.14,.145,.025),cream)
    block("Pouch",(-side*2,2.98,-1.34),(1.23,.37,.64),c)
    block("Zip",(-side*2,3.18,-1.34),(1.14,.042,.08),brass)
    block("Bag",(side*1.94,1.05,.49),(1.2,2.1,1.16),navy)
    block("Pocket",(side*1.94,.81,-.24),(1.05,1.03,.31),c)
    block("Strap",(side*1.94,1.08,-.41),(.84,.085,.04),brass)
    use(room+"/Faculty"+str(i),(x,0,z))
    block("Patch",(-.57,3.15,-.55),(.36,.38,.055),cream)
    block("Monogram",(-.57,3.15,-.59),(.21,.21,.035),c,pi/4)
    for s in [-1,1]:
        block("Trim",(s*.47,2.49,-.54),(.73,.09,.05),cream)
        block("Sole",(s*.46,.056,-1.5),(.88,.105,1.13),cream)
        block("Cheek",(s*.49,4.36,-.771),(.16,.055,.041),"DB896F")
    if i==1:
        part("Smirk",(.01,4.22,-.832),(.42,.062,.06),ink,r=rot(.14))
        for s in [-1,1]:
            block("Stripe",(s*1.26,3.46,-.24),(.71,.105,.68),cream)
            block("CapSeam",(s*.5,5.4,-.836),(.04,.39,.04),brass,-s*.34)
    elif i==3:
        for s in [-1,1]:
            block("EarPanel",(s*1.085,4.5,-.03),(.05,.43,.42),gold)
            block("EarTrim",(s*1.119,4.5,-.03),(.03,.24,.24),ink)
        block("Bun",(0,5.77,.37),(.91,.75,.89),hair[i])
    elif i==4:
        for s in [-1,1]:
            for y in (4.32,4.75):block("Specs",(s*.31,y,-.9),(.56,.062,.064),ink)
            for k in (-1,1):block("Specs",(s*.31+k*.25,4.54,-.9),(.058,.42,.065),ink)
            block("Braid",(s*.86,4.02,.3),(.36,1.91,.43),hair[i],s*.12)
        block("Bridge",(0,4.55,-.91),(.13,.06,.07),ink)
    else:
        for j in range(5):block("Quiff",(-.69+j*.34,5.4-.06*abs(j-2),-.35),(.38,.7,.74),hair[i],-.32)
        block("Hood",(0,3.65,.55),(2.05,.68,.63),navy)
use("Library/MsGreen")
for s in [-1,1]:
    block("Lapel",(s*.37,3.67,.588),(.287,1.19,.083),"44718A",-s*.45)
    block("Piping",(s*.24,3.66,.64),(.045,1.22,.026),brass,-s*.45)
    block("HipPocket",(s*.55,2.97,.553),(.48,.18,.07),navy)
    block("PocketEdge",(s*.55,3.064,.60),(.49,.046,.025),brass)
    block("Lash",(s*.32,5.16,.784),(.16,.039,.035),ink,s*.18)
    block("Temple",(s*.637,5.11,.493),(.054,.068,.75),brass)
    block("Cheek",(s*.46,4.91,.73),(.18,.049,.056),"CF7F6D")
    block("Sidewave",(s*.804,5.27,-.18),(.235,.96,.88),"66333F",s*.15)
    block("Pleat",(s*.54,1.98,.57),(.061,.68,.06),"39516B",s*.11)
block("Brooch",(0,3.81,.79),(.25,.25,.08),brass,pi/4)
block("Gem",(0,3.81,.848),(.14,.14,.047),jade,pi/4)
block("Nameplate",(.62,3.45,.601),(.55,.227,.065),brass)
block("Signature",(.62,3.45,.643),(.51,.19,.03),navy,txt="GREEN")
for j in range(4):
    block("Chignon",(-.46+j*.305,5.93-.105*abs(j-1.5),-.53),(.38,.76,.82),"592B39",-.25)
block("Hairpin",(.59,5.94,-.19),(.72,.09,.12),brass,.55)
bpy.context.view_layer.update()
bpy.ops.wm.save_as_mainfile(filepath=str(root/"IQ-Campus.blend"),compress=True)
