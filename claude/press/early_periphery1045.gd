extends RefCounted
## Existing scanned assets and the original architecture kit continue
## behind the print room and behind the first street, outside the route.
const STUDIO=preload("res://studio.gd")
const FOLIO=preload("res://art/dictionary915/hughes_1903_v2_scan-024.jpg")
var citykit:Node3D
var librarykit:Node3D
var runner:Node3D
var clerk:Node3D
var relay:Node3D
var escaped_pages:Array[MeshInstance3D]=[]
var tray:Node3D
var volume:Node3D
var cross_lamp:OmniLight3D
var clerk_lamp:OmniLight3D

func house(tool,parent:Node3D,x:float,y:float,z:float,d:Vector3,c:String,tex:String)->MeshInstance3D:
 return tool.box(parent,x,y,z,d.x,d.y,d.z,c,tex)

func city(tool,parent:Node3D)->void:
 citykit=STUDIO.new()
 citykit.name="TheBackOfTheEarlyWebStreet"
 parent.add_child(citykit)
 citykit.keep_original_materials=true
 # Join the existing pavers at Z=7 and leave an actual bent service street.
 house(tool,citykit,0.,-.19,13.50,Vector3(10.98,.32,13.02),"a192ba","stone_floor")
 house(tool,citykit,-.74,-.155,21.5,Vector3(13.13,.30,4.2),"9284a3","stone_floor")
 house(tool,citykit,-6.5,-.17,25.9,Vector3(7.10,.28,5.15),"78677e","old_wood_floor")
 # Two unlike service façades lean into the old avenue's stonework.
 for side in [-1,1]:
  var x:=float(side)*5.92
  var scale:=float(side)
  for j in 3:
   var z:=7.35+4.0*j
   var height:=5.4+.83*float((j+side+3)%3)
   citykit.cast("Wall_UnevenBrick_Window_Wide_Round",Vector3(x,.0,z),height,-scale*PI*.5)
   citykit.cast("Wall_Plaster_WoodGrid",Vector3(x+scale*1.43,height-.16,z+.84),2.85+.9*j,-scale*PI*.5)
   if j!=1:citykit.cast("window_rounded",Vector3(x-scale*.18,1.90,z),1.81,-scale*PI*.5)
   citykit.cast("Roof_RoundTiles_6x6",Vector3(x+scale*1.62,height+2.10,z),2.18,-scale*PI*.5)
  citykit.cast("Lantern_Wall",Vector3(x-scale*.42,2.52,10.43),.64,-scale*PI*.5)
  tool.glow(citykit,Vector3(x-scale*.91,2.78,10.36),"ffaf89" if side<0 else "89c4ff",2.,5.42)
 var arch:Node3D=citykit.cast("stone_archway",Vector3(-1.6,0.,18.7),5.18,PI)
 arch.scale.x*=1.46
 citykit.cast("Wall_UnevenBrick_Straight",Vector3(4.21,.0,18.86),5.12,PI)
 citykit.cast("Wall_UnevenBrick_Straight",Vector3(2.24,0.,23.0),5.87,PI-.44)
 citykit.cast("Wall_Arch",Vector3(-6.07,0.,23.02),4.18,-PI*.37)
 citykit.cast("Crate_Wooden",Vector3(-4.3,.01,17.04),.75,1.06)
 citykit.cast("Prop_Wagon",Vector3(3.92,.025,15.7),1.28,-.85)
 citykit.cast("CandleStick_Triple",Vector3(-2.87,.01,22.37),1.21,.14)
 cross_lamp=tool.glow(citykit,Vector3(-2.23,2.35,20.72),"ffc484",2.5,6.76)
 runner=citykit.cast("worker",Vector3(-2.38,.025,16.3),1.64,.58,"Walk")
 # File relay: use the same archived page as the street, facing its rear court.
 relay=Node3D.new()
 citykit.add_child(relay)
 relay.position=Vector3(-2.35,1.00,15.92)
 var paper=tool.panel(relay,Vector3.ZERO,.45,.28,tool.print_material("w0","net"))
 paper.rotation.x=-.26
 # Two loose leaves travel in world space, rather than snapping out of
 # existence with the bundle. Until the gust they are clipped to its back.
 for i in range(4):
  var leaf:MeshInstance3D=tool.panel(citykit,Vector3.ZERO,.49-.06*(i%2),.33-.04*(i%2),tool.print_material("w0","net"))
  leaf.name="CourierLooseFolio%d"%i
  escaped_pages.append(leaf)

