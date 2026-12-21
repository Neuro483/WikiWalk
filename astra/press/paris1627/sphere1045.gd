extends Node3D
## Reach behind the established direction. No camera movement, overlays or sound cues.
const W:float=-7.26
const PHOTO=preload("res://press/paris1627/PH24516-distant.png")
var kit:Node3D
var lookout:Node3D
var courier:Node3D
var cart:Node3D
var mare:Node3D
var watch:AnimationPlayer

func setup(city:Node3D)->void:
 city.add_child(self)
 name="RearParallax1045"
 distant_photo()
 rear_reach(city)
 kit=preload("res://studio.gd").new()
 add_child(kit)
 lookout=kit.cast("worker",Vector3(.10,.018,8.48),1.68,1.52,"walk")
 var candidates:=lookout.find_children("*","AnimationPlayer",true,false)
 if not candidates.is_empty():watch=candidates[0] as AnimationPlayer
 # The imported wagon travels on the roadway already built for the bridge.
 var bridge:=city.get_node("RetourSurLaSeine") as Node3D
 courier=Node3D.new()
 bridge.add_child(courier)
 var road_kit=preload("res://studio.gd").new()
 courier.add_child(road_kit)
 mare=road_kit.cast("Horse",Vector3(1.38,0.,0.),1.81,PI*.5,"Walk")
 cart=road_kit.cast("Prop_Wagon",Vector3(-1.26,0.,0.),1.18,PI*.5)
 courier.set_meta("motion_kit",road_kit)
 var wood=StandardMaterial3D.new()
 wood.albedo_color=Color("4e4143")
 for s in [-.29,.29]:
  var bar:=BoxMesh.new()
  bar.size=Vector3(1.38,.043,.039)
  var o:=MeshInstance3D.new()
  o.mesh=bar
  o.material_override=wood
  courier.add_child(o)
  o.position=Vector3(.34,.52,s)
 beat(530.36)

func beat(t:float)->void:
 if not is_instance_valid(lookout):return
 var walk:=smoothstep(530.57,534.13,t)
 var start:=Vector3(.10,.019,8.45)
 var stop:=Vector3(5.43,.019,10.43)
 lookout.position=start.lerp(stop,walk)
 lookout.rotation.y=lerpf(.81,-2.62,smoothstep(533.78,534.57,t))
 if watch:
  if t<534.08:
   if watch.assigned_animation!="walk":watch.play("walk")
   watch.seek(fposmod(walk*3.59,watch.get_animation("walk").length),true)
  else:
   if watch.assigned_animation!="idle":watch.play("idle")
   watch.seek(fposmod(t-534.08,watch.get_animation("idle").length),true)
 var lift:=sin(PI*smoothstep(533.6,538.68,t))
 lookout.rotation.x=.105*lift
 # +/-11 m centre reserve: horse and wheels do not leave the bridge at either cut.
 var cross:=clampf((t-530.36)/19.61,0.,1.)
 courier.position=Vector3(lerpf(-11.25,10.30,cross),4.70,-.34)
 var move_kit=courier.get_meta("motion_kit")
 move_kit.run(540.+cross*24.)

func edge(z:float,city:Node3D)->float:
 return city.bank(z)+2.35*smoothstep(31.,87.,z)

