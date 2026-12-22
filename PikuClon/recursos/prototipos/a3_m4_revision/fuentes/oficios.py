import bpy,math,random,bmesh
from math import sin,cos,pi,tan
from mathutils import Vector
def crear(fichero,glb):
    sc=bpy.data.scenes.new("M4 · Oficios y fauna")
    R=random.Random(44).uniform
    pal={'Roca':'514664','Pizarra':'2b3857','Amatista':'9462db','Turquesa':'27c4b8','Luz':'ffcd5b','Bronce':'bd6b37','Oro':'ffc247','Nogal':'723823','Marfil':'ffedb2','Musgo':'75b34b','Agua':'5cefea','Sello':'a76475','Fondo':'15172f','Ala':'309398','Ojo':'fff9df','Pupila':'172138','Pata':'462841','Cuerno':'ec9931','Caparazon':'25415c'}
    pal.update({'SalaMar':'447084','SalaEco':'594974','SalaEstrato':'76545e','SalaVerdin':'9ed33d','SalaCalcita':'e59264','SalaMadera':'9e4729','SalaPilar':'dba578','SalaOro':'ffbf40','SalaCampana':'c36d2e'})
    pal.update({'Bosque':'225043','Cobre':'d56831','PizarraAzul':'384559','Teja':'ad4130','Trigo':'ffd578','Jade':'168c85','Azul':'253859','Lino':'ffe4a3','Mora':'6c4687','Salvia':'669848','PieA':'403144','PieB':'503047','Peca':'ffe1a5','Marco':'943d23','Nudo':'ffc358','Liston':'d88942','Clavo':'542d29'})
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
    def bola(name,x,y,z,w,h,d):
        strip(name,[[pt(x+w*cos(t)*cos(a),y+h*sin(t),z+d*cos(t)*sin(a)) for a in [k*pi/10 for k in range(20)]] for t in [(k-5)*.312 for k in range(11)]],True)
    # Caparazón dividido, ojos con brillo, antenas y dos trípodes alternos.
    bola('Azul',-5,538,0,45,22,29)
    bola('Jade',-9,528,0,42,26,32)
    for k in range(8):
        a=k*pi/8
        tube('Azul',(-9-42*cos(a),528-26*sin(a),0),(-9-42*cos(a+pi/8),528-26*sin(a+pi/8),0),1.6,8)
    for i in range(3):
        bola('Peca',-33+20*i,526-8*sin(i*1.6),26+i%2*4,5,5,3)
    bola('Azul',32,534,4,23,22,25)
    for dx,z in [(24,25),(42,23)]:
        bola('Ojo',dx,529,z,9,12,6)
        bola('Pupila',dx+2,530,z+5,4.7,7,3)
        bola('Peca',dx+3,527,z+8,2,2,1.3)
    for u in [-1,1]:
        tube('Azul',(34+u*5,518,4),(40+u*14,501,5),2,8)
        bola('Cuerno',40+u*14,501,5,4,4,4)
        for k in range(3):
            x=-32+k*28
            key='PieA' if (k+(u>0))%2 else 'PieB'
            tube(key,(x,543,u*12),(x-7,552,u*24),4,10)
            tube(key,(x-7,552,u*24),(x-3,565,u*25),3.7,10)
            bola(key,x,565,u*25,9,5,7)
    # Cajón reforzado con tirantes y pernos, 80 por 50.
    for i in range(5):box('Liston',5920+(i-2)*15,281,-18,14.8,46,54)
    for s in [-1,1]:
        box('Marco',5920+s*35,281,-17,10,50,62)
        box('Marco',5920,281+s*20,-17,70,10,62)
        tube('Nudo',(5891,281-s*14,15),(5949,281+s*14,15),3.7,10)
        for h in [262,300]:bola('Clavo',5920+s*35,h,16,3.8,3.8,2)
    # Tejas de barro con alero, repisas, soportes tallados y herrajes.
    for side in (-1,1):
        for k in range(9):
            x=4750+side*(12+k*22)
            y=1256+k*13.8
            for i in range(4):
                z=-352+54*i
                tube('Teja' if (k+i)%3 else 'Cobre',(x-side*14,y-9,z),(x+side*14,y+9,z),14,12)
                tube('Teja',(x-side*14,y-9,z),(x-side*14,y-9,z+54),12,12)
        x=4750+side*95
        box('Nogal',x,1521,-172,100,14,55)
        box('Cobre',x,1438,-173,99,15,51)
        for dx in [-36,36]:
            tube('Nogal',(x+dx,1550,-200),(x+dx,1520,-146),6)
        for k in range(7):
            bola('Salvia',x-39+k*13,1510,-149,13,R(8,19),12)
            if k%2:bola('Trigo',x-39+k*13,1491,-141,5,6,6)
        for y in [1503,1583]:
            box('PizarraAzul',4750+side*34,y,-174,26,7,6)
            bola('Trigo',4750+side*40,y,-169,3,3,3)
    # Conductos de cobre y ruedas dentadas adosados al taller.
    def cog(x,y,z,r):
        for k in range(16):
            a=k*pi/8;b=a+pi/8
            tube('Cobre',(x+r*cos(a),y+r*sin(a),z),(x+r*cos(b),y+r*sin(b),z),r*.127,10)
            bola('Oro',x+r*1.12*cos(a),y+r*1.12*sin(a),z,6,6,7)
            if k%4==0:tube('Bronce',(x,y,z),(x+r*cos(a),y+r*sin(a),z),5,8)
        bola('Oro',x,y,z+6,r*.25,r*.25,9)
    cog(4568,1547,-142,41)
    cog(4517,1512,-150,22)
    tube('Cobre',(4858,1336,-311),(4858,1205,-311),22)
    for y in [1208,1223,1284]:lathe('Bronce',4858,y,-311,[(0,28,28),(10,28,28)],20)
    # Contrafuertes de la galería del montacargas y vigas de madera.
    for x in [6610,6810]:
        for y in [306,1110]:
            box('PizarraAzul',x,y+19,-30,65,41,83)
            box('Cobre',x,y+2,-30,57,12,82)
        for y in range(370,1100,119):
            box('Nogal',x,y,-24,36,32,28)
            bola('Oro',x,y,29,5,5,3)
    for y in range(340,1070,119):
        box('Nogal',6710,y,-87,225,15,21)
        tube('Bronce',(6610,y,-87),(6710,y+65,-87),7)
        tube('Bronce',(6810,y,-87),(6710,y+65,-87),7)
    # Pilares de la caldera, raíces, faroles y geodas secundarias.
    for x,y in [(8060,522),(8860,230),(9760,-128),(10630,-489)]:
        for i in range(12):
            u=x+R(-89,89)
            z=R(-226,-174)
            h=R(29,109)
            lathe('PizarraAzul',u,y,z,[(-10,16,16),(h-5,12,12),(h,9,9)],6)
            lathe('Cobre',u,y,z,[(h-6,13,13),(h,11,11)],6)
    for cx in [15000,19000]:
        for dx in [-636,-405,366,624]:
            x=cx+dx
            for k in range(3):
                u=x+k*18
                for i in range(7):
                    def raiz(t):return (u+24*sin(k+t*.52),-166+t*(24+k*5),-179+14*sin(t*.4))
                    tube('Nogal',raiz(i),raiz(i+1),10-i,9)
                for i in [3,5,7]:
                    bola('Salvia' if cx==15000 else 'Mora',*raiz(i),15,7,11)
        for i in range(17):
            x=cx+R(-610,610)
            if x<cx-450:continue
            y=R(528,564)
            tube('Lino',(x,590,-141),(x+7,y,-143),5,10)
            lathe('Mora' if cx==19000 else 'Cobre',x+7,y,-143,[(-4,14,15),(1,23,22),(8,20,20),(18,8,7),(19,1,1)],16)
            for dx in [-8,6]:bola('Lino',x+7+dx,y-6,-125,3,3,2)
    for name,(verts,faces) in groups.items():
        if not verts:continue
        mesh=bpy.data.meshes.new(name+'45')
        mesh.from_pydata(verts,[],faces)
        bm=bmesh.new();bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
        bm.to_mesh(mesh);bm.free()
        for f in mesh.polygons:f.use_smooth=True
        mat=bpy.data.materials.new(name+'45')
        mat.use_nodes=True
        bs=next(n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
        bs.inputs[0].default_value=[(int(pal[name][i:i+2],16)/255)**2.2 for i in (0,2,4)]+[1]
        mesh.materials.append(mat)

        mesh.update()
        sc.collection.objects.link(bpy.data.objects.new(name+'45',mesh))
    bpy.data.libraries.write(str(fichero),{sc},fake_user=True)
    with bpy.context.temp_override(scene=sc,view_layer=sc.view_layers[0]):
        bpy.ops.export_scene.gltf(filepath=str(glb),use_active_scene=True,export_format='GLB',export_apply=False)


if __name__=="__main__":
    from pathlib import Path
    base=Path(__file__).resolve().parent
    crear(base/'Oficios.blend',base/'Oficios.glb')
