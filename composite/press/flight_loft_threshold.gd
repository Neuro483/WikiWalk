extends Node3D
## The lit upper landing of the photo arcade, seen first from the air.
## Fixed in both sets; the departure's last meters carry the descent to it.
const ROCK=preload("res://art/surface914/stone.jpg")
const METAL=preload("res://art/surface914/metal.jpg")
const OUT_EYE:=Vector3(-19.37569,123.25815,-90.)
const IN_EYE:=Vector3(-3.589525,8.958205,4.61593)
const OUT_DIR:=Vector3(-.710,0.,-.704)
const IN_DIR:=Vector3(.889,0.,.458)
var wash:OmniLight3D
static func sample_on(parent:Node3D,t:float,outbound:bool)->void:
 var old:=parent.get_node_or_null("FlightLoftThreshold") as Node3D
 if not old:
  old=load("res://press/flight_loft_threshold.gd").new()
  parent.add_child(old)
  old.install(outbound)
 old.show()
 old.wash.light_energy=.33+.52*smoothstep(462.,463.17,t)
func make(color:String,tex:Texture2D,uv:Vector2=Vector2.ONE)->StandardMaterial3D:
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(color)
 m.albedo_texture=tex
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.disable_fog=true
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
 m.uv1_scale=Vector3(uv.x,uv.y,1.)
 return m
func box(at:Vector3,siz:Vector3,mat:Material,roll:=0.)->void:
 var mesh:=BoxMesh.new()
 mesh.size=siz
 var o:=MeshInstance3D.new()
 o.mesh=mesh
 o.material_override=mat
 o.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 o.position=at
 o.rotation.z=roll
 add_child(o)
func install(outbound:bool)->void:
 name="FlightLoftThreshold"
 global_transform=Transform3D(Basis.looking_at((OUT_DIR if outbound else IN_DIR).normalized(),Vector3.UP),OUT_EYE if outbound else IN_EYE)
 var limestone:=make("606d93",ROCK,Vector2(1.7,1.2))
 var lit_edge:=make("a19ba1",ROCK)
 var oak:=make("5b5677",ROCK)
 var rail:=make("51485f",METAL)
 var rail_rim:=make("847785",METAL)
 var lit:=make("ffcb83",null)
 if outbound:
  # Narrow stone pavilion borne by a planted tower outside the aerial roofs.
  var tower:=make("57546a",ROCK,Vector2(2.2,5.2))
  box(Vector3(0.,-13.26,.34),Vector3(3.21,23.1,5.09),tower)
  box(Vector3(0.,-2.37,.34),Vector3(3.64,.33,5.41),limestone)
  for side in [-1,1]:
   for z in [-2.1,2.77]:
    box(Vector3(float(side)*1.48,-12.1,z),Vector3(.34,21.5,.39),limestone)
   for y in [-4.6,-7.2,-9.8,-12.4]:
    box(Vector3(float(side)*1.614,y,-.28),Vector3(.10,.99,.43),rail)
    box(Vector3(float(side)*1.696,y-.535,-.28),Vector3(.15,.093,.65),lit_edge)
 # Height is the existing balcony datum. Small continuous tiles and a
 # distinct stone edge read in an ordinary frame as well as right below.
 box(Vector3(0.,-1.665,.34),Vector3(3.43,.16,5.50),limestone)
 for j in 8:
  var z:=-2.13+.666*float(j)
  box(Vector3(0.,-1.581,z),Vector3(3.41,.016,.028),oak)
  box(Vector3(0.,-1.573,z+.332),Vector3(.055,.014,.055),rail_rim,PI/4.)
 for side in [-1,1]:
  var x:=float(side)
  box(Vector3(x*1.72,-1.471,.34),Vector3(.22,.24,5.5),lit_edge)
  box(Vector3(x*1.71,-.622,.34),Vector3(.13,.095,5.41),rail_rim)
  for z in [-2.32,-1.73,-1.14,-.55,.04,.63,1.22,1.81,2.40,2.99]:
   box(Vector3(x*1.71,-1.033,z),Vector3(.065,.80,.07),rail)
  for z in [-1.40,1.67]:
   box(Vector3(x*1.78,-.235,z),Vector3(.38,2.77,.41),limestone)
   box(Vector3(x*1.78,1.193,z),Vector3(.46,.13,.50),lit_edge)
  box(Vector3(x*1.68,.721,-.29),Vector3(.12,.81,.11),rail)
  box(Vector3(x*1.68,1.172,-.29),Vector3(.24,.27,.25),lit)
  box(Vector3(x*1.68,1.337,-.29),Vector3(.35,.061,.36),rail)
  box(Vector3(x*1.68,1.008,-.29),Vector3(.35,.06,.36),rail)
 for z in [-1.4,1.67]:
  for j in 13:
   var a:=PI*float(j)/12.
   box(Vector3(1.78*cos(a),1.25+1.01*sin(a),z),Vector3(.47,.25,.41),limestone,atan2(1.01*cos(a),-1.78*sin(a)))
 # The roof has ribs and an open railing, not a tube filling the view.
 box(Vector3(0.,2.44,.32),Vector3(3.80,.22,4.91),oak)
 for z in [-1.7,-.85,.0,.85,1.70,2.55]:
  box(Vector3(0.,2.29,z),Vector3(3.68,.136,.14),rail)
 wash=OmniLight3D.new()
 add_child(wash)
 wash.position=Vector3(.19,1.72,-.31)
 wash.light_color=Color("f7bb89")
 wash.omni_range=3.0
 wash.shadow_enabled=false
