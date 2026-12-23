"""School exhibits: individual wearable objects, incubation capsules and perimeter."""
from pathlib import Path
exec(Path(__file__).with_name("atelier.py").read_text(encoding="utf8"))
for ob in list(scene.objects):
    if "roblox" not in ob:continue
    row=json.loads(ob["roblox"])
    if row["path"].startswith(("Library/Relic","Library/Capsule","Map/CampusEnclosure","Map/PetWorks")):
        bpy.data.objects.remove(ob,do_unlink=True)
navy,cream,red,gold,mint,sky,teal,purple="243650","FFF3D0","DD3943","FFB725","56E2B7","74D8FF","166F74","774EB9"
def b(n,x,y,z,w,h,d,c,a=0,label="",pivot=False,glow=False):
    labels=[dict(text=label,face=f,w=480,h=max(90,int(480*h/w)),color=cream) for f in ("Front","Back")] if label else []
    return part(n,(x,y,z),(w,h,d),c,r=rot(a),primary=pivot,labels=labels,lit=glow)
def link(n,x,y,u,v,z,t,c):
    b(n,(x+u)/2,(y+v)/2,z,math.hypot(u-x,v-y),t,t,c,math.atan2(v-y,u-x))
def orbit(n,w,h,angle,c):
    def pt(t):
        x,y=w*cos(t),h*sin(t)
        return x*cos(angle)-y*sin(angle),x*sin(angle)+y*cos(angle)
    for j in range(12):link(n,*pt(j*pi/6),*pt((j+1)*pi/6),0,.062,c)
