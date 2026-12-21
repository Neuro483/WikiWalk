extends RefCounted
# Optional spherical-only mix. Never touches original files or Narrator.
const CLOTH="res://tools/wikiwalk360/cloth_shutter.stream"
const DROP="res://tools/wikiwalk360/pre_drop.stream"
const CUES=[[549.272,CLOTH,-12.],[549.718,DROP,-2.],[550.465,DROP,-1.],[551.020,DROP,-4.]]
var available:=true
var previous:=0.
var sounds:Array[AudioStreamPlayer]=[]
var old_volume:float

func attach(scene:Node,begin:float)->void:
 previous=begin-.001
 old_volume=scene.stems[1].volume_db
 for event in CUES:
  var sound:=AudioStreamPlayer.new()
  sound.bus="Actions"
  sound.stream=AudioStreamOggVorbis.load_from_buffer(FileAccess.get_file_as_bytes(event[1]))
  sound.volume_db=event[2]
  scene.add_child(sound)
  sounds.append(sound)
  if not sound.stream:available=false

func sample(scene:Node,t:float)->void:
 var hold:=smoothstep(549.16,549.88,t)*(1.-smoothstep(550.72,551.35,t))
 scene.stems[1].volume_db=old_volume-8.*hold
 if available:
  for i in CUES.size():
   var cue:float=CUES[i][0]
   if previous<cue and t>=cue and t-cue<.12:sounds[i].play(t-cue)
 previous=t
