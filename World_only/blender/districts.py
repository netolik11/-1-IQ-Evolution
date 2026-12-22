"""Campus pass, executed by film.py with the same geometry and export helpers."""
prefix='Map/Sky Academy/'
zones=['Schoolyard','Science Hall','Space Academy']
# Replace the old scenery, retaining all gate hitboxes and the walkable road.
for ob in list(scene.objects):
    if 'roblox' not in ob: continue
    row=json.loads(ob['roblox'])
    path,n=row['path'],row['name']
    x,y,z=B.transposed()@ob.location
    if (ob.get('atlas_detail') or path.startswith(('Library/Pet','Library/Calculator','Library/Cosmos'))
        or path in [prefix+k for k in zones+['Orchard','Tidal gardens','Sun court','Amethyst peaks','Crown walk','Courtyard']]
        or (path=='Map/Gardens' and n in ('Crown','Elm','Hedge'))
        or (path=='Map' and z<-45 and (n=='Orb' or
            (n=='Campus' and (abs(x)>29 and z>-539 or abs(abs(x)-22)<.01 or abs(abs(x)-1.35)<.01 and y<1))))
        or (path=='Map' and abs(x)>79 and z<-539)
        or (path=='Map' and n=='Light' and y>24 and ob.scale.z>400)):
        bpy.data.objects.remove(ob,do_unlink=True)
        continue
    if not ob.get('atlas_layout'):
        if path=='Map/Graduation arch' or (path=='Map' and n=='Rebirth'):
            ob.location+=B@V(20,0,5)
        if path=='Map/School records' or (path=='Map' and n in ('peak','lifetime','r','correct','best')):
            ob.location+=B@V(0,0,6)
        if path==prefix+'Library walk' and z>48: ob.location+=B@V(0,0,5)
        if path==prefix+'Hall of scholars':ob.location+=B@V(17,0,0)
        ob['atlas_layout']=True
    if path=='Map' and n.startswith('Gate'):row['alpha']=.91
    if path=='Map' and n.startswith('SideWall'):row['alpha']=.97
    if path=='Map' and n=='Campus':
        if ob.scale.z>600:row['material']='Grass'
        if 490<ob.scale.z<510:row['material']='Pavement'
        if abs(z+545.55)<.1:row['material']='Glass'
    if n in ('Volume','Desktop','Shelf','Shelf lip','Binding','Frame','Post','Wing','Pipework'):row['material']='Wood'
    if n in ('Path','Steps','Terrace','Marquetry','Plinth','Capital','Fluted ivory'):row['material']='Marble'
    if n in ('Gilding','Band','Foil','Finial','Pinion','Hour','Eaves') and row['material']!='Neon':row['material']='Metal'
    if n in ('Paver','Sandstone'):row['material']='Pavement'
    if n in ('Courtyard','Dais','Seal'):row['material']='Marble'
    if n in ('Hedge','Topiary','Lawn'):row['material']='Grass'
    if path=='Library/Classroom' and n=='Decor' and ob.scale.x>35 and y<.04:row['material']='WoodPlanks'
    ob['roblox']=json.dumps(row)

# A wedge slopes up toward local +Z. Use the same axes in the Blender viewport and Roblox.
w=bpy.data.meshes.new('Pitched roof')
w.from_pydata([(-.5,-.5,-.5),(.5,-.5,-.5),(.5,-.5,.5),(-.5,-.5,.5),(-.5,.5,.5),(.5,.5,.5)],[],
              [(0,1,2,3),(0,4,5,1),(0,3,4),(1,5,2),(3,2,5,4)])
w.update()
templates['Wedge']=w
navy='203256'
brass='E9A242'
mint='57FDD4'
ice='B6EDFF'
def finish(ob,material,alpha=0):
    row=json.loads(ob['roblox'])
    row.update(material=material,alpha=alpha)
    ob['roblox']=json.dumps(row)
def beam(n,a,b,h,d,c,lit=False):
    v=Vector(b)-Vector(a)
    part(n,(Vector(b)+Vector(a))/2,(v.length+.025,h,d),c,r=V(1,0,0).rotation_difference(v).to_matrix(),lit=lit)