func library(tool,parent:Node3D)->void:
 librarykit=STUDIO.new()
 librarykit.name="OpenPrintRoom"
 parent.add_child(librarykit)
 librarykit.keep_original_materials=true
 # The margins become a real room at the same scale as the oversized leaf.
 for side in [-1,1]:
  var x:=float(side)*7.42
  house(tool,librarykit,x,3.98,.35,Vector3(.34,7.99,19.34),"726063","old_wood_floor")
  house(tool,librarykit,x-float(side)*.15,5.95,.35,Vector3(.38,.25,19.23),"976345","old_wood_floor")
  for z in [-6.25,-2.5,2.35,6.45]:
   house(tool,librarykit,x-float(side)*.16,4.16,z,Vector3(.28,8.29,.31),"704e44","old_wood_floor")
  librarykit.cast("Wall_UnevenBrick_Window_Wide_Round",Vector3(x-float(side)*.07,4.22,5.55),2.88,-float(side)*PI*.5)
  librarykit.cast("window_rounded",Vector3(x-float(side)*.17,4.30,5.55),1.42,-float(side)*PI*.5)
  tool.glow(librarykit,Vector3(x-float(side)*.81,5.28,5.43),"e6a970",1.24,3.38)
  # Roof spans end in thin dark timber, not a featureless ceiling plate.
  for z in [-7.46,-3.22,.84,4.85,8.81]:
   var beam:=house(tool,librarykit,float(side)*3.81,7.74,z,Vector3(7.86,.37,.31),"785244","old_wood_floor")
   beam.rotation.z=-.12*float(side)
  var panel:=house(tool,librarykit,float(side)*3.66,8.15,.42,Vector3(7.90,.30,19.72),"775b56","old_wood_floor")
  panel.rotation.z=-.10*float(side)
 var rear_arch:Node3D=librarykit.cast("stone_archway",Vector3(-1.68,.0,8.85),4.38,PI)
 rear_arch.scale.x*=1.38
 house(tool,librarykit,0.,-.22,12.07,Vector3(12.9,.40,4.74),"75645a","old_wood_floor")
 house(tool,librarykit,5.07,4.16,9.12,Vector3(4.84,8.31,.37),"735f5b","old_wood_floor")
 house(tool,librarykit,-5.75,4.16,9.12,Vector3(3.21,8.31,.37),"67555c","old_wood_floor")
 house(tool,librarykit,-.78,6.19,9.12,Vector3(6.75,3.75,.39),"755a55","old_wood_floor")
 house(tool,librarykit,0.,4.16,-9.41,Vector3(14.98,8.31,.37),"6a5559","old_wood_floor")
 house(tool,librarykit,-1.62,2.19,13.43,Vector3(4.88,4.37,.42),"62504e","mossy_brick")
 librarykit.cast("Bookcase_2",Vector3(-1.8,.0,12.89),4.05,PI)
 librarykit.cast("Lantern_Wall",Vector3(-3.75,2.78,11.44),.64,PI/2.)
 tool.glow(librarykit,Vector3(-3.50,3.08,11.50),"dda879",2.6,4.91)
 var desk=librarykit.cast("Workbench_Drawers",Vector3(3.14,.0,6.58),1.16,PI)
 var book=librarykit.cast("Book_Stack_2",Vector3(3.53,1.16,6.52),.47,-.25)
 librarykit.cast("Scroll_1",Vector3(2.62,1.16,6.67),.29,-.24)
 librarykit.cast("Chair_1",Vector3(3.23,.0,7.56),1.17,PI)
 clerk=librarykit.cast("worker",Vector3(3.06,0.,5.66),1.76,PI-.11,"idle")
 tray=Node3D.new()
 librarykit.add_child(tray)
 tray.position=Vector3(3.10,1.187,6.43)
 volume=tool.panel(tray,Vector3.ZERO,.53,.74,tool.folio_mat(FOLIO))
 volume.rotation.x=-PI*.5
 clerk_lamp=tool.glow(librarykit,Vector3(3.05,2.58,6.33),"ffca85",2.37,4.35)
 librarykit.cast("CandleStick_Triple",Vector3(2.38,1.14,6.87),.46,.38)
 librarykit.cast("Crate_Wooden",Vector3(4.28,.0,7.97),.88,.27)

func sample_street(t:float)->void:
 if not is_instance_valid(runner):return
 var p:=smoothstep(19.25,28.96,t)
 runner.position=Vector3(lerpf(-2.38,-1.29,p),.025,lerpf(16.24,20.93,p))
 runner.rotation.y=.17+1.93*smoothstep(25.93,28.92,t)
 citykit.run(t-18.0)
 relay.position=runner.position+Vector3(-.25,1.16,.19)
 relay.rotation.y=runner.rotation.y+.44
 relay.rotation.z=.12*sin((t-19.25)*4.2)
 relay.visible=t>=19.19 and t<29.02
 sample_courier_gust(t)
 cross_lamp.light_energy=2.24+.19*sin(t*2.9)+.25*sin(p*PI)

