extends RefCounted

# Printed copies should replay the same collision, including its timing.
# Anchors are local to the two already-animated atlas leaves.
const GRESTIN=preload("res://press/geo4/grestin.png")
var tableaux:Array[Node3D]=[]
var cars:Array[Node3D]=[]
var arms:Array[Node3D]=[]
var sparks:Array[Node3D]=[]
var spark_bits:Array[Array]=[]
const GUARD=[preload("res://press/geo4/guard0.png"),preload("res://press/geo4/guard1.png")]
var guard:Node3D
var east_guard:Node3D
var undo1619:Node3D
var travel=preload("res://press/geoplus/nav.gd").new()

func roadside(atlas, parent:Node3D, at:float, second:bool)->void:
 var x:=1.52 if not second else -1.7
 var title:="ARSTOTZKA" if not second else "CITY 17"
 var p:=Vector3(x,1.56,at+.22)
 _sign(atlas,parent,p,title,1.46,"38443a" if not second else "384451")
 if second:
  east_guard=atlas.plate(GUARD[0],Vector3.ZERO,Vector2(.41,.64))
  east_guard.reparent(parent,false)
  east_guard.material_override.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  travel.roadside(atlas,parent,at)
  _alpha_benchmark(atlas,parent,at)
  preload("res://press/observer1414.gd").set_at(parent,Vector3(2.30,.005,at-2.85),-.40,1.23)
 if not second:
  var booth:Node3D=atlas.plate(GRESTIN,Vector3.ZERO,Vector2(.94,.66))
  booth.reparent(parent,false)
  booth.position=Vector3(x,.616,at+.225)
  booth.material_override.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  var shell:MeshInstance3D=atlas.block(parent,booth.position-Vector3(0,0,.108),Vector3(.96,.69,.19),"463b36")
  shell.material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
  atlas.block(parent,Vector3(x,.269,at+.122),Vector3(1.02,.051,.23),"665951")
  guard=atlas.plate(GUARD[0],Vector3.ZERO,Vector2(.41,.64))
  guard.reparent(parent,false)
  guard.material_override.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  _sign(atlas,parent,Vector3(-1.69,1.4,at+1.30),"GRAVITY FALLS",1.24,"454137")
  _route_finger(atlas,parent,Vector3(-3.01,.92,at+.39),"VICE CITY","←","7d4d70",.19)
  var first_exit:=_route_finger(atlas,parent,Vector3(-3.01,.69,at+.39),"SPRINGFIELD","←","887249",.19,false)
  undo1619=preload("res://press/geo4/undo1619.gd").new()
  undo1619.install(parent,first_exit)
  _route_finger(atlas,parent,Vector3(3.43,1.04,at+.08),"RACCOON CITY","→","51434b",-.15)
  _route_finger(atlas,parent,Vector3(3.43,.80,at+.08),"GOTHAM","→","455669",-.15,false)
  _route_directory(atlas,parent,Vector3(-3.74,2.08,at+1.86),.17,"←",["КВАЙАХОГ","БИКИНИ-БОТТОМ","ХИЛЛ-ВЭЛЛИ"],"534752")
  _route_directory(atlas,parent,Vector3(3.77,2.12,at+1.86),-.19,"→",["ЛИБЕРТИ-СИТИ","БОРАМИРСКАЯ ОБЛАСТЬ","ОМСК"],"425750")


func _route_finger(atlas,parent:Node3D,p:Vector3,title:String,arrow:String,color:String,yaw:float,pole:=true)->Node3D:
 var branch:=Node3D.new()
 branch.name=title.to_pascal_case()+"RouteFinger"
 parent.add_child(branch)
 branch.position=p
 branch.rotation.y=yaw
 if pole:atlas.block(branch,Vector3(0,-.37,-.04),Vector3(.063,.94,.062),"79735d")
 var wood:MeshInstance3D=atlas.block(branch,Vector3.ZERO,Vector3(1.09,.206,.068),color)
 wood.material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
 var text:Label3D=atlas.word(Vector3.ZERO,title,.113 if title.length()>10 else .127,"f3ddae")
 text.reparent(branch,false)
 text.position=Vector3(-.075 if arrow=="→" else .063,0,.041)
 text.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
 var tip:Label3D=atlas.word(Vector3.ZERO,arrow,.142,"f3ddae")
 tip.reparent(branch,false)
 tip.position=Vector3(.441 if arrow=="→" else -.444,0,.040)
 return branch