def pine(x,z,h):
    finish(disc('Cedar',(x,h*.31,z),h*.1,h*.67,'8D5540'),'Wood')
    for j in range(3):
        width=h*(.58-.105*j)
        for s in (-1,1):
            finish(part('Needles',(x,h*(.42+.21*j),z+s*width*.25),(width,h*.43,width*.5),
                   ['117669','24956F','63BC79'][j],'Wedge',rot(pi if s==1 else 0,'Y')),'Grass')
def hoop():
    part('Standard',(0,6,-1),(1,12,1),navy)
    beam('Brace',(0,7,-1),(0,11,1),.51,.51,navy)
    part('Glassboard',(0,12,.8),(10,6,.56),white)
    part('Paint',(0,12,1.1),(9.42,5.43,.12),'2D6186')
    for s in (-1,1):
        part('Key',(s*2,11.74,1.2),(.23,3,.15),white)
        part('Key',(0,11.74+s*1.41,1.2),(4,.23,.15),white)
    for j in range(12):
        a=j*pi/6
        part('Rim',(1.74*cos(a),10.28,3+1.74*sin(a)),(.26,.27,1),red,r=rot(-a,'Y'))
        if j%2==0:rod('Net',(1.74*cos(a),10.28,3+1.74*sin(a)),(cos(a+.44),8.33,3+sin(a+.44)),.105,white)
    disc('Net binding',(0,8.36,3),2.12,.13,white)
def lockers():
    part('Cabinet',(0,4.2,0),(14,8.4,3),navy)
    for j in range(4):
        x=(j-1.5)*3.43
        finish(part('Locker',(x,4.27,1.53),(3.28,7.92,.21),['3186A7','2AABA7','ED8251','FFC340'][j]),'Metal')
        for y in (6.32,6.77,7.22):part('Vent',(x,y,1.65),(1.86,.19,.09),navy)
        part('Latch',(x+1,4.15,1.76),(.35,1.36,.28),white)
        ball('Lock',(x+1,4.51,1.87),.25,navy)
def bench():
    for s in (-1,1):
        part('Cast iron',(4*s,1.48,0),(.52,2.95,2.56),navy)
        part('Rail',(4*s,3,-1),(.42,5,.42),navy,r=rot(.14,'X'))
    for j in range(3):
        for y,z in [(2.18,j*.91-.65),(3.13+j*.91,-.89-.12*j)]:
            finish(part('Slat',(0,y,z),(11.88,.36,.844) if y==2.18 else (11.88,.84,.36),'D58A4B'),'Wood')
def telescope():
    for j in range(3):
        a=j*2*pi/3
        rod('Tripod',(0,7,0),(4*sin(a),0,4*cos(a)),.42,brass)
    ball('Bearing',(0,7.2,0),2.58,navy)
    for k,l,d,c in [(-4,2,1.25,ink),(-2,3,2.08,brass),(1,5,2.94,white),(3.8,1.25,3.57,navy),(4.46,.17,3.2,mint)]:
        part('Telescope',(k*.8,8+k*.6,0),(l,d,d),c,'Cylinder',rot(.6435),lit=c==mint)
def lab():
    part('Bench',(0,2,0),(13.4,4,5),navy)
    part('Light strip',(0,3.62,0),(13.6,.23,5.16),mint,lit=True)
    part('Worktop',(0,4.27,0),(14,.46,5.5),white)
    for j,c in enumerate([mint,'FF7794','80A8FF']):
        x=4.25*(j-1)
        h=4+j%2*2
        finish(ball('Flask',(x,6.46,0),3.93,ice),'Glass',.57)
        ball('Reagent',(x,6.05,0),(3.53,2.97,3.53),c,lit=True)
        disc('Neck',(x,6+h*.5,0),1.36,h,ice)
        disc('Lip',(x,6+h,0),1.85,.42,c)
        for k in range(2):ball('Bubble',(x+.48*k,7.4+h+1.5*k,0),.72-.29*k,c,lit=True)
