"""Training: piloto original de personagem em massinha 3D.
Render externo (GitHub Actions), sem dados do usuário.
Referência de movimento: ACE, Bodyweight Squat, exercício 135.
Personagem e cena inteiramente procedurais; não é prescrição.
"""
import bpy, math, os
from mathutils import Vector
from math import sin, cos, pi, sqrt
from pathlib import Path
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)
out=Path(os.environ.get('TRAINING_RENDER_DIR','/tmp/training-render'))
out.mkdir(parents=True,exist_ok=True)
scene=bpy.context.scene
scene.render.engine='CYCLES'
scene.cycles.device='CPU'
scene.cycles.samples=64
scene.cycles.use_denoising=True
scene.render.threads_mode='FIXED'
scene.render.threads=4
scene.render.resolution_x=448
scene.render.resolution_y=448
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
scene.render.fps=16
scene.world.use_nodes=True
scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.65,.60,.53,1)
scene.world.node_tree.nodes['Background'].inputs[1].default_value=.24
scene.view_settings.view_transform='Standard'
scene.view_settings.exposure=-.30
def mat(name,col,rough=.75,texture=True):
    m=bpy.data.materials.new(name);m.diffuse_color=(*col,1);m.use_nodes=True
    n=m.node_tree.nodes;bs=n.get('Principled BSDF')
    bs.inputs['Base Color'].default_value=(*col,1);bs.inputs['Roughness'].default_value=rough
    if texture:
        noise=n.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=85;noise.inputs['Detail'].default_value=2
        bump=n.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.025;bump.inputs['Distance'].default_value=.00025
        m.node_tree.links.new(noise.outputs['Fac'],bump.inputs['Height']);m.node_tree.links.new(bump.outputs['Normal'],bs.inputs['Normal'])
    return m
skin=mat('argila pêssego',(.56,.235,.11));shirt=mat('coral',(.68,.093,.040));short=mat('grafite',(.033,.034,.040));hair=mat('castanho chocolate',(.052,.020,.008));beard=mat('barba',(.095,.035,.014))
ivory=mat('marfim',(.93,.86,.72));sole=mat('sola',(.75,.73,.67));eye=mat('olhos creme',(.94,.9,.83),.42,False);dark=mat('íris',(.08,.045,.025),.35,False);mouthmat=mat('sorriso',(.36,.11,.06),.65,False)
floor=mat('estúdio creme',(.77,.67,.52),.9,False)
def sphere(name,material):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=40,ring_count=24)
    o=bpy.context.object;o.name=name;o.data.materials.append(material)
    for p in o.data.polygons:p.use_smooth=True
    return o
def place(o,p,scale,rotation=None):
    o.location=Vector(p);o.scale=scale
    if rotation is not None:
        o.rotation_mode='QUATERNION';o.rotation_quaternion=rotation
    else:
        o.rotation_mode='XYZ';o.rotation_euler=(0,0,0)
def segment(o,a,b,rx,ry,overlap=.025):
    a,b=Vector(a),Vector(b);v=b-a
    place(o,(a+b)/2,(rx,ry,v.length/2+overlap),v.to_track_quat('Z','Y'))
def add_fixed(name,m,p,s):
    o=sphere(name,m);place(o,p,s);return o
def loft(name,material,profiles):
    # Malha contínua: a camiseta não é uma pilha de esferas.
    verts=[];faces=[];n=48
    for z,rx,ry,cx in profiles:
        for i in range(n):
            t=2*pi*i/n
            verts.append((cx+rx*cos(t),ry*sin(t),z))
    for j in range(len(profiles)-1):
        for i in range(n):
            a=j*n+i;b=j*n+(i+1)%n
            faces.append((a,b,b+n,a+n))
    faces.append(tuple(reversed(range(n))))
    faces.append(tuple((len(profiles)-1)*n+i for i in range(n)))
    mesh=bpy.data.meshes.new(name);mesh.from_pydata(verts,[],faces);mesh.update()
    o=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(o);o.data.materials.append(material)
    for p in mesh.polygons:p.use_smooth=True
    sub=o.modifiers.new('bordas de massinha','SUBSURF');sub.levels=2;sub.render_levels=2
    return o
V=Vector
pelvis=sphere('quadril shorts',short)
torso=loft('camiseta esculpida',shirt,[(.015,.081,.130,0),(.025,.116,.16,0),(.065,.134,.174,0),(.13,.122,.155,0),(.21,.124,.153,.007),(.29,.134,.168,.009),(.36,.139,.192,.007),(.415,.126,.201,0),(.455,.103,.169,-.003),(.49,.065,.080,-.004),(.505,.050,.067,-.003)])
neck=sphere('pescoço',skin)
head=sphere('cabeça',skin)
jaw=sphere('mandíbula',skin)
facial=[]
def face(name,m,offset,scale):
    o=sphere(name,m);facial.append((o,V(offset),scale));return o
face('nariz',skin,(.108,0,-.013),(.029,.028,.037))
face('maxilar barba',beard,(.022,0,-.099),(.099,.090,.046))
face('lábios',mouthmat,(.117,0,-.065),(.006,.028,.006))
for side in [-1,1]:
    face('orelha',skin,(-.015,side*.106,-.003),(.034,.027,.052))
    face('olho',eye,(.088,side*.047,.035),(.018,.026,.018))
    face('pupila',dark,(.103,side*.047,.036),(.007,.011,.012))
    face('sobrancelha',hair,(.091,side*.048,.065),(.010,.028,.008))
