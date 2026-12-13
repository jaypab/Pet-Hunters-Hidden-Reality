"""Build Pet Hunters field packs in a fresh background Blender process."""
import bpy, math, json, pathlib
from mathutils import Vector
from math import sin,cos,pi,radians as R
out=pathlib.Path(__file__).resolve().parent
assert bpy.app.background
bpy.ops.wm.read_factory_settings(use_empty=True)
scene=bpy.context.scene
scene.render.engine='CYCLES'
scene.cycles.samples=5
scene.cycles.use_denoising=True
scene.render.resolution_x=1600
scene.render.resolution_y=700
scene.render.resolution_percentage=100
scene.world=bpy.data.worlds.new('Studio')
scene.world.use_nodes=True
scene.world.node_tree.nodes['Background'].inputs[0].default_value=(.48,.55,.7,1)
scene.world.node_tree.nodes['Background'].inputs[1].default_value=.65
palette=[
('Starter','22515a','eddbb9','24f6ff','064150'),
('Verdant','4b6a22','f4d49f','c5ff30','3b6805'),
('TwinPulse','164ada','e6eafe','26f5ff','04356c'),
('Crystal','844ca8','f3ecff','45faff','146187'),
('ArcDrum','e5691a','ffefcf','27f5ff','08405b'),
('FrostFork','4277a1','f3f7ff','59edff','197cba'),
('Inferno','a82521','c37846','ff9d18','7a2108'),
('CyberCube','71951a','e1e4ec','baff14','486606'),
('Quantum','794196','f1eaff','ed78ff','76329b'),
('VoidCrown','571b50','ffa937','ff2ebc','79054a')]
data={}
materials={}
def mat(key):
    col=colors[key]
    if (col,key) not in materials:
        rgb=tuple((int(col[i:i+2],16)/255)**2.2 for i in (0,2,4))+(1,)
        m=bpy.data.materials.new(key+'_'+col)
        m.diffuse_color=rgb
        m.use_nodes=True
        b=m.node_tree.nodes.get('Principled BSDF')
        b.inputs['Base Color'].default_value=rgb
        b.inputs['Metallic'].default_value=.32 if key in 'tr' else .1
        b.inputs['Roughness'].default_value=.33
        if key=='e':
            b.inputs['Emission Color'].default_value=rgb
            b.inputs['Emission Strength'].default_value=2.1
        materials[col,key]=m
    return materials[col,key]
def part(k,x,y,z,w,h,d,a=0,shape='b',name='Armor'):
    # Local axes in the design data: right, up, outward.
    rec=[shape+k,*[round(t,4) for t in (x,y,z,w,h,d,a)]]
    if name.startswith('Slot'): rec.append(name)
    rows.append(rec)
    p=(x+ox,-z,y+oy)
    if shape=='b':
        bpy.ops.mesh.primitive_cube_add(size=1,location=p,rotation=(0,-R(a),0))
        obj=bpy.context.object
        obj.data.transform(__import__('mathutils').Matrix.Diagonal((w,d,h,1)))
    elif shape=='s':
        bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8,radius=w/2,location=p)
        obj=bpy.context.object
    else:
        bpy.ops.mesh.primitive_cylinder_add(vertices=24,radius=w/2,depth=d,location=p,rotation=(pi/2,0,0))
        obj=bpy.context.object
    obj.name=name
    obj.data.materials.append(mat(k))
    if shape!='s':
        m=obj.modifiers.new('Edge highlights','BEVEL')
        m.width=min(.022,min(w,h,d)*.19)
        m.segments=1
        m.harden_normals=True
        obj.modifiers.new('Panel normals','WEIGHTED_NORMAL')
    coll.objects.link(obj)
    scene.collection.objects.unlink(obj)
def disk(k,x,y,z,size,d=.06):
    part(k,x,y,z,size,size,d,0,'c','Hub')
def bar(k,p,q,z,w=.09,d=.085):
    x,y=p;u,v=q
    part(k,(x+u)/2,(y+v)/2,z,math.hypot(u-x,v-y)+.026,w,d,math.degrees(math.atan2(v-y,u-x)),name='Edge')
def ring(k,x,y,z,r,n=8,start=22.5,w=.09):
    pts=[(x+r*cos(R(start+i*360/n)),y+r*sin(R(start+i*360/n))) for i in range(n)]
    for i,p in enumerate(pts):bar(k,p,pts[(i+1)%n],z,w)
def paw(x,y,z,s=1):
    for u,v,r in [(0,-.065,.175),(-.065,-.096,.114),(.065,-.096,.114),(-.14,.047,.091),(-.047,.114,.096),(.047,.114,.096),(.14,.047,.091)]:
        part('e',x+u*s,y+v*s,z+(.004 if u==0 else 0),r*s,r*s,.045,0,'c','Paw')
def octagon(x,y,z,r,k='t',n=8):
    disk('d',x,y,z,r*2+.07,.125)
    disk('i',x,y,z+.07,r*1.86,.052)
    ring(k,x,y,z+.11,r,n,22.5 if n==8 else 90,.097)
    paw(x,y,z+.12,r*1.96)