def projection():
    disc('Emitter',(0,1.67,0),10,3.5,navy)
    disc('Source',(0,3.55,0),8,.35,mint,lit=True)
    ball('Nucleus',(0,10,0),3.38,'FFAF4E',lit=True)
    for j in range(3):
        a=j*pi/3
        def orbit(t):return V(0,10,0)+rot(a)@V(6*cos(t),2.1*sin(t),1.8*sin(t))
        for k in range(12):beam('Hologram',orbit(k*pi/6),orbit((k+1)*pi/6),.19,.19,ice,True)
        ball('Electron',orbit(0),1.29,mint,lit=True)
def planet(i):
    c=['AF77FF','FF9555','4396DC','F06895','FDBF45'][i]
    ball('Planet',(0,16,0),14.75,c)
    for j in range(16):
        a=j*pi/8
        part('Orbit',V(0,16,0)+rot(.42)@V(11.5*cos(a),0,11.5*sin(a)),(1.55,.32,4.62),white if j%3 else gold,r=rot(.42)@rot(-a,'Y'),lit=True)
    ball('Moon',(8,25,2),3.2,ice)
def arch(i):
    for s in (-1,1):
        for x,y,w,h,c in [(21,7,3,9,navy),(21,7,3.2,.55,gold),(21,12,4,1.2,brass),(21,2,3.1,.46,ice)]:
            part('Floating pier',(s*x,y,0),(w,h,w),c,lit=c==ice)
        for j in range(3):
            part('Fin',(s*(23.15+.83*j),12.2+j*1.91,0),(.775,5.61,1.24),gold if j%2==0 else white,r=rot(-s*.36))
    def point(k,r):return (21*sin(k*pi/16),12+r*cos(k*pi/16),0)
    for k in range(-8,8):
        beam('Flying arch',point(k,9),point(k+1,9),1.86,2.6,navy if k%2 else brass)
        beam('Starlight',point(k,7.76),point(k+1,7.76),.26,2.68,ice,True)
    part('Star',(0,21,1.58),(3,3,.68),gold,r=rot(pi/4),lit=True)

use(prefix+'Courtyard')
for s in (-1,1):
    for j in range(6):pine(s*(97+j%2*4),-36+16*j,14+6*(j%3))
    for j in range(7):
        finish(part('Pavers',(s*24,.012,-32+j*11),(8,.16,10.74),'EADAC5'),'Pavement')
