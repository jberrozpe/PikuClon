import bpy,math,random,bmesh
from math import sin,cos,pi,tan
from mathutils import Vector
def crear(fichero,glb):
    sc=bpy.data.scenes.new("A3-M4.4 · Secretos del colmenar")
    R=random.Random(44).uniform
    pal={'Roca':'514664','Pizarra':'2b3857','Amatista':'9462db','Turquesa':'27c4b8','Luz':'ffcd5b','Bronce':'bd6b37','Oro':'ffc247','Nogal':'723823','Marfil':'ffedb2','Musgo':'75b34b','Agua':'5cefea','Sello':'a76475','Fondo':'15172f','Ala':'309398','Ojo':'fff9df','Pupila':'172138','Pata':'462841','Cuerno':'ec9931','Caparazon':'25415c'}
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
    def arch(x,y,seal=None):
        box('Fondo',x,y-64,-147,139,145,27)
        rock('Fondo',x,y-126,-151,72,67,16)
        for side in (-1,1):
            for i in range(4):
                box('Bronce' if i%2 else 'Nogal',x+side*80,y-17-33*i,-111,36,35,76)
        for i in range(13):
            a=pi*i/12
            rock('Oro' if i==6 else 'Bronce',x+79*cos(a),y-128-74*sin(a),-107,21,24,34)
        for dx in [-55,55]:
            box('Luz',x+dx,y-111,-97,8,66,8)
        if seal:
            for i in range(7):
                box(seal,x+(i-3)*18,y-72,-80,18,144+35*cos((i-3)*.65),24)
    arch(6880,306,'Agua')
    arch(9210,107,'Sello')
    for j,cx in enumerate([15000,19000]):
        stone='Amatista' if j else 'Turquesa'
        box('Fondo',cx,360,-1050,4300,2650,90)
        for i in range(-13,14):
            x=cx+i*104
            rock('Pizarra',x,370,-640,141,R(442,756),161,R(-70,70))
            rock('Roca',x,-205,-348,135,R(236,389),172,R(-65,65))
            rock('Roca',x,665,-360,114,R(98,228),114)
        for side in [-1,1]:
            for i in range(7):
                rock('Roca',cx+side*R(735,806),i*126,-98,142,125,124)
        box('Pizarra',cx,1044,-170,3600,900,326)
        box('Roca',cx,611,-114,2600,57,244)
        for i in range(-17,18):
            rock(stone if i%5==1 else 'Pizarra',cx+i*58,665,0,49,R(28,78),39)
            rock('Musgo' if not j else 'Bronce',cx+i*58,611,2,43,20,24)
        for x,y in [(-238,456),(54,302),(365,152)]:
            rock('Roca',cx+x,y+55,-85,123,55,83)
            box('Bronce',cx+x,y+14,-74,237,28,186)
            box('Oro',cx+x,y+7,-74,242,10,189)
            for dx in [-94,94]:rock('Luz',cx+x+dx,y+21,23,7,7,7)
        arch(cx-510,600)
        for k in range(17):
            x=cx+R(-660,665)
            y=R(390,589) if k%2 else R(63,152)
            for i in range(4):
                a=R(-58,58)
                h=R(40,140)*(1 if k%2 else -1)
                strip(stone,[[pt(x+a*t+r*cos(b),y-h*t,-330+r*sin(b)) for b in [m*pi/3 for m in range(6)]] for t,r in [(0,18),(.66,19),(1,.7)]],True)
        for x in [-370,0,368]:
            tube('Nogal',(cx+x,-156,-241),(cx+x,54,-241),5)
            if j or x:
                rock('Luz',cx+x,81,-241,22,32,22)
                for yy in [52,108]:box('Oro',cx+x,yy,-241,47,10,38)
            else:
                lathe('Oro',cx,233,-242,[(0,112,102),(11,119,108),(24,108,97),(41,86,80),(131,72,68),(163,45,43),(172,21,19)])
                rock('Bronce',cx,242,-238,27,28,25)
                for dx in [-44,0,44]:rock('Luz',cx+dx,166,-151,9,10,8)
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
        mesh.color_attributes.new(name='Sol',type='FLOAT_COLOR',domain='POINT')
        mesh.update()
        sc.collection.objects.link(bpy.data.objects.new(name+'44',mesh))
    iluminar(sc,fichero,glb)

import bpy
from mathutils import Vector
def iluminar(sc,fuente,salida):
    sc.render.engine='CYCLES'
    sc.cycles.samples=12
    sc.cycles.max_bounces=2
    sc.render.bake.target='VERTEX_COLORS'
    sc.world=bpy.data.worlds.new("Cielo de la caldera")
    sc.world.use_nodes=True
    bg=next(n for n in sc.world.node_tree.nodes if n.type=='BACKGROUND')
    bg.inputs[0].default_value=(.68,.78,1,1)
    bg.inputs[1].default_value=.66
    luz=bpy.data.lights.new("Sol de tarde",'SUN')
    luz.energy=2.7
    luz.angle=.19
    luz.color=(1,.84,.64)
    sol=bpy.data.objects.new("Luz de la caldera",luz)
    sc.collection.objects.link(sol)
    sol.rotation_euler=Vector((.54,.44,-.76)).to_track_quat('-Z','Y').to_euler()
    layer=sc.view_layers[0]
    layer.update()
    objetivos=[]
    previo={}
    for o in sc.objects:
        o.select_set(False,view_layer=layer)
        if o.type!='MESH':continue
        me=o.data
        if not me.color_attributes:continue
        me.color_attributes.active_color_index=0
        if not o.name.startswith(('Fondo','Luz','Agua')):
            objetivos.append(o)
            
            o.select_set(True,view_layer=layer)
    layer.objects.active=objetivos[0]
    with bpy.context.temp_override(scene=sc,view_layer=layer,active_object=objetivos[0],object=objetivos[0],selected_objects=objetivos,selected_editable_objects=objetivos):
        result=bpy.ops.object.bake(type='DIFFUSE',pass_filter={'DIRECT','INDIRECT'},use_clear=True,target='VERTEX_COLORS')
        print('Cycles',result,len(objetivos))
        assert 'FINISHED' in result
    for o in objetivos:
        vals=o.data.color_attributes[0].data
        print(o.name,len(vals),round(sum(p.color[0] for p in vals)/len(vals),3))
        for i,p in enumerate(vals):
            c=p.color
            p.color=(1.,min(1,(c[0]+c[1]+c[2])/4.5),min(1,c[0]*.65),1.)
    sc.collection.objects.unlink(sol)
    bpy.data.libraries.write(str(fuente),{sc},fake_user=True)
    with bpy.context.temp_override(scene=sc,view_layer=layer):
        options={'export_vertex_color':'ACTIVE'} if 'export_vertex_color' in bpy.ops.export_scene.gltf.get_rna_type().properties else {}
        bpy.ops.export_scene.gltf(filepath=str(salida),use_active_scene=True,export_format='GLB',export_apply=False,**options)

if __name__=="__main__":
    from pathlib import Path
    base=Path(__file__).resolve().parent
    crear(base/'Secretos.blend',base.parent/'Secretos.glb')