for i in range(1,16):
    use("Library/Relic"+str(i))
    parent.location=(310+3*i,100,0)
    if i==1:
        b("Mirror",0,0,0,.89,1.14,.2,navy,label="YOU")
        for s in (-1,1):b("Trim",s*.49,0,0,.08,1.14,.2,mint)
    if i==2:
        for s in (-1,1):b("Apple",s*.186,-.06,0,.4,.64,.57,red,s*.12)
        b("Stem",0,.36,0,.09,.28,.08,brown,-.25)
        b("Leaf",.19,.43,0,.32,.135,.14,jade,.48)
        b("Glint",-.24,.11,-.304,.085,.14,.04,cream)
    if i==3:
        for k in range(4):b("Telescope",-.38+k*.25,-.15+k*.135,0,.29,.19+.063*k,.24+.06*k,navy if k%2==0 else gold,.49)
        b("Lens",.54,.34,0,.08,.35,.36,sky,.49)
        for s in (-1,1):link("Tripod",0,0,s*.26,-.5,0,.067,brown)
    if i==4:
        b("Finch",0,-.04,0,.63,.49,.43,"BE732D",.15)
        b("Breast",.1,-.12,-.14,.43,.32,.24,gold)
        b("Head",.24,.25,0,.41,.36,.39,"945022")
        b("Bill",.53,.22,0,.2,.115,.16,gold)
        b("Tail",-.39,-.09,0,.41,.13,.31,brown,.34)
        for s in (-1,1):
            b("Eye",.31,.29,.2*s,.075,.077,.04,navy)
            b("Wing",-.15,0,.24*s,.49,.18,.09,brown,-.24)
    if i==5:
        b("Flask",0,-.24,0,.77,.43,.55,teal)
        b("Glass",0,.03,0,.62,.14,.44,sky)
        b("Neck",0,.25,0,.26,.39,.23,sky)
        b("Stopper",0,.48,0,.36,.13,.31,brown)
        b("Culture",0,-.22,-.29,.57,.29,.035,jade,label="+")
        for s in (-1,1):b("Bubble",s*.37,.24+s*.1,0,.1,.1,.1,mint,pi/4)
    if i==6:
        for j in range(4):b("Coil",0,-.41+.108*j,0,.41,.066,.34,"CC6421")
        b("Rod",0,-.26,0,.14,.56,.15,navy)
        for a in [(-.1,0,.14,.21),(.14,.21,-.11,.21),(-.11,.21,.27,.61)]:link("Arc",*a,0,.114,sky)
    if i==7:
        b("Computer",0,0,0,1,.82,.43,navy)
        b("Tape",0,.16,-.23,.88,.37,.05,jade,label="0101")
        for j in range(4):b("Key",-.32+j*.21,-.21,-.26,.15,.12,.11,mint if j<3 else red)
        b("CPU",0,0,.23,.78,.49,.04,jade,label="CPU")
    if i==8:
        b("Pot",0,-.34,0,.57,.33,.49,"CB6241")
        b("Lip",0,-.17,0,.69,.1,.57,gold)
        b("Stem",0,.15,0,.069,.57,.07,jade)
        for s in (-1,1):b("Leaf",s*.18,.21+s*.14,0,.42,.2,.16,mint if s==1 else jade,s*.56)
    if i==9:
        for j,(x,y,c,t) in enumerate([(-.24,.24,teal,"H"),(.24,.24,red,"O"),(-.24,-.24,navy,"Fe"),(.24,-.24,purple,"Au")]):
            b("Element",x,y,0,.46,.46,.28,c,label=t)
    if i==10:
        for s in (-1,1):
            b("Magnet",s*.34,.04,0,.22,.73,.27,red if s==1 else "287BE4")
            b("Pole",s*.34,.45,0,.22,.16,.27,cream)
        b("Yoke",0,-.39,0,.89,.19,.27,navy)
        b("Charge",0,.34,0,.19,.19,.16,gold,.785)
    if i==11:
        b("Spindle",0,0,0,.12,1.2,.14,navy,-.45)
        for j in range(5):b("Screw",-.16+.08*j,-.32+.16*j,0,.53,.096,.41,gold,-.13)
    if i==12:
        orbit("Ellipse",.62,.29,.52,gold)
        b("Sun",-.16,-.09,0,.31,.31,.32,"FF773D",pi/4)
        b("Satellite",.36,.38,.1,.23,.23,.22,sky,.4)
    if i==13:
        b("Glider",0,0,0,.15,.79,.22,brown)
        for s in (-1,1):
            for j in range(3):
                b("Wing",s*(.17+.2*j),.19-j*.08,0,.19,.57-.13*j,.1,cream,-s*.23)
            link("Spar",0,.51,s*.71,.1,-.095,.06,brown)
    if i==14:
        orbit("Accretion",.66,.18,-.31,"FF9640")
        b("Core",0,0,0,.57,.57,.53,"151329",pi/4)
        for s in (-1,1):b("Jet",s*.15,s*.46,0,.09,.37,.1,purple,-.3)
    if i==15:
        b("Slate",0,0,0,1.26,.73,.16,"154F47",label="E=mc²")
        for s in (-1,1):b("Rail",0,s*.393,0,1.34,.07,.19,gold)
        b("Chalk",.37,-.32,-.12,.33,.057,.08,cream)
for i,(c,accent) in enumerate([(red,gold),("3188D2",mint),(purple,gold),("E96A21",gold),("465590",sky)],1):
    use("Library/Capsule"+str(i))
    parent.location=(310+i*8,110,0)
    b("Shell",0,-.2,0,3.8,.4,3.21,navy,pivot=True)
    b("Band",0,.07,0,4.22,.34,3.5,accent)
    for j,(y,w,h) in enumerate([(-2.33,2.19,.52),(-1.78,3.19,.58),(-1.17,3.91,.64),(-.61,4.2,.48),(.62,4.15,.76),(1.35,3.66,.7),(1.97,2.98,.54),(2.45,2.01,.42)]):
        n="Crown" if y>0 else "Base"
        # Stepped octagonal sections
        d=w*.8
        b(n,0,y,0,w-.83,h,d,cream if j in (1,2) else c)
        for s in (-1,1):b(n,s*(w/2-.2075),y,0,.415,h,d-.69,cream if j in (1,2) else c)
    for s in (-1,1):
        b("Base",0,-1.36,s*1.6,2.03,.93,.18,navy,label=["ABC","π","IQ","SUN","MOON"][i-1])
    if i==1:
        b("Crown",0,2.85,0,4.1,.3,3.71,navy)
        b("Crown",1.91,2.18,0,.17,1.2,.17,gold)
        b("Crown",1.91,1.49,0,.33,.45,.32,gold)
    if i==2:
        for s in (-1,1):
            b("Crown",s*.82,2.97,0,1.73,.36,2,cream,s*.29)
            b("Crown",s*.85,2.74,0,1.85,.14,2.1,navy,s*.29)
    if i==3:
        for j in range(3):b("Crown",(j-1)*.73,2.91,0,.41,1.7-abs(j-1)*.7,.4,accent,(1-j)*.45)
    if i==4:
        for j in range(7):
            a=j*pi/6
            b("Crown",2.78*cos(a),.38+2.78*sin(a),0,.95,.48,.71,accent,a)
    if i==5:
        for s in (-1,1):b("Crown",s*1.33,2.53,0,.81,1.64,.74,c,s*.49)
        b("Crown",0,1.09,-1.56,.75,.75,.27,accent,.785)