# Keep the centre of each gate free. The solid side walls sit at x = +/-27.
for i in range(15):
    section=i//5
    name=prefix+zones[section]
    z=-56-i*32
    c=['F18B49',mint,'FFC750'][section]
    use(name,(0,0,z))
    # Side rails, sockets and chalk shelves are hidden with each broken board.
    use('Map/Board'+str(i+1),(0,0,z))
    w=13 if i==14 else 10.5
    for s in (-1,1):
        for x in (w,21.6):
            part('Socket',(s*x,7.58,.56),(.64,6.29,.87),navy)['atlas_detail']=True
            for y in (4.55,10.57):
                part('Ferrule',(s*x,y,.56),(.85,.36,1.06),c)['atlas_detail']=True
        part('Corner',(s*(w-.66),11.95,.76),(1.29,.77,.32),brass)['atlas_detail']=True
    part('Chalk rail',(0,1.42,1),(w*2+.56,.34,1.29),navy)['atlas_detail']=True
    for k in range(3):
        part('Chalk',(k*1.22-4,1.71,1.29),(1.05,.23,.23),[white,red,c][k],'Cylinder')['atlas_detail']=True
    use(name,(0,0,z))
    for s in (-1,1):
        x=s*24.7
        for y in (1.3,16.7):
            finish(part('Gate trim',(x,y,0),(3.18,1.33,3.32),brass if section!=1 else white),'Metal')
        beam('Knee',(x,12,0),(x-s*5,18,0),1.1,1.48,c)
        part('Lane',(s*6,.132,-15.95),(.21,.061,31.81),c,lit=section>0)
        for j in range(4):
            finish(part('Verge',(s*17.44,.096,-4-j*8),(16.33,.052,7.91),
                 [['EFC49B','EBB587'],['8FBBCB','ABD5DC'],['554C83','463F72']][section][j%2]),'Pavement' if section==0 else 'Marble')
        if i%5==0:
            part('Pennant',(s*16.25,15,0),(10.46,4.85,.53),navy,
                 labels=[dict(text=['SCHOOLYARD','SCIENCE HALL','SPACE ACADEMY'][section],face='Back',w=480,h=120,color=c)])
    for s in (-1,1):
        use(name)
        for j in range(2):
            x=s*(68+15*j)
            h=21+(i*7+j*11)%28
            finish(part('Crag',(x,4,z-14),(23,h,32),'698CA4' if section<2 else '62578F',r=rot(s*.15)),'Rock')
            finish(part('Ridge',(x-s*.074*h,4+h*.49,z-14),(23.7,2,32.36),['69C77D',ice,'9985E1'][section],r=rot(s*.15)),'Grass' if not section else 'Slate')
        if section<2:
            pine(s*49,z-1,18+5*(i%3))
            pine(s*51,z-25,11+2*(i%4))
        # Building fronts follow the road on both banks, with mixed bays at the boundary.
        use(name,(s*55,0,z-14),rot(-s*pi/2,'Y'))
        if i<10:
            school=i<4 or i==4 and s==1
            h=15 if school else 21
            finish(part('Faculty',(0,h/2,0),(29,h,7),'C76E54' if school else 'E2E9ED'),'Brick' if school else 'Concrete')
            for j in range(2):
                y=(.26+.47*j)*h
                finish(part('Transom',(0,y,3.58),(26,.31*h,.23),'365677' if school else '186282'),'Glass')
                part('Sill',(0,y-.157*h,3.86),(27,.47,1.06),white)
                for dx in range(-10,11,5):part('Mullion',(dx,y,3.84),(.33,.31*h,.24),white)
            part('Cornice',(0,h,0),(30,.81,8.73),white)
            if school:
                for d in (-1,1):part('Roof',(0,h+1.95,d*2.28),(30,3.34,4.56),navy,'Wedge',rot(pi if d==1 else 0,'Y'))
                part('Chimney',(-9,h+3.7,0),(2.3,6,2.1),'BA583F')
            else:
                part('Lightwell',(0,h+1,0),(26,.6,6.7),mint,lit=True)
                for dx in (-14,14):part('Pilaster',(dx,h*.5,3.96),(1.52,h+4,2.74),navy)
                if i%2:
                    ball('Observatory',(0,h+1,0),(14,12,14),'8AC9DC')
                    disc('Rotunda',(0,h+1.66,0),15,1.67,navy)
        else:
            for k in range(5):
                a=(i+k)*1.76
                part('Starfield',(12*sin(a),14+10*cos(a),5),(.63,.63,.43),ice,r=rot(pi/4),lit=True)
            for k in (-1,1):
                part('Obelisk',(k*8,8,2),(4,21,4),navy,r=rot(k*.15))
                part('Beam',(k*8,8,4),(.39,21,.25),'918CFF',r=rot(k*.15),lit=True)
        use(name,(s*36,0,z-14),rot(-s*1.17,'Y'))
        if section==0:
            [lockers,hoop,bench][(i+(1 if s==1 else 0))%3]()
        elif section==1:
            [lab,telescope,projection][(i+(1 if s==1 else 0))%3]()
        elif s==(-1)**i:planet(i-10)
        else:
            for k in range(3):
                part('Prism',((k-1)*6,10+k*4,0),(4,4,4),[ice,gold,'BA78FF'][k],r=rot(.79)@rot(.59,'X'),lit=k==1)
    if section==2 and i<14:
        use(name,(0,0,z-15))
        arch(i)