for j,(label,main,trim,light,inner) in enumerate(palette):
    name=label+'Pack'
    ox,oy=(j%5-2)*2.37,(.5-j//5)*2.65
    coll=bpy.data.collections.new(name)
    scene.collection.children.link(coll)
    colors=dict(m=main,t=trim,e=light,i=inner,d='181827',r='424555',b='090e19',v='afb5c1')
    rows=[]
    data[name]=[colors,rows]
    part('d',0,0,0,1.57,1.76,.42,name='Frame')
    part('m',0,0,.253,1.47,1.64,.245)
    part('d',0,.125,.39,1.25,1.04,.075)
    for s in (-1,1):
        part('r',s*.55,.84,0,.27,.29,.38,name='Harness')
        part('m',s*.55,.95,.07,.24,.12,.31)
        part('t',s*.55,.97,.235,.12,.055,.035)
        part('m',s*.75,.035,.15,.17,1.27,.47)
        if j in (2,6,8,9):
            part('m',s*.787,.08,.168,.216,.852,.46)
        if j in (4,6,9):
            part('d',s*.675,-.774,.156,.329,.312,.51)
        part('r',s*.765,.14,.4,.14,.69,.12)
        part('e',s*.765,.14,.467,.056,.47,.04)
        for t in (-1,1):
            part('t' if j!=6 else 'm',s*.635,t*.718,.434,.282,.21,.185,-s*t*42,name='Bumper')
            disk('v' if j!=9 else 't',s*.635,t*.71,.546,.075,.044)
    if j in (0,1,2,4,7):
        part('m' if j else 't',0,.98,.11,.5,.093,.16)
        for s in (-1,1):part('m' if j else 't',s*.25,.9,.11,.09,.22,.16,s*32)
    if j==0:
        part('t',0,.135,.474,1.01,.92,.14)
        part('d',0,.135,.55,.842,.76,.065)
        part('i',0,.135,.59,.73,.65,.05)
        paw(0,.135,.63,1.33)
        for s in (-1,1):
            for t in (-1,1):disk('r',s*.436,.135+t*.395,.565,.068,.04)
            for t in (-1,1):part('t',s*.765,.14+t*.3,.475,.19,.15,.15)
    elif j==1:
        part('i',0,.08,.48,1.156,.46,.11)
        for s in (-1,1):
            part('m',0,.08+s*.262,.53,1.05,.083,.111)
            part('e',0,.08+s*.224,.57,.96,.027,.046)
            part('e',s*.601,.08,.54,.047,.26,.071)
            for t in (-1,1):bar('m',(s*.5,.08+t*.26),(s*.632,.08+t*.123),.54)
            bar('m',(0,.414),(s*.46,.647),.49,.134)
            disk('t',s*.52,.64,.54,.085)
        part('t',0,.43,.574,.097,.097,.045,45)
        paw(0,.08,.573,1.08)
    elif j==2:
        for s in (-1,1):
            octagon(s*.36,.135,.46,.322)
            for t in (-1,1):
                bar('e',(s*.125,.135+t*.384),(s*.533,.135+t*.384),.46,.033,.043)
                bar('e',(0,.135+t*.468),(s*.125,.135+t*.384),.46,.033,.043)
    elif j==3:
        for k,w,z in [('t',.808,.465),('m',.697,.53),('e',.632,.566),('i',.585,.593)]:
            part(k,0,.12,z,w,w,.067,45)
        paw(0,.12,.658,1.13)
        part('e',0,.806,.422,.618,.041,.052)
        for s in (-1,1):part('m',s*.57,-.438,.449,.183,.432,.16)
    elif j==4:
        disk('r',.08,.13,.489,1.08,.25)
        disk('e',.08,.13,.623,.916,.07)
        disk('m',.08,.13,.679,.814,.10)
        disk('r',-.055,.13,.752,.691,.095)
        disk('i',-.055,.13,.82,.546,.074)
        paw(-.055,.13,.875,1.07)
        for s in (-1,1):
            for i in range(6):
                a=R(i*26+22);b=a+R(26)
                bar('t',(.08+.555*cos(a),.13+s*.555*sin(a)),(.08+.555*cos(b),.13+s*.555*sin(b)),.734,.118,.11)
            part('d',s*.575,.13,.731,.355,.117,.13)
    elif j==5:
        part('i',0,.09,.455,.85,1.03,.13)
        disk('i',0,.095,.535,.74)
        paw(0,.095,.575,1.2)
        part('e',0,.82,.4,.77,.176,.201)
        for s in (-1,1):disk('r',s*.357,.82,.363,.299,.164)
        for s in (-1,1):
            part('t',s*.32,.82,.4,.129,.28,.29)
            points=[(.37,-.57),(.37,-.276),(.566,-.074),(.566,.482),(.418,.64)]
            for a,b in zip(points,points[1:]):
                for k,dx,z,w in [('t',0,.54,.17),('e',-.071,.632,.04)]:
                    bar(k,(s*(a[0]+dx),a[1]),(s*(b[0]+dx),b[1]),z,w,.108)
    elif j==6:
        part('i',0,.119,.45,.93,.68,.131)
        paw(0,.11,.54,1.27)
        part('r',0,.84,.24,.85,.314,.45)
        for i in range(-1,2):
            part('e',i*.161,.849,.485,.066,.163,.046,-i*12)
            part('e',i*.12,-.819,.405,.056,.096,.044)
        for s in (-1,1):
            part('t',0,.115+s*.361,.55,1.14,.103,.114)
            part('r',s*.341,.115,.575,.105,.921,.156)
            bar('m',(s*.314,.737),(s*.692,.427),.517,.141)
            for t in (-1,1):disk('t',s*.341,.115+t*.362,.67,.068)
    elif j==7:
        part('i',0,.189,.468,.72,.693,.126)
        paw(0,.189,.569,1.13)
        for s in (-1,1):
            part('r',s*.44,.19,.565,.094,.95,.18)
            part('r',0,.19+s*.439,.565,.96,.099,.18)
            part('e',s*.315,.19,.539,.044,.637,.065)
            for t in (-1,1):
                part('t',s*.445,.19+t*.439,.654,.198,.198,.158)
                part('r',s*.445,.19+t*.439,.745,.085,.085,.05)
        part('e',0,-.716,.394,.624,.049,.037)
    elif j==8:
        part('i',0,.145,.47,.74,.74,.74,0,'s','Plasma')
        paw(0,.145,.851,1.12)
        ring('t',0,.14,.58,.535,12,0,.065)
        for s in (-1,1):
            bar('t',(s*.25,.733),(s*.595,.433),.471,.158)
            disk('m',s*.513,.148,.574,.165,.405)
            part('m',0,.742*s,.457,.529,.12,.093)
            for t in (-1,1):
                bar('t',(s*.52,.148),(s*.246,.148+t*.206),.772,.064)
                disk('t',s*.246,.148+t*.206,.821,.081,.141)
                bar('t',(s*.246,.148+t*.206),(0,.148+t*.232),.875,.052)
    else:
        disk('i',0,.058,.472,.78,.102)
        for s in (-1,1):bar('t',(s*.315,.802),(s*.44,1.049),.422,.098)
        part('t',0,1.012,.423,.17,.17,.14,45)
        for k,r,z in [('m',.528,.54),('t',.44,.607)]:
            ring(k,0,.045,z,r,5,90,.097 if k=='m' else .054)
        paw(0,.037,.617,1.13)
        for s in (-1,1):
            bar('t',(0,.724),(s*.359,.911),.47,.079)
            part('t',s*.34,.872,.474,.075,.228,.077,-s*21)
        for k,w,z,y in [('t',.238,.513,.878),('m',.157,.564,.863),('e',.088,.62,.863)]:
            part(k,0,y,z,w,w,.077,45)
    disk('r',.79,-.39,.417,.286,.175)
    disk('t',.79,-.39,.515,.232,.068)
    disk('e',.79,-.39,.554,.169,.036)
    cap=j+3
    width=min(1.06,.48+cap*.067)
    part('t' if j in (4,5,8,9) else 'r',0,-.566,.551,width+.118,.304,.149)
    part('b',0,-.566,.637,width+.045,.231,.074)
    for i in range(cap):
        step=width/cap
        part('d',(i-(cap-1)/2)*step,-.566,.682,step*.76,.151,.053,name='Slot'+str(i+1))
    (out/(name+'.json')).write_text(json.dumps(data[name],separators=(',',':')))
    print(name,len(rows))

def point(obj,pos,target=(0,0,0)):
    obj.location=pos
    obj.rotation_euler=(Vector(target)-obj.location).to_track_quat('-Z','Y').to_euler()
for loc,power,size in [((-4,-6,6),780,6),((5,-4,2),450,5),((0,2,5),830,5)]:
    bpy.ops.object.light_add(type='AREA')
    lamp=bpy.context.object
    point(lamp,loc)
    lamp.data.energy=power
    lamp.data.shape='DISK'
    lamp.data.size=size
bpy.ops.object.camera_add()
cam=bpy.context.object
scene.camera=cam
cam.data.type='ORTHO'
cam.data.ortho_scale=12.25
point(cam,(0,-22,.8))
scene.view_settings.view_transform='AgX'
scene.view_settings.look='AgX - Medium High Contrast'
scene.render.filepath=str(out/'lineup.png')
bpy.ops.object.select_all(action='DESELECT')
for area in bpy.context.screen.areas:
    if area.type=='VIEW_3D':
        area.spaces.active.region_3d.view_distance=10
        area.spaces.active.region_3d.view_rotation=cam.rotation_euler.to_quaternion()
        area.spaces.active.region_3d.view_perspective='ORTHO'
        area.spaces.active.shading.color_type='MATERIAL'
        area.spaces.active.overlay.show_overlays=False
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(out/'FieldPacks.blend'))
bpy.ops.render.render(write_still=True)