func _route_directory(atlas,parent:Node3D,p:Vector3,yaw:float,direction:String,places:Array,color:String)->void:
 var stand:=Node3D.new()
 stand.name="SurveyDirectory"+str(roundi(p.x))
 parent.add_child(stand)
 stand.position=p
 stand.rotation.y=yaw
 var board:MeshInstance3D=atlas.block(stand,Vector3.ZERO,Vector3(1.69,.75,.074),color)
 board.material_override.albedo_texture=preload("res://press/plank_flooring_04.png")
 # The easel's feet meet the stone verge; old low fingerposts remain separate.
 var height:=p.y-.259
 var footing:=-.54 if p.x<0. else .54
 atlas.block(stand,Vector3(footing,-height*.5,-.063),Vector3(.110,height,.115),"8f7e69")
 atlas.block(stand,Vector3(0.,-.231,-.053),Vector3(1.47,.087,.108),"9b7f66")
 for x in [-.77,.77]:
  for y in [-.297,.290]:
   atlas.block(stand,Vector3(x,y,.048),Vector3(.038,.041,.018),"bc9e6d")
 for j in 3:
  var y:=.23-float(j)*.232
  if j>0:atlas.block(stand,Vector3(0.,y+.111,.041),Vector3(1.55,.012,.007),"9b856d")
  var text:Label3D=atlas.word(Vector3.ZERO,places[j],.112 if places[j].length()>15 else .141,"f7e4bf")
  text.reparent(stand,false)
  text.position=Vector3(-.092 if direction=="→" else .087,y,.047)
  text.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
  var arrow:Label3D=atlas.word(Vector3.ZERO,direction,.157,"f7e4bf")
  arrow.reparent(stand,false)
  arrow.position=Vector3(.701 if direction=="→" else -.700,y,.047)
  arrow.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST

func _alpha_benchmark(atlas,parent:Node3D,at:float)->void:
 var post:=Node3D.new()
 post.name="HistoricalAlphaSeedMarker"
 parent.add_child(post)
 post.position=Vector3(-2.98,.83,at+.58)
 post.rotation.y=.30
 atlas.block(post,Vector3(0.,-.405,-.025),Vector3(.080,.435,.082),"8e8174")
 var body:MeshInstance3D=atlas.block(post,Vector3.ZERO,Vector3(1.34,.43,.075),"695848")
 body.material_override.albedo_texture=preload("res://press/patina.png")
 for j in 3:
  var label:Label3D=atlas.word(Vector3.ZERO,["ALPHA 1.0.16_02","478868574082066804","X 5.06   Z −298.54"][j],[.114,.112,.090][j],"f2dfb6")
  label.reparent(post,false)
  label.position=Vector3(0.,.132-.132*j,.045)
  label.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST

func _sign(atlas,parent:Node3D,p:Vector3,title:String,width:float,col:String)->void:
 atlas.block(parent,p-Vector3(0,.51,.025),Vector3(.045,1.46,.06),"676354")
 atlas.block(parent,p,Vector3(width,.29,.04),col)
 var text:Label3D=atlas.word(p+Vector3(0,0,.025),title,minf(.18,width/(title.length()*.57)),"eee0bb")
 text.reparent(parent,false)
 text.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST

