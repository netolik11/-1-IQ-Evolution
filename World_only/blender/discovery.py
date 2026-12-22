"""Final Blender pass. Model silhouettes in native solids, with triangular faces
for the tapered features. This pass needs no uploaded meshes or API permissions."""
from pathlib import Path
exec(Path(__file__).with_name('atelier.py').read_text(encoding='utf8'))
import re
config=(Path(__file__).parents[1]/'src/Shared/Config.luau').read_text(encoding='utf8')
titles=re.findall(r'"([^"]+)"',config.split('skins = {')[1].split('eggs = {')[0])
assert len(titles)==15
charcoal,slate,linen,brass,oxide,glow='18252D','334555','F7ECD7','D6A251','AB4B2F','70F1E6'
def meta(ob,**fields):
    data=json.loads(ob['roblox'])
    data.update(fields)
    ob['roblox']=json.dumps(data)
    return ob
def solid(n,p,d,c,r=I,mat='',**kw):
    o=part(n,p,d,c,r=r,**kw)
    if mat:meta(o,material=mat)
    return o
def wedge(n,p,d,c,r=I):
    return part(n,p,d,c,'Wedge',r)
def line(n,a,b,w,c,depth=None):
    a,b=Vector(a),Vector(b)
    vec=b-a
    return solid(n,(a+b)/2,(vec.length,w,depth or w),c,V(1,0,0).rotation_difference(vec).to_matrix())
def triangle(n,a,b,c,color,thick=.014):
    a,b,c=map(Vector,(a,b,c))
    a,b,c=max([(a,b,c),(b,c,a),(c,a,b)],key=lambda t:(t[1]-t[0]).length_squared)
    base=(b-a).normalized()
    foot=a+base*(c-a).dot(base)
    h=(c-foot).length
    if h<.004:return
    up=(c-foot)/h
    for end in (a,b):
        length=(foot-end).length
        if length<.005:continue
        z=(foot-end)/length
        wedge(n,(end+c)/2,(thick,h,length),color,Matrix((up.cross(z),up,z)).transposed())
def quad(n,a,b,c,d,col):
    triangle(n,a,b,c,col)
    triangle(n,c,d,a,col)
def octagon(y,x,z,cut=.31,off=0):
    return [V(x*u,y,z*v+off) for u,v in [(-1+cut,-1),(1-cut,-1),(1,-1+cut),(1,1-cut),
            (1-cut,1),(-1+cut,1),(-1,1-cut),(-1,-1+cut)]]
def panel(n,a,b,colors,edges=range(8)):
    for j in edges:
        k=(j+1)%len(a)
        quad(n,a[j],a[k],b[k],b[j],colors[j%len(colors)] if isinstance(colors,list) else colors)
def crystal(n,p,d,c,accent=None):
    x,y,z=p
    a,b,h=d[0]*.5,d[2]*.5,d[1]*.5
    ring=[(x+a,y,z),(x,y,z+b),(x-a,y,z),(x,y,z-b)]
    for i in range(4):
        for s in (-1,1):triangle(n,ring[i],ring[(i+1)%4],(x,y+s*h,z),accent if accent and i%2==1 else c)
def tint(col,f):
    return ''.join('%02X'%max(0,min(255,round(v*f))) for v in bytes.fromhex(col))
discard=[]
def remove(ob): discard.append(ob)
def props(ob):
    return json.loads(ob['roblox'])

# Five keyed incubators. Upper and lower plates have independent opening transforms.
shells=[('D1B181','264B4A','A7EED5'),('87A4B1','21334E','79E3FF'),('D39B52','3D2C3F','FFDA8D'),
        ('B74C27','462A28','FFBE4C'),('ABBDDC','252641','AE92FF')]
