import bpy, math, random
from math import sin,cos,pi,tan
def construir(fichero,glb):
    scene=bpy.data.scenes.new("A3-M3.6 · Bóveda del Colmenar R1")
    scene.render.engine='CYCLES'
    rng=random.Random(360)
    R=rng.uniform
    pal={'Fondo36':'504064','Boveda36':'97614f','Cobre36':'c88256','Raiz36':'82442f','Violeta36':'76516a','Pizarra36':'574766','Musgo36':'84ad43','Caliza36':'cc996d','Cristal36':'55ddee','Puntas36':'bbfff2','Ambar36':'ffb339','Tallo36':'e5ba94','Seta36':'6afcff','Polen36':'fff9c9'}
    pal.update({'Jade36':'52f6ce','Lila36':'bca3ff','Malva36':'b583ef','Laminas36':'ffdb9d','Seta36':'28baba','Tallo36':'eab579'})
    data={name:([],[],[]) for name in pal}
    def pt(x,y,z):
        return (x,-z,(570-y)/cos(pi/18)+z*tan(pi/18))
    def skin(name,rows,loop=True,caps=True):
        verts,faces,uv=data[name]
        start=len(verts);w=len(rows[0]);h=len(rows)
        for j,row in enumerate(rows):
            verts.extend(row)
            uv.extend([(i/w,1-j/(h-1)) for i in range(w)])
        for j in range(h-1):
            for i in range(w if loop else w-1):
                a=start+j*w+i;b=start+j*w+(i+1)%w
                faces.append((a,b,b+w,a+w))
        if caps:
            faces.extend([tuple(start+i for i in reversed(range(w))),tuple(start+(h-1)*w+i for i in range(w))])
    def ring(name,profile,n=14,rough=0):
        phase=R(0,6)
        rows=[]
        for x,y,z,a,b in profile:
            row=[]
            for i in range(n):
                u=2*pi*i/n
                k=1+rough*(.6*cos(3*u+phase)+.4*sin(5*u))
                row.append(pt(x+a*cos(u)*k,y+a*.28*rough*cos(2*u+phase),z+b*sin(u)*k))
            rows.append(row)
        skin(name,rows)
    def stone(name,x,y,z,w,h,d,lean=0):
        ring(name,[(x+lean*t,y+h*t,z,w*s,d*s) for t,s in [(-1,.38),(-.92,.74),(-.62,.94),(-.2,1),(.48,.97),(.85,.76),(1,.39)]],16,.14)
    def floor(x):return 765-44*max(0,min(1,(x-1460)/290))
    def roof(x):return 638-130*sin(pi*max(0,min(1,(x-1250)/852)))+16*sin(x*.016)
    # Borde compartido con el anillo 22 de Terraza2. La superficie desciende
    # más deprisa que la cara inferior original y queda debajo de ella.
    rows=[]
    n=int((2380-1250)/3)
    for i in range(n+1):
        x=1250+1130*i/n
        edge=sin(x*.018)+.42*cos(x*.055)
        z=-103+12*edge
        y=roof(x)
        top=425-198*(.5-.5*cos(pi*min(1,(x-1250)/650)))
        dx=-(max(0,1-i/32)**2)*min(22,max(0,y-top-24)*.33) if i<32 else 0
        row=[pt(x+dx,y,z)]
        room=max(0,min(1,(floor(x)-y-67)/85))
        for j in range(1,41):
            t=j/40
            dep=z+(-535-z)*t
            fold=.5+.5*cos(.052*x+1.6*sin(.022*x)+4*t)
            rib=(.5+.5*cos(.111*x+1.4*cos(.052*x)+5*t))**3
            ridge=(7+10*fold+6*rib)*sin(pi*t)**.63
            # Las puntas minerales son parte de la misma retícula.
            teeth=0
            for k,c in enumerate([1300,1364,1418,1542,1573,1785,1811,1865,1995,2187,2250]):
                r=((x-c)/(9+3*(k%3)))**2+((t-.18-.07*(k%4))/.087)**2
                teeth+=(18+11*(k%4))/(1+2.6*r)**1.68
            yy=y+22*(1-(1-t)**5)+room*(ridge+teeth*min(1,12*t))
            row.append(pt(x+dx,yy,dep))
        for j in range(1,26):
            t=j/25
            row.append(pt(x+dx,y+22+(820-y-22)*t,-535-106*sin(pi*t)+sin(pi*t)*(18*sin(x*.034+t*8)+9*cos(x*.088))))
        rows.append(row)
    skin('Fondo36',rows,False,False)
    # Afloramientos bajos detrás del sendero, sin ocupar el espacio del techo.
    for i in range(16):
        x=1288+i*65
        h=min(R(31,83),max(19,(floor(x)-roof(x)-58)*.44))
        stone('Pizarra36' if i%2 else 'Violeta36',x,floor(x)-9,-412,42,h,65,R(-9,9))
    # Repisa con cubierta vegetal, superficie a la cota 642 del juego.
    ring('Boveda36',[(1718,y,-84,a,b) for y,a,b in [(638,100,54),(651,115,68),(668,112,65),(695,84,66),(751,102,77)]],36,.046)
    ring('Musgo36',[(1718,y,-80,a,b) for y,a,b in [(639,103,63),(642,114,74),(650,116,75),(658,101,67)]],36,.035)
    for i in range(16):
        x=1619+13*i
        stone('Musgo36',x,650,-19,10,R(6,16),9)
    # Geodas abiertas. Cada prisma tiene seis caras anchas, biseles estrechos
    # y una terminación oblicua orientada hacia el exterior del grupo.
    for k,x in enumerate([1300,1456,1573,1797,1998,2192]):
        y=floor(x)-18
        z=-172+R(-15,15)
        stone('Pizarra36',x,y+6,z,57,20,38)
        for j,(dx,dz,hh,w) in enumerate([(0,-13,110,15),(-25,0,73,11),(24,1,79,12),(-10,19,49,9),(12,23,39,7),(-42,10,31,6),(41,13,35,6)]):
            h=hh*R(.79,1.1)
            lean=dx*R(.55,.91)+R(-5,5)
            a0=R(0,1)
            rows=[]
            for t,r in [(0,.72),(.14,.96),(.69,1),(.74,.97),(.93,.31),(1,.015)]:
                row=[]
                for l in range(6):
                    for da in [-.044,.044]:
                        a=l*pi/3+a0+da
                        elev=t+.069*sin(a+a0)*sin(pi*t)
                        row.append(pt(x+dx+lean*elev+w*r*cos(a),y+9-h*elev,z+dz+dz*.41*t+w*r*sin(a)))
                rows.append(row)
            skin(['Cristal36','Jade36','Lila36'][(j+k)%3],rows)
        for j in range(9):
            stone('Musgo36',x-40+j*10,y+R(-3,4),z+30,8,R(4,8),8)
    # Sombreros asimétricos con labio opalino, láminas radiales y pie curvo.
    for k,x in enumerate([1355,1519,1850,1926,2129]):
        for j,(dx,dz,scale) in enumerate([(0,-9,1),(-27,4,.54),(25,10,.42)]):
            px=x+dx
            z=-87+dz
            y=floor(px)-9
            h=R(43,63)*scale
            r=R(24,31)*scale
            lean=R(-8,8)*scale+dx*.22
            tilt=R(-.26,.26)
            phase=R(0,6)
            def stalk(t):
                return px+lean*t+sin(t*pi)*5*scale,y-t*h,z+4*t
            ring('Tallo36',[(*stalk(t),r*b,r*b*.9) for t,b in [(0,.43),(.15,.39),(.35,.25),(.66,.19),(.81,.22),(.94,.31),(1,.34)]],18)
            ring('Laminas36',[(*stalk(t),r*b,r*b) for t,b in [(.69,.26),(.73,.38),(.77,.32),(.82,.21)]],18)
            cx,cy,cz=stalk(1)
            def cap(a,rho,dy):
                rad=r*rho*(1+.048*sin(3*a+phase)+.029*cos(5*a))
                return pt(cx+rad*cos(a),cy+dy*r+rad*(tilt*cos(a)+.045*sin(4*a+phase)-.12*sin(a)),cz+rad*sin(a))
            def layer(name,profile):
                skin(name,[[cap(2*pi*i/48,b,t) for i in range(48)] for b,t in profile],True,False)
            layer('Seta36' if k%2==0 else 'Malva36',[(.001,-.84),(.22,-.81),(.45,-.72),(.67,-.56),(.83,-.37),(.96,-.17),(1,-.065)])
            layer('Puntas36',[(1,-.065),(1.014,-.02),(1,.033),(.95,.055)])
            layer('Laminas36',[(.95,.055),(.72,.023),(.42,-.038),(.18,-.07),(.01,-.072)])
            for l in range(22):
                a=l*2*pi/22
                skin('Tallo36',[[cap(a+da,b,t+rise) for da,rise in [(-.044,0),(0,.047),(.044,0)]] for b,t in [(.94,.055),(.72,.023),(.42,-.038),(.22,-.067)]],False,False)
            for l in range(10):
                a=phase+l*2.4
                b=[.22,.45,.67,.83][l%4]
                t=[-.81,-.72,-.56,-.37][l%4]
                xx,negz,height=cap(a,b,t)
                d=R(.042,.104)*r
                stone('Polen36',xx,570-(height+negz*tan(pi/18))*cos(pi/18),-negz,d,d*.61,d)
    for x in [1480,1930]:
        for y,r in [(577,15),(620,12)]:
            ring('Ambar36',[(x,y+t,-65,r*k,r*k) for t,k in [(-5,.61),(-2,1),(3,.99),(5,.65)]],12)
        for sign in [-1,1]:
            ring('Raiz36',[(x+sign*dx,y,-60,2,2) for dx,y in [(9,578),(15,590),(15,606),(9,620)]],8)
    for name,(verts,faces,uv) in data.items():
        if not verts:continue
        mesh=bpy.data.meshes.new(name)
        mesh.from_pydata(verts,[],faces)
        layer=mesh.uv_layers.new(name='Relieve')
        for loop in mesh.loops:layer.data[loop.index].uv=uv[loop.vertex_index]
        for face in mesh.polygons:face.use_smooth=name not in ('Cristal36','Jade36','Lila36')
        color=pal[name]
        mat=bpy.data.materials.new(name)
        mat.use_nodes=True
        bs=next(n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
        bs.inputs[0].default_value=[(int(color[k:k+2],16)/255)**2.2 for k in (0,2,4)]+[1]
        mesh.materials.append(mat)
        mesh.update()
        obj=bpy.data.objects.new(name,mesh)
        scene.collection.objects.link(obj)
    bpy.data.libraries.write(str(fichero),{scene},fake_user=True)
    with bpy.context.temp_override(scene=scene,view_layer=scene.view_layers[0]):
        bpy.ops.export_scene.gltf(filepath=str(glb),use_active_scene=True,export_format='GLB',export_apply=False)


from pathlib import Path
base=Path(__file__).resolve().parent
construir(base/'GrutaR1.blend',base.parent/'GrutaR1.glb')
