extends RefCounted
## Documentary inserts are props in the existing scene, not screen overlays.
## Every source and derivative is listed in credits.txt.
# The corridor piers have a front face at -4.0 + .72/2 = -3.64.
# Leave several centimetres behind the complete mount, not merely an
# epsilon behind the print; the photographs must not share that plane.
const PLATE_Z := -3.409
const ARCHIVE_SUPPORT_Z := PLATE_Z - .23
const PLATE_Y := 2.02
const PHOTOGRAPHER := Vector3(-2.25, PLATE_Y, PLATE_Z)
const WORKER := Vector3(0, PLATE_Y, PLATE_Z)
const REMAINS := Vector3(2.38, PLATE_Y, PLATE_Z)
const ARCHIVE := [
 preload("res://press/nad1.jpg"),
 preload("res://press/nadar_cart.jpg"),
 preload("res://press/nad2.jpg"),
]
const CREDITS := ["Надар · автопортрет", "Надар · фигура с тележкой", "Надар · оссуарий"]

static func archive_room(world: Node3D) -> void:
 var entrance := Vector3(-2.66,2.12,2.0)
 var view: MeshInstance3D = world.picture(preload("res://press/nad0.jpg"),entrance,Vector2(1.92,2.40))
 view.rotation.y=PI*.5
 view.name="NadarCatacombsEntrance"
 view.set_meta("caption","Парижские катакомбы · Надар, 1861")
 world.box(-2.77,2.12,2.0,.10,2.53,2.05,"3b281c")
 # One rail carries three separate, materially distinct archive mounts.
 world.box(.06,1.08,PLATE_Z-.115,6.37,.11,.46,"52392b")
 # Recessed textile backing conceals the service door behind the archive rail.
 world.box(.06,2.1,-4.06,6.39,2.30,.07,"392f32")
 for sx in [-2.88,-1.62,-.54,.56,1.72,3.02]:
  world.box(sx,.56,ARCHIVE_SUPPORT_Z,.14,1.10,.21,"49332a")
 for i in [0,1,2]:
  var center: Vector3 = [PHOTOGRAPHER,WORKER,REMAINS][i]
  var tex: Texture2D = ARCHIVE[i]
  var height:float = [1.71,1.76,1.83][i]
  var width := height * float(tex.get_width()) / float(tex.get_height())
  world.box(center.x, center.y, center.z-.13, width+.24, height+.23, .12, "37281e")
  world.box(center.x, center.y, center.z-.06, width+.15, height+.15, .02, ["ae9a7a","c5b797","988671"][i])
  for side in [-1,1]:
   world.box(center.x+side*(width*.5+.10),center.y,center.z-.022,.04,height+.23,.045,"51392b")
   world.box(center.x,center.y+side*(height*.5+.10),center.z-.022,width+.22,.04,.045,"51392b")
  var ph: MeshInstance3D = world.picture(tex, center, Vector2(width, height))
  ph.name = ["NadarSelfPortrait","NadarMannequin","NadarOssuary"][i]
  ph.set_meta("caption", CREDITS[i])
  ph.material_override.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
  ph.material_override.albedo_color=Color(.47,.44,.40)
  # A hooded wattage lamp lets the viewer read the photos, not a title card.
  world.box(center.x,3.03,center.z+.32,.37,.09,.19,"46372b")
  world.box(center.x,3.02,center.z+.09,.07,.07,.35,"3b3028")
  var lamp:OmniLight3D=world.light(center+Vector3(0,.92,.37),"ffd7a3",.15,1.53)
  lamp.name="PlateLamp%d" % i
  var bar:MeshInstance3D=MeshInstance3D.new()
  var body:=BoxMesh.new()
  body.size=Vector3(.24,.027,.09)
  bar.mesh=body
  var glow:=StandardMaterial3D.new()
  glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  glow.albedo_color=Color("796049")
  bar.material_override=glow
  bar.position=Vector3(0,-.038,-.05)
  lamp.add_child(bar)
  lamp.position.y+=.045