def egg(i,scale):
    body,trim,light=shells[i]
    # The equator remains the rotation origin used by the client.
    solid('Band',(0,0,0),Vector((2.166,.133,2.166))*scale,trim,rot(pi/4,'Y'))
    solid('Shell',(0,0,0),Vector((1.878,.149,1.878))*scale,light,primary=True,lit=True)
    levels=[(-1.884,.421),(-1.231,1.172),(-.07,1.456),(.07,1.456),(1.023,1.164),(1.823,.372)]
    rings=[[v*scale for v in octagon(y,w,w,.586)] for y,w in levels]
    for j,name in [(0,'Base'),(1,'Base'),(3,'Crown'),(4,'Crown')]:
        panel(name,rings[j],rings[j+1],[body,tint(body,.84),trim,tint(body,.93)])
        for k in range(0,8,2):
            line(name,rings[j][k],rings[j+1][k],.081*scale,trim if j==4 else brass)
    for s in (-1,1):
        name='Crown' if s==1 else 'Base'
        solid(name,(0,s*1.846*scale,0),Vector((.734,.137,.734))*scale,trim)
        for q in (-1,1):
            y=.467*s
            solid(name,V(0,y,q*1.401)*scale,Vector((.68,.68,.153))*scale,trim,rot(.785))
            solid(name,V(0,y,q*1.492)*scale,Vector((.384,.384,.081))*scale,light,rot(.785),lit=True)
            for j in range(i+1):
                x=(j-i/2)*.136
                solid(name,V(x,s*.992,1.19)*scale,V(.079,.221,.083)*scale,light,rot(-.38*s,'X'))
    for k in range(4):
        angle=pi/4+k*pi/2
        for sign in (-1,1):
            name='Crown' if sign>0 else 'Base'
            solid(name,rot(angle,'Y')@V(0,.493*sign,1.391)*scale,V(.298,.926,.133)*scale,trim,rot(angle,'Y')@rot(-sign*.25,'X'))
            solid(name,rot(angle,'Y')@V(0,.414*sign,1.483)*scale,V(.107,.573,.077)*scale,light,rot(angle,'Y')@rot(-sign*.25,'X'),lit=True)
    if i in (1,3):
        for side in (-1,1):
            for j in range(3):
                triangle('Crown',V(side*1.24,.114+j*.22,0)*scale,V(side*1.782,1.28+j*.257,0)*scale,
                         V(side*1.204,.843+j*.18,0)*scale,brass if j%2==0 else trim,.114*scale)
    if i in (2,4):crystal('Crown',(0,2.071*scale,0),V(.557,.852,.544)*scale,light,brass)
def hatchery():
  for i,n in enumerate(['School','Smart','Genius','Solar','Lunar']):
    use('Library/Egg'+str(i+1))
    egg(i,1)
    use('Map/Hatchery/'+n,([-15,0,15,-43,43][i],6.245,42))
    egg(i,2)


discard=[]
for ob in list(scene.objects):
    if 'roblox' not in ob:continue
    data=props(ob)
    path,n=data['path'],data['name']
    if path.startswith(('Library/Look','Library/Uniform','Library/MsGreen','Map/MsGreen','Library/Classroom/Faculty','Library/Egg','Library/Expression')) or (
        path.startswith('Map/Honor stands/Look ') and n!='Pedestal') or (
        path.startswith('Map/Hatchery/') and n not in ('Foot','Halo','Plinth')):
        discard.append(ob)
    if path=='Map' and re.fullmatch('Look[0-9]+',n) and data['labels']:
        label=data['labels'][0]
        label['text']=titles[int(n[4:])-1]+'  ×'+label['text'].split('×')[-1]
        label['w']=170
        meta(ob,labels=data['labels'])
bpy.data.batch_remove(ids=discard)
hatchery()

# Classic toy proportions with clipped corners, broad shoulders and a cylindrical head.
black='191628'
yellow='FFD343'
paper='FFFBEB'
def oval(n,p,size,c,r=I,**kw): return part(n,p,size,c,'Ball',r,**kw)
def drum(n,p,w,h,c,r=I,**kw):return part(n,p,(h,w,w),c,'Cylinder',r@rot(pi/2),**kw)
def chamfer(n,p,d,c,b=.086,primary=False):
    x,y,z=p
    w,h,dep=d
    solid(n,p,(w-2*b,h,dep),c,primary=primary)
    for s in (-1,1):
        solid('Seam',(x+s*(w-b)/2,y,z),(b,h,dep-2*b),c)
        for t in (-1,1):
            xaxis=V(0,s*t,0)
            up=V(s,0,0)
            back=V(0,0,-t)
            wedge('Bevel',(x+s*(w-b)/2,y,z+t*(dep-b)/2),(h,b,b),c,Matrix((up.cross(back),up,back)).transposed())
