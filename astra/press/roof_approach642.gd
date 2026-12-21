extends Node3D
## A small run of iron cresting on the existing roof.
## Nothing changes the walkable surface or the documented city skyline.
func install(parent:Node3D,service_clear:=false):
 name="RoofApproach642"
 parent.add_child(self)
 var lead=material("544e54",preload("res://press/patina.png"))
 var finial=material("807061",preload("res://press/patina.png"))
 for z in [-4.,5.]:
  for i in 3:
   var x=15.+i*3.
   var rail_start:float=x+.03
   var rail_end:float=x+2.97
   var in_passage:bool=service_clear and z==5.
   # The preserved runs turn into physical capped stubs on either side of
   # the later passage, rather than passing invisibly through its floor.
   if in_passage:
    var spans:Array[Vector2]=[Vector2(rail_start,minf(rail_end,16.18)),Vector2(maxf(rail_start,19.65),rail_end)]
    for span in spans:
     if span.y<=span.x:continue
     var center:float=(span.x+span.y)*.5
     var width:float=span.y-span.x
     bar(Vector3(center,18.19,z),Vector3(width,.085,.088),lead)
     bar(Vector3(center,17.90,z),Vector3(width,.054,.072),lead)
   else:
    bar(Vector3(x+1.5,18.19,z),Vector3(2.94,.085,.088),lead)
    bar(Vector3(x+1.5,17.90,z),Vector3(2.94,.054,.072),lead)
   for j in 3:
    var post_x:float=x+.73+j*.76
    if in_passage and post_x>16.18 and post_x<19.65:continue
    var post=bar(Vector3(post_x,18.048,z),Vector3(.051,.33,.041),finial)
    post.rotation.z=.23 if (i+j)%2==0 else -.23
 if service_clear:
  for x in [16.14,19.69]:
   bar(Vector3(x,17.978,5.),Vector3(.076,.48,.079),lead)
   bar(Vector3(x,18.231,5.),Vector3(.122,.083,.105),finial)
func bar(p:Vector3,s:Vector3,m:StandardMaterial3D)->MeshInstance3D:
 var mesh=BoxMesh.new()
 mesh.size=s
 var inst=MeshInstance3D.new()
 inst.mesh=mesh
 inst.material_override=m
 add_child(inst)
 inst.position=p
 return inst
func material(c:String,tex:Texture2D)->StandardMaterial3D:
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(c)
 m.albedo_texture=tex
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 m.roughness=.91
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 return m