face('cabelo base',hair,(-.034,0,.103),(.111,.110,.078))
for i in range(8):
    ang=(i/8)*2*pi
    face('mecha',hair,(-.040+.068*cos(ang),.065*sin(ang),.137+.017*cos(ang*2)),(.055,.047,.045))
face('topete',hair,(.035,-.012,.154),(.068,.082,.044))
legs=[];arms=[]
for side in [-1,1]:
    y=side*.185
    # pés permanecem imóveis no piso
    add_fixed('sola tênis',sole,(.056,y,.025),(.153,.082,.026))
    add_fixed('tênis',ivory,(.058,y,.069),(.143,.075,.062))
    add_fixed('tornozelo meia',ivory,(0,y,.124),(.055,.053,.073))
    for k in range(3):
        add_fixed('cadarço',sole,(.035+k*.026,y,.12-k*.002),(.008,.052,.006))
    legs.append((side,sphere('coxa shorts',short),sphere('coxa pele',skin),sphere('joelho',skin),sphere('panturrilha',skin)))
    arms.append((side,sphere('manga',shirt),sphere('braço',skin),sphere('cotovelo',skin),sphere('antebraço',skin),sphere('mão',skin),sphere('polegar',skin)))
bpy.ops.mesh.primitive_plane_add(size=200,location=(0,0,-.002))
bpy.context.object.data.materials.append(floor)
def light(name,pos,power,size,color):
    bpy.ops.object.light_add(type='AREA',location=pos);o=bpy.context.object;o.name=name;o.data.energy=power;o.data.shape='DISK';o.data.size=size;o.data.color=color
    o.rotation_euler=(V((0,0,.9))-o.location).to_track_quat('-Z','Y').to_euler()
light('principal',(3,-4,4),480,2.5,(1,.90,.83))
light('preenchimento',(1,4,3),180,3.5,(.87,.93,1))
light('contorno',(-4,-1,4),260,2.5,(1,.9,.8))
bpy.ops.object.camera_add(location=(4.1,-5.8,2.5))
cam=bpy.context.object;cam.data.type='ORTHO';cam.data.ortho_scale=2.03
cam.rotation_euler=(V((.04,0,.91))-cam.location).to_track_quat('-Z','Y').to_euler();scene.camera=cam
def knee_ik(ank,hip,l1=.44,l2=.43):
    v=hip-ank;d=v.length
    assert abs(l1-l2)<d<l1+l2, (d,l1,l2)
    n=v.normalized()
    along=(l2*l2-l1*l1+d*d)/(2*d)
    forward=V((1,0,0));f=(forward-n*forward.dot(n)).normalized()
    return ank+n*along+f*sqrt(max(0,l2*l2-along*along))
N=48
for i in ([0,24] if os.environ.get('TRAINING_QA_ONLY')=='1' else range(N)):
    # Partida e retorno suaves; ângulos e trajetórias em tempo próprio.
    q=(1-cos(2*pi*i/N))/2
    hip=V((-.19*q,0,.948-.334*q))
    angle=math.radians(7+22*q)
    u=V((sin(angle),0,cos(angle)));r=u.to_track_quat('Z','Y')
    place(pelvis,hip+u*.010,(.137,.174,.125),r)
    place(torso,hip,(1,1,1),r)
    place(neck,hip+u*.526,(.061,.067,.087),r)
    h=hip+u*.655+V((.013,0,.018))
    place(head,h,(.116,.108,.147))
    place(jaw,h+V((.012,0,-.065)),(.105,.095,.085))
    for o,p,s in facial:place(o,h+p,s)
    for side,a,b,k,shin in legs:
        ankle=V((0,side*.185,.12));hh=hip+V((0,side*.105,0))
        knee=knee_ik(ankle,hh)
        # z, comprimento e pé são preservados durante todo o ciclo.
        assert abs((knee-ankle).length-.43)<1e-6 and abs((hh-knee).length-.44)<1e-6
        # quadril inicia a descida; coxas flexionam, calcanhares fixos.
        segment(a,hh,hh.lerp(knee,.67),.108,.096,.046)
        segment(b,hh.lerp(knee,.55),knee,.077,.078,.034)
        place(k,knee,(.073,.076,.075))
        segment(shin,knee,ankle,.061,.068,.034)
    for side,sleeve,upper,elbow,lower,hand,thumb in arms:
        shoulder=hip+u*.421+V((0,side*.181,0))
        ang=math.radians(12+73*q)
        direction=V((sin(ang),side*.06,-cos(ang))).normalized()
        e=shoulder+direction*.27
        direction2=V((sin(ang+.17),-side*.045,-cos(ang+.17))).normalized()
        wrist=e+direction2*.255
        segment(sleeve,shoulder,shoulder.lerp(e,.40),.075,.075,.031)
        segment(upper,shoulder.lerp(e,.31),e,.046,.052,.023)
        place(elbow,e,(.046,.046,.046))
        segment(lower,e,wrist,.042,.047,.027)
        place(hand,wrist+direction2*.052,(.045,.036,.074),direction2.to_track_quat('Z','Y'))
        place(thumb,wrist+direction2*.035+V((0,-side*.027,0)),(.022,.022,.038),direction2.to_track_quat('Z','Y'))
    scene.render.filepath=str(out/f'frame{i:03}.png')
    bpy.ops.render.render(write_still=True)
    print(f'TRAINING_RENDER frame {i+1}/{N}',flush=True)
print('TRAINING_RENDER complete',flush=True)
