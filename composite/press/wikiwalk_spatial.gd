extends RefCounted
## Only the interactive panorama and XR controller instantiate the helper.
## Other tracks (including narrator, score, original effects and street air)
## retain their original two-channel, head-locked behavior.
const MEDIA="res://sound/spatial_live/"
const CUES=[
 # start/end, existing layer, clip, optional visible stage anchor,
 # relative source origin, bus, attenuation reference/range, spectrum, spread
 [250.680,261.860,"live_rooms","toulouse","BasinAssembly",Vector3(0.,.94,0.),"Location",3.9,17.0,4500.,.92],
 [270.100,271.065,"live_things","paper","FountainProofProp",Vector3(0.,.19,0.),"Actions",3.4,12.0,5300.,1.02],
 [584.880,585.870,"live_things","stone_step","PassingServiceLantern",Vector3(0.,-1.10,0.),"Stone",6.4,23.0,1750.,.94],
]
var host:Node
var camera:Camera3D
var holder:Node3D
var stone_bus:StringName
var players:Array[AudioStreamPlayer3D]=[]
var old_tracks:Dictionary={}
var saved:Dictionary={}
var previous:float=-1.
var stage:Node3D
var anchors:Dictionary={}

func start(movie:Node,listener_camera:Camera3D)->bool:
 stop()
 if not is_instance_valid(movie) or not is_instance_valid(listener_camera) or not listener_camera.is_inside_tree():
  return false
 host=movie
 camera=listener_camera
 for track in host.get("stems"):
  if track is AudioStreamPlayer and String(track.name) in ["live_rooms","live_things"]:
   old_tracks[String(track.name)]=track
 if old_tracks.is_empty():
  stop()
  return false
 holder=Node3D.new()
 holder.name="WikiWalkAnchoredAudio"
 camera.add_child(holder)
 holder.top_level=true
 holder.global_transform=Transform3D.IDENTITY
 stone_bus=StringName("WikiWalkStone_%d"%holder.get_instance_id())
 AudioServer.add_bus()
 var channel:=AudioServer.bus_count-1
 AudioServer.set_bus_name(channel,stone_bus)
 AudioServer.set_bus_send(channel,&"Actions")
 var tail:=AudioEffectReverb.new()
 tail.room_size=.44
 tail.damping=.67
 tail.hipass=.15
 tail.spread=.83
 tail.dry=1.
 tail.wet=.11
 AudioServer.add_bus_effect(channel,tail)
 for row in CUES:
  var p=AudioStreamPlayer3D.new()
  p.name="WorldAudio_"+str(row[3])
  p.bus=stone_bus if row[6]=="Stone" else StringName(row[6])
  p.attenuation_model=AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
  p.unit_size=row[7]
  p.max_distance=row[8]
  p.attenuation_filter_cutoff_hz=row[9]
  p.attenuation_filter_db=-8. if row[6]!="Stone" else -14.
  p.max_db=0.
  p.panning_strength=row[10]
  p.area_mask=0
  p.doppler_tracking=AudioStreamPlayer3D.DOPPLER_TRACKING_DISABLED
  var path=MEDIA+row[3]+".stream"
  if FileAccess.file_exists(path):
   p.stream=AudioStreamOggVorbis.load_from_buffer(FileAccess.get_file_as_bytes(path))
  holder.add_child(p)
  players.append(p)
 host.tree_exiting.connect(stop,CONNECT_ONE_SHOT)
 return true

func active_room(route_root:Node)->Node3D:
 if is_instance_valid(route_root) and route_root!=host and route_root is Node3D:
  return route_root
 var which:=int(host.get("current_set"))
 if which>=0:
  var sets:Dictionary=host.get("cutaways")
  return sets.get(which) as Node3D
 if which<=-2:
  var places:Dictionary=host.get("locs")
  return places.get(-which-2) as Node3D
 return null

func origin(room:Node3D,row:Array)->Variant:
 var key:String=row[4]
 if not anchors.has(key):
  anchors[key]=room.find_child(key,true,false)
 var anchor=anchors[key]
 if is_instance_valid(anchor) and anchor is Node3D and anchor.is_visible_in_tree():
  return anchor.to_global(row[5])
 # The table stays exactly here even while its moving proof slips behind
 # the frame. The fountain and foot fallback to the unmodified bed if
 # their physical scene is absent (e.g. the external gallery cut).
 if key=="FountainProofProp" and int(host.get("current_set"))==5:
  return room.to_global(Vector3(-2.82,1.30,-.56))
 return null

func restore(track:AudioStreamPlayer, key:String)->void:
 if not saved.has(key):return
 if is_instance_valid(track):track.volume_db=float(saved[key])
 saved.erase(key)

func sample(t:float,route_root:Node=null)->void:
 if not is_instance_valid(host) or not is_instance_valid(camera) or not is_instance_valid(holder):return
 if not camera.is_current():
  for p in players:p.stop()
  for k in saved.keys():restore(old_tracks.get(k),k)
  previous=-1.
  return
 var room:=active_room(route_root)
 if not is_instance_valid(stage) or room!=stage:
  anchors.clear()
  stage=room
 var voice:AudioStreamPlayer=host.get("voice")
 var is_paused:=is_instance_valid(voice) and voice.stream_paused
 var audio_running:=is_instance_valid(voice) and (voice.playing or is_paused)
 var seek:=previous<0. or t-previous>.22 or t<previous-.011
 var wants:Dictionary={}
 for i in CUES.size():
  var row:Array=CUES[i]
  var p:=players[i]
  var key:String=row[2]
  var offset:float=t-row[0]
  var at:Variant=null
  if audio_running and is_instance_valid(room) and old_tracks.has(key) and p.stream and offset>=0. and t<row[1] and offset<p.stream.get_length():
   at=origin(room,row)
  if at is Vector3:
   var existing:AudioStreamPlayer=old_tracks[key]
   if not saved.has(key):saved[key]=existing.volume_db
   existing.volume_db=-80.
   wants[key]=true
   p.global_position=at
   if not is_paused and (seek or not p.playing):p.play(offset)
   p.stream_paused=is_paused
  else:
   if p.playing:p.stop()
 for key in saved.keys():
  if not wants.has(key):restore(old_tracks.get(key),key)
 previous=t

func stop()->void:
 for key in saved.keys():restore(old_tracks.get(key),key)
 for p in players:
  if is_instance_valid(p):p.stop()
 players.clear()
 if is_instance_valid(holder):holder.queue_free()
 holder=null
 if not stone_bus.is_empty():
  var idx=AudioServer.get_bus_index(stone_bus)
  if idx>=0:AudioServer.remove_bus(idx)
 stone_bus=&""
 if is_instance_valid(host) and host.tree_exiting.is_connected(stop):host.tree_exiting.disconnect(stop)
 host=null
 camera=null
 stage=null
 previous=-1.
 anchors.clear()
 old_tracks.clear()
 saved.clear()
