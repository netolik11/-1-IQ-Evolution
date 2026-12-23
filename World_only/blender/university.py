from pathlib import Path
exec(Path(__file__).with_name("atelier.py").read_text(encoding="utf8"))
for ob in list(scene.objects):
    if "roblox" not in ob:continue
    d=json.loads(ob["roblox"])
    if (d["path"].endswith("/Sky harbour") and d["name"] in ("Pine","Band")) or d["name"] in ("Cedar","Needles") or d["path"] in ("Map/Collegiate","Library/CollegeGate","Library/ExamPencil") or d["name"].startswith("CampusDetail"):
        bpy.data.objects.remove(ob,do_unlink=True)
navy,brick,stone,glass="203553","AB5447","FFE4BB","6096BB"
for s in [-1,1]:
    for j in range(3):
        use("Map/Collegiate",(s*111,0,-30+36*j),rot(s*pi/2,'Y'))
        h=28 if j==1 else 19
        part("Hall",(0,h/2-2,0),(34,h+4,15),brick if j!=1 else navy)
        part("Cornice",(0,h,0),(35,1.3,16),stone)
        part("Roof",(0,h+1.7,0),(32,2.1,14),navy)
        for k in range(2+(j==1)):
            part("Sill",(0,6.1+k*7,-7.8),(31,.45,.95),stone)
            for x in range(-12,13,6):
                part("Pane",(x,8.5+k*7,-7.61),(4,4.25,.2),glass if (k+x//6)%3 else "FFD48B")
                part("Mullion",(x,8.5+k*7,-7.78),(.25,4.25,.13),navy)
        if j==1:
            for i,c in enumerate([red,jade,gold]):
                part("Library book",(-6+6*i,32,0),(5,8+i*2,5),c)
                part("Binding",(-6+6*i,34+i,-2.6),(4,.45,.2),white)
use("Library/CollegeGate")
for s in [-1,1]:
    part("Plinth",(s*6,1,0),(2.6,2,3.5),navy)
    part("Stone",(s*6,6,0),(2,8,2.8),stone)
    for y in (2.25,9.75):part("Capital",(s*6,y,0),(2.5,.5,3.3),gold)
    for face in [-1,1]:
        part("Pennant",(s*6,6,face*1.46),(1.4,6,.1),jade)
        part("Crest",(s*6,7,face*1.54),(.86,.86,.06),gold,r=rot(.785))
part("Lintel",(0,11.25,0),(15,2.5,3.6),navy,primary=True,labels=[dict(text="UNIVERSITY",face=f,w=800,h=128,color=white) for f in ("Front","Back")])
part("Fascia",(0,12.72,0),(16,.44,4),stone)
for s in [-1,1]:
    part("Gable",(s*3.9,14.1,0),(8.2,.55,4),navy,r=rot(-s*.29))
    part("Open book",(s*1.38,14.05,0),(2.8,.64,3.2),gold,r=rot(s*.24))
    part("Pages",(s*1.38,14.48,0),(2.75,.28,3),white,r=rot(s*.24))
use("Library/ExamPencil")
part("Barrel",(0,0,0),(1.58,.16,.16),"FFB926",primary=True)
part("Stripe",(0,.048,-.083),(1.58,.035,.01),white)
part("Ferrule",(.88,0,0),(.18,.18,.18),"94B1BB")
part("Rubber",(1.06,0,0),(.18,.17,.17),red)
part("Wood",(-.88,0,0),(.18,.12,.12),stone)
part("Lead",(-1.015,0,0),(.09,.06,.06),ink)
for i,(x,z) in {1:(-8,0),3:(8,0),4:(-8,6.6),5:(8,6.6)}.items():
    use("Library/Classroom/Faculty"+str(i),(x,0,z))
    c={1:red,3:jade,4:gold,5:plum}[i]
    part("CampusDetailTie",(0,3.1,-.61),(.24,.68,.12),c)
    for s in [-1,1]:
        part("CampusDetailBrow",(s*.28,4.76,-.82),(.32,.07,.07),brown,r=rot(s*(.24 if i==1 else -.1)))
    if i==1:
        part("CampusDetailCap",(0,5.37,0),(1.82,.47,1.65),red)
        part("CampusDetailVisor",(0,5.15,-1),(1.92,.11,.8),red)
        part("CampusDetailPatch",(0,5.4,-.84),(.37,.31,.06),white)
    if i==3:
        for s in [-1,1]:part("CampusDetailCans",(s*.94,4.49,0),(.25,.76,.65),jade)
        part("CampusDetailBand",(0,5.48,0),(1.94,.17,.29),ink)
    for k in range(3):
        part("CampusDetailTextbook",(1.83,2.94+k*.19,-2.22),(1.02,.18,1.23),[c,white,navy][k],r=rot(k*.12,"Y"))
use("Library/MsGreen")
for s in [-1,1]:
    part("CampusDetailEarring",(s*.83,4.58,.28),(.12,.26,.15),gold,r=rot(.4))
part("CampusDetailBadge",(.58,3.42,.57),(.56,.38,.08),white)
part("CampusDetailBadgeInk",(.58,3.47,.62),(.46,.12,.02),jade)
use("Library/Classroom")
for s in [-1,1]:
    for j in range(3):
        part("CampusDetailFrame",(s*(6+j*3.6),7,-11.42),(3.1,3.7,.12),navy)
        part("CampusDetailPoster",(s*(6+j*3.6),7,-11.32),(2.86,3.48,.06),[jade,red,glass][j],labels=[dict(text=["π","E = mc²","Σ"][j],face="Back",w=240,h=300,color=white)])
bpy.context.view_layer.update()
bpy.ops.wm.save_as_mainfile(filepath=str(root/"IQ-Campus.blend"),compress=True)
