import bpy, math, random
from math import sin,cos,tan,pi
from pathlib import Path
def construir(fichero,glb,base):
    sc=bpy.data.scenes.new("A3-M3.7 · Valle del Colmenar")
    sc.render.engine='CYCLES'
    rng=random.Random(370)
    R=rng.uniform
    pal={'Loma37':'69aa75','Cumbre37':'75a7a4','Pino37':'4a927a','Abeto37':'488374','Risco37':'637d83','Prado37':'89bd44','Labio37':'6fdce1','Juncos37':'52983b','Hojas37':'8bc749','Espiga37':'ba6432','Lirio37':'fff5c3','Corazon37':'ffc53c'}
    grupos={nombre:([],[]) for nombre in pal}
    def pt(x,y,z):
        return (x,-z,(570-y)/cos(pi/18)+z*tan(pi/18))
    def banda(nombre,filas,cerrar=False):
        verts,caras=grupos[nombre]
        k=len(verts);w=len(filas[0])
        for fila in filas:verts.extend(fila)
        for j in range(len(filas)-1):
            for i in range(w if cerrar else w-1):
                a=k+j*w+i;b=k+j*w+(i+1)%w
                caras.append((a,b,b+w,a+w))
    def torno(nombre,perfil,n=12):
        banda(nombre,[[(x+a*cos(i*2*pi/n),-z-b*sin(i*2*pi/n),h) for i in range(n)] for x,h,z,a,b in perfil],True)
    # Dos dorsales onduladas, con una abertura sobre el salto de agua.
    for nivel,nombre in enumerate(['Cumbre37','Loma37']):
        z=[-1470,-1060][nivel]
        def cresta(x):
            return 334+109*nivel+66*sin(x*.006+2*nivel)+39*sin(.012*x+1.23)+13*sin(.027*x)+35*cos(.003*x)
        filas=[]
        for i in range(291):
            x=-900+i*14
            y=cresta(x)
            filas.append([pt(x,y+a,z+b+21*sin(.014*x+.003*a)) for a,b in [(596,42),(190,34),(92,28),(45,9),(16,-14),(3,-38),(0,-55),(15,-102),(50,-138),(185,-190)]])
        banda(nombre,filas)
        for i in range(106):
            x=R(-730,2960)
            if sin(x*.017+nivel)<-.43:continue
            y=cresta(x)+12
            h=R(29,88)*(1+.23*nivel)
            for k in range(3):
                w=h*(.25-.045*k)
                torno(['Abeto37','Pino37'][nivel],[(x,pt(x,y-h*(k*.208+t),z-45)[2],z-45,w*r,w*r) for t,r in [(.6,.015),(.47,.38),(.21,.88),(.085,1),(.03,.91),(0,.03)]],9)
    # El coronamiento sigue el nacimiento de la cascada, sin pilares.
    wall=[];sod=[];lip=[]
    for i in range(181):
        x=580+840*i/180
        gate=max(0,min(1,(abs(x-991)-139)/90))
        gate=gate*gate*(3-2*gate)
        y=248+gate*(-26+21*sin(.027*x)+11*sin(.06*x))
        z=-683+gate*16*sin(.033*x)
        row=[]
        for j in range(41):
            t=j/40
            relieve=13*sin(x*.034+t*3)+8*cos(.081*x-t*4)+7*sin(t*35+.025*x)
            row.append(pt(x,y+12+t*565,z+relieve*sin(pi*t)**.48+22*t))
        wall.append(row)
        sod.append([pt(x,y+a,z+b) for a,b in [(18,1),(14,8),(3,7),(-5,-4),(-9,-32),(-6,-94),(42,-155)]])
        if 844<x<1140:
            lip.append([pt(x,yy,zz) for yy,zz in [(239,-782),(237,-695),(242,-628),(252,-590),(267,-570)]])
    banda('Risco37',wall)
    banda('Prado37',sod)
    banda('Labio37',lip)
    # Primer plano en coordenadas físicas: la superficie oscila alrededor de -252.
    for centro,d in [(100,394),(386,360),(707,259),(1252,379),(1665,325),(2024,403),(2230,328)]:
        for i in range(19):
            x=centro+R(-44,44);z=d+R(-18,18)
            h=R(34,84);a=R(-29,29);b=R(-17,17);w=R(3.2,6.1)
            torno('Juncos37' if i%3 else 'Hojas37',[(x+t*t*a,-262+h*t,z+t*b,w*r,w*.38*r) for t,r in [(0,.54),(.29,.92),(.5,1),(.82,.55),(1,.02)]],6)
        for i in range(3):
            x=centro+R(-27,27);h=R(60,106);a=R(-13,13)
            torno('Juncos37',[(x+a*t,-262+h*t,d,1.4,1.4) for t in [0,.5,1]],7)
            torno('Espiga37',[(x+a,-262+h+dh,d,r,r) for dh,r in [(-20,.2),(-18,4),(-15,4.7),(1,4.3),(4,2),(5,.1)]],9)
    for x,z in [(471,270),(539,306),(966,232),(1492,308),(1890,211)]:
        for i in range(4):
            px=x+R(-46,46);pz=z+R(-35,35)
            if i==0:px=x;pz=z
            r=R(17,29)
            torno('Hojas37',[(px,-248+dy,pz,r*s,r*.8*s) for dy,s in [(1,.04),(.8,.87),(.45,1),(-1,.94),(-4,.1)]],18)
        for j in range(10):
            a=2*pi*j/10
            filas=[]
            for t,w in [(0,.1),(.38,3.8),(.65,4.2),(.85,2.4),(1,.06)]:
                filas.append([(x+14*t*cos(a)-w*sin(a)*cos(b),-z-14*t*sin(a)-w*cos(a)*cos(b),-247+10*t*t+1.5*sin(b)) for b in [i*pi/3 for i in range(6)]])
            banda('Lirio37',filas,True)
        torno('Corazon37',[(x,-244+dy,z,r,r) for dy,r in [(5,.1),(4,4),(1,5),(-3,.5)]])
    for nombre,(verts,faces) in grupos.items():
        mesh=bpy.data.meshes.new(nombre)
        mesh.from_pydata(verts,[],faces)
        for f in mesh.polygons:f.use_smooth=True
        c=pal[nombre]
        mat=bpy.data.materials.new(nombre)
        mat.use_nodes=True
        bs=next(n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
        bs.inputs[0].default_value=[(int(c[i:i+2],16)/255)**2.2 for i in (0,2,4)]+[1]
        mesh.materials.append(mat)
        mesh.update()
        obj=bpy.data.objects.new(nombre,mesh)
        sc.collection.objects.link(obj)
    with bpy.context.temp_override(scene=sc,view_layer=sc.view_layers[0]):
        bpy.ops.export_scene.gltf(filepath=str(glb),use_active_scene=True,export_format='GLB',export_apply=False)
    # Montaje editable por colecciones. Godot conserva sus controladores originales.
    for num,name in [(2,'Terrazas'),(4,'Montaje'),(5,'Ribera'),(6,'GrutaR1')]:
        path=base/('a3_m3_'+str(num))/'fuentes'/(name+'.blend')
        with bpy.data.libraries.load(str(path),link=False) as (src,dst):
            dst.scenes=[src.scenes[0]]
        coleccion=bpy.data.collections.new('M3.'+str(num)+' '+name)
        sc.collection.children.link(coleccion)
        for pieza in dst.scenes[0].objects:
            coleccion.objects.link(pieza)
        if num==4:sc.world=dst.scenes[0].world
    with bpy.data.libraries.load(str(base/'a3_m3_3'/'fuentes'/'Flora.blend'),link=False) as (src,dst):
        dst.objects=['Naranjo','Mandarino']
    arboles=bpy.data.collections.new('M3.3 Frutales')
    sc.collection.children.link(arboles)
    for i,(x,y,k) in enumerate([(-24,570,1.26),(423,570,.56),(681,442,.44),(1355,411,.54),(1567,326,.76),(2210,228,1.08)]):
        arbol=dst.objects[int(sin(x*.017)>0)].copy()
        arbol.location=pt(x,y-19,-280)
        arbol.scale=(k,)*3
        arboles.objects.link(arbol)
    for x,y,nombre in [(685,443,'Obrador'),(1010,443,'Salto'),(1560,553,'Gruta'),(1630,274,'Molino')]:
        cam=bpy.data.cameras.new(nombre)
        cam.sensor_fit='VERTICAL';cam.sensor_height=24;cam.lens=24*2350/864
        cam.clip_end=8000
        o=bpy.data.objects.new(nombre,cam)
        sc.collection.objects.link(o)
        o.rotation_euler.x=pi/2-pi/18
        o.location=(x,-2350*cos(pi/18),(570-y)/cos(pi/18)+2350*sin(pi/18))
        if nombre=='Salto':sc.camera=o
    bpy.data.libraries.write(str(fichero),{sc},fake_user=True)

base=Path(__file__).resolve().parent
construir(base/'Valle.blend',base.parent/'Paisaje.glb',base.parents[1])
