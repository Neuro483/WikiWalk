extends Node3D
## A small, timed local incident alongside quieter work on the roofs.
const SURF=preload("res://art/surface914/surfaces.gd")
var city:Node3D
var kit:Node3D
var launch_bridge:Node3D
var river_sloop:Node3D
var birds:Array[Node3D]=[]
var cloths:Array[Array]=[]
var bird_starts:Array[Vector3]=[]
var bird_out:Array[Vector3]=[]
var launch_times:Array[float]=[535.76,535.96,536.17]
var wings:Array[Array]=[]
var cloth_shader:ShaderMaterial
const WOOD:=Color("796055")
const RIVER:float=-7.26

func mount(environment_city:Node3D)->void:
 city=environment_city
 city.add_child(self)
 name="ParisRoofWorkAndBridgeLife"
 cloth_shader=ShaderMaterial.new()
 var flutter:=Shader.new()
 flutter.code="""shader_type spatial;
 render_mode cull_disabled;
 uniform sampler2D linen : source_color;
 uniform float stamp=0.0;
 void vertex(){float d=UV.y*UV.y; VERTEX.z+=.115*d*sin(9.*UV.x+stamp*5.7)+.035*d*sin(UV.y*10.-stamp*9.); VERTEX.y+=.036*d*sin(5.*UV.x+stamp*5.7);}
 void fragment(){ALBEDO=texture(linen,UV*1.35).rgb*COLOR.rgb; ROUGHNESS=.89;}
 """
 cloth_shader.shader=flutter
 cloth_shader.set_shader_parameter("linen",preload("res://art/surface914/fabric.jpg"))

func roof_y(q:Vector3, base:Array[Vector3], mid:Array[Vector3], top:Array[Vector3], stepped:bool)->float:
 var strips:Array= [[base,mid],[mid,top]] if stepped else [[base,top]]
 var from:=q+Vector3.UP*18.
 for strip in strips:
  for i in 4:
   var j:=(i+1)%4
   for tri in [[strip[0][i],strip[0][j],strip[1][j]],[strip[0][i],strip[1][j],strip[1][i]]]:
    var hit:Variant=Geometry3D.ray_intersects_triangle(from,Vector3.DOWN,tri[0],tri[1],tri[2])
    if hit!=null:return hit.y
 for tri in [[top[0],top[1],top[2]],[top[0],top[2],top[3]]]:
  var hit:Variant=Geometry3D.ray_intersects_triangle(from,Vector3.DOWN,tri[0],tri[1],tri[2])
  if hit!=null:return hit.y
 return q.y-1.

func roof(p:Vector3,bw:float,bd:float,yaw:float,rise:float,v:int, base:Array[Vector3],mid:Array[Vector3],top:Array[Vector3])->void:
 if not (p.z>7. and p.z<23. and absf(p.x)>8. and absf(p.x)<24.) and not (p.z>-8. and p.z<-2. and absf(p.x)<14. and absf(p.x)>11.):return
 var f:=Vector3(cos(yaw),0.,-sin(yaw))
 var g:=Vector3(sin(yaw),0.,cos(yaw))
 var crest:=p+Vector3.UP*rise
 var stepped:=posmod(v,6)<3
 # Real prop meshes for the pots. Keep the existing masonry and capital.
 var pot:=preload("res://art/Prop_Chimney.gltf").instantiate() as Node3D
 add_child(pot)
 pot.position=crest-f*bw*.19-g*bd*.055
 pot.position.y=roof_y(pot.position,base,mid,top,stepped)-.10
 pot.scale=Vector3.ONE*(.53 if p.x<0. else .66)
 pot.rotation.y=yaw+.25
 # Side-facing copper-framed dormers on two slate slopes, separate from
 # the established dormers on the facing façade and from the stunt roof.
 if p.z>7. and p.z<17. and absf(p.x)>10. and absf(p.x)<16. and posmod(v,2)==0:
  var window:=preload("res://art/roof_red_dormer_window.glb").instantiate() as Node3D
  add_child(window)
  window.position=crest-f*bw*.12-g*bd*.36
  window.position.y=roof_y(window.position,base,mid,top,stepped)-.17
  window.scale=Vector3.ONE*.46
  window.rotation.y=yaw+PI
 if not ((p.x<0. and p.z>11. and p.z<15.) or (p.x>0. and p.z<0.)):return
 var centre:=crest+g*.36+Vector3.UP*.96
 var half:=minf(bw*.41,2.1)
 for sign in [-1.,1.]:
  var foot:Vector3=crest+f*half*sign+g*.36
  var low:=roof_y(foot,base,mid,top,stepped)-.095
  var high:=centre.y+.13
  city.box3(Vector3(foot.x,(low+high)*.5,foot.z),Vector3(.11,high-low,.115),"wood",WOOD,yaw)
  city.box3(foot+Vector3.UP*.98,Vector3(.11,.12,.19),"wood",WOOD,yaw)
  city.box3(Vector3(foot.x,low+.10,foot.z),Vector3(.23,.075,.49),"wood",WOOD,yaw+.11*sign)
 for i in 12:
  var s0:=float(i)/12.*2.-1.
  var s1:=float(i+1)/12.*2.-1.
  var a:=centre+f*s0*half+Vector3.DOWN*.10*(1.-s0*s0)
  var b:=centre+f*s1*half+Vector3.DOWN*.10*(1.-s1*s1)
  city.quad("wood",a+Vector3.UP*.024,b+Vector3.UP*.024,b,a,WOOD.darkened(.21))
  city.quad("wood",a+g*.02,b+g*.02,b,a,WOOD)
 for q in [[-.63,.67,.67,Color("d4bbb0")],[-.20,.84,.83,Color("f0dfc7")],[.29,.50,.53,Color("a7a5a6")],[.61,.71,.70,Color("e1cebb")]]:
  var strut:=float(q[0])
  var hanger:=Node3D.new()
  add_child(hanger)
  hanger.position=centre+f*strut*half+Vector3.DOWN*.10*(1.-strut*strut)
  hanger.rotation.y=yaw
  var m:=cloth_panel(q[1],q[2],q[3],posmod(v+int(strut*5.),7)*.137)
  hanger.add_child(m)
  cloths.append([hanger,yaw,strut])