func rear_reach(city:Node3D)->void:
 var source:=city.get_node("Seine") as MeshInstance3D
 var st:=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 st.set_material(source.mesh.surface_get_material(0))
 for j in 17:
  var z:=31.+j*4.
  var next:=z+4.
  var a:=edge(z,city)
  var b:=edge(next,city)
  for point in [Vector3(a-10.,W,z),Vector3(b+10.,W,next),Vector3(a+10.,W,z),Vector3(a-10.,W,z),Vector3(b-10.,W,next),Vector3(b+10.,W,next)]:
   st.set_normal(Vector3.UP)
   st.set_uv(Vector2(point.x,point.z)*.056)
   st.add_vertex(point)
  for k in [-1.,1.]:
   var p:=Vector3(a+k*10.,W+.77,z)
   var q:=Vector3(b+k*10.,W+.77,next)
   var o:=Vector3(k*2.45,0,0)
   city.quad("quay",p+Vector3.DOWN*1.1,q+Vector3.DOWN*1.1,q,p,Color("bead99"))
   city.quad("quay",p,q,q+o,p+o,Color("b8a797"))
   city.quad("road",p+o,q+o,q+2.35*o,p+2.35*o,Color("94877f"))
 var mesh:=MeshInstance3D.new()
 mesh.name="SeineAfterBridge"
 mesh.mesh=st.commit()
 mesh.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(mesh)
 # Actual 3D second crossing hides the end of the new reach under a roofline.
 preload("res://press/paris_river1627.gd").build(self,Vector3(edge(98.,city),W,98.2),-.10,32.,5.3)
 for i in 8:
  var z:float=67.+i*5.2
  for side in [-1.,1.]:
   var x:float=edge(z,city)+side*(19.5+.85*sin(i*1.5))
   city.building(Vector3(x,-1.47+.7*sin(i*1.9+side),z),6.2,5.3,.15,false,334+i)
 for i in 5:
  var z:float=103.+6.*i
  var x:float=edge(97.,city)-14.+i*4.9
  city.building(Vector3(x,-1.85+1.15*sin(i),z),8.,6.5,.20,false,410+i)
 # A few broken Haussmann blocks below the west view, not another background plane.
 var blocks:=[Vector2(-40.,8.),Vector2(-58.,12.5),Vector2(-77.,13.6),Vector2(-94.,17.8),Vector2(-115.,23.),Vector2(-135.,29.),Vector2(-64.,29.9),Vector2(-83.,37.),Vector2(-113.,43.),Vector2(-142.,51.),Vector2(-100.,61.)]
 for i in blocks.size():
  var b:Vector2=blocks[i]
  for j in 3:
   var p:=Vector3(b.x+j*4.9,-1.63+1.03*sin(i*1.35+j*.92),b.y+(j-1)*1.25)
   city.building(p,4.30+.24*sin(j+i),5.87,.15+.17*sin(i),false,500+3*i+j)

 # The remaining rose-coloured shelf sits west of the launch, between
 # the first diagonal alleys. Broken courtyards give it depth; no skyline wall.
 var west:=[
  Vector3(-71.,-1.42,5.1),Vector3(-82.,-2.0,3.8),Vector3(-91.4,-1.68,6.6),
  Vector3(-101.5,-1.89,2.2),Vector3(-112.1,-1.32,6.9),Vector3(-125.4,-1.36,5.8),Vector3(-140.8,-1.91,8.0),
  Vector3(-100.,-1.49,-5.3),Vector3(-118.4,-1.63,-3.3),Vector3(-135.5,-1.48,-5.9),Vector3(-151.4,-1.52,-2.),
  Vector3(-142.3,-1.9,14.4),Vector3(-154.5,-1.73,19.5),Vector3(-163.2,-2.36,10.7),
  Vector3(-34.8,-1.80,.1),Vector3(-42.9,-1.67,-4.8),Vector3(-51.5,-2.24,2.1),
  Vector3(-54.5,-1.72,-10.7),Vector3(-64.7,-1.60,-5.7),Vector3(-71.5,-1.81,-12.1),
  Vector3(-81.8,-1.26,-19.3),Vector3(-90.7,-2.1,-13.3),Vector3(-96.4,-1.79,-20.3),
  Vector3(-114.8,-1.88,-22.3),Vector3(-120.0,-2.23,-31.0)
 ]
 for i in west.size():
  var p:Vector3=west[i]
  var yaw:float=.15+.27*sin(i*1.77)
  for j in (2 if i%4==0 else 3):
   var u:float=(float(j)-.8)*4.65
   var q:=p+Vector3(u,.28*sin(i+j),0.).rotated(Vector3.UP,yaw)
   city.building(q,4.21+.18*sin(i+j*3.),5.58+.49*cos(i*2.+j),yaw,false,632+i*4+j)

func distant_photo()->void:
 var st:=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 52:
  var a0:=float(j)/52.
  var a1:=float(j+1)/52.
  var a:=lerpf(-1.54,1.54,a0)
  var b:=lerpf(-1.54,1.54,a1)
  var r:=326.
  var p:=Vector3(r*sin(a),-14.,r*cos(a))
  var q:=Vector3(r*sin(b),-14.,r*cos(b))
  var rise:=Vector3.UP*39.
  for x in [[p,Vector2(a0,1.)],[q,Vector2(a1,1.)],[q+rise,Vector2(a1,0.)],[p,Vector2(a0,1.)],[q+rise,Vector2(a1,0.)],[p+rise,Vector2(a0,0.)]]:
   st.set_uv(x[1])
   st.add_vertex(x[0])
 var m:=StandardMaterial3D.new()
 m.albedo_texture=PHOTO
 m.albedo_color=Color(.84,.80,.85)
 m.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 m.disable_fog=true
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 m.render_priority=18
 st.set_material(m)
 var prop:=MeshInstance3D.new()
 prop.name="PH24516_AuthenticParisDistance"
 prop.mesh=st.commit()
 prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(prop)