func duplicate(atlas, leaf:Node3D,i:int)->void:
 travel.rig(atlas,leaf,i)
 var pocket:=Node3D.new()
 pocket.name="SameTrafficIncident%d"%i
 leaf.add_child(pocket)
 pocket.position=Vector3(-.14,-1.58,.44)
 pocket.rotation.x=.44
 tableaux.append(pocket)
 var dir:=1.0 if i==0 else -1.0
 var board:Node3D=atlas.block(pocket,Vector3(0,-.061,0),Vector3(2.40,.11,.63),"535b66")
 var surface=preload("res://art/surface914/surfaces.gd")
 surface.apply(board.material_override,"stone",.75)
 for k in 6:
  atlas.block(pocket,Vector3(-.96+k*.384,.001,.24),Vector3(.19,.012,.025),"d0bc7f")
 atlas.block(pocket,Vector3(dir*.58,.11,-.079),Vector3(.08,.26,.1),"937c59")
 var bar:=Node3D.new()
 pocket.add_child(bar)
 bar.position=Vector3(dir*.58,.231,-.079)
 arms.append(bar)
 for k in 5:
  var stripe:MeshInstance3D=atlas.block(bar,Vector3(-dir*(.035+k*.075),0,.017+k*.04),Vector3(.089,.055,.057),"f5d894" if k%2==0 else "a14958")
  stripe.rotation.y=dir*.49
 var kit=preload("res://studio.gd").new()
 pocket.add_child(kit)
 kit.keep_original_materials=true
 var car:Node3D=kit.cast("car2-trb1-2008",Vector3.ZERO,.28,-dir*PI/2.)
 cars.append(car)
 var spark:=Node3D.new()
 pocket.add_child(spark)
 spark.position=Vector3(dir*.43,.24,.14)
 sparks.append(spark)
 var bits:Array[Node3D]=[]
 for k in 3:
  var shard:Node3D=atlas.block(spark,Vector3.ZERO,Vector3(.09,.022,.012),"ffdc8a" if k!=1 else "ffebac")
  bits.append(shard)
 spark_bits.append(bits)
 spark.hide()
 pocket.hide()

func play(t:float)->void:
 travel.play(t)
 if is_instance_valid(undo1619):undo1619.sample(t)
 if is_instance_valid(guard):
  var patrol:=smoothstep(141.12,143.40,t)
  guard.position=Vector3(lerpf(2.36,2.13,patrol),.60,lerpf(-11.64,-10.65,patrol))
  guard.material_override.albedo_texture=GUARD[int(floor(t*5.))%2 if patrol>0. and patrol<1. else 0]
 if is_instance_valid(east_guard):
  var patrol:=smoothstep(143.72,146.00,t)
  east_guard.position=Vector3(lerpf(-2.33,-2.16,patrol),.60,lerpf(-18.54,-17.55,patrol))
  east_guard.material_override.albedo_texture=GUARD[int(floor((t-2.60)*5.))%2 if patrol>0. and patrol<1. else 0]
 # Exact same deceleration, shock, and dying lever bounce on the mirrored roads.
 var drive:=smoothstep(136.38,138.39,t)
 var jolt:=smoothstep(138.39,138.49,t)
 var settle:=smoothstep(138.49,139.15,t)
 var tremor:=sin((t-138.49)*26.)*jolt*(1.-settle) if t>=138.49 else 0.
 var fleck:=clampf((t-138.38)/.265,0.,1.)
 for i in tableaux.size():
  var dir:=1.0 if i==0 else -1.0
  var tableau:=tableaux[i]
  var fade:=smoothstep(135.95,136.43,t)*(1.-smoothstep(140.38,141.20,t))
  tableau.visible=fade>.003
  tableau.scale=Vector3.ONE*maxf(.001,fade*1.14)
  var car:=cars[i]
  car.position=Vector3(dir*(lerpf(-.91,.158,drive)-.19*jolt+.031*settle),.020+.018*sin(jolt*PI),.075+.069*jolt-.024*settle)
  car.rotation=Vector3(0,dir*(-PI/2.+.55*jolt-.17*settle),dir*(-.15*sin(jolt*PI)+.061*tremor))
  arms[i].rotation.z=dir*(1.09*jolt-.61*settle+.24*tremor)
  sparks[i].visible=fleck>0. and fleck<1.
  for k in 3:
   var edge:Node3D=spark_bits[i][k]
   var angle:float=1.09+.54*k
   var reach:float=(.19+.051*k)*fleck
   edge.position=Vector3(dir*cos(angle)*reach,sin(angle)*reach,.015+.018*k)
   edge.rotation.z=atan2(sin(angle),dir*cos(angle))
   edge.scale.x=maxf(.02,sin(fleck*PI)*(1.56-.17*k))
