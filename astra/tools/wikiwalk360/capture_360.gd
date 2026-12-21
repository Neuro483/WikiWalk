extends SceneTree
# Opt-in exporter: never changes the ordinary project scene or its window.
const DIRECTIONS=[Vector3.FORWARD,Vector3.RIGHT,Vector3.BACK,Vector3.LEFT,Vector3.UP,Vector3.DOWN]
const UPS=[Vector3.UP,Vector3.UP,Vector3.UP,Vector3.UP,Vector3.BACK,Vector3.FORWARD]
const NAMES=["front","right","back","left","top","bottom"]
const STITCH=r"""
shader_type canvas_item;
render_mode unshaded;
uniform float archive_desaturation=0.0;
uniform sampler2D front_tex : filter_linear, repeat_disable;
uniform sampler2D right_tex : filter_linear, repeat_disable;
uniform sampler2D back_tex : filter_linear, repeat_disable;
uniform sampler2D left_tex : filter_linear, repeat_disable;
uniform sampler2D top_tex : filter_linear, repeat_disable;
uniform sampler2D bottom_tex : filter_linear, repeat_disable;
void fragment() {
 float lon=(UV.x-.5)*TAU;
 float lat=(.5-UV.y)*PI;
 vec3 d=vec3(sin(lon)*cos(lat),sin(lat),-cos(lon)*cos(lat));
 vec3 a=abs(d);
 vec2 p;
 if(a.z>=a.x && a.z>=a.y){
  if(d.z<0.){ p=vec2(d.x,-d.y)/a.z; COLOR=texture(front_tex,.5+.5*p); }
  else{ p=vec2(-d.x,-d.y)/a.z; COLOR=texture(back_tex,.5+.5*p); }
 }else if(a.x>=a.y){
  if(d.x>0.){ p=vec2(d.z,-d.y)/a.x; COLOR=texture(right_tex,.5+.5*p); }
  else{ p=vec2(-d.z,-d.y)/a.x; COLOR=texture(left_tex,.5+.5*p); }
 }else{
  if(d.y>0.){ p=vec2(d.x,-d.z)/a.y; COLOR=texture(top_tex,.5+.5*p); }
  else{ p=vec2(d.x,d.z)/a.y; COLOR=texture(bottom_tex,.5+.5*p); }
 }
 float luma=dot(COLOR.rgb,vec3(.299,.587,.114));
 COLOR.rgb=mix(COLOR.rgb,vec3(luma*.76),archive_desaturation*.86);
}
"""
var cameras:Array[Camera3D]=[]
var faces:Array[SubViewport]=[]
var result:SubViewport
var scene:Node
var catacomb_shroud:Node3D
var panorama_material:ShaderMaterial
var balanced_yaw:=false

func _initialize()->void:
 call_deferred("_main")

func die(problem:String)->void:
 printerr(problem)
 quit(2)

