import bpy,math,random
from math import sin,cos,pi,tan
from mathutils import Vector
tramos={'alta':[[6770,306],[7480,306],[7940,522],[8170,522],[8740,230],[8980,230],[9650,-128],[9870,-128],[10540,-489],[10720,-489],[11360,-829],[12300,-829]],'baja':[[6770,1110],[12300,1110]]}
def construir(fichero,glb):
    sc=bpy.data.scenes.new("A3-M4.3 · Caldera")
    sc.render.engine='CYCLES'
    rng=random.Random(42)
    R=rng.uniform
    pal={'Hierba':'88bd3d','Borde':'b1dc45','Senda':'fac578','Caliza':'be7852','Arcilla':'96523e','Roca':'766073','Pizarra':'554766','Gruta':'3e3554','Nieve':'eafffa','Hielo':'9bcfe3','Veta':'97f9e9','Pinos':'33846c','Brote':'56aa74','Madera':'9b4e2e','Tablon':'e39748','Trigo':'ffc85c','Cobre':'d76b34','Lago':'47c2ce','Cima':'80abb9','Falda':'618f9c','Teja':'e65732','Marfil':'ffdfa3','Luz':'ffbf49','Noria':'ae5a2c','Palas':'e89237','Aro':'ffce61','Cabina':'e5a041','Cable':'724238'}
    pal.update({'RioR1':'44b6bf','MusgoR1':'77b446'})
    pal.update({'Basalto':'504058','Ceniza':'856077','Lava':'ff5823','Fuego':'ffcc4a','Bronce':'bd6836','Oro':'ffbf45','Azul':'21536a','Turquesa':'2c9b9e','Vidrio':'66f9fa','Torre':'ffd995','Jamba':'903e30','Puerta':'374361','Aguja':'fff1a7','Crater':'824451','Fondo':'786488'})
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
        strip(name,[[pt(x+r*cos(a),y-h,z+d*sin(a)-d*sin(a)*0)[:2]+((570-y)/cos(pi/18)+z*tan(pi/18)+h,) for a in [2*pi*k/steps for k in range(steps)]] for h,r,d in profile],True)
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
    for i in range(76):
        x=R(7490,12200);y=path(tramos['alta'],x);z=R(-342,-245)
        for k in range(3):
            r=R(26,69);h=R(48,153)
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
    bpy.data.libraries.write(str(fichero),{sc},fake_user=True)
    with bpy.context.temp_override(scene=sc,view_layer=sc.view_layers[0]):
        bpy.ops.export_scene.gltf(filepath=str(glb),use_active_scene=True,export_format='GLB',export_apply=False)

if __name__ == "__main__":
    from pathlib import Path
    base=Path(__file__).resolve().parent
    construir(base/'Caldera.blend',base.parent/'Caldera.glb')