# Enclosed vestibule behind the launch opening
use("Map/CampusEnclosure")
b("Back",0,6,-562,10.6,12,.5,navy)
b("Floor",0,.43,-554,10.6,.86,16,"A7A79A")
for s in (-1,1):
    b("Door",s*2.04,5.41,-561.58,4,9,.3,teal)
    b("Window",s*2.04,7.33,-561.37,2.8,3.47,.11,sky)
    b("Bar",s*2.04,4.12,-561.32,3.24,.22,.21,gold)
for z in (-549,-554,-559):b("Ceiling",0,11.8,z,5,.21,1,cream,glow=True)
# Pet Lab: glazed incubation cabinet facing the plaza
use("Map/PetWorks",(39,0,-35))
b("Housing",0,2,0,9.4,4,5.8,navy)
b("Desk",0,4.22,0,10,.45,6.3,cream)
b("Monitor",0,2.35,2.98,5.5,1.46,.23,teal,label="DNA    +    IQ")
for s in (-1,1):
    b("Pillar",s*4.39,7.07,0,.92,5.3,4.7,teal)
    for j in range(3):b("Vent",s*3.7,1.43+.47*j,2.97,1.05,.18,.17,sky)
    b("Strip",s*4.39,7.06,2.4,.19,4.54,.13,mint,glow=True)
    b("Tray",s*2.1,4.68,0,3.12,.47,3.33,navy)
    b("Sample",s*2.1,6.54,0,3.02,3.25,2.94,"76D6F7")
    b("Lid",s*2.1,8.29,0,3.23,.26,3.15,navy)
    b("Scanner",s*2.1,6.54,1.58,2.97,.055,.078,mint,glow=True)
    for t in (-1,1):
        b("Valve",s*2.1+t*.64,8.97,0,.38,1.09,.42,gold)
        b("Meter",s*2.1+t*.64,8.97,.22,.19,.68,.055,mint,glow=True)
    b("ID",s*2.1,5.16,1.74,1.84,.45,.16,navy,label="A-01" if s==1 else "B-02")
b("Roof",0,10,0,10.34,.64,5.73,navy)
b("Lab",0,11.38,0,8.87,2.12,1,teal,label="PET LAB")
for s in (-1,1):
    for x,z,angle,w,limit in [(s*63,-45,0,74,42),(s*50,55,pi,100,40),(s*99,4,-s*pi/2,98,39)]:
        use("Map/CampusEnclosure",(x,0,z),rot(angle,"Y"))
        b("Wall",0,(limit+5)/2,0,w,limit-5,1.95,"355775")
        b("Cap",0,limit+.4,0,w,.8,2.5,cream)
        for y in [6,17]:
            b("Course",0,y,1.13,w,.55,.34,"668399")
        for j in range(6):
            u=w*((j+.5)/6-.5)
            b("Buttress",u,(limit+5)/2,1.22,1.1,limit-5,.54,"73949E")
            for h in [11.5,22]:
                b("Recess",u+w/24,h,1.03,3.54,5.87,.1,navy)
                b("Window",u+w/24,h,1.13,3.1,5.34,.11,"5787A5")
                b("Transom",u+w/24,h+.85,1.26,3.25,.24,.18,"9FBDC2")
bpy.context.view_layer.update()
bpy.ops.wm.save_as_mainfile(filepath=str(root/"IQ-Campus.blend"),compress=True)
