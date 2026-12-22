import bpy,math,random,bmesh
from math import sin,cos,pi,tan
from mathutils import Vector
def crear(fichero,glb):
    sc=bpy.data.scenes.new("M4 · Cimientos y abeja guardiana")
    R=random.Random(44).uniform
    pal={'Roca':'514664','Pizarra':'2b3857','Amatista':'9462db','Turquesa':'27c4b8','Luz':'ffcd5b','Bronce':'bd6b37','Oro':'ffc247','Nogal':'723823','Marfil':'ffedb2','Musgo':'75b34b','Agua':'5cefea','Sello':'a76475','Fondo':'15172f','Ala':'309398','Ojo':'fff9df','Pupila':'172138','Pata':'462841','Cuerno':'ec9931','Caparazon':'25415c'}
    pal.update({'SalaMar':'447084','SalaEco':'594974','SalaEstrato':'76545e','SalaVerdin':'9ed33d','SalaCalcita':'e59264','SalaMadera':'9e4729','SalaPilar':'dba578','SalaOro':'ffbf40','SalaCampana':'c36d2e'})
    pal.update({'Bosque':'225043','Cobre':'d56831','PizarraAzul':'384559','Teja':'ad4130','Trigo':'ffd578','Jade':'168c85','Azul':'253859','Lino':'ffe4a3','Mora':'6c4687','Salvia':'669848','PieA':'403144','PieB':'503047','Peca':'ffe1a5','Marco':'943d23','Nudo':'ffc358','Liston':'d88942','Clavo':'542d29'})
    pal.update({'Zocalo':'70434b','Basalto':'68435a','Esquisto':'a56153','Cantera':'e0aa68','Ocre':'cf8153','Violeta':'9368d3','Granate':'603d77','Carbon':'27182f','MielRoja':'ff8424','Esclera':'fff5d5','Alerta':'ed382e','AlaFria':'b6f5ff','AlaLejos':'81cefa'})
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
    # Cimiento hasta más allá del borde derecho de la cámara.
    def cota(x):return -489-340*min(1,max(0,(x-10720)/640))
    rows=[]
    for i in range(225):
        x=10980+8*i
        v=cota(x)
        t=max(0,min(1,(x-10980)/340))
        w=sin(x*.031)+.35*sin(x*.073)
        d=-190+193*t+8*w
        row=[(-455,-18),(-285,-8),(-86,4),(d-24,20),(d-13,42),(d,49+5*w),(d+5,73+6*w)]
        for k in range(1,21):
            y=76+42*k
            row.append((d-7+10*cos(x*.021+k*.4)+4*sin(k+x*.052),y+9*w+6*sin(x*.019+k)))
        row.extend([(-145,994),(-590,994),(-590,43)])
        rows.append([pt(x,v+dy,z) for z,dy in row])
    strip('Zocalo',rows,True)
    for k in range(24):
        x=11250+k*52
        y=cota(x)
        h=R(86,229)
        r=R(36,61)
        a=R(-.26,.26)
        phase=R(-1,1)
        def ring(t,s):
            return [pt(x+t*h*a+r*s*cos(b),y+42+t*h+8*sin(b+phase),6+r*.7*s*sin(b)) for b in [phase+i*pi/4 for i in range(8)]]
        strip('Basalto' if k%3 else 'Esquisto',[ring(t,s) for t,s in [(0,.46),(.055,.91),(.2,1),(.72,.87),(.98,.61),(1,.22)]],True)
    for i in range(74):
        x=R(11210,12360)
        rock('Ocre' if i%4==0 else 'Esquisto',x,cota(x)+R(49,75),R(12,40),R(9,24),R(7,22),R(12,23))
    for k in range(13):
        x=11473+k*40
        rock('Cantera',x,-822,-68,24,12,42,R(-4,4))
    # Nervaduras de la geoda, arcos y basas con molduras.
    for i in range(34):
        a=i*pi/17
        rock('Granate' if i%3 else 'Violeta',19166+277*cos(a),257+268*sin(a),-454,41,46,34)
    for dx in [-505,-181,181,505]:
        for h in [68,158,396,497]:
            r=66 if h in [68,497] else 46
            lathe('Cantera',15000+dx,626,-411,[(h-7,r,r),(h-3,r+5,r+5),(h+5,r+5,r+5),(h+9,r,r)],32)
    for cx in [15000,19000]:
        for dx,y in ([(-250,455),(60,302),(367,154)] if cx==15000 else [(312,458),(32,311),(-284,174)]):
            for i in range(4):
                u=cx+dx+R(-84,84)
                rock('Cantera' if cx==15000 else 'Violeta',u,y+34,-31,19,23,17,8)
    # Abeja guardiana orientada hacia la derecha.
    bola('Carbon',-8,570,0,29,20,19)
    for i in [-1,0,1]:
        dx=i*14
        r=math.sqrt(1-(dx/29)**2)
        strip('MielRoja',[[pt(-8+dx+e,570+20.8*r*cos(b),19.8*r*sin(b)) for b in [k*pi/14 for k in range(28)]] for e in [-4,0,4]],True)
    bola('MielRoja',16,566,0,20,20,18)
    for dx in [10,25]:
        bola('Esclera',dx,565,16,7,9,5)
        bola('Carbon',dx+2,565,20,3.8,5,2.6)
        bola('Esclera',dx+3,563,22,1.3,1.5,1.)
    for s in [-1,1]:
        tube('Carbon',(17+s*14,552,22),(17+s,560,22),2.7,10)
        tube('Carbon',(16+s*6,551,0),(14+s*14,535,0),1.8,8)
        bola('Alerta',14+s*14,535,0,4,4,4)
        for k in range(2):
            u=-15+k*17
            tube('Carbon',(u,582,s*6),(u+6,593,s*10),2.6,8)
            bola('Carbon',u+6,593,s*10,4,3,3)
    strip('Carbon',[[pt(x,570+r*cos(t),r*sin(t)) for t in [a*pi/7 for a in range(14)]] for x,r in [(-31,8),(-40,5),(-51,.3)]],True)
    for s in [-1,1]:
        bola('AlaFria' if s==1 else 'AlaLejos',-19 if s==1 else -6,536,s*9,13,22,4)
    for name,(verts,faces) in groups.items():
        if not verts:continue
        mesh=bpy.data.meshes.new(name+'46')
        mesh.from_pydata(verts,[],faces)
        bm=bmesh.new();bm.from_mesh(mesh)
        bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
        bm.to_mesh(mesh);bm.free()
        for f in mesh.polygons:f.use_smooth=True
        mat=bpy.data.materials.new(name+'46')
        mat.use_nodes=True
        bs=next(n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
        bs.inputs[0].default_value=[(int(pal[name][i:i+2],16)/255)**2.2 for i in (0,2,4)]+[1]
        mesh.materials.append(mat)

        mesh.update()
        sc.collection.objects.link(bpy.data.objects.new(name+'46',mesh))
    bpy.data.libraries.write(str(fichero),{sc},fake_user=True)
    with bpy.context.temp_override(scene=sc,view_layer=sc.view_layers[0]):
        bpy.ops.export_scene.gltf(filepath=str(glb),use_active_scene=True,export_format='GLB',export_apply=False)


if __name__=="__main__":
    from pathlib import Path
    base=Path(__file__).resolve().parent
    crear(base/'Atalaya.blend',base/'Atalaya.glb')
