"""Student costumes, stationery and classroom furniture after final_exam.py."""
from pathlib import Path
exec(Path(__file__).with_name("atelier.py").read_text(encoding="utf8"))
room="Library/Classroom"
ink,cream,metal="17243C","FFF1CE","92ACBE"
# Coordinated colours across face, hands, sleeves and stationery.
tone={1:"EBA46E",3:"AD6C4D",4:"FFD0A1",5:"EFAB73"}
accent={1:"F7BF50",3:"75E0C7",4:"F1A7BE",5:"FFE2A2"}
cloth={1:"962E45",3:"17666E",4:"534275",5:"CD5527"}
shadow={1:"631E35",3:"134452",4:"352955",5:"8D381C"}
def recolor(obj,c):
    key=("dress",obj.data.name,c)
    material=bpy.data.materials.get('Dress '+c) or bpy.data.materials.new('Dress '+c)
    material.diffuse_color=tuple(((v/255+.055)/1.055)**2.4 for v in bytes.fromhex(c))+(1,)
    obj.data=obj.data.copy()
    obj.data.materials.clear()
    obj.data.materials.append(material)
for ob in list(scene.objects):
    if 'roblox' not in ob:continue
    row=json.loads(ob['roblox'])
    path,n=row["path"],row["name"]
    if n.startswith("Class_"):
        bpy.data.objects.remove(ob,do_unlink=True)
    elif path.startswith(room+"/Faculty"):
        i=int(path[-1])
        if n in ("Brow","Studio_Cheek") or (i==5 and n in ("Tied hair","Ribbon","Fringe","CampusDetailTie")) or (i==3 and n=="Fringe"):
            bpy.data.objects.remove(ob,do_unlink=True)
        elif n in ("Skin","Head","Hand","Writing"):recolor(ob,tone[i])
        elif n in ("Blazer","Seam","Bevel","Sleeve","Arm","Elbow"):
            recolor(ob,cream if i==1 and n in ("Sleeve","Arm","Elbow") else cloth[i])
        elif n in ("CampusDetailTie","Studio_Pocket"):recolor(ob,accent[i])
        elif n=="Eye":
            ob.scale.x=.158
            ob.scale.y=.247
        elif n=="Gleam":ob.scale.x=.055
    elif path==room and n=="Desktop":recolor(ob,"CD955F")

def b(n,p,d,c,roll=0,yaw=0):
    return part("Class_"+n,p,d,c,r=rot(yaw,"Y")@rot(roll))
for x,z,i in [(-8,0,1),(8,0,3),(-8,6.6,4),(8,6.6,5)]:
    use(room+"/Faculty"+str(i),(x,0,z))
    col,edge=cloth[i],accent[i]
    for s in (-1,1):
        b("Ear",(.75*s,4.4,-.09),(.205,.32,.23),tone[i])
        b("Cheek",(.476*s,4.325,-.662),(.165,.063,.046),"B86450" if i==3 else "E3856C",0,-s*.65)
        b("Pocket",(.54*s,2.78,-.54),(.48,.09,.065),shadow[i],s*.28)
        b("Piping",(.54*s,2.83,-.58),(.43,.023,.031),edge,s*.28)
        b("Shoe",(.48*s,.22,-1.99),(.84,.175,.11),edge)
        for j in range(2):
            b("Lace",(.48*s,.46,-1.86+.15*j),(.5,.05,.063),cream)
    if i==1:
        for s in (-1,1):
            b("CapEdge",(s*.89,5.39,-.61),(.09,.38,.4),shadow[i])
            b("CapTrim",(s*.56,5.17,-1.395),(.72,.055,.044),edge)
            b("ArmStripe",(s*1.26,3.31,-.24),(.708,.093,.69),col)
        b("CapStar",(0,5.4,-.895),(.178,.178,.04),col,.785)
        b("Button",(0,5.65,0),(.29,.1,.28),edge)
        for j in range(3): b("Snap",(.025,2.6+j*.17,-.562),(.07,.07,.07),cream,.785)
    elif i==3:
        for s in (-1,1):
            b("BandLink",(s*.938,5.08,0),(.148,.68,.245),ink)
            b("Inset",(s*.938,4.52,-.343),(.174,.43,.06),edge)
            b("Hairpin",(s*.66,4.94,-.615),(.24,.07,.12),edge,s*.6)
        for k in range(4):
            b("Wave",(-.55+k*.337,5.09+.067*k,-.676),(.47,.41,.35),["292432","393043"][k%2],.38)
        b("Knot",(0,3.38,-.683),(.236,.23,.09),ink,.785)
        for s in (-1,1): b("Bow",(s*.24,3.4,-.655),(.31,.29,.12),edge,s*.29)
    elif i==4:
        for s in (-1,1):
            b("Hinge",(s*.601,4.61,-.61),(.055,.084,.62),gold)
            b("Glint",(s*.44,4.69,-.946),(.132,.039,.025),white,.63)
            b("Ribbon",(s*.966,3.25,.295),(.421,.14,.49),edge)
            for k in range(4):
                b("Plait",(s*(.86+.03*k),4.36-.284*k,.071),(.31,.34,.24),["773821","A3512C"][k%2],(-1)**k*.53)
        for j in range(3):b("Part",(-.5+j*.385,5.09+j*.063,-.58),(.54,.28,.49),"954021",.46)
    else:
        for s in (-1,1):
            b("Cowl",(s*.552,3.643,-.49),(.89,.245,.33),shadow[i],s*.29)
            b("Cord",(s*.228,3.183,-.648),(.046,.71,.053),cream,-s*.11)
            b("Tip",(s*.186,2.823,-.648),(.069,.15,.068),ink)
            for j in range(3):
                b("Freckle",(s*(.34+j*.074),4.358+.044*(j%2),-.75+j*.043),(.037,.039,.046),"925138")
        for j in range(3):
            b("Lock",(-.28+j*.36,5.26+j*.05,-.639),(.29,.595,.316),"F4AB4B",-.45)
    # Different props for each desk. Keep the two arm sweeps free.
    use(room,(x,0,z))
    side=1 if x>0 else -1
    for k in range(2):
        b("Binding",(side*1.97,2.893+k*.26,-3.155),(1.24,.175,.05),[ink,col][k])
        for s in (-1,1):b("GoldFoil",(side*1.97+s*.465,2.893+k*.26,-3.19),(.049,.16,.023),gold)
    b("ZipTab",(-side*2.42,3.227,-1.36),(.214,.044,.124),metal)
    b("Handle",(side*1.94,2.16,.49),(.61,.224,.154),col)
    b("Buckle",(side*1.94,1.075,-.457),(.18,.19,.06),edge)
    for j in range(5):
        b("Coil",(-.949,2.885,-2.72+j*.348),(.18,.078,.074),metal)
    b("Bookmark",(side*1.59,3.123,-1.415),(.206,.074,.27),edge)
    if i==1:
        for j in range(3):b("Badge",(-2.38+.36*j,3.304,-2.38),(.23,.03,.26),[cream,edge,cream][j],.0,.2)
    elif i==3:
        b("Player",(2,3.34,-2.37),(.79,.112,1.16),ink)
        b("Screen",(2,3.405,-2.525),(.647,.02,.68),edge)
        for j in range(4):b("Beat",(1.79+.131*j,3.426,-2.53),(.072,.027,.14+.11*(j%3)),ink)
    elif i==4:
        for j in range(3):
            b("Pen",(-2.24+.225*j,3.346,-2.36),(.12,.12,1.165),[edge,cream,ink][j])
            b("Cap",(-2.24+.225*j,3.35,-2.77),(.15,.15,.36),metal)
    else:
        b("Juice",(2,3.74,-2.34),(.58,.9,.56),"F48538")
        b("Label",(2,3.74,-2.633),(.51,.35,.038),cream)
        b("Straw",(2.08,4.38,-2.35),(.075,.48,.075),jade,-.23)