func sample_courier_gust(t:float)->void:
 var gust:=24.02
 var notice:=smoothstep(gust+.12,gust+.31,t)*(1.-smoothstep(gust+.72,gust+1.40,t))
 runner.rotation.y-=.53*notice
 runner.rotation.z=.070*notice
 for i in range(escaped_pages.size()):
  var leaf:=escaped_pages[i]
  if i>=2:
   # The same gust carries loose flyers off the pavement nearer the arch.
   # The take samples the landing analytically, including after a seek.
   var j:=i-2
   var draft:=clampf((t-gust-.21*j)/1.52,0.,1.)
   var lift:=pow(sin(draft*PI),1.25)
   var roll:=smoothstep(0.,1.,draft)
   leaf.visible=t>=23.60
   leaf.position=Vector3(1.11+.42*j,.025,-7.53+.66*j).lerp(Vector3(2.31+.46*j,.027,-5.64+.65*j),roll)+Vector3(-.25*lift,.81*lift,.63*lift)
   leaf.rotation=Vector3(-PI*.5+lift*cos(draft*8.+j)*1.30,.42*j-lift*1.72,.41+lift*sin(draft*13.+j)*.95)
   continue
  var launch:=gust+.12*i
  var settle:=launch+1.27+.35*i
  var flight:=clampf((t-launch)/(settle-launch),0.,1.)
  leaf.visible=t>=19.19
  if t<launch:
   leaf.position=relay.position+Vector3(.007+i*.022,.022-i*.034,.028+i*.063)
   leaf.rotation=relay.rotation+Vector3(-.25,.04*(i+1),-.12)
   continue
  var step:=smoothstep(19.25,28.96,launch)
  var start:=Vector3(lerpf(-2.38,-1.29,step)-.24,1.19,lerpf(16.24,20.93,step)+.22)
  var end:=Vector3(-4.52+.58*i,.014+.005*i,18.42+1.20*i)
  var p:=1.-pow(1.-flight,1.46)
  var airborne:=sin(flight*PI)
  leaf.position=start.lerp(end,p)+Vector3(-.24*airborne,.67*airborne,.34*airborne)
  leaf.rotation=Vector3(lerpf(-.25,-PI*.5,p)+.86*airborne*sin(flight*9.5),-.40-.41*p+.52*airborne,.66*airborne*cos(flight*11.)+.16*i*(1.-p))

func sample_room(t:float)->void:
 if not is_instance_valid(clerk):return
 var p:=smoothstep(90.34,97.86,t)
 librarykit.run(t-87.39)
 clerk.rotation.y=PI-.11-.31*sin(p*PI)
 clerk.rotation.z=.035*sin(p*PI)
 tray.position.x=3.10-.34*sin(p*PI)
 tray.position.y=1.187+.13*sin(p*PI)
 tray.rotation.x=.22*sin(p*PI)
 clerk_lamp.light_energy=2.13+.45*sin(p*PI)+.12*sin(t*7.)

func dovecote(w:Node3D,shift:int)->void:
 var yard=STUDIO.new()
 yard.name="WorkingDovecoteYard"
 yard.keep_original_materials=true
 w.add_child(yard)
 var a:MeshInstance3D=w.part(yard,Vector3(.4,-.038,10.94),Vector3(10.3,.06,7.85),"786354")
 preload("res://art/surface914/surfaces.gd").apply(a.material_override,"stone",.78)
 var fen:Node3D=yard.cast("stone_archway",Vector3(.38,.022,10.22),3.12,PI)
 fen.scale.x*=1.33
 for side in [-1,1]:
  yard.cast("Wall_UnevenBrick_Straight",Vector3(float(side)*3.54,.02,10.27),3.51,PI)
  yard.cast("Roof_RoundTiles_6x6",Vector3(float(side)*4.12,3.43,10.69),1.22,PI)
  yard.cast("Wall_UnevenBrick_Window_Wide_Round",Vector3(float(side)*5.14,0.,12.17),3.81,-float(side)*PI*.5)
  yard.cast("CommonTree_1",Vector3(float(side)*7.08,.015,15.95),4.99+float(side)*.53,float(side)*1.44)
  yard.cast("Lantern_Wall",Vector3(float(side)*1.99,2.01,10.11),.47,PI)
  w.light(Vector3(float(side)*1.78,2.14,10.28),"ffc58e",1.33,4.90)
 yard.cast("Wall_UnevenBrick_Straight",Vector3(1.05,0.,18.05),4.30,PI+.44)
 yard.cast("Roof_RoundTiles_6x6",Vector3(.98,3.77,18.3),1.15,PI+.44)
 yard.cast("Workbench_Drawers",Vector3(-2.31,.02,13.07),1.06,PI)
 yard.cast("Cage_Small",Vector3(-2.71,1.072,12.95),.80,PI+.55)
 yard.cast("Crate_Wooden",Vector3(2.94,.035,12.65),.74,PI-.39)
 yard.cast("Scroll_1",Vector3(-2.12,1.075,12.93),.27,.45)
 yard.cast("worker",Vector3(-1.96,.04,13.58),1.62,PI-.21,"idle")
 yard.cast("Pigeon",Vector3(1.08,.027,13.92),.54,PI+.84,"Idle")
 yard.cast("Pigeon",Vector3(2.07,.037,14.48),.43,PI-.73,"Idle")
 yard.set_meta("period",shift)
