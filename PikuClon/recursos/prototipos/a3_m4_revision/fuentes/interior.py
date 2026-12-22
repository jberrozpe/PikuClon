import bpy,math,random,bmesh
from math import sin,cos,pi,tan
from mathutils import Vector
def crear(fichero,glb):
    sc=bpy.data.scenes.new("M4 · Campanario y geoda")
    R=random.Random(44).uniform
    pal={'Roca':'514664','Pizarra':'2b3857','Amatista':'9462db','Turquesa':'27c4b8','Luz':'ffcd5b','Bronce':'bd6b37','Oro':'ffc247','Nogal':'723823','Marfil':'ffedb2','Musgo':'75b34b','Agua':'5cefea','Sello':'a76475','Fondo':'15172f','Ala':'309398','Ojo':'fff9df','Pupila':'172138','Pata':'462841','Cuerno':'ec9931','Caparazon':'25415c'}
    pal.update({'SalaMar':'447084','SalaEco':'594974','SalaEstrato':'76545e','SalaVerdin':'9ed33d','SalaCalcita':'e59264','SalaMadera':'9e4729','SalaPilar':'dba578','SalaOro':'ffbf40','SalaCampana':'c36d2e'})
    groups={k:([],[]) for k in pal}
    def pt(x,y,z):
        return (x,-z,(570-y)/cos(pi/18)+z*tan(pi/18))
    def path(line,x):
        for (u,y),(v,h) in zip(line,line[1:]):
            if x<=v:return y+(h-y)*max(0,(x-u)/(v-u))
        return line[-1][1]
    def strip(name,rows,loop=False):
        verts,faces=groups[name]
        start=len(verts);w=len(rows[0])
        for row in rows:verts.extend(row)
        for j in range(len(rows)-1):
            for i in range(w if loop else w-1):
                a=start+j*w+i;b=start+j*w+(i+1)%w
                faces.append((a,b,b+w,a+w))
        if loop:
            faces.extend([tuple(start+i for i in reversed(range(w))),tuple(start+(len(rows)-1)*w+i for i in range(w))])
    def box(name,x,y,z,w,h,d):
        r=min(w,h,d)*.16
        profile=[(-w/2+r,-d/2),(w/2-r,-d/2),(w/2,-d/2+r),(w/2,d/2-r),(w/2-r,d/2),(-w/2+r,d/2),(-w/2,d/2-r),(-w/2,-d/2+r)]
        strip(name,[[pt(x+a*s,y+dy,z+b*s) for a,b in profile] for dy,s in [(-h/2,.94),(-h/2+r,1),(h/2-r,1),(h/2,.94)]],True)
    def rock(name,x,y,z,w,h,d,lean=0):
        strip(name,[[pt(x+lean*t+w*r*cos(a)*(1+.09*sin(3*a+x)),y+t*h,z+d*r*sin(a)) for a in [i*pi/7 for i in range(14)]] for t,r in [(-1,.37),(-.91,.73),(-.5,.98),(.27,1),(.81,.8),(1,.42)]],True)
    def lathe(name,x,y,z,profile,steps=48):
        strip(name,[[pt(x+r*cos(a),y-h,z+d*sin(a))[:2]+((570-y)/cos(pi/18)+z*tan(pi/18)+h,) for a in [2*pi*k/steps for k in range(steps)]] for h,r,d in profile],True)
    def tube(name,p,q,r,steps=20):
        u,v=Vector(pt(*p)),Vector(pt(*q))
        axis=(v-u).normalized()
        a=axis.cross(Vector((0,1,0))).normalized()
        b=axis.cross(a)
        strip(name,[[tuple(o+r*m*(cos(t)*a+sin(t)*b)) for t in [k*2*pi/steps for k in range(steps)]] for o,m in [(u,.87),(u+axis*2,1),(v-axis*2,1),(v,.87)]],True)
    # Secciones continuas desde la pared frontal hasta el fondo y la bóveda.
    for j,cx in enumerate([15000,19000]):
        stone='Amatista' if j else 'Turquesa'
        rows=[]
        for i in range(261):
            u=(i-130)*11
            x=cx+u
            w=sin(u*.019)+.47*sin(u*.051)+.17*cos(u*.14)
            edge=-5+11*w
            floor=600
            arch=-126+min(1,abs((u-165*j)/903)**2)*367+25*w
            row=[(edge-53,1450),(edge-44,762),(edge-32,680+5*w),(edge+9,648+4*w),(edge+12,619),(edge+5,605),(-26,600),(-130,595),(-240,577+5*w),(-324,552+9*w)]
            for k in range(1,23):
                t=k/22
                d=-324-440*sin(t*pi)+w*26*sin(pi*t)+19*sin(u*.04+8*t)
                y=552+(arch-552)*t+15*sin(11*t+u*.026)
                row.append((d,y))
            for k in range(1,16):
                t=k/15
                teeth=66*(.5+.5*sin(u*.061+sin(u*.027)))**7
                row.append((-324+370*t,arch+(37+teeth)*sin(pi*t)+11*sin(t*9+w)))
            row.extend([(18,arch-57),(0,-910)])
            rows.append([pt(x,y,z) for z,y in row])
        strip('SalaEco' if j else 'SalaMar',rows)
        for side in (-1,1):
            for i in range(7):
                rock('Roca',cx+side*(813+R(-44,44)),i*121-148,-129,162,165,204,R(-29,29))
        # Repisas con anclaje en profundidad y bordes irregulares.
        ledges=[(-250,455,242),(60,302,219),(367,154,258)] if not j else [(312,458,263),(32,311,192),(-284,174,219)]
        for dx,y,width in ledges:
            for name,profile in [('SalaEstrato',[(7,.95),(24,1),(57,.89),(103,.65),(150,.28),(182,.04)]),('SalaCalcita' if j else 'SalaVerdin',[(-4,.88),(0,.99),(10,1),(19,.97),(24,.88)])]:
                strip(name,[[pt(cx+dx+width*.51*r*cos(a)*(1+.028*sin(5*a)),y+h+(h*.09)*sin(a*4+dx),-103+116*r*sin(a)-max(h,0)**1.17) for a in [i*pi/24 for i in range(48)]] for h,r in profile],True)
            for k in range(6):
                rock('Musgo' if not j else 'Amatista',cx+dx+R(-90,90),y+18,-8,13,R(7,18),13)
        for k in range(16):
            u=R(-656,656)
            for i in range(5):
                a=R(-52,52);h=R(35,126)*(1.55 if j else .78)
                x=cx+u+R(-32,32)
                z=R(-370,-231)
                strip(stone,[[pt(x+a*t+r*cos(b),568-h*t,z+r*sin(b)) for b in [m*pi/3 for m in range(6)]] for t,r in [(0,18),(.66,19),(1,.7)]],True)
        # Umbral interior de vuelta.
        x=cx-510
        rock('Fondo',x,509,-209,86,124,39)
        for i in range(17):
            a=i*pi/16
            rock('Bronce' if not j else 'Pizarra',x+88*cos(a),584-182*sin(a),-148,23,26,38)
    # Campanario inundado: arquería, contrafuertes, aros y badajo.
    for dx in [-505,-181,181,505]:
        x=15000+dx
        lathe('SalaPilar',x,626,-411,[(0,68,64),(84,65,58),(112,49,47),(447,42,44),(478,63,61),(508,69,67)])
        for h in [115,446]:
            lathe('SalaOro',x,626,-411,[(h,52,54),(h+7,59,57),(h+18,57,55)])
    for dx in [-343,0,343]:
        strip('SalaPilar',[[pt(15000+dx+r*cos(a),182-r*.83*sin(a),z) for r,z in [(134,-451),(134,-359),(145,-344),(179,-344),(185,-366),(185,-451)]] for a in [pi*i/36 for i in range(37)]],True)
    tube('Nogal',(15000,-147,-295),(15000,87,-295),11)
    lathe('SalaCampana',15000,267,-286,[(0,119,109),(9,127,116),(16,123,111),(26,108,97),(41,88,84),(119,78,68),(151,64,59),(175,26,25),(182,20,19)])
    for h,r in [(34,99),(113,81),(132,77)]:
        lathe('SalaOro',15000,267,-286,[(h,r,r*.94),(h+6,r+3,r*.94),(h+10,r,r*.93)])
    rock('Bronce',15000,277,-276,29,30,27)
    for dx in [-54,0,54]:rock('Luz',15000+dx,191,-206,9,10,8)
    # Geoda radial con vetas internas y cristales de distinta inclinación.
    for i in range(56):
        a=i*pi/28
        r=R(265,304)
        h=R(61,188)
        def prism(t,b):
            s=a+.078*t*sin(i)
            return pt(19166+(r-h*t)*cos(s)+b[0]*sin(s),257+(r-h*t)*sin(s)-b[0]*cos(s),-385+b[1]+t*53)
        strip('Amatista' if i%4 else 'Turquesa',[[prism(t,(w*cos(b),w*sin(b))) for b in [m*pi/3 for m in range(6)]] for t,w in [(0,26),(.69,20),(1,.7)]],True)
    for i in range(24):
        a=i*pi/12
        rock('Luz',19166+74*cos(a),257+74*sin(a),-407,4,4,4)
    # Cierres enrasados en la ribera y el basalto.
    for x,y,name in [(6880,306,'Agua'),(9210,107,'Sello')]:
        rock('Fondo',x,y-50,-206,65,91,36)
        for s in [-1,1]:
            rock('Roca',x+s*67,y-49,-172,52,74,60,-s*16)
        rock('Roca',x,y-128,-178,91,42,56,-17)
        if name=='Sello':
            rock(name,x,y-54,-112,76,88,58,8)
        else:
            for k in range(11):
                u=x-50+10*k
                tube(name,(u,y-132+7*sin(k),-147),(u+3*sin(k),y-6,-90),7)
    # Cubierta del taller, cerchas y contactos con el terreno.
    for s in [-1,1]:
        tube('SalaMadera',(4749,1261,-161),(4750+s*208,1387,-161),15)
        tube('SalaOro',(4750,1254,-157),(4750+s*212,1379,-157),5)
        for k in range(5):
            box('SalaMadera',4750+s*143,1419+k*44,-196,36,13,48)
        box('SalaOro',4750+s*55,1548,-180,9,133,18)
    rock('SalaOro',4780,1550,-181,8,8,7)
    for i in range(12):
        a=i*pi/6
        rock('Bronce',4750+34*cos(a),1343+34*sin(a),-154,10,10,10)
    rock('Luz',4750,1343,-157,25,25,12)
    # Pórticos de la línea de regreso y cable con apoyo en la cima.
    estaciones=[(2280,227),(3990,-851),(11450,-829)]
    for x,y in estaciones:
        for dx in [-76,76]:
            box('Nogal',x+dx,y-111,-151,21,242,38)
            for h in [20,185,225]:box('Oro',x+dx,y-h,-151,32,16,45)
            tube('Bronce',(x+dx,y-132,-154),(x,y-220,-154),10)
        box('Bronce',x,y-231,-144,209,22,39)
        rock('Nogal',x,y-208,-104,38,38,13)
        rock('Oro',x,y-208,-88,23,23,10)
        rock('Luz',x,y-208,-73,11,11,6)
    for (a,b),(c,d) in zip(estaciones,estaciones[1:]):
        tube('Nogal',(a,b-208,-100),(c,d-208,-100),6)
        tube('Oro',(a,b-210,-93),(c,d-210,-93),2)
    # Escarabajo en coordenadas locales.
    rock('Caparazon',0,537,0,55,27,34)
    for s in [-1,1]:
        rock('Ala',s*19,519,0,27,24,34)
        rock('Cuerno',s*19,520,32,7,6,6)
        for i in range(3):
            u=s*(12+i*15)
            tube('Pata',(u,539,16),(u+s*9,562,20),6)
            rock('Pata',u+s*10,564,20,10,6,9)
    rock('Caparazon',44,531,7,25,23,28)
    for u in [38,57]:
        rock('Ojo',u,524,32,9,12,7)
        rock('Pupila',u+3,525,39,4,7,3)
    tube('Cuerno',(55,523,0),(76,495,0),7)
    rock('Cuerno',77,493,0,8,8,9)
    for name,(verts,faces) in groups.items():
        if not verts:continue
        mesh=bpy.data.meshes.new(name+'44')
        mesh.from_pydata(verts,[],faces)
        bm=bmesh.new();bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
        bm.to_mesh(mesh);bm.free()
        for f in mesh.polygons:f.use_smooth=True
        mat=bpy.data.materials.new(name+'44')
        mat.use_nodes=True
        bs=next(n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
        bs.inputs[0].default_value=[(int(pal[name][i:i+2],16)/255)**2.2 for i in (0,2,4)]+[1]
        mesh.materials.append(mat)

        mesh.update()
        sc.collection.objects.link(bpy.data.objects.new(name+'44',mesh))
    bpy.data.libraries.write(str(fichero),{sc},fake_user=True)
    with bpy.context.temp_override(scene=sc,view_layer=sc.view_layers[0]):
        bpy.ops.export_scene.gltf(filepath=str(glb),use_active_scene=True,export_format='GLB',export_apply=False)

if __name__=="__main__":
    from pathlib import Path
    base=Path(__file__).resolve().parent
    crear(base/'Interior.blend',base.parent/'Interior.glb')