def pathline(n,points,r,c):
    for p,q in zip(points,points[1:]):
        v=Vector(q)-Vector(p)
        part(n,(Vector(p)+Vector(q))*.5,(v.length+.013,r,r),c,'Cylinder',V(1,0,0).rotation_difference(v).to_matrix())
def face(stage,col,teacher=False):
    # Eye and lip strokes wrap around the actual head instead of floating on a flat card.
    def at(x,y,d=.019):return (x,y,-math.sqrt(max(.03,.76**2-x*x))-d)
    def dot(n,x,y,w,h,c,d=.019,roll=0):
        oval(n,at(x,y,d),(w,h,.054),c,rot(-math.asin(x/.76),'Y')@rot(roll))
    def stroke(n,coords,width,c,depth=.031):
        pathline(n,[at(x,y,depth) for x,y in coords],width,c)
    def smile(curve=1,slope=0):
        stroke('Grin',[(.38*j/5,-.316+curve*.142*(j/5)**2+slope*j/5) for j in range(-5,6)],.051,black)
    label=[dict(text='Show me what you learned!',color='FFFFFF',w=208,h=42,y=2.58)] if target=='Map/MsGreen' else []
    solid('Head',(0,0,0),(.79,.983,.78),col,primary=target.startswith('Library/Expression'),labels=label)
    drum('Skin',(0,0,0),1.52,1.033,col)
    for s in (-1,1):
        drum('Skin',(0,.541*s,0),1.472,.069,col)
        drum('Skin',(0,.596*s,0),1.342,.059,col)
        drum('Skin',(0,.634*s,0),1.151,.036,col)
    if stage<=1:
        k=1 if stage==0 else .48
        for s in (-1,1):
            x=.271*s
            y=.105+.064*s*k
            dot('Outline',x,y,.443-.044*s*k,.46-.078*s*k,black,.022,s*.21)
            dot('Eye',x,y,.397-.044*s*k,.411-.081*s*k,'FFFFFF',.052,s*.21)
            dot('Iris',x+.086*s*k,y+.101*s*k,.122,.144,black,.105)
            stroke('Brow',[(x-.136,.36+.081*s*k),(x+.096,.402+.056*s*k)],.044,black)
        dot('Mouth',.013,-.267,.586,.259,black,.026,-.19*k)
        dot('Tongue',-.061,-.347,.251,.126,'F56F78',.07,-.165)
        solid('Tooth',(.098,-.21,-.819),(.121,.104,.034),paper,rot(-.119))
        if not stage:
            dot('Drip',-.214,-.414,.077,.236,'50CEF7',.076)
            dot('Drop',-.215,-.538,.101,.122,'8FE9FF',.073)
        return
    for s in (-1,1):
        x=s*.268
        if stage==3 and s==-1:
            stroke('Wink',[(x-.118,.054),(x,.121),(x+.102,.073)],.053,black)
        else:
            dot('Eye',x,.093,.117,.236 if not teacher else .194,black)
            dot('Gleam',x-.014,.149,.03,.048,paper,.051)
        if stage>=4 or teacher:
            stroke('Brow',[(s*.107,.263),(s*.303,.328),(s*.443,.306)],.057,black)
        if stage==5 or teacher:
            points=[(x+.224*cos(k*pi/8),.083+.193*sin(k*pi/8)) for k in range(17)]
            stroke('Frame',points,.045,'442334' if teacher else black,.084)
    if stage==5 or teacher:solid('Bridge',(0,.094,-.85),(.121,.041,.06),brass)
    if teacher:
        dot('Mouth',0,-.274,.341,.075,'752335')
    elif stage==6:
        dot('Mouth',0,-.247,.623,.249,black)
        dot('Teeth',0,-.216,.552,.153,paper,.062)
        for s in (-1,1):
            line('Gleam',(s*.452,-.12,-.709),(s*.452,-.298,-.709),.035,paper)
            line('Gleam',(s*.38,-.206,-.709),(s*.519,-.206,-.709),.035,paper)
    else:smile(.79 if stage==4 else 1,.058 if stage in (3,4) else 0)
