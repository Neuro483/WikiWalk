# Blender Python. Preserve the existing project's creature geometry; only add
# anatomical skin weights, bind transforms and a two-channel inspection UV.
import bpy, math, sys
from pathlib import Path
from mathutils import Vector
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
src,out=map(Path,sys.argv[sys.argv.index('--')+1:][:2])
v=[]; faces=[]
for line in src.open():
 if line.startswith('v '):v.append(tuple(map(float,line.split()[1:4])))
 elif line.startswith('f '):faces.append([int(token.split('/')[0])-1 for token in line.split()[1:]])
def fix(p):return (p[0],-p[2],p[1])
mesh=bpy.data.meshes.new("SleeperOriginal")
mesh.from_pydata([fix(p) for p in v],[],faces);mesh.update()
obj=bpy.data.objects.new("SleeperSkin",mesh);bpy.context.collection.objects.link(obj)
for poly in mesh.polygons:poly.use_smooth=True
uv=mesh.uv_layers.new(name='SourceProjection')
detail=mesh.uv_layers.new(name='DepthProjection')
for loop in mesh.loops:
 x,y,z=v[loop.vertex_index]
 uv.data[loop.index].uv=(.5+x*.75,.5-y*.9)
 detail.data[loop.index].uv=(.5+z*1.6,.5)
mat=bpy.data.materials.new('SleeperBase');mat.diffuse_color=(.05,.08,.08,1.);mesh.materials.append(mat)
data=bpy.data.armatures.new("SleeperSkeleton");rig=bpy.data.objects.new("SleeperRig",data);bpy.context.collection.objects.link(rig)
bpy.context.view_layer.objects.active=rig; rig.select_set(True);bpy.ops.object.mode_set(mode='EDIT')
def bone(name,parent,h,t):
 b=data.edit_bones.new(name);b.head=fix(h);b.tail=fix(t)
 if parent:b.parent=data.edit_bones[parent]
bone('Pelvis',None,(0,-.35,-.065),(0,-.17,-.065))
bone('Thorax','Pelvis',(0,-.18,-.073),(0,.045,-.065))
bone('Neck','Thorax',(0,.010,-.065),(0,.112,-.011))
bone('Skull','Neck',(0,.063,.029),(0,.208,.020))
bone('Jaw','Skull',(0,.041,.045),(0,-.043,.089))
for s,suf in [(-1,'L'),(1,'R')]:
 def p(x,y,z):return (s*x,y,z)
 bone('Shoulder'+suf,'Thorax',p(.071,.058,-.043),p(.165,.050,-.008))
 bone('Arm'+suf,'Shoulder'+suf,p(.154,.036,-.009),p(.205,-.068,.022))
 bone('Wrist'+suf,'Arm'+suf,p(.196,-.062,.018),p(.262,-.14,.074))
 bone('Wing'+suf,'Thorax',p(.082,.059,-.074),p(.231,.224,-.141))
 bone('WingMid'+suf,'Wing'+suf,p(.207,.183,-.143),p(.352,.304,-.096))
 bone('WingTip'+suf,'WingMid'+suf,p(.328,.270,-.105),p(.518,.384,-.109))
 for i,x in enumerate([.010,.025,.041]):
  bone('Filament'+str(i)+suf,'Jaw',p(x,.009,.074),p(x*1.25,-.052-.013*(2-i),.126-.012*i))
bpy.ops.object.mode_set(mode='OBJECT')
groups={b.name:obj.vertex_groups.new(name=b.name) for b in data.bones}
def S(a,b,x):
 q=max(0.,min(1.,(x-a)/(b-a)));return q*q*(3.-2.*q)
max_count=0; totals={k:0 for k in groups}
for i,(x,y,z) in enumerate(v):
 a=abs(x);s='L' if x<0 else 'R'
 wing=S(.085,.18,a)*max(S(.095,.185,y),S(.13,.25,-z)*S(.05,.13,a)*S(-.02,.08,y))
 arm=(1.-wing)*S(.072,.164,a)*(1.-S(.085,.175,y))*S(-.20,-.088,y)*S(-.136,-.035,z)
 face=(1.-wing-arm)*(1.-S(.040,.080,a))*S(-.10,.023,y)*S(-.038,.064,z)
 partial_jaw=(1.-S(.022,.067,y))*S(.042,.087,z)*(1.-S(.049,.095,a))
 face=max(face,(1.-wing-arm)*.92*partial_jaw)
 torso=max(0.,1.-wing-arm-face)
 pelvis=1.-S(-.29,-.12,y)
 W={'Thorax':torso*(1.-pelvis),'Pelvis':torso*pelvis}
 outer=S(.14,.41,a)
 W['Wing'+s]=wing*(1.-outer)
 tip=S(.30,.48,a)
 W['WingMid'+s]=wing*outer*(1.-tip)
 W['WingTip'+s]=wing*outer*tip
 fore=1.-(1.-S(-.038,.052,-y))*(1.-S(.12,.22,a))
 wrist=S(.063,.145,-y)*S(.17,.264,a)
 W['Shoulder'+s]=arm*(1.-fore)
 W['Arm'+s]=arm*fore*(1.-wrist)
 W['Wrist'+s]=arm*fore*wrist
 jaw=1.-S(.014,.071,y)
 neck=1.-S(.047,.105,y)
 W['Neck']=face*(1.-jaw)*neck
 W['Skull']=face*(1.-jaw)*(1.-neck)
 filament=S(-.012,.059,-y)*S(.070,.110,z)
 W['Jaw']=face*jaw*(1.-filament)
 spread=[math.exp(-pow((a-b)/.014,2.0)) for b in (.009,.024,.044)]
 for j,weight in enumerate(spread):W['Filament'+str(j)+s]=face*jaw*filament*weight/max(sum(spread),.000001)
 best=sorted(((w,n) for n,w in W.items() if w>.0007),reverse=True)[:4]
 den=sum(w for w,n in best)
 assert den>0
 max_count=max(len(best),max_count)
 for w,n in best:
  groups[n].add([i],w/den,'REPLACE')
  totals[n]+=1
obj.parent=rig
mod=obj.modifiers.new('OriginalMeshSkin', 'ARMATURE');mod.object=rig
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=str(out), export_format='GLB', use_selection=True, export_animations=False, export_yup=True)
print('SKIN_REPORT',len(v),len(faces),len(groups),max_count,totals)