use(prefix+zones[-1],(0,0,-535))
finish(part('Gold stage',(0,.137,0),(21,.09,11.4),gold),'Metal')
for s in (-1,1):
    part('Carpet border',(s*6,.199,0),(.38,.044,11.3),white,lit=True)
    for k in range(4):
        x=s*(13.1+k*2.9)
        finish(disc('Organ',(x,6+k*1.5,-6),2.36,12+3*k,brass),'Metal')
        disc('Fire',(x,12+3*k,-6),2.42,.52,white,lit=True)
    for k in range(3):
        part('Laurel',(s*(8+k*.65),4.4+k*2,-6),(.63,5,.68),gold,r=rot(-s*.64))
use('Library/Calculator')
finish(part('Housing',(0,.14,0),(1.37,.3,1.91),gold),'Metal')
part('Glass',(0,.301,-.58),(1.17,.055,.46),ink)
for j in range(4):
    part('Digit',(.43-j*.2,.341,-.58),(.09,.03,.25),mint,lit=True)
    for k in range(3):
        part('Key',((k-1)*.406,.36,-.167+j*.313),(.316,.11,.236),red if k==2 else white)
use('Library/Cosmos')
disc('Cradle',(0,.13,0),1.36,.28,gold)
ball('Core',(0,.94,0),1.21,'7262F8',lit=True)
for k in range(12):
    a=k*pi/6
    part('Orbit',V(0,.94,0)+rot(.44)@V(.89*cos(a),0,.89*sin(a)),(.09,.085,.51),gold,r=rot(.44)@rot(-a,'Y'))
ball('Moon',(.83,1.34,0),.26,mint,lit=True)