for k in range(7):
    use('Library/Expression'+str(k+1))
    face(k,yellow)

def hair(c,style):
    drum('Hair',(0,.572,0),1.643,.276,c)
    oval('Sweep',(0,.706,.043),(1.641,.482,1.532),c)
    for s in (-1,1):
        oval('Locks',(s*.712,.312,.021),(.233,.745,.714),c,rot(s*.196))
    for j in range(3):
        oval('Fringe',(-.393+j*.362,.58+.057*j,-.536),(.867,.307,.554),tint(c,1.09 if j==1 else 1),rot(.366 if style%2 else -.344))
    if style in (4,6,12,17):
        oval('Tied hair',(0,.662,.654),(.954,.919,.802),c)
        for s in (-1,1):
            oval('Locks',(s*.612,-.008,.454),(.449,1.218,.574),c,rot(s*.15))
        drum('Ribbon',(0,.485,.684),.94,.139,'CA5055')

# The displays are fictional Roblox students wearing discovery-themed gear.
# No portraits, likeness rigs or animation data are used for real people.
colors=[('1F91EC','91CF3D'),('773646','FFB651'),('213C6B','7DDEFA'),('497150','EDD085'),
        ('F3F5F2','39EFC9'),('223553','43BCFF'),('6B3064','FF9C85'),('317E68','A3D655'),
        ('EFEDE5','2AA6A3'),('3F4265','F34D53'),('B9813F','FFE384'),('392F66','E2B555'),
        ('EBE5DA','C55681'),('20293F','B97EEF'),('304951','FAD15A')]