func cloth_panel(w:float,h:float,shade:Color,phase:float)->MeshInstance3D:
 var st:=SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for j in 4:
  for i in 6:
   for c in [Vector2(0,0),Vector2(1,1),Vector2(1,0),Vector2(0,0),Vector2(0,1),Vector2(1,1)]:
    var u:float=(i+c.x)/6.
    var v:float=(j+c.y)/4.
    st.set_uv(Vector2(u,v))
    st.set_color(shade.darkened(.09*sin(u*32.+phase)*v))
    st.set_normal(Vector3.BACK)
    st.add_vertex(Vector3((u-.5)*w*(1.-.065*v),-v*h+.034*sin(u*9.+phase)*v,.038*sin(u*25.+phase)*v))
 var mesh:=MeshInstance3D.new()
 mesh.mesh=st.commit()
 mesh.material_override=cloth_shader
 return mesh

func ready_city()->void:
 kit=preload("res://studio.gd").new()
 add_child(kit)
 kit.keep_original_materials=true
 # Reuse the already loaded ready-made hull. A modest sloop passes below the bridge.
 river_sloop=kit.cast("Ship_Small",Vector3.ZERO,2.28,0.)
 launch_bridge=city.get_node("RetourSurLaSeine") as Node3D
 # The existing stonework top is at road y 4.70 in bridge-local coordinates.
 for i in 3:
  var p:=Vector3(-3.38+float(i)*.67,4.735,-.88+float(i%2)*.24)
  var b:Node3D=kit.cast("cast914/bird",Vector3.ZERO,.42+float(i%2)*.035,0.)
  var r:Skeleton3D=b.find_children("*","Skeleton3D",true,false)[0]
  var l:=r.find_bone("wing_root.L")
  var right:=r.find_bone("wing_root.R")
  wings.append([r,l,right,r.get_bone_pose_rotation(l),r.get_bone_pose_rotation(right)])
  b.name="BridgePigeon"+str(i)
  birds.append(b)
  bird_starts.append(p)
  bird_out.append(Vector3(2.4+1.80*i,9.0+i*.79,-5.7-i*.78))
  b.reparent(launch_bridge,false)
 tick(530.36)

func tick(t:float)->void:
 if not is_instance_valid(kit):return
 cloth_shader.set_shader_parameter("stamp",t-530.)
 for item in cloths:
  var anchor:Node3D=item[0]
  var yaw:float=item[1]
  var phase:float=item[2]
  anchor.rotation=Vector3(.12+.14*sin((t-530.)*4.4+phase*6.)+.04*sin(t*12.7),yaw,.045*sin(t*3.1+phase))
 # Downstream timber boat originates on the other side of the arched
 # crossing. Stone hides its mast and hull independently during transit.
 var z:=43.0-(t-530.36)*1.48
 # The authored bow points along its X axis; cross on the centre arch
 # normal, not through the right-hand pier.
 var slot:=launch_bridge.position.x+tan(launch_bridge.rotation.y)*(z-launch_bridge.position.z)
 var under:=smoothstep(21.,26.0,z)*(1.-smoothstep(34.1,38.3,z))
 river_sloop.position=Vector3(lerpf(city.bank(z)+2.67,slot,under),RIVER-.11+.035*sin(t*3.1),z)
 river_sloop.rotation=Vector3(.026*sin(t*1.9),lerp_angle(-PI*.5-atan((city.bank(z+1.)-city.bank(z-1.))*.5),-PI*.5+launch_bridge.rotation.y,under),.016*sin(t*2.7))
 for i in birds.size():
  var b:=birds[i]
  var tau:=t-launch_times[i]
  var p:=bird_starts[i]
  var q:=bird_out[i]
  var w:Array=wings[i]
  var skeleton:Skeleton3D=w[0]
  var takeoff:=smoothstep(0.,.16,tau)
  var flap:=lerpf(.88,.68*sin(tau*TAU*(5.2+.22*i)),takeoff)
  skeleton.set_bone_pose_rotation(w[1],w[3]*Quaternion(Vector3.FORWARD,flap))
  skeleton.set_bone_pose_rotation(w[2],w[4]*Quaternion(Vector3.FORWARD,-flap))
  var direction:=(q-p).normalized()
  var aim:=atan2(direction.x,direction.z)
  if tau<0.:
   b.position=p
   # Birds turn to the approaching wheels before leaving the stones.
   var attention:=smoothstep(-.52,0.,tau)
   b.rotation=Vector3(-.12*attention,lerp_angle(-.45+1.24*i+.23*sin(t*3.1+i),aim,attention),0.)
  else:
   var run:=tau-.13*(1.-exp(-tau/.13))
   var a:=1.-exp(-1.42*run)
   # After the leap the flock continues in depth. No pose reset, no
   # visibility gate, and no new cameo to disguise the departure.
   var drift:=maxf(0.,tau-.65)
   b.position=p+(q-p)*a+direction*drift*2.22+Vector3(.0,.21,-.37)*drift
   b.position.y+=.17*sin(tau*19.)*exp(-tau*2.1)
   b.rotation=Vector3(-.34*exp(-tau*2.)+.07*sin(tau*21.)*exp(-tau),atan2(direction.x,direction.z),.14*sin(tau*8.)*exp(-tau))
 kit.run(t)
