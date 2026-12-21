extends Node3D
## Short physical service bay behind the first quarry arch, once outside the lens.
const SURF=preload("res://art/surface914/surfaces.gd")

func lim(tone:String,kind:String,ink:float)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(tone)
 m.roughness=1.
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 SURF.apply(m,kind,.83,true)
 m.emission_enabled=true
 m.emission=Color(tone)
 m.emission_texture=m.albedo_texture
 m.emission_energy_multiplier=ink
 return m

func slab(p:Vector3,s:Vector3,m:Material,solid:=true)->void:
 var obj:=MeshInstance3D.new()
 var mesh:=BoxMesh.new()
 mesh.size=s
 obj.mesh=mesh
 obj.material_override=m
 add_child(obj)
 obj.position=p
 if not solid:return
 var body:=StaticBody3D.new()
 add_child(body)
 body.position=p
 var col:=CollisionShape3D.new()
 var shape:=BoxShape3D.new()
 shape.size=s
 col.shape=shape
 body.add_child(col)

func install(section:Node3D)->void:
 section.add_child(self)
 name="QuarryReturn360"
 var floor:=lim("41374c","tile",.17)
 var casing:=lim("4a3c50","stone",.15)
 var end:=lim("34283d","brick",.15)
 var timber:=lim("5d4140","wood",.18)
 # The existing gate opens into a narrow, receding stone bay, not the void.
 slab(Vector3(0.,3.77,16.76),Vector3(4.40,.45,7.58),floor)
 for x in [-2.10,2.10]:
  slab(Vector3(x,4.63,16.76),Vector3(.32,1.30,7.56),casing)
  for y in [4.42,4.72]:slab(Vector3(x*.892,y,16.07),Vector3(.16,.18,6.17),timber,false)
  for z in [13.32,15.10,17.15,19.04]:
   slab(Vector3(x*.928,4.35,z),Vector3(.19,.71,.18),timber,false)
 slab(Vector3(0.,5.72,20.54),Vector3(4.37,3.55,.40),end)
 var shell:=SurfaceTool.new()
 shell.begin(Mesh.PRIMITIVE_TRIANGLES)
 shell.set_material(casing)
 for j in 16:
  var a:float=PI*j/16.
  var b:float=PI*(j+1)/16.
  var p:=Vector3(1.97*cos(a),5.24+1.97*sin(a),12.975)
  var q:=Vector3(1.97*cos(b),5.24+1.97*sin(b),12.975)
  for v in [p,q,q+Vector3.BACK*7.72,p,q+Vector3.BACK*7.72,p+Vector3.BACK*7.72]:shell.add_vertex(v)
 shell.generate_normals()
 var cap:=MeshInstance3D.new()
 cap.mesh=shell.commit()
 add_child(cap)
 for j in range(7):
  var y:=4.14+j*.37
  for i in 4:
   var x:float=-1.52+i*.91+.23*(j%2)
   slab(Vector3(x,y,20.29),Vector3(.866,.327,.15+absf(.14*sin(i*7.+j))),casing if (i+j)%3 else end,false)
 var glass:=lim("d29c71","metal",.92)
 slab(Vector3(-.84,5.61,18.95),Vector3(.13,.23,.13),glass,false)
 slab(Vector3(-.84,5.84,18.95),Vector3(.04,.23,.04),end,false)
 var lamp:=OmniLight3D.new()
 lamp.light_color=Color("dfac87")
 lamp.light_energy=.53
 lamp.omni_range=4.2
 add_child(lamp)
 lamp.position=Vector3(-.84,5.64,18.81)