tones=['FFD343','F8B077','F9C58E','AB673C','FFD19B','DF975E','AB674D','FBC896','DE9255','945434','FCC693','C87E55','F9C8A1','AF754F','FFD39B']
def uniform(i,wear):
    c,a=colors[i]
    depth=.553
    if wear:solid('Jacket',(0,0,0),(2.046,2.012,1.079),c,mat='Fabric')
    solid('Shirt',(0,.545,-depth),(.586,.878,.085),paper)
    solid('Tie',(0,.375,-.637),(.203,.796,.103),a)
    solid('Knot',(0,.731,-.672),(.235,.235,.084),a,rot(pi/4))
    for s in (-1,1):
        line('Lapel',(s*.414,.984,-.62),(s*.105,.162,-.624),.184,tint(c,.68),.075)
        solid('Shoulder cord',(s*.751,.742,-.585),(.36,.128,.085),a)
        solid('Pocket',(s*.644,-.416,-.568),(.512,.344,.095),tint(c,.874))
        solid('Flap',(s*.644,-.269,-.628),(.53,.112,.097),tint(c,1.087))
    solid('Belt',(0,-.833,0),(2.065,.162,1.094),charcoal)
    solid('Buckle',(0,-.834,-.612),(.338,.188,.073),brass)
    solid('Field pack',(0,.027,.774),(1.519,1.72,.524),tint(c,.66))
    for s in (-1,1):
        solid('Webbing',(s*.646,.035,1.029),(.146,1.787,.152),a)
    h=0 if wear else 1.661
    def cap(n,x,y,z,d,c,r=I):
        solid('H_'+n,(x,h+y,z),d,c,r)
    def stripe(n,x,y,w,t,c,ang=0,z=1.183):
        solid(n,(x,y,z),(w,t,.14),c,rot(ang))
    def glasses():
        for s in (-1,1):
            cap('Goggles',s*.321,.465 if wear else .099,-.818,(.603,.396,.132),black)
            cap('Lens',s*.321,.461 if wear else .095,-.896,(.494,.27,.059),'397797')
            cap('Shine',s*.321-.065,.497 if wear else .131,-.943,(.088,.201,.042),paper,rot(-.63))
        cap('Bridge',0,.478 if wear else .112,-.819,(.126,.091,.085),brass)
    # Contrasting collars, apron cuts and chest badges read at approach distance.
    if i in (1,2,6,7,11):
        for s in (-1,1):
            solid('Collar',(s*.177,.683,-.706),(.224,.509,.089),linen,r=rot(.241*s))
        oval('Pin',(0,.66,-.781),(.153,.162,.066),a)
    if i in (4,8,12):
        for s in (-1,1):
            solid('Lab coat',(s*.516,-1.026,.018),(.979,.588,1.067),c)
        for j in range(3):
            solid('Pen',(-.752+j*.106,.018,-.628),(.052,.425,.069),[red,a,slate][j])
    if i in (3,10):
        line('Sash',(-.916,.947,-.724),(.887,-.82,-.73),.244,'955632' if i==3 else linen,.101)
        solid('Sash clasp',(-.53,.561,-.803),(.292,.331,.067),brass,rot(.785))
    if i in (5,9,13,14):
        for s in (-1,1):
            oval('Bowtie',(s*.163,.657,-.766),(.346,.21,.121),a,rot(.247*s))
        solid('Bow knot',(0,.644,-.815),(.112,.142,.098),charcoal)
    if i==1:
        # Newton's apple and a diagram of the path of a falling body.
        for x in (-.149,.149):oval('Apple',(-1.109+x,1.361,-.033),(.542,.657,.646),'E6323B',rot(x))
        line('Stem',(-1.113,1.55,-.043),(-1.038,1.943,-.043),.073,'643721')
        oval('Leaf',(-.933,1.781,-.049),(.382,.161,.205),'68C042',rot(.536))
        solid('Treatise',(0,0,1.183),(1.186,1.416,.282),'8C3834')
        oval('Gravity apple',(0,.185,1.38),(.462,.428,.102),'FF6344')
        for k in range(3):stripe('Gravity',0,-.166-.164*k,.091,.093,brass,0,1.383)
    elif i==2:
        for j in range(4):
            x=.997-.472*j
            part('Spyglass',(x,1.317-.607*j,1.346),(.846,.594-.103*j,.594-.103*j),brass if j%2==0 else charcoal,'Cylinder',rot(.909))
        part('Lens',(1.293,1.693,1.346),(.165,.717,.717),a,'Cylinder',rot(.909),lit=True)
        cap('Headband',0,.454,0,(1.684,.144,1.389),charcoal)
        for s in (-1,1):oval('H_Optics',(s*.313,h+.516,-.704),(.576,.441,.297),brass)
    elif i==3:
        drum('H_Hat',(0,h+.577,0),2.306,.122,'E6B76F')
        drum('H_Crown',(0,h+.839,0),1.567,.463,'BA8847')
        drum('H_Band',(0,h+.727,0),1.608,.126,'674327')
        solid('Specimen case',(0,0,1.186),(1.256,1.207,.32),'9B5C35')
        for s in (-1,1):
            oval('Finch wing',(s*.34,.21,1.414),(.512,.748,.139),a,rot(-s*.591))
        oval('Finch',(-1.212,1.219,-.02),(.656,.642,.61),'479F83')
        oval('Beak',(-1.216,1.237,-.381),(.22,.156,.202),brass)
        for s in (-1,1):oval('Eye',(-1.21+s*.141,1.321,-.295),(.082,.106,.07),black)
    elif i==4:
        glasses()
        for j in (-1,0,1):
            x=j*.489
            drum('Vial',(x,.148,1.356),.391,1.452,'31E4BC' if j else '8EFFE5',lit=True)
            for y in (-.553,.888):drum('Shield',(x,y,1.356),.456,.215,charcoal)
        line('Tube',(-.492,.999,1.338),(-1.088,1.684,1.232),.117,charcoal)
        drum('Sample',(-1.125,1.472,.107),.349,.705,a,lit=True)
    elif i==5:
        for s in (-1,1):
            x=s*1.07
            line('Coil base',(0,-.351,1.236),(x,.342,1.231),.254,brass)
            drum('Copper',(x,.993,1.234),.301,1.51,'B96834')
            for k in range(6):drum('Winding',(x,.409+.212*k,1.231),.469,.095,brass)
            oval('Terminal',(x,1.815,1.224),(.685,.402,.677),'8ACBEC')
            cap('Phones',s*.831,.177,0,(.241,.665,.655),slate)
        for k in range(6):solid('Discharge',((k-2.5)*.364,1.863,1.223),(.506,.081,.084),a,r=rot(.694*(-1)**k),lit=True)
    elif i==6:
        for k in range(3):
            stripe('Card',.095*k,.178+.433*k,1.246,1.187,linen,-.118*k,1.564-.205*k)
            for j in range(5):stripe('Punch',-.458+.217*j+.095*k,.492+.433*k,.088,.16,plum,-.118*k,1.649-.205*k)
        for s in (-1,1):
            oval('H_Bow',(s*.221,h+.837,-.187),(.585,.397,.289),a,rot(.416*s))
        cap('Silk',0,.788,-.235,(.263,.262,.24),oxide,rot(.785))
    elif i==7:
        for s in (-1,1):
            line('Stem',(0,-.665,1.149),(s*1.091,1.659,1.284),.085,'458F47')
            for j in range(4):
                oval('Leaf',(s*(.534+.178*j),.42+j*.399,1.219),(.744,.234,.263),a if j%2 else '62B950',rot(.536*s*(-1)**j))
        for k in range(4):oval('Pea pod',(.107*k-.165,-.454+.276*k,1.417),(.334,.362,.253),'AEDF52')
    elif i==8:
        for x in range(4):
            for y in range(4):
                if y==3 and x in (1,2):continue
                stripe('Element',x*.356-.535,y*.362-.544,.321,.324,[a,'365D83','F57C47','E2B05A'][(x+y//2)%4])
        for x in (-1,1):
            drum('Test tube',(x*.821,1.138,.92),.273,.831,a if x>0 else 'FA7853')
            drum('Cap',(x*.821,1.574,.92),.322,.133,charcoal)
    elif i==9:
        for s in (-1,1):
            stripe('Magnet',s*.526,.538,.367,1.609,'EF3A4B' if s<0 else '397CDA')
            stripe('Pole',s*.526,1.529,.381,.364,linen)
        stripe('Yoke',0,-.416,1.408,.374,slate)
        for s in (-1,1):cap('Headphones',s*.829,.058,0,(.252,.674,.642),a if s<0 else '3C79E2')
    elif i==10:
        drum('H_Gold',(0,h+.536,0),1.671,.201,brass)
        for k in range(8):
            t=k*pi/4
            cap('Diadem',.757*sin(t),.786,-.757*cos(t),(.338,.338,.147),gold,rot(-t,'Y')@rot(.786))
        stripe('Balance',0,.368,.152,1.985,brass)
        stripe('Bar',0,1.116,2.308,.136,brass)
        for s in (-1,1):
            stripe('Cord',s*.966,.678,.057,.833,linen)
            drum('Scale',(s*.966,.237,1.183),.739,.129,gold)
    elif i==11:
        oval('Sun',(0,.42,1.267),(.907,.909,.591),gold,lit=True)
        for k in range(16):
            t=k*pi/8
            stripe('Orbit',1.196*cos(t),.44+.777*sin(t),.42,.087,brass,t+pi/2)
        for s in (-1,1):oval('Planet',(s*1.038,.405+s*.408,1.37),(.479,.479,.48),a if s<0 else '51B3EE')
    elif i==12:
        glasses()
        for k in range(10):
            x=.893*sin(k*.714)
            y=-.729+.283*k
            stripe('DNA',0,y,max(abs(x)*2,.123),.07,brass)
            for s in (-1,1):oval('Pair',(s*x,y,1.318+s*.139*cos(k*.714)),(.248,.249,.235),a if s<0 else glow)
    elif i==13:
        oval('Singularity',(0,.449,1.121),(1.41,1.41,.713),'0C1125')
        for j in range(2):
            for k in range(14):
                t=k*pi/7
                ang=.511 if j else -.511
                q=rot(ang)@V(1.38*cos(t),.527*sin(t),0)
                stripe('Accretion',q.x,.478+q.y,.542,.116,a if j else 'FF9A61',t+pi/2+ang,1.534+.09*j)
    else:
        # Mass-energy equivalence, printed on a portable chalkboard.
        solid('Chalkboard',(0,.118,1.161),(2.16,1.495,.201),'194A44',labels=[dict(text='E = mc²',face='Back',w=430,h=234,color='FFFFE1')])
        for s in (-1,1):
            stripe('Frame',0,.118+s*.78,2.373,.103,brass,0,1.187)
            stripe('Frame',s*1.125,.118,.111,1.652,brass,0,1.187)
        for k in range(3):
            line('Chalk',(-.742+.523*k,-.573,1.349),(-.384+.523*k,-.573,1.349),.085,linen)
        cap('Visor',0,.491,0,(1.702,.131,1.492),brass)
        for s in (-1,1):
            cap('Bolt',s*.869,.483,-.104,(.192,.375,.272),a,rot(.438*s))

def display_details(i):
    # Static museum mannequins only. The wearable leaves the player's IQ face intact.
    silver='E8E6DC'
    umber='553425'
    if i in (1,2,3,8,10,11,14):
        c=silver if i in (1,3,10,14) else ('8D6B51' if i==2 else umber)
        for s in (-1,1):
            if i in (1,8):
                for k in range(4):
                    oval('Curl',(s*(.764+.044*(k%2)),.468-k*.308,.11),(.491,.572,.773),c,rot(.29*s))
            if i in (2,3,8,10,11):
                line('Whisker',(s*.59,.012,-.45),(s*.428,-.395,-.612),.17,c)
                oval('Beard',(s*.243,-.489,-.561),(.614,.35 if i==11 else .517,.317),c,rot(.21*s))
            if i in (2,3,5,8,10,11,14):
                oval('Moustache',(s*.156,-.164,-.786),(.382,.12 if i!=14 else .169,.107),c,rot(-s*.226))
            if i==14:
                for k in range(4):
                    oval('Flyaway',(s*(.658+.056*k),.193+.164*k,.062),(.878,.329,.734),silver,rot(s*(.318+.193*k)))
                oval('Temple',(s*.488,.584,-.279),(.719,.325,.638),silver,rot(.347*s))
        if i==14:oval('Comb',(0,.663,0),(1.557,.38,1.468),silver)
        if i in (3,8,10):oval('Beard',(0,-.694,-.546),(.763,.754,.431),c)
    if i==5:
        for s in (-1,1):oval('Moustache',(s*.119,-.147,-.781),(.266,.072,.068),black,rot(-s*.199))
    if i in (6,12):
        for s in (-1,1):oval('Earring',(s*.773,-.259,0),(.118,.256,.116),brass)
    if i in (7,13):
        for s in (-1,1):
            for y in (-.051,.24):
                solid('Spectacles',(s*.293,y,-.782),(.49,.042,.053),umber)
            for x in (.066,.52):
                solid('Spectacles',(s*x,.094,-.779),(.041,.319,.054),umber)
        solid('Bridge',(0,.129,-.783),(.135,.047,.058),umber)

def outfit(i):
    c,a=colors[i]
    skin=tones[i]
    chamfer('Torso',(0,0,0),(1.993,1.981,1.046),c,primary=True)
    if i:uniform(i,False)
    for s in (-1,1):
        chamfer('Leg',(s*.508,-1.922,0),(.959,1.927,.977),slate if i else a)
        chamfer('Boot',(s*.508,-2.791,-.041),(.985,.346,1.092),charcoal if i else a)
        chamfer('Sleeve',(s*1.49,.247,0),(.962,1.491,1.011),c if i else skin)
        chamfer('Hand',(s*1.49,-.736,0),(.934,.491,.961),skin)
        if i:
            solid('Cuff',(s*1.489,-.398,0),(.969,.124,1.017),a)
            solid('Patch',(s*1.49,.523,-.532),(.39,.297,.068),a,r=rot(.785))
    use(target,offset+basis@V(0,1.661,0),basis)
    face(2 if i else 0,skin)
    if i and i not in (3,10,14):
        hair({1:'DDD6C9',2:'8D6B51',5:black,8:'553425',11:'553425',13:'AC9075'}.get(i,['5B3629','341E19','523332','9E542E'][i%4]),i)
    display_details(i)
for i in range(15):
    use('Library/Look'+str(i+1))
    outfit(i)
    if i<10:
        use('Map/Honor stands/Look %02d'%(i+1),(46+17*(i//5),3.77+3.2*(i//5),-16+10*(i%5)),rot(pi/2,'Y'))
        outfit(i)
    if i:
        use('Library/Uniform'+str(i+1))
        uniform(i,True)

for p,pos in [('Library/MsGreen',(0,0,0)),('Map/MsGreen',(-6,0,-538))]:
    use(p,pos)
    coat='11695F'
    chamfer('Jacket',(0,3.22,0),(1.923,2.183,1.02),coat,primary=True)
    chamfer('Skirt',(0,2.116,0),(1.981,1.002,1.099),'174542')
    solid('Belt',(0,2.682,0),(1.986,.167,1.125),charcoal)
    solid('Buckle',(0,2.687,.592),(.317,.208,.079),brass)
    solid('Blouse',(0,3.963,.532),(.581,.687,.101),paper)
    for s in (-1,1):
        line('Collar',(s*.529,4.26,.576),(s*.127,3.59,.576),.192,paper,.104)
        oval('Bow',(s*.16,3.83,.639),(.378,.221,.198),red,rot(s*.29))
        # A single part per arm segment for the classroom IK animation.
        side='L' if s<0 else 'R'
        solid(side+'Sleeve',(s*1.312,3.704,0),(.739,1.172,.965),coat,rot(s*.051))
        solid(side+'Forearm',(s*1.369,2.81,.082),(.692,.948,.866),coat,rot(.165,'X'))
        solid(side+'Cuff',(s*1.369,2.347,.168),(.704,.147,.871),linen)
        solid(side+'Palm',(s*1.369,2.062,.217),(.655,.502,.732),'F7BC89')
        solid('Leg',(s*.484,1.037,0),(.872,1.412,.877),charcoal)
        solid('Shoe',(s*.484,.213,.081),(.913,.418,1.045),plum)
        solid('Buckle',(s*.484,.234,.605),(.308,.162,.05),brass)
    for j in range(3):oval('Button',(0,3+j*.222,.538),(.123,.125,.094),brass)
    use(p,Vector(pos)+V(0,4.976,0),rot(pi,'Y'))
    face(4,'F7BC89',True)
    hair('532530',17)
for i,(x,z) in enumerate([(-8,0),(0,0),(8,0),(-8,6.6),(8,6.6)]):
    if i==1:continue
    use('Library/Classroom/Faculty'+str(i+1),(x,0,z))
    c=['2E79C3','9266BC','CD5654','599F62','714BBB'][i]
    skin=tones[i+1]
    chamfer('Blazer',(0,2.826,0),(1.917,1.939,1.021),c)
    for s in (-1,1):
        line('Collar',(s*.489,3.741,-.528),(0,3.177,-.528),.159,linen)
        solid('Knee',(s*.477,2.213,-.728),(.835,.571,1.906),slate)
        solid('Shin',(s*.477,1.099,-1.321),(.819,1.716,.655),slate)
        solid('Boot',(s*.477,.231,-1.468),(.866,.449,1.061),charcoal)
        solid('Sleeve',(s*1.261,3.284,-.241),(.676,1.071,.652),c,rot(.364,'X'))
        solid('Arm' if s==1 else 'Elbow',(s*1.114,3.12,-.984),(.619,.576,1.521),c,rot(s*.264,'Y'))
        solid('Writing' if s==1 else 'Hand',(s*.825,3.106,-1.749),(.524,.488,.546),skin)
    line('Pencil',(.568,2.858,-2.011),(1.062,3.991,-1.438),.096,brass)
    solid('Eraser',(1.062,3.991,-1.438),(.126,.162,.14),red)
    use(target,(x,4.441,z-.06))
    face(2+i%3,skin)
    hair(['322334','A36829','633D2F','281F29','9C5537'][i],i)
bpy.context.view_layer.update()
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(root/'IQ-Campus.blend'),compress=True)
