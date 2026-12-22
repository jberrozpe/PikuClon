import bpy,math,random
from math import sin,cos,pi,tan
from mathutils import Vector
tramos={"alta":[[2230,227],[2410,227],[2820,4],[2960,4],[3450,-283],[3600,-283],[3890,-446],[4050,-446],[4560,-159],[4700,-159],[5180,119],[5330,119],[5690,306],[6770,306]],"baja":[[2308,721],[2450,721],[3040,1045],[3190,1045],[3750,1340],[3970,1340],[4510,1610],[4990,1610],[5480,1350],[5700,1350],[6140,1110],[6770,1110]],"repisas":[[3190,-316,176],[3355,-469,194],[3540,-607,174],[3745,-742,215],[3980,-851,274],[4200,-696,167],[4370,-511,155],[4550,-344,174],[3680,1120,195],[3900,985,216],[4130,1100,190],[5240,1207,163],[5430,1074,177]]}
def construir(fichero,glb):
    sc=bpy.data.scenes.new("A3-M4.2 · Las cumbres y el lago R1")
    sc.render.engine='CYCLES'
    rng=random.Random(42)
    R=rng.uniform
    pal={'Hierba':'88bd3d','Borde':'b1dc45','Senda':'fac578','Caliza':'be7852','Arcilla':'96523e','Roca':'766073','Pizarra':'554766','Gruta':'3e3554','Nieve':'eafffa','Hielo':'9bcfe3','Veta':'97f9e9','Pinos':'33846c','Brote':'56aa74','Madera':'9b4e2e','Tablon':'e39748','Trigo':'ffc85c','Cobre':'d76b34','Lago':'47c2ce','Cima':'80abb9','Falda':'618f9c','Teja':'e65732','Marfil':'ffdfa3','Luz':'ffbf49','Noria':'ae5a2c','Palas':'e89237','Aro':'ffce61','Cabina':'e5a041','Cable':'724238'}
    pal.update({'RioR1':'44b6bf','MusgoR1':'77b446'})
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
    def p(x,y,z):
        return (x,-z,(570-y)/cos(pi/18)+z*tan(pi/18))
    def perfil(x,q):
        y=path(tramos['baja' if q==0 else 'alta'],x)
        if q==0:return y,y+395
        fin=path(tramos['baja'],x)-369+17*sin(.016*x)+12*cos(.031*x)
        return y,fin+(638+16*sin(x*.016)-fin)*(1-ease((x-2380)/390))
    def bank(q,start,end,box):
        verts=[];faces=[];idx=[];uv=[]
        n=int((end-start)/3.7)
        for i in range(n+1):
            u=i/n;x=start+(end-start)*u
            y,bottom=perfil(x,q)
            edge=sin(x*.018)+.42*cos(x*.055)
            z=(80 if q==0 else -25)+12*edge
            sway=sin(x*.009)+.45*sin(x*.021)
            path=(-37 if q==0 else -137)+14*sway
            width=43+5*sin(x*.023)
            bulge=(.5+.5*cos(x*.102+.45*sin(x*.039)+.67*sin(.057*x)))**.34
            h=bottom-y
            r=min(1.,h/120)
            drape=(33+12*bulge+2.3*sin(x*.046))*r
            # Depth, height below the path, material to the next ring
            rings=[(-372,-35+4*edge,0),(-257,-30+3*edge,1),(path-width-10,-19+2*sway,2),
               (path-width,-13+1.6*sway,4),(path-width+9,-11+sway,3),(path+width-9,-.6+sway,4),
               (path+width,1+sway,5),(z-30,1+2*edge,5),(z-12,4,6),(z+3,10,6),
               (z+9+4*bulge,drape*.53,7),(z+10+7*bulge,drape*.74,7),(z+7+4*bulge,drape*.92,8),
               (z-3,drape,8),(z-17,drape-3,9),(z-30,drape-10,9),
               (z-33,drape+4,10),(z-32+7*edge,.21*h+29+6*edge,10),
               (z-29+12*sway,.43*h+16+6*sin(x*.046),11),(z-32+8*edge,.62*h+10*sin(x*.028),11),
               (z-41+7*sway,.81*h+5*edge,12),(z-55,h-11,12),(z-78,h,13),(-295,h+18,13)]
            v=[0,.084,.144,.161,.178,.249,.265,.294,.31,.324,.344,.362,.377,.389,.405,.42,.44,.55,.66,.76,.85,.908,.934,1.]
            w=len(rings)
            for j,(depth,dy,c) in enumerate(rings):
                # Round the exposed ends without moving the path centre.
                a=0
                if q==1 and i>n-35:a=-ease((i-n+35)/35)*min(80,max(0,dy-9)*.35)
                if q==2 and i<35:a=ease((35-i)/35)*min(80,max(0,dy-9)*.35)
                if j>=16:
                    depth+=min(1,(dy-40)/110)*min(1,(h-dy)/60)*(14*sin(x*.023+dy*.018)+10*cos(.061*x+.003*dy))
                verts.append(p(x+a,y+dy,depth))
                uv.append((box[0]+u*box[2],box[1]+(1-v[j])*box[3]))
                if i and j<w-1:
                    k=i*w+j
                    faces.append((k-w,k-w+1,k+1,k))
                    snow=ease((x-3070)/470)*ease((4820-x)/460)
                    limite=.48+.24*sin(.027*x+j*.26)+.15*cos(.059*x-j*.41)
                    offset=14 if q and snow>limite else (28 if not q and x>2480+25*sin(j) else 0)
                    idx.append(c+offset)
        mesh=bpy.data.meshes.new('Terraza'+str(q))
        mesh.from_pydata(verts,[],faces)
        layer=mesh.uv_layers.new(name='Luz')
        for m in materials:mesh.materials.append(m)
        for face,c in zip(mesh.polygons,idx):
            face.use_smooth=True
            face.material_index=c
            for k in face.loop_indices:layer.data[k].uv=uv[mesh.loops[k].vertex_index]
        mesh.update()
        obj=bpy.data.objects.new('CornisaR1_'+str(q),mesh)
        sc.collection.objects.link(obj)
    bank(0,2380,7450,(.004,.005,.992,.357))
    bank(1,2380,5714,(.004,.375,.992,.407))
    bank(2,6432,7450,(.004,.795,.992,.195))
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
    # Repisas de contorno redondeado y falda rocosa estriada.
    for x,y,w in tramos['repisas']:
        for name,profile in [('Roca',[(5,.85),(16,.99),(29,.94),(47,.74),(70,.32),(79,.05)]),('Nieve' if y<0 else 'Caliza',[(-4,.76),(-1,.94),(6,1),(14,.98),(19,.89)])]:
            strip(name,[[pt(x+w*.51*r*cos(a),y+t+min(1,max(0,t/26))*sin(6*a+x)*6,-102+101*r*sin(a)*(1+.05*sin(5*a))) for a in [k*pi/24 for k in range(48)]] for t,r in profile],True)
        for j in range(4):
            rock('Hielo' if y<0 else 'Pizarra',x+R(-.29,.29)*w,y+38,-60,R(10,24),R(12,31),23)
    # Macizos asimétricos, con cumbres y lenguas de nieve que siguen el relieve.
    for cx,w,h in [(2730,510,710),(3620,606,1020),(4110,530,950),(4920,586,763),(5590,390,525),(6330,780,508),(7060,450,670)]:
        for i in range(2):
            x=cx+R(-156,156);y=path(tramos['alta'],cx)+428
            z=-1430+i*264;lean=R(-160,130);phase=R(-3,3)
            def ridge(t,r,ice=False):
                row=[]
                for k in range(48):
                    a=k*pi/24
                    f=1+.09*sin(3*a+phase)+.055*cos(7*a+t*3)
                    melt=(sin(5*a+phase)*26+sin(11*a)*17+68*max(0,cos(3*a+phase))**6) if ice else 0
                    row.append(pt(x+t*lean+w*r*f*cos(a),y-h*t+(14*sin(3*a)+melt)*min(1,r*4),z+320*r*f*sin(a)))
                return row
            strip('Cima' if i==0 else 'Falda',[ridge(t,r) for t,r in [(1,.025),(.98,.091),(.86,.202),(.65,.39),(.42,.64),(0,1)]],True)
            strip('Nieve',[ridge(t,r,True) for t,r in [(1.025,.01),(1.017,.064),(.99,.106),(.91,.198),(.815,.326),(.811,.304)]],True)
    # Abetos con ramas en abanico y nieve apoyada en los extremos.
    for x in range(2460,6850,103):
        if 5450<x<6500 or R(0,1)<.25:continue
        y=path(tramos['alta'],x)-21;h=R(124,304);z=R(-325,-242)
        strip('Madera',[[pt(x+r*cos(a),y-h*t,z+r*sin(a)) for a in [j*pi/6 for j in range(12)]] for t,r in [(1,3),(.22,11),(.02,16),(-.08,21)]],True)
        for j in range(4):
            w=h*(.225-j*.036)
            for k in range(6):
                a=(k+.5*j)*pi/3
                u=x+cos(a)*w*.49;v=z+sin(a)*w*.49
                yy=y-h*(.31+.16*j)+R(-5,5)
                rock('Pinos' if j<2 else 'Brote',u,yy,v,w*.62,h*.133,w*.58,cos(a)*w*.28)
                if 3040<x<4850:
                    rock('Nieve',u,yy-h*.064,v,w*.625,h*.082,w*.62,cos(a)*w*.17)
        rock('Nieve' if 3040<x<4850 else 'Brote',x,y-h*.915,z,h*.072,h*.108,h*.076)
    # Agua continua. El cauce conserva la rasante original y baja hacia la mina.
    def lecho(x):
        return -252-max(0,min(930,(path(tramos['baja'],min(x,4600))-721)/cos(pi/18)))
    strip('RioR1',[[(x,-z,lecho(x)+1.6*sin(.018*x+.052*z)+.8*cos(.043*x-.035*z)) for z in range(23,1634,17)] for x in range(-600,7860,15)])
    # El lago se estrecha entre las orillas; paredes rocosas cierran la sección vista desde la mina.
    strip('Lago',[[(6018+(u-.5)*(854+122*cos(z*.006)+67*sin(z*.013)),-z,181+sin((6018+u*800)*.057+z*.04)*2) for z in range(-863,1662,14)] for u in [i/88 for i in range(89)]])
    for s in [-1,1]:
        strip('Pizarra',[[ (6018+s*((854+122*cos(z*.006)+67*sin(z*.013))*.5+dx),-z,181+dy+9*sin(z*.021)) for dx,dy in [(-14,-126),(-12,-34),(-4,-6),(11,12),(37,23),(71,27),(104,12),(140,-52),(144,-216)]] for z in range(-864,1666,10)])
        for z in range(-802,1430,76):
            xx=6018+s*((854+122*cos(z*.006)+67*sin(z*.013))*.5+55)
            rock('MusgoR1',xx,570-213*cos(pi/18)+z*sin(pi/18),z,56,R(15,35),60)
    strip('Pizarra',[[pt(x,yy,z+16*sin(x*.023)) for yy,z in [(356,-465),(445,-349),(528,-247),(679,-194),(764,-205),(801,-346)]] for x in range(5560,6621,8)])
    for x in range(5600,6560,83):
        rock('Roca',x,670,-206,74,R(85,139),64)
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
construir(base/'CumbresR1.blend',base.parent/'CumbresR1.glb')