static func focus_archive(world: Node3D, t: float) -> void:
 # The entrance starts at the same low eyeline and the same isolated
 # practical light as the quarry. Let the actual gallery lights read
 # gradually before turning into the print, instead of an orange flash.
 var adapt:=smoothstep(553.42,554.91,t)
 for source in world.get_children():
  if not source is OmniLight3D:continue
  if str(source.name).begins_with("PlateLamp"):continue
  if not source.has_meta("nadar_original_energy"):
   source.set_meta("nadar_original_energy",source.light_energy)
   source.set_meta("nadar_original_tint",source.light_color)
  var original:float=source.get_meta("nadar_original_energy")
  var tint:Color=source.get_meta("nadar_original_tint")
  var near_entry:bool=source.position.z>=2.0 and source.position.z<=7.0
  # The rear practical stays as a local anchor; distant pools do not snap on.
  source.light_energy=original*lerpf(.72 if near_entry else .45,1.0,adapt)
  source.light_color=Color.from_hsv(tint.h,tint.s*.63,tint.v).lerp(tint,adapt)
 var first := smoothstep(556.18,560.84,t) * (1.-.77*smoothstep(570.32,572.52,t))
 var bridge := smoothstep(580.28,580.77,t)
 var second := smoothstep(570.32,572.52,t) * (1.-.78*bridge)
 var names := ["NadarSelfPortrait","NadarMannequin","NadarOssuary"]
 for i in [0,1,2]:
  var pane := world.get_node_or_null(names[i]) as MeshInstance3D
  var lamp := world.get_node_or_null("PlateLamp%d" % i) as OmniLight3D
  if pane and lamp:
   var strength: float = [first,second,bridge][i]
   var exposure := lerpf(.38,1.,strength)
   pane.material_override.albedo_color=Color(exposure,exposure*.985,exposure*.95)
   lamp.light_energy=lerpf(.03,.56,strength)
   lamp.get_child(0).material_override.albedo_color=Color("796049").lerp(Color("f3cf92"),strength)

static func shot(cue: int, t: float, eye: Vector3, aim: Vector3) -> Array:
 if cue==334 and t>=553.42:
  var arrival := smoothstep(556.18,563.5,t)
  eye = Vector3(-.13,1.81,5.5).lerp(Vector3(-2.01,2.00,-1.46),arrival)
  var carry:=1.-smoothstep(553.53,554.82,t)
  var entry_focus:=Vector3(-2.66,2.12,2).lerp(Vector3(-1.83,.24,-5.7),carry)
  aim = entry_focus.lerp(PHOTOGRAPHER,smoothstep(556.18,559.61,t))
  var entrance:=smoothstep(553.42,557.24,t)*(1.-arrival)
  eye+=Vector3(-.09,.025,-.55)*entrance
 elif cue==340:
  # First the real photographer at work; then the apparent worker as it is named.
  var pass_across := smoothstep(570.32,572.52,t)
  eye = Vector3(-2.01,2.00,-1.46).lerp(Vector3(.04,2.00,-1.49),pass_across)
  aim = PHOTOGRAPHER.lerp(WORKER,pass_across)
  eye.z-=.21*smoothstep(565.01,570.30,t)*(1.-pass_across)
  aim.y+=.075*smoothstep(565.01,570.30,t)*(1.-pass_across)
 elif cue==343:
  # The deictics in the recording are 578.40 "вот этот человек" and 580.59
  # "а вот эти все". Keep readable holds on either side of one fast eyeline move.
  var look_right := smoothstep(580.28,580.77,t)
  eye = Vector3(.04,2.00,-1.49).lerp(Vector3(2.15,1.95,-1.60),look_right)
  aim = WORKER.lerp(REMAINS-Vector3(0,.06,0),look_right)
  # Crossing the print replaces the circular software wipe; the paper edge
  # drops out of frame as the same dark opening becomes the next corridor.
  var into:=smoothstep(581.50,582.265,t)
  eye=eye.lerp(REMAINS+Vector3(-.13,-.10,.42),into)
  aim=aim.lerp(REMAINS+Vector3(-.12,-.10,0.),into)
 elif cue==346:
  var advance := smoothstep(582.27,594.53,t)
  eye = Vector3(.08,1.63,9.34).lerp(Vector3(-.16,1.66,6.),advance)
  var release:=smoothstep(582.62,585.30,t)
  eye+=Vector3(.34,-.10,.08)*(1.-release)
  aim = Vector3(2.84,1.37,7.88).lerp(Vector3(0,2.66,-2.62),release)
  aim = aim.lerp(Vector3(-2.50,1.18,3.17),smoothstep(584.55,586.4,t))
  aim = aim.lerp(Vector3(2.74,1.51,3.9),smoothstep(591.05,594.53,t))
 return [eye,aim]