use(room)
for x,z in [(-8,0),(8,0),(0,0),(-8,6.6),(8,6.6)]:
    b("Lip",(x,2.63,z-3.315),(5.56,.137,.053),"885036")
    b("Rail",(x,2.167,z-2.55),(4.88,.22,.27),"41536A")
    for s in (-1,1):
        b("Corner",(x+s*2.632,2.63,z-3.348),(.236,.19,.054),metal)
        b("Rivet",(x+s*2.632,2.63,z-3.392),(.074,.071,.038),ink)
        b("Brace",(x+s*2.06,1.86,z-2.55),(.973,.136,.189),metal,s*.72)
for x in (-8,8):
    for z in (-8,0,8):
        b("PendantStem",(x,11.759,z),(.281,.43,.281),ink)
        for s in (-1,1):
            b("LampTrim",(x+s*.521,11.026,z),(.062,.053,1.81),metal)
for s in (-1,1):
    for j in range(3):
        b("TrayChalk",(s*(6.24+j*.66),2.49,-10.68),(.53,.095,.094),[cream,"EF937D","75E0C7"][j])
    b("Tray",(s*6.44,2.36,-10.83),(4.75,.163,.69),"926140")
# Recessed gallery outside the double doors. The ejection ends before Z=11.
b("Threshold",(0,.006,16.88),(9.5,.06,5.77),"C8B494")
b("Transom",(0,8.87,12.48),(7.79,.36,.38),"603526")
b("ExitFrame",(0,9.78,12.73),(3.22,1.09,.28),"F9D396")
part("Class_Exit",(0,9.78,12.55),(3.04,.91,.118),"1A7062",labels=[dict(text="E X I T",face="Front",w=540,h=151,color=cream)])
b("RailTop",(0,2.89,16.15),(9,.16,.26),"534651")
b("Parapet",(0,.51,16.15),(9,1.1,.33),"DBB880")
for k in range(-5,6):
    b("Baluster",(k*.85,1.93,16.15),(.114,1.81,.14),"465F6C")
for s in (-1,1):
    b("Wall",(s*4,2.19,19.135),(5.5,8.3,.68),"BA714B")
    b("Cornice",(s*4,6.5,19.12),(5.67,.32,.91),cream)
    b("Eave",(s*4,6.84,19.19),(5.45,.38,.72),"254869")
    for k in range(3):
        x=s*(1.97+k*1.49)
        b("Window",(x,4.46,18.77),(1.08,2.49,.13),"689BB9")
        b("Sill",(x,3.21,18.65),(1.21,.13,.28),cream)
        b("Pane",(x,4.98,18.68),(1.12,.076,.06),cream)
    b("Cypress",(s*1.37,2.02,17.95),(1.09,4.18,.85),"20795D")
    b("CypressTip",(s*1.37,4.39,17.95),(.63,.69,.65),"56AD81")
b("Roof",(0,2.07,19.41),(2.5,5.92,.41),"637F9C")
b("SkyTrim",(0,5.18,19.41),(2.54,.31,.45),"B8D2D4")
bpy.context.view_layer.update()
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root/"IQ-Campus.blend"),compress=True)
