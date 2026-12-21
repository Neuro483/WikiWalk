extends RefCounted
const S=preload("res://art/surface914/surfaces.gd")
func block(w,p:Node3D,x:Vector3,d:Vector3,c:String,kind:String)->MeshInstance3D:
 var mesh:MeshInstance3D=w.part(p,x,d,c)
 S.apply(mesh.material_override,kind,.92)
 return mesh

func workshop(w,p:Node3D)->Node3D:
 var root:=Node3D.new()
 root.name="SurveyWorkshopArchitecture"
 p.add_child(root)
 for s in [-1,1]:
  var x:float=s*7.7
  for i in 5:
   var z:=7.4-float(i)*4.0
   block(w,root,Vector3(x,1.31,z),Vector3(.34,2.62,3.98),"667482" if i%2 else "59687a","stone")
   block(w,root,Vector3(x-s*.19,1.05,z),Vector3(.16,.12,3.85),"917762","wood")
   block(w,root,Vector3(x-s*.19,2.5,z),Vector3(.18,.18,4.0),"7c644e","wood")
   block(w,root,Vector3(x-s*.27,3.14,z+1.91),Vector3(.46,6.27,.42),"504743","wood")
   block(w,root,Vector3(x-s*.15,5.48,z),Vector3(.25,.25,3.76),"77634f","wood")
   if i in [0,2,4]:
    var kit=preload("res://studio.gd").new()
    root.add_child(kit)
    kit.keep_original_materials=true
    kit.cast("Wall_UnevenBrick_Window_Wide_Round",Vector3(x-s*.08,2.4,z),3.7,s*PI*.5)
  for level in [2.83,5.56]:
   block(w,root,Vector3(x-s*.29,level,-1),Vector3(.39,.17,16.3),"503e3a","wood")
 return root

func settlement(w,p:Node3D)->void:
 var root:=Node3D.new()
 root.name="SurveyVergeAndSettlement"
 p.add_child(root)
 for side in [-1,1]:
  for j in 3:
   var z:float=-10.15-6.18*j
   var x:float=side*(4.68+.31*j)
   block(w,root,Vector3(x,.48,z),Vector3(1.47,.40,5.95),"747468" if j%2 else "7d7871","brick")
   block(w,root,Vector3(x,.72,z),Vector3(1.54,.10,5.95),"8b7b68","stone")
  block(w,root,Vector3(side*5.6,-.19,-30.8),Vector3(8.44,.89,19.5),"6c766c","stone")
 block(w,root,Vector3(0.,-.19,-34.),Vector3(3.13,.91,21.),"555e61","stone")
 var kit=preload("res://studio.gd").new()
 root.add_child(kit)
 kit.keep_original_materials=true
 for n in 7:
  var s:float=-1. if n%2==0 else 1.
  var j:=floori(n*.5)
  var z:float=-28.3-3.85*j-.76*(n%2)
  var x:float=s*(3.28+1.39*j)
  var h:float=2.62+.23*(n%3)+.29*j
  var y:float=.29
  kit.cast("Wall_UnevenBrick_Window_Wide_Round",Vector3(x,y,z),h,s*.19)
  kit.cast("Wall_Plaster_WoodGrid",Vector3(x+s*.88,y,z-.88),h,s*(PI*.5+.2))
  kit.cast("Wall_UnevenBrick_Straight",Vector3(x-s*.88,y,z-.88),h,s*(PI*.5+.2))
  kit.cast("Roof_RoundTiles_6x6",Vector3(x,y+h-.14,z-.76),.76+.08*j,s*.19)
  if n in [2,3,5,6]:
   kit.cast("TwistedTree_3" if n%3==0 else "CommonTree_1",Vector3(x+s*1.95,.27,z+1.32),3.35+.40*j,n*1.13)
 # Real sloped shoulder overlaps the hard straight sides of the raised verge.
 # The road remains level and unobstructed; only the outer edges fall away.
 for side in [-1,1]:
  var builder:=SurfaceTool.new()
  builder.begin(Mesh.PRIMITIVE_TRIANGLES)
  for k in 6:
   var dz:float=-26.-float(k)*3.2
   var z2:float=dz-3.2
   var inner_a:=Vector3(side*8.15,.215,dz)
   var inner_b:=Vector3(side*8.15,.215,z2)
   var outer_a:=Vector3(side*(12.5+1.6*sin(k*1.7)), -.73+.22*sin(k*2.7),dz+.42*cos(k*2.3))
   var outer_b:=Vector3(side*(12.5+1.6*sin((k+1)*1.7)), -.73+.22*sin((k+1)*2.7),z2+.42*cos((k+1)*2.3))
   var corners:=[inner_a,inner_b,outer_b,inner_a,outer_b,outer_a] if side==1 else [inner_a,outer_b,inner_b,inner_a,outer_a,outer_b]
   for vertex:Vector3 in corners:
    builder.set_uv(Vector2(vertex.x,vertex.z)*.24)
    builder.add_vertex(vertex)
  builder.generate_normals()
  var apron:=MeshInstance3D.new()
  apron.mesh=builder.commit()
  var ground:=StandardMaterial3D.new()
  ground.albedo_color=Color("676557")
  ground.cull_mode=BaseMaterial3D.CULL_DISABLED
  S.apply(ground,"stone",.75)
  apron.material_override=ground
  root.add_child(apron)
  for j in 3:
   var z:float=-29.6-j*4.8
   var rock=kit.cast("Rock_Medium_1",Vector3(side*(9.05+.47*sin(j*2.3)),-.27,z),.58+.21*j,side*.82*j)
   rock.scale.x*=1.5
   if j!=1:
    var lean=kit.cast("TwistedTree_3",Vector3(side*(10.3+.56*j),-.48,z-1.6),2.52+.45*j,side*.78*j)
    lean.rotation.z=.06*side
 for n in 9:
  if n==4:continue
  var x:float=-14.4+n*3.6
  var rock=kit.cast("Rock_Medium_1",Vector3(x,-.75,-47.7-.85*sin(n*3.)),2.8+1.5*pow(abs(sin(n*2.4)),1.4),n*.78)
  rock.scale.x*=2.6