func _main()->void:
 var config:Dictionary={}
 for opt in OS.get_cmdline_user_args():
  if not opt.begins_with("--") or not "=" in opt:
   die("Use --out=<absolute_dir> --size=2048 --times=18.30,860; see README.");return
  var kv=opt.trim_prefix("--").split("=",true,1)
  if kv[0] not in ["out","size","times","range","fps","upright","calibrate","save_faces","archive_plates","control","projection"] or config.has(kv[0]):
   die("Unknown or repeated flag: "+opt);return
  config[kv[0]]=kv[1]
 var folder:=String(config.get("out",""))
 if not folder.is_absolute_path() or folder.begins_with("res://") or folder.begins_with("user://"):
  die("The output must be an absolute filesystem directory outside the project.");return
 if ProjectSettings.localize_path(folder).begins_with("res://"):
  die("Writing into the project is not allowed.");return
 if DisplayServer.get_name()=="headless":
  die("A rendering display is required (do not use --headless).");return
 if DirAccess.make_dir_recursive_absolute(folder)!=OK:
  die("Could not open output directory.");return
 var w:=int(config.get("size","2048"))
 if w<512 or w>8192 or w%4!=0:
  die("Width must be a multiple of 4 from 512 to 8192.");return
 var projection:=String(config.get("projection","sphere"))
 if projection not in ["flat","sphere"] or (projection=="flat" and w not in [640,1280,1920,2560,3840]):
  die("Invalid projection or flat resolution.");return
 var flat:=projection=="flat"
 var h:=roundi(float(w)*9./16.) if flat else w/2
 var calibration:bool=config.get("calibrate","0")=="1"
 balanced_yaw=config.get("upright","0")=="1"
 var fps:=int(config.get("fps","30"))
 if calibration and flat:
  die("Calibration chart is for spherical capture.");return
 var present_plates:bool=not flat and config.get("archive_plates","1")=="1"
 var first:=0
 var count:=0
 var preview:Array[float]=[]
 if calibration:
  preview.append(0.)
 elif config.has("range") and not config.has("times"):
  var endpoints:=String(config.range).split(",",false)
  if endpoints.size()!=2 or not endpoints[0].is_valid_float() or not endpoints[1].is_valid_float() or fps<1 or fps>60:
   die("Range example: --range=20,24 --fps=30 (end is exclusive).");return
  first=roundi(fps*float(endpoints[0]))
  count=ceili(fps*float(endpoints[1]))-first
  if count<=0:
   die("Range must have a positive duration.");return
 elif config.has("times") and not config.has("range"):
  for tok in String(config.times).split(",",false):
   if not tok.is_valid_float():
    die("Invalid timestamp.");return
   preview.append(float(tok))
 else:
  die("Specify --times=... or an explicit --range=start,end.");return
 if not calibration:
  RenderingServer.global_shader_parameter_set("ww360_exporting",true)
  RenderingServer.global_shader_parameter_set("ww360_time",0.)
  scene=load("res://main.tscn").instantiate()
  if flat:
   result=SubViewport.new()
   result.name="OrdinaryFilm"
   result.size=Vector2i(w,h)
   result.own_world_3d=true
   result.render_target_update_mode=SubViewport.UPDATE_ALWAYS
   result.canvas_item_default_texture_filter=root.canvas_item_default_texture_filter
   root.add_child(result)
   result.add_child(scene)
  else:root.add_child(scene)
  await process_frame
  if not scene.has_method("draw_take"):
   die("This checkout does not expose the WikiWalk staging camera.");return
  scene.set_process(false)
  scene.set_physics_process(false)
  scene.started=true
  scene.quick=true
  if is_instance_valid(scene.navigation):scene.navigation.hide()
  if scene.voice.playing: scene.voice.stop()
  var finish:float=scene.clip.get_length()
  if first<0 or (count>0 and (first+count-1)/float(fps)>=finish):
   die("Range exceeds the narrated timeline.");return
  for t in preview:
   if not is_finite(t) or t<0. or t>=finish:
    die("Preview time exceeds the narrated timeline.");return
  if present_plates:
   catacomb_shroud=preload("res://tools/wikiwalk360/catacomb_shroud.gd").new()
   root.add_child(catacomb_shroud)
 else: setup_direction_chart()
 var thresholds:Node3D=null
 if not calibration and not flat:
  thresholds=preload("res://tools/wikiwalk360/seams_bat.gd").new()
  root.add_child(thresholds)
 var control:=String(config.get("control",""))
 if not flat:setup_capture(w)
 var files:=maxi(count,preview.size())
 for i in files:
  if not control.is_empty() and FileAccess.file_exists(control):
   var command:=FileAccess.get_file_as_string(control).strip_edges()
   if command in ["pause","cancel"]:
    quit(75);return
  var t:float=(first+i)/float(fps) if count>0 else preview[i]
  var name:="frame_%06d"%i if count>0 else "preview_%08.3f"%t
  var file:=folder.path_join(name+".png")
  if FileAccess.file_exists(file):
   die("Refusing to overwrite "+file);return
  var shot:=Transform3D.IDENTITY
  var source:Camera3D=null
  if not calibration:
   RenderingServer.global_shader_parameter_set("ww360_time",t)
   scene.timer=t
   scene.draw_take(t)
   source=scene.eye
   shot=source.global_transform
   if thresholds:shot=thresholds.sample(t,shot)

  if balanced_yaw:
   var aim:=-shot.basis.z
   aim.y=0.
   if aim.length_squared()>.00001:
    shot.basis=Basis.looking_at(aim.normalized(),Vector3.UP)
  shot.basis=shot.basis.orthonormalized()
  if present_plates and not calibration:
   panorama_material.set_shader_parameter("archive_desaturation",catacomb_shroud.sample(t,shot))
  for j in cameras.size():
   var cam:=cameras[j]
   cam.global_transform=shot*Transform3D(Basis.looking_at(DIRECTIONS[j],UPS[j]),Vector3.ZERO)
   if source:
    cam.environment=source.environment
    cam.attributes=source.attributes
    cam.near=source.near
    cam.far=source.far
    cam.cull_mask=source.cull_mask
  # The first render produces all six faces. The second redraw samples
  # the stitched texture with unchanged scene time and camera data.
  await RenderingServer.frame_post_draw
  await RenderingServer.frame_post_draw
  var picture:=result.get_texture().get_image()
  if picture.is_empty() or picture.get_width()!=w or picture.get_height()!=h or picture.save_png(file)!=OK:
   die("Could not save frame "+file);return
  if config.get("save_faces","0")=="1" and count==0:
   for j in faces.size():
    var side:=folder.path_join(name+"_"+NAMES[j]+".png")
    if FileAccess.file_exists(side) or faces[j].get_texture().get_image().save_png(side)!=OK:
     die("Could not save face "+side);return
  print("360 ",t," ",file)
 quit()

func setup_capture(w:int)->void:
 var shader:=Shader.new()
 shader.code=STITCH
 var material:=ShaderMaterial.new()
 panorama_material=material
 material.shader=shader
 for j in 6:
  var view:=SubViewport.new()
  view.name="Face_"+NAMES[j]
  view.world_3d=root.world_3d
  view.disable_3d=false
  view.size=Vector2i(w/4,w/4)
  view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
  root.add_child(view)
  var eye:=Camera3D.new()
  eye.fov=90.
  eye.keep_aspect=Camera3D.KEEP_HEIGHT
  view.add_child(eye)
  eye.make_current()
  faces.append(view)
  cameras.append(eye)
  material.set_shader_parameter(NAMES[j]+"_tex",view.get_texture())
 result=SubViewport.new()
 result.disable_3d=true
 result.render_target_update_mode=SubViewport.UPDATE_ALWAYS
 result.size=Vector2i(w,w/2)
 root.add_child(result)
 var rect:=ColorRect.new()
 rect.size=Vector2(result.size)
 rect.material=material
 result.add_child(rect)

func setup_direction_chart()->void:
 # Procedural validation chart, not part of the production project.
 var ball:=MeshInstance3D.new()
 var globe:=SphereMesh.new()
 globe.radius=9.
 globe.height=18.
 globe.radial_segments=96
 globe.rings=64
 ball.mesh=globe
 var paint:=ShaderMaterial.new()
 var shader:=Shader.new()
 shader.code=r"""
 shader_type spatial;
 render_mode unshaded,cull_front;
 varying vec3 direction;
 void vertex(){direction=VERTEX;}
 void fragment(){ ALBEDO=.5+.4*normalize(direction); }
 """
 paint.shader=shader
 ball.material_override=paint
 root.add_child(ball)