# Small companions have a shared face rig, with species-specific silhouettes and trim.
for i,c in enumerate(['51C2EE','49CD9F','429AFF','9471EF','FFBA38','CC7345','288D92','65BE59',
                      '566ECC','CD7FFF','5478B7','B57342','3593EF','975ECF','713FC4','FF9238','A496FF'],1):
    use('Library/Pet'+str(i))
    if i<=5:
        width=.86 if i==1 else 1.52
        part('Case',(0,0,0),(width,1.44,.84),c,primary=True)
        if i==1:
            disc('Ferrule',(0,.67,0),1.24,.23,brass)
            disc('Eraser',(0,.93,0),1.02,.34,'F77097')
            for s in (-1,1):
                part('Tip',(0,-.94,s*.21),(.84,.46,.42),'FFDEA4','Wedge',rot(pi,'X')@rot(pi if s<0 else 0,'Y'))
            ball('Lead',(0,-1.14,0),.22,ink)
        if i==2:
            part('Rubber',(0,.78,0),(1.49,.42,.81),'FA8B8B')
            part('Paper',(0,.52,0),(1.56,.11,.88),white)
        if i in (3,5):
            part('Leaves',(0,0,0),(1.57,1.34,.65),white)
            for j in range(5):part('Loop',(-.74,.54-j*.258,0),(.34,.099,.97),ink)
            part('Bookmark',(.4,-.76,-.24),(.24,.45,.11),red)
        if i==4:
            part('Screen',(0,.29,-.45),(1.37,.71,.1),navy)
            for k in range(8):part('Key',(-.48+.32*(k%4),-.34-.23*(k//4),-.47),(.24,.16,.12),white if k%4!=3 else red)
        depth=.52 if i==4 else .435
    else:
        ball('Body',(0,0,0),(1.72,1.54,1.37),c,primary=True)
        depth=.68
        for s in (-1,1):
            ball('Paw',(s*.46,-.64,-.26),(.46,.32,.6),brass if i in (6,16) else white)
            if i in (6,11,17):
                part('Ear',(s*.536,.72,0),(.49,.61,.49),c,'Wedge',rot(s*-.29))
                ball('Cheek',(s*.32,.04,-.478),(.827,.85,.37),white)
            if i in (6,16):
                ball('Wing',(s*.98,.01,0),(.43,1.27,.72),gold,r=rot(s*.61))
            if i==8:
                ball('Lid',(s*.49,.57,-.13),.71,c)
                ball('Bulge',(s*.49,.68,-.32),.51,white)
                ball('Pupil',(s*.49,.73,-.57),.23,ink)
            if i==12:ball('Ear',(s*.91,.03,0),(.51,1.41,.76),brown,r=rot(s*.21))
            if i in (9,14):
                disc('Motor',(s*.92,0,0),.75,.24,white,rot(pi/2))
                rod('Feelers',(s*.43,.49,0),(s*.62,1.12,0),.08,ink)
                ball('Sensor',(s*.62,1.12,0),.23,mint,lit=True)
        if i in (7,12):
            disc('Cap',(0,.69,0),1.25,.39,navy)
            part('Mortarboard',(0,.91,0),(1.55,.125,1.55),ink,r=rot(.54,'Y'))
            part('Tassel',(.87,.65,-.26),(.122,.72,.122),gold)
        if i in (10,15):
            for j in range(5):ball('Lobe',((j-2)*.31,.72-.083*abs(j-2),0),(.417,.5,1.03),'F8A4DF')
        if i in (13,15,16,17):
            for j in range(8):
                a=j*pi/4
                part('Halo',(1.03*cos(a),.86+.26*cos(a),1.03*sin(a)),(.115,.117,.83),gold if i!=17 else ice,r=rot(-a,'Y'),lit=True)
    for s in (-1,1):
        x=s*(.2 if i==1 else .316)
        y=.21 if i==4 else .087
        if i!=8:
            ball('Eye',(x,y,-depth),(.235,.322,.15),mint if i in (4,9,14) else ink)
            ball('Catchlight',(x-.036,y+.067,-depth-.069),.075,white)
        if i not in (1,4):
            ball('Blush',(s*.52,-.122,-depth+.074),(.224,.12,.21),'FF8A91')
    if i!=4:
        for s in (-1,1):part('Smile',(.066*s,-.159,-depth),(.162,.051,.081),ink,r=rot(.32*s))

# Enamel badges, finials and filigree are shared between the hatchery and item previews.
for i,egg in enumerate(['School','Smart','Genius']):
    for scale in (1,2):
        use('Map/Hatchery/'+egg if scale==2 else 'Library/Egg'+str(i+1),
            ((i-1)*15,6,42) if scale==2 else (0,0,0))
        def ornament(n,p,d,c,r=I):
            ob=part(n,Vector(p)*scale,Vector(d)*scale,c,r=r)
            ob['atlas_detail']=True
        for s in (-1,1):
            ornament('Brooch',(0,0,1.56*s),(.76,.76,.164),navy,rot(pi/4))
            ornament('Jewel',(0,0,1.66*s),(.49,.49,.108),gold,rot(pi/4))
        for j in range(6):
            a=j*pi/3
            ornament('Filigree',(1.29*sin(a),-.97,1.29*cos(a)),(.44,.44,.134),white,rot(a,'Y')@rot(pi/4))
        if i==0:
            ornament('Cap',(0,1.96,0),(1.61,.13,1.61),navy,rot(.44,'Y'))
            ornament('Tassel',(.95,1.67,.13),(.095,.76,.095),gold)
        if i==1:
            for s in (-1,1):
                for j in range(3):
                    ornament('Feathers',(s*(1.49+j*.22),.16+j*.28,0),(.267,1.1,.37),gold if j==1 else white,rot(-s*.57))
        if i==2:
            for j in range(6):
                a=j*pi/3
                ornament('Crown',(.823*cos(a),1.99,.823*sin(a)),(.278,1.04,.278),gold,rot(a,'Y'))
use(prefix+'Courtyard')
for side in (-1,1):
    for z in (-27,30):
        for x in (12.6,27.8):
            px=x*side
            disc('Plinth',(px,.57,z),1.74,1.12,navy)
            disc('Post',(px,4.36,z),.44,8.31,navy)
            disc('Ferrule',(px,7.82,z),1.34,.47,brass)
            part('Lantern',(px,9.11,z),(1.51,2.21,1.51),'FFF2B8',lit=True)
            for s in (-1,1):
                part('Lantern roof',(px,10.56,z+s*.55),(2.2,.79,1.1),navy,'Wedge',rot(pi if s==1 else 0,'Y'))
                part('Bar',(px+s*.73,9.11,z+s*.73),(.15,2.26,.15),navy)
