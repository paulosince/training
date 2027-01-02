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
scene.cycles.samples=16
scene.cycles.use_denoising=True
scene.render.threads_mode='FIXED'
scene.render.threads=4
scene.render.resolution_x=384
scene.render.resolution_y=384
scene.render.resolution_percentage=100
scene.render.image_settings.file_format='PNG'
scene.render.fps=16
scene.world.use_nodes=True
scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.65,.60,.53,1)
scene.world.node_tree.nodes['Background'].inputs[1].default_value=.45
try: scene.view_settings.view_transform='AgX'
except: scene.view_settings.view_transform='Filmic'
def mat(name,col,rough=.75,texture=True):
    m=bpy.data.materials.new(name);m.diffuse_color=(*col,1);m.use_nodes=True
    n=m.node_tree.nodes;bs=n.get('Principled BSDF')
    bs.inputs['Base Color'].default_value=(*col,1);bs.inputs['Roughness'].default_value=rough
    if texture:
        noise=n.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=115;noise.inputs['Detail'].default_value=2
        bump=n.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.10;bump.inputs['Distance'].default_value=.002
        m.node_tree.links.new(noise.outputs['Fac'],bump.inputs['Height']);m.node_tree.links.new(bump.outputs['Normal'],bs.inputs['Normal'])
    return m
skin=mat('argila pêssego',(.72,.38,.22));shirt=mat('coral',(.82,.22,.105));short=mat('grafite',(.085,.082,.075));hair=mat('castanho chocolate',(.16,.075,.038));beard=mat('barba',(.22,.105,.06))
ivory=mat('marfim',(.93,.86,.72));sole=mat('sola',(.75,.73,.67));eye=mat('olhos creme',(.94,.9,.83),.42,False);dark=mat('íris',(.08,.045,.025),.35,False);mouthmat=mat('sorriso',(.36,.11,.06),.65,False)
floor=mat('estúdio creme',(.84,.75,.63),.9,False)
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
V=Vector
pelvis=sphere('quadril shorts',short)
torso=sphere('camiseta cintura',shirt)
chest=sphere('camiseta ombros',shirt)
neck=sphere('pescoço',skin)
head=sphere('cabeça',skin)
jaw=sphere('mandíbula',skin)
facial=[]
def face(name,m,offset,scale):
    o=sphere(name,m);facial.append((o,V(offset),scale));return o
face('nariz',skin,(.104,0,-.004),(.040,.037,.038))
face('maxilar barba',beard,(.042,0,-.091),(.092,.092,.052))
face('lábios',mouthmat,(.120,0,-.065),(.010,.041,.009))
for side in [-1,1]:
    face('orelha',skin,(-.015,side*.106,-.003),(.034,.027,.052))
    face('olho',eye,(.091,side*.050,.030),(.029,.035,.027))
    face('pupila',dark,(.113,side*.053,.031),(.010,.014,.016))
    face('sobrancelha',hair,(.094,side*.053,.068),(.016,.037,.010))
face('cabelo base',hair,(-.022,0,.122),(.115,.115,.055))
for i in range(9):
    ang=(i/9)*2*pi
    face('mecha',hair,(-.025+.063*cos(ang),.075*sin(ang),.143+.012*cos(ang*2)),(.056,.049,.042))
face('topete',hair,(.045,0,.161),(.071,.096,.045))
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
light('principal',(3,-4,5),650,4,(1,.88,.76))
light('preenchimento',(1,4,3),400,3.5,(.83,.9,1))
light('contorno',(-4,-1,4),500,3,(1,.86,.72))
bpy.ops.object.camera_add(location=(3.0,-6.2,2.35))
cam=bpy.context.object;cam.data.type='ORTHO';cam.data.ortho_scale=2.12
cam.rotation_euler=(V((.04,0,.91))-cam.location).to_track_quat('-Z','Y').to_euler();scene.camera=cam
def knee_ik(ank,hip,l1=.44,l2=.43):
    v=hip-ank;d=v.length
    assert abs(l1-l2)<d<l1+l2, (d,l1,l2)
    n=v.normalized()
    along=(l2*l2-l1*l1+d*d)/(2*d)
    forward=V((1,0,0));f=(forward-n*forward.dot(n)).normalized()
    return ank+n*along+f*sqrt(max(0,l2*l2-along*along))
N=48
for i in range(N):
    # Partida e retorno suaves; ângulos e trajetórias em tempo próprio.
    q=(1-cos(2*pi*i/N))/2
    hip=V((-.19*q,0,.948-.334*q))
    angle=math.radians(7+22*q)
    u=V((sin(angle),0,cos(angle)));r=u.to_track_quat('Z','Y')
    place(pelvis,hip+u*.025,(.137,.175,.119),r)
    place(torso,hip+u*.203,(.131,.157,.219),r)
    place(chest,hip+u*.386,(.142,.205,.155),r)
    place(neck,hip+u*.526,(.061,.067,.087),r)
    h=hip+u*.655+V((.013,0,.018))
    place(head,h,(.116,.108,.147))
    place(jaw,h+V((.015,0,-.074)),(.102,.095,.081))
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
