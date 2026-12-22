import bpy,math,random
from math import sin,cos,pi,tan
from mathutils import Vector
tramos={'alta':[[6770,306],[7480,306],[7940,522],[8170,522],[8740,230],[8980,230],[9650,-128],[9870,-128],[10540,-489],[10720,-489],[11360,-829],[12300,-829]],'baja':[[6770,1110],[12300,1110]]}
def construir(fichero,glb):
    sc=bpy.data.scenes.new("A3-M4.3 · Caldera R1")
    sc.render.engine='CYCLES'
    rng=random.Random(42)
    R=rng.uniform
    pal={'Hierba':'88bd3d','Borde':'b1dc45','Senda':'fac578','Caliza':'be7852','Arcilla':'96523e','Roca':'766073','Pizarra':'554766','Gruta':'3e3554','Nieve':'eafffa','Hielo':'9bcfe3','Veta':'97f9e9','Pinos':'33846c','Brote':'56aa74','Madera':'9b4e2e','Tablon':'e39748','Trigo':'ffc85c','Cobre':'d76b34','Lago':'47c2ce','Cima':'80abb9','Falda':'618f9c','Teja':'e65732','Marfil':'ffdfa3','Luz':'ffbf49','Noria':'ae5a2c','Palas':'e89237','Aro':'ffce61','Cabina':'e5a041','Cable':'724238'}
    pal.update({'RioR1':'44b6bf','MusgoR1':'77b446'})
    pal.update({'Basalto':'504058','Ceniza':'856077','Lava':'ff5823','Fuego':'ffcc4a','Bronce':'bd6836','Oro':'ffbf45','Azul':'21536a','Turquesa':'2c9b9e','Vidrio':'66f9fa','Torre':'ffd995','Jamba':'903e30','Puerta':'374361','Aguja':'fff1a7','Crater':'824451','Fondo':'786488'})
    pal.update({'Lejos':'645676','Caliza':'ffe2ae','PiedraLuz':'b27365','Espuma':'affff4'})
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
    colors=['579d35','89c538','a9d943','ffcf75','f5b961','b8e539','8cce32','77b535','539032','904827','cd8548','ba7040','985035','6f3927']
    colors+=['add4e9','d7edf7','f5feff','e4f0e2','c8dfe1','ffffff','dbecf9','b2d8ec','81aacc','5a6f93','918095','676382','525372','3c405d']
    colors+=['49536d','648579','879752','edb473','c08560','a9c754','87ae49','6f893e','536d3c','623938','ac6c56','955954','734857','49364a']
    materials=[]
    for i,h in enumerate(colors):
        m=bpy.data.materials.new('Colina%02d'%i)
        m.use_nodes=True
        bs=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
        bs.inputs[0].default_value=[((int(h[j:j+2],16)/255+.055)/1.055)**2.4 for j in (0,2,4)]+[1]
        bs.inputs[2].default_value=.77
        materials.append(m)
    def ease(t):
        t=max(0,min(1,t))
        return t*t*(3-2*t)
    # Sección continua desde la senda superior hasta el fondo de la bóveda.
    verts=[];faces=[];uv=[]
    for i in range(1530,2764):
        x=1250+i*4
        low=path(tramos['baja'],x)
        y=425-198*(.5-.5*cos(pi*min(1,(x-1250)/650))) if x<2230 else path(tramos['alta'],x)
        lake=ease((x-5580)/164)*ease((6560-x)/164)
        top=y+lake*180
        roof0=638-130*sin(pi*min(1,(x-1250)/852))+16*sin(x*.016)
        opening=ease((x-1930)/510)
        chamber=85*ease((x-3410)/220)*ease((4300-x)/220)+65*ease((x-5030)/240)*ease((5720-x)/220)
        bottom=780*ease((x-7370)/650)+(1-opening)*roof0+opening*(low-356-chamber+21*sin(.015*x)+13*cos(.045*x))
        h=bottom-top
        edge=sin(.018*x)+.42*cos(.055*x)
        z=-25+12*edge-117*lake
        sway=sin(x*.009)+.45*sin(x*.021)
        line=-137+14*sway-117*lake
        w=43+5*sin(x*.023)
        bulge=(.5+.5*cos(.102*x+.45*sin(.039*x)+.67*sin(.057*x)))**.34
        lip=33+12*bulge+2.3*sin(x*.046)
        row=[(-372-117*lake,-35+4*edge),(-257-117*lake,-30+3*edge),(line-w-10,-19+2*sway),(line-w,-13+1.6*sway),(line-w+9,-11+sway),(line+w-9,-.6+sway),(line+w,1+sway),(z-30,1+2*edge),(z-12,4),(z+3,10),(z+9+4*bulge,lip*.53),(z+10+7*bulge,lip*.74),(z+7+4*bulge,lip*.92),(z-3,lip),(z-17,lip-3),(z-30,lip-10),(z-33,lip+4)]
        for j in range(1,23):
            t=j/22
            wave=sin(pi*t)
            dy=lip+4+(h-lip-19)*t+wave*min(1,h/420)*(12*sin(.021*x+t*4)+13*cos(.008*x-t*8))
            relief=15*sin(.022*x+dy*.01)+7*cos(.063*x)+6*sin(.048*dy+.018*x)
            row.append((z-33-18*t+relief*wave,dy))
        row.extend([(z-59,h-5),(z-76,h),(z-103,h+6)])
        for j in range(1,20):
            t=j/19
            arch=sin(pi*t)
            ribs=9+9*sin(x*.056+3*t)+6*cos(x*.016)
            teeth=(.5+.5*cos(x*.054+sin(x*.018)))**10*54*math.exp(-((t-.36)/.15)**2)
            row.append(((z-103)*(1-t)-556*t,h+6+arch*(ribs+teeth)+19*t))
        for j in range(1,16):
            t=j/15
            row.append((-556-95*sin(pi*t)+sin(pi*t)*(27*sin(x*.023+t*7)+9*cos(x*.07)),h+25+t*(low+227-bottom-25)))
        k=len(verts);count=len(row)
        for j,(depth,dy) in enumerate(row):
            a=-ease(1-i/23)*min(22,max(0,dy-24)*.33)
            verts.append(pt(x+a,top+dy,depth))
            uv.append(((i-1530)/1233,1-j/80))
            if i>1530 and j:
                b=k+j
                faces.append((b-count-1,b-1,b,b-count))
    mesh=bpy.data.meshes.new('BovedaR2')
    mesh.from_pydata(verts,[],faces)
    layer=mesh.uv_layers.new(name='Seccion')
    for loop in mesh.loops:layer.data[loop.index].uv=uv[loop.vertex_index]
    for f in mesh.polygons:f.use_smooth=True
    mesh.materials.append(materials[10])
    mesh.update()
    sc.collection.objects.link(bpy.data.objects.new('BovedaR2',mesh))
    def lathe(name,x,y,z,profile,steps=48):
        strip(name,[[pt(x+r*cos(a),y-h,z+d*sin(a))[:2]+((570-y)/cos(pi/18)+z*tan(pi/18)+h,) for a in [2*pi*k/steps for k in range(steps)]] for h,r,d in profile],True)
    def tube(name,p,q,r,steps=20):
        u,v=Vector(pt(*p)),Vector(pt(*q))
        axis=(v-u).normalized()
        a=axis.cross(Vector((0,1,0))).normalized()
        b=axis.cross(a)
        strip(name,[[tuple(o+r*m*(cos(t)*a+sin(t)*b)) for t in [k*2*pi/steps for k in range(steps)]] for o,m in [(u,.87),(u+axis*2,1),(v-axis*2,1),(v,.87)]],True)
    # Conos lejanos y caldera de laderas acanaladas.
    for cx,cy,z,w,h in [(8210,-255,-1740,1280,1490),(11190,-1010,-1720,1570,1740),(9460,-790,-1070,1410,1910)]:
        def slope(a,t,extra=0):
            r=w*(.125+.86*t**1.48)*(1+.046*cos(11*a)+.035*sin(a*17+t*4)+.02*sin(a*29))+extra
            return pt(cx+r*cos(a),cy+h*t+13*sin(9*a)+11*cos(5*a),z+.29*r*sin(a))
        strip('Crater' if cx==9460 else 'Fondo',[[slope(k*pi/96,t/36) for k in range(192)] for t in range(37)],True)
        if cx==9460:
            lathe('Lava',cx,cy,z,[(-22,188,51),(9,178,41),(13,148,37),(14,1,1)])
            for j in range(12):
                a=.22+j*.241
                strip('Lava',[[slope(a+.055*sin(i*.27+j)+s*.062/(1+i*.12),i/48,12) for s in [-1,0,1]] for i in range(22+j%5*5)])
    for i in range(38):
        x=R(7490,12200);y=path(tramos['alta'],x);z=R(-342,-245)
        for k in range(3):
            r=R(26,69);h=R(35,97)
            rock('Basalto' if k!=1 else 'Ceniza',x+45*k,y-18,z,r,h,r,R(-28,28))
    # Calderas termales con anillos concéntricos.
    for x,y in [(8060,522),(8860,230),(9760,-128),(10630,-489)]:
        for i in range(13):
            a=2*pi*i/13
            rock('Ceniza' if i%3 else 'Basalto',x+93*cos(a),y-6,-99+59*sin(a),29,R(12,26),23)
        lathe('Vidrio',x,y,-96,[(4,78,52),(12,76,48),(15,1,1)])
    # Cañón con aros y ruedas de bronce.
    def gun(x,y,d):
        def at(t):return (x+t*d*.63,y-61-t*.78,-94)
        tube('Azul',at(-28),at(128),47)
        for t in [-24,14,92,124]:tube('Oro',at(t-7),at(t+7),52)
        tube('Basalto',at(131),at(134),38)
        for dx in [-39,39]:
            rock('Jamba',x+dx,y-32,-42,35,35,14)
            rock('Oro',x+dx,y-32,-24,14,14,9)
    gun(7240,306,1)
    gun(10810,path(tramos['alta'],10810),-1)
    # Observatorio cilíndrico, cúpula estriada, lucarnas y telescopio.
    x,y,z=11710,-829,-222
    lathe('Torre',x,y,z,[(-32,236,163),(5,236,163),(21,220,149),(252,220,149),(266,228,154)])
    for h in [8,223,262,282]:
        lathe('Bronce',x,y,z,[(h-10,225,155),(h-5,241,165),(h+7,241,165),(h+12,223,154)])
    lathe('Turquesa',x,y,z,[(281+199*sin(t),232*cos(t),161*cos(t)) for t in [j*pi/48 for j in range(25)]])
    for j in range(13):
        a=pi*j/12
        def rib(t):return (x+234*cos(a)*cos(t),y-276-198*sin(t)+29*sin(a)*cos(t),z+163*sin(a)*cos(t))
        for i in range(12):tube('Oro',rib(i*pi/24),rib((i+1)*pi/24),4,8)
    for dx in [-169,-114,114,169]:
        dz=z+149*math.sqrt(1-(dx/220)**2)
        box('Jamba',x+dx,y-117,dz+8,43,105,24)
        box('Fuego',x+dx,y-117,dz+24,33,90,10)
        box('Bronce',x+dx,y-119,dz+32,42,7,9)
    box('Jamba',x,y-87,-56,178,194,41)
    box('Puerta',x,y-86,-28,152,175,18)
    for dx in [-87,87]:box('Oro',x+dx,y-96,-20,12,199,21)
    for dx in range(-90,91,30):rock('Oro',x+dx,y-204,-19,8,8,6)
    def scope(t):return (x+85+t*.84,y-374-t*.54,-117)
    tube('Azul',scope(-48),scope(208),46)
    for t in [0,97,190]:tube('Oro',scope(t-9),scope(t+10),53)
    tube('Vidrio',scope(209),scope(213),40)
    for i in range(16):
        a=2*pi*i/16
        rock('Aguja',x+66*cos(a),y-255+66*sin(a),-27,6,6,5)
    # Basaltos de enfriamiento, fracturas, terrazas minerales y agujas lejanas.
    for cx in [7570,7820,8420,8690,9130,9490,9980,10240,11140,11990,12200]:
        for k in range(-4,5):
            u=cx+k*R(29,43)
            v=path(tramos['alta'],u)
            depth=R(-353,-261)
            h=(1-abs(k)*.17)*R(124,345)
            r=R(25,49)
            lean=R(-.2,.18)
            phase=R(0,1)
            def col(t,s):
                return [pt(u+lean*h*t+r*s*cos(a),v+22-h*t+9*sin(a+phase),depth+r*s*sin(a)) for a in [phase+i*pi/3 for i in range(6)]]
            strip('Basalto' if k%3 else 'Ceniza',[col(t,s) for t,s in [(0,1.14),(.52,1),(.94,.97),(.99,.88),(1,.67)]],True)
            strip('PiedraLuz',[col(.992,.89),col(1.01,.70),col(1.015,.01)],True)
    for i in range(46):
        u=R(7480,12230)
        v=path(tramos['alta'],u)
        h=R(160,545)
        rock('Lejos',u,v+50,-795,R(91,273),h,128,R(-75,75))
    # Piedra desmenuzada y pequeñas flores junto al sendero.
    for i in range(265):
        u=R(7430,12160)
        v=path(tramos['alta'],u)
        if min(abs(u-g) for g in [8060,8860,9760,10630,10810,11710])<120:continue
        r=R(3,14)
        rock('Ceniza' if i%3 else 'PiedraLuz',u,v-1,-57,r,r*.75,r*.85)
    for cx,cy in [(8060,522),(8860,230),(9760,-128),(10630,-489)]:
        for j in range(2):
            ring=[]
            for i in range(61):
                a=i*pi/30
                r=77+j*32+4*sin(5*a)+2*cos(9*a)
                ring.append([pt(cx+(r+dr)*cos(a),cy-7-dy,-101+(r+dr)*.58*sin(a)) for dr,dy in [(-8,0),(-6,7),(0,10),(6,7),(9,0)]])
            strip('Espuma' if j==0 else 'Caliza',ring)
        for k in range(9):
            u=cx+R(-84,84)
            rock('Turquesa',u,cy-22,-172,14,R(16,54),14,R(-12,12))
    # Trenes de ruedas, remaches y empuñaduras.
    for u,d in [(7240,1),(10810,-1)]:
        v=path(tramos['alta'],u)
        box('Jamba',u,v-46,-70,147,31,76)
        for dx in [-39,39]:
            for i in range(8):
                a=i*pi/4
                tube('Bronce',(u+dx,v-32,-23),(u+dx+29*cos(a),v-32+29*sin(a),-23),3,8)
                rock('Oro',u+dx+28*cos(a),v-32+28*sin(a),-20,3,3,3)
        tube('Bronce',(u-26*d,v-59,-94),(u-65*d,v-93,-94),7)
        rock('Fuego',u-65*d,v-93,-94,12,12,12)
    # Fachada curva de piedra labrada con zócalo de doble moldura.
    for i in range(3):
        lathe('Caliza' if i==1 else 'Bronce',x,y,z,[(i*10-5,249-i*6,181-i*5),(i*10+3,250-i*6,182-i*5),(i*10+7,245-i*6,177-i*5)])
    for dx in [-206,-143,143,206]:
        zz=z+149*math.sqrt(1-(dx/220)**2)+17
        lathe('Caliza',x+dx,y,zz,[(9,18,18),(33,19,19),(45,12,12),(185,11,11),(197,16,16),(213,20,20)],16)
        for h in [42,188]:
            lathe('Oro',x+dx,y,zz,[(h,14,14),(h+6,15,15)],16)
    for dx in [-169,-114,114,169]:
        zz=z+149*math.sqrt(1-(dx/220)**2)
        rock('Jamba',x+dx,y-167,zz+7,22,25,11)
        rock('Fuego',x+dx,y-166,zz+20,16,18,7)
        box('Bronce',x+dx,y-132,zz+32,5,106,7)
        box('Caliza',x+dx,y-61,zz+23,48,13,38)
    # Reloj astronómico, marquesina y perforaciones de la galería.
    for h,r in [(236,246),(274,252),(301,232)]:
        lathe('Oro',x,y,z,[(h-4,r-6,165),(h,r,172),(h+6,r,172),(h+10,r-6,165)])
    for i in range(29):
        a=pi*i/28
        u=x+240*cos(a)
        zz=z+171*sin(a)
        lathe('Azul',u,y,zz,[(227,5,5),(279,4,4)],10)
        rock('Oro',u,y-257+30*sin(a),zz,7,7,7)
    for name,r,zz in [('Bronce',64,-40),('Oro',58,-32),('Azul',52,-22)]:
        rock(name,x,y-256,zz,r,r,11)
    for i in range(12):
        a=i*pi/6
        rock('Aguja',x+43*cos(a),y-256+43*sin(a),-8,3,3,3)
    for a,l in [(-.98,36),(-2.87,26)]:
        tube('Oro',(x,y-256,-4),(x+l*cos(a),y-256+l*sin(a),-4),3)
    rock('Fuego',x,y-256,0,8,8,6)
    for dx in [-1,1]:
        box('Caliza',x+dx*90,y-91,-32,23,183,36)
        for h in [12,171]:
            box('Oro',x+dx*90,y-h,-27,34,17,40)
    box('Azul',x,y-82,-49,151,171,20)
    for i in range(9):
        box('Puerta',x-66+i*16.5,y-84,-16,14,162,9)
    for h in [18,141]:
        box('Puerta',x,y-h,-8,148,9,10)
    lathe('Bronce',x,y,z,[(467,58,50),(483,47,38),(495,35,29),(502,32,28)])
    rock('Oro',x,y-517,z,22,26,22)
    tube('Oro',(x,y-516,z),(x,y-583,z),4)
    for j in range(8):
        a=j*pi/4
        tube('Oro',(x,y-568,z),(x+31*cos(a),y-568+31*sin(a),z),4)
    for t in [36,47,159,169,215]:
        tube('Bronce',scope(t),scope(t+5),48 if t<200 else 44)
    tube('Vidrio',scope(220),scope(223),38)
    for name,(verts,faces) in groups.items():
        if not verts:continue
        mesh=bpy.data.meshes.new(name+'43')
        mesh.from_pydata(verts,[],faces)
        for f in mesh.polygons:f.use_smooth=True
        c=pal[name]
        mat=bpy.data.materials.new(name+'43')
        mat.use_nodes=True
        bs=next(n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
        bs.inputs[0].default_value=[(int(c[i:i+2],16)/255)**2.2 for i in (0,2,4)]+[1]
        mesh.materials.append(mat)
        mesh.update()
        obj=bpy.data.objects.new(name+'43',mesh)
        sc.collection.objects.link(obj)
        if name in ['Noria','Aro','Palas']:obj.location=pt(6000,198,-261)
    # Oclusión de contacto por vértice, trazada en el espacio de la escena.
    from mathutils.bvhtree import BVHTree
    import bmesh
    points=[];polys=[]
    for ob in sc.objects:
        me=ob.data
        if not ob.name.startswith(('Boveda','Fondo','Crater','Lava','Lejos')):
            bm=bmesh.new()
            bm.from_mesh(me)
            bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
            bm.to_mesh(me)
            bm.free()
        start=len(points)
        points.extend(v.co.copy() for v in me.vertices)
        polys.extend(tuple(start+i for i in f.vertices) for f in me.polygons)
    tree=BVHTree.FromPolygons(points,polys)
    rays=[Vector((cos(i*2.4)*math.sqrt(1-t*t),sin(i*2.4)*math.sqrt(1-t*t),t)) for i in range(20) for t in [(i+.5)/10-1]]
    for ob in sc.objects:
        if ob.name.startswith(('Fondo','Crater','Lava','Lejos')):continue
        me=ob.data
        ao=me.color_attributes.new(name='Contacto',type='FLOAT_COLOR',domain='POINT')
        for v in me.vertices:
            shade=0.
            if not ob.name.startswith('Boveda') or v.index%76<18:
                n=v.normal
                origin=v.co+n*1.1
                for d in rays:
                    weight=d.dot(n)
                    if weight<.06:continue
                    dist=tree.ray_cast(origin,d,110.)[3]
                    if dist is not None:shade+=weight*(1-dist/110.)
            f=max(.36,1.-shade*.146)
            ao.data[v.index].color=(f,f,f,1.)
        me.update()
    bpy.data.libraries.write(str(fichero),{sc},fake_user=True)
    with bpy.context.temp_override(scene=sc,view_layer=sc.view_layers[0]):
        bpy.ops.export_scene.gltf(filepath=str(glb),use_active_scene=True,export_format='GLB',export_apply=False)

if __name__ == "__main__":
    from pathlib import Path
    base=Path(__file__).resolve().parent
    construir(base/'CalderaR1.blend',base.parent/'CalderaR1.glb')


