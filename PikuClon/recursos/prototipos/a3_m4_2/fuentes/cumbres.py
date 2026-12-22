import bpy,math,random
from math import sin,cos,pi,tan
from mathutils import Vector
tramos={"alta":[[2230,227],[2410,227],[2820,4],[2960,4],[3450,-283],[3600,-283],[3890,-446],[4050,-446],[4560,-159],[4700,-159],[5180,119],[5330,119],[5690,306],[6770,306]],"baja":[[2308,721],[2450,721],[3040,1045],[3190,1045],[3750,1340],[3970,1340],[4510,1610],[4990,1610],[5480,1350],[5700,1350],[6140,1110],[6770,1110]],"repisas":[[3190,-316,176],[3355,-469,194],[3540,-607,174],[3745,-742,215],[3980,-851,274],[4200,-696,167],[4370,-511,155],[4550,-344,174],[3680,1120,195],[3900,985,216],[4130,1100,190],[5240,1207,163],[5430,1074,177]]}
def construir(fichero,glb):
    sc=bpy.data.scenes.new("A3-M4.2 · Las cumbres y el lago")
    sc.render.engine='CYCLES'
    rng=random.Random(42)
    R=rng.uniform
    pal={'Hierba':'88bd3d','Borde':'b1dc45','Senda':'fac578','Caliza':'be7852','Arcilla':'96523e','Roca':'766073','Pizarra':'554766','Gruta':'3e3554','Nieve':'eafffa','Hielo':'9bcfe3','Veta':'97f9e9','Pinos':'33846c','Brote':'56aa74','Madera':'9b4e2e','Tablon':'e39748','Trigo':'ffc85c','Cobre':'d76b34','Lago':'47c2ce','Cima':'80abb9','Falda':'618f9c','Teja':'e65732','Marfil':'ffdfa3','Luz':'ffbf49','Noria':'ae5a2c','Palas':'e89237','Aro':'ffce61','Cabina':'e5a041','Cable':'724238'}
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
    def land(start,end,lower):
        rows=[]
        for i in range(1+round((end-start)/6)):
            x=start+(end-start)*i/round((end-start)/6)
            y=path(tramos['baja' if lower else 'alta'],x)
            bottom=2200 if lower else path(tramos['baja'],x)-364+24*sin(x*.013)
            h=bottom-y
            m=sin(x*.024)+.49*cos(x*.055)
            lip=(60 if lower else -30)+10*m
            rows.append([pt(x,y+dy,z) for z,dy in [(-304,-31),(-199,-19+m),(-146,-14),(-82,-7),(lip-39,1),(lip-8,3),(lip+5,13),(lip+8,29+4*m),(lip,43+6*m),(lip-9,51+6*m),(lip-12,h*.26+7*m),(lip-21,h*.49+18*m),(lip-13,h*.65+16*m),(lip-29,h*.87),(lip-52,h-15),(lip-95,h),(-335,h+18)]])
        layers=['Hierba','Borde','Senda','Senda','Borde','Hierba','Hierba','Hierba','Caliza','Arcilla','Caliza','Arcilla','Roca','Pizarra','Roca','Pizarra']
        for j,c in enumerate(layers):
            for a,b in zip(rows,rows[1:]):
                x=a[0][0]
                name=c
                if lower:name=['Pizarra','Roca','Caliza','Caliza','Trigo','Roca','Roca','Pizarra','Arcilla','Pizarra','Roca','Pizarra','Gruta','Pizarra','Gruta','Gruta'][j]
                elif 3340+36*sin(x*.04)<x<4540+23*cos(x*.03) and j<10:name='Nieve' if j<7 else 'Hielo'
                v,f=groups[name];k=len(v)
                v.extend([a[j],b[j],b[j+1],a[j+1]]);f.append((k,k+1,k+2,k+3))
    land(2377,5710,False);land(6440,6920,False);land(2377,6920,True)
    # Galería profunda con contrafuertes y menas.
    rows=[]
    for i in range(458):
        x=2300+10*i;y=path(tramos['baja'],x)
        rows.append([pt(x,y+dy,z+23*sin(.026*x+dy*.01)) for dy,z in [(-675,-490),(-376,-359),(-315,-455),(-252,-605),(-120,-660),(70,-421),(700,-413)]])
    strip('Gruta',rows)
    for x in range(2400,6900,92):
        y=path(tramos['baja'],x)
        rock('Pizarra',x,y-38,-326,76,R(60,134),70,R(-19,19))
        rock('Roca',x,y-358,-251,68,R(32,94),87)
        if x%4==0 and rng.random()<.42:
            for j in range(4):
                rock('Veta',x+18*j,y-27,-130,9,R(32,76),11,(j-2)*9)
    for x,y,w in tramos['repisas']:
        rock('Roca',x,y+41,-108,w*.49,44,101)
        box('Nieve' if y<0 else 'Caliza',x,y+7,-96,w,19,159)
        for j in range(6):rock('Hielo' if y<0 else 'Pizarra',x-w*.37+j*w*.15,y+20,-28,16,R(7,18),13)
    for cx,w,h in [(2730,510,710),(3620,606,1020),(4110,530,950),(4920,586,763),(5590,390,525),(6330,780,508),(7060,450,670)]:
        for i in range(3):
            x=cx+R(-165,165);y=path(tramos['alta'],cx)+428
            z=-1310+i*147
            def cone(t,r):
                return [pt(x+t*99+w*r*cos(a),y-h*t+14*sin(a*3),z+229*r*sin(a)) for a in [j*pi/12 for j in range(24)]]
            strip('Cima' if i==0 else 'Falda',[cone(t,r) for t,r in [(1,.04),(.89,.18),(.65,.39),(.42,.64),(0,1)]],True)
            strip('Nieve',[cone(t,r) for t,r in [(1.025,.01),(1,.071),(.88,.211),(.8,.299)]],True)
    for x in range(2480,6750,89):
        if 5560<x<6500:continue
        y=path(tramos['alta'],x)-15;h=R(86,271);z=R(-292,-223)
        box('Madera',x,y-h*.26,z,16,h*.62,17)
        for j in range(3):
            def pine(t,r):
                return [pt(x+h*r*(1-j*.15)*cos(a),y-h*(.16*j+t),z+h*r*(1-j*.15)*sin(a)) for a in [k*pi/8 for k in range(16)]]
            strip('Pinos' if j==0 else 'Brote',[pine(t,r) for t,r in [(.72,.006),(.51,.095),(.25,.234),(.19,.235),(.16,.05)]],True)
            if 3130<x<4720:strip('Nieve',[pine(t,r) for t,r in [(.74,.006),(.52,.112),(.32,.213)]],True)
    # Lago, pasarela y rueda hidráulica independiente.
    strip('Lago',[[(x,-z,181+sin(x*.057+z*.04)*2) for z in range(-830,1011,16)] for x in range(5575,6571,10)])
    for i in range(25):
        x=5700+30*i
        box('Tablon' if i%3 else 'Trigo',x,316,-87,29.8,20,164)
        if i%4==0:
            for z in [-161,-20]:
                box('Madera',x,379,z,20,161,22)
                box('Trigo',x,304,z,26,10,26)
            box('Madera',x,274,-170,16,85,18)
            box('Cobre',x,234,-170,21,12,23)
    box('Madera',6070,333,-72,768,14,109)
    for x in [5870,6130]:box('Madera',x,269,-335,29,281,37)
    box('Tablon',6000,200,-323,341,29,35)
    def radial(name,theta,r1,r2,w,d):
        strip(name,[[((r*cos(theta)-a*sin(theta)),b,r*sin(theta)+a*cos(theta)) for a,b in [(-w,-d),(w,-d),(w,d),(-w,d)]] for r in [r1,r2]],True)
    for j in range(16):
        a=j*pi/8
        radial('Noria',a,10,155,6,9)
        radial('Palas',a,139,163,14,32)
    for radius,depth,thick,name in [(138,-20,8,'Aro'),(138,19,9,'Noria'),(28,-16,11,'Aro'),(17,0,15,'Noria')]:
        strip(name,[[((radius+thick*cos(b))*cos(a),depth+thick*sin(b),(radius+thick*cos(b))*sin(a)) for b in [j*pi/5 for j in range(10)]] for a in [i*pi/32 for i in range(65)]],True)
    # Fachada del taller bajo la montaña.
    for x in [4610,4890]:
        box('Madera',x,1493,-233,33,247,44)
        box('Trigo',x,1377,-223,47,26,54)
    box('Marfil',4750,1500,-284,306,222,107)
    for j in range(5):
        box('Teja' if j%2==0 else 'Cobre',4750,1378-j*20,-264,369-49*j,30,187-14*j)
    box('Madera',4750,1543,-207,96,137,29)
    for x in [4655,4845]:
        box('Madera',x,1481,-216,71,77,32)
        box('Luz',x,1481,-193,54,60,24)
        box('Trigo',x,1481,-179,7,63,7);box('Trigo',x,1481,-179,57,7,7)
    for x in [6505,6655]:
        box('Cable',x,696,-177,10,899,13)
        box('Trigo',x,260,-177,21,55,22)
    for x in [6500,6580,6660]:box('Cabina',x,750,-91,81,29,110)
    box('Cabina',6580,771,-91,209,22,93)
    for name,(verts,faces) in groups.items():
        if not verts:continue
        mesh=bpy.data.meshes.new(name+'42')
        mesh.from_pydata(verts,[],faces)
        for f in mesh.polygons:f.use_smooth=True
        c=pal[name]
        mat=bpy.data.materials.new(name+'42')
        mat.use_nodes=True
        bs=next(n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
        bs.inputs[0].default_value=[(int(c[i:i+2],16)/255)**2.2 for i in (0,2,4)]+[1]
        mesh.materials.append(mat)
        mesh.update()
        obj=bpy.data.objects.new(name+'42',mesh)
        sc.collection.objects.link(obj)
        if name in ['Noria','Aro','Palas']:obj.location=pt(6000,198,-261)
    bpy.data.libraries.write(str(fichero),{sc},fake_user=True)
    with bpy.context.temp_override(scene=sc,view_layer=sc.view_layers[0]):
        bpy.ops.export_scene.gltf(filepath=str(glb),use_active_scene=True,export_format='GLB',export_apply=False)

from pathlib import Path
base=Path(__file__).resolve().parent
construir(base/'Cumbres.blend',base.parent/'Cumbres.glb')
