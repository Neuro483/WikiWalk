extends RefCounted
## Optional subject/location layer. All cues are licensed real recording
## excerpts; this does not change any original stem or existing sphere cue.
const CUES=[
 [217.999,"astra_slr_f384.stream","Actions",-7.0],
 [532.47,"astra_tent_f226.stream","Location",-7.8],
 [553.89,"astra_cavedrop_f358.stream","Actions",-0.6],
]
const ROOT="res://tools/wikiwalk360/"
var previous:=0.
var initial:=true
var sounds:Array[AudioStreamPlayer]=[]

func attach(scene:Node,begin:float)->void:
 previous=begin-.001
 for cue in CUES:
  var audio:=AudioStreamPlayer.new()
  audio.bus=cue[2]
  audio.volume_db=cue[3]
  var path:String=ROOT+cue[1]
  if FileAccess.file_exists(path):
   audio.stream=AudioStreamOggVorbis.load_from_buffer(FileAccess.get_file_as_bytes(path))
  scene.add_child(audio)
  sounds.append(audio)
  if not audio.stream:push_warning("Optional Astra recording unavailable: "+path)

func sample(t:float)->void:
 for i in CUES.size():
  if not sounds[i].stream:continue
  var offset:float=t-CUES[i][0]
  if offset>=0. and offset<sounds[i].stream.get_length() and (initial or previous<CUES[i][0]):
   sounds[i].play(offset)
 previous=t
 initial=false
