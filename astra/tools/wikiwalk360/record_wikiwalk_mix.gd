extends SceneTree
# Standalone opt-in real-time mix capture. Writes WAV only.
var scene:Node
var effect:AudioEffectRecord
var outfile:String
var begin:float
var end:float
var control:=""
var record_start_usec:int
var sphere_sound:RefCounted
var astra_foley:RefCounted

func _initialize()->void:
 call_deferred("_main")

func stop(problem:String)->void:
 printerr(problem)
 quit(2)

func _main()->void:
 var opts:=OS.get_cmdline_user_args()
 var extra:=false
 var astra:=false
 if opts.size()<3 or opts.size()>6 or not opts[1].is_valid_float() or not opts[2].is_valid_float():
  stop("Usage: -- /absolute/new-file.wav start_sec end_sec [--catacomb-sphere-audio] [--astra-foley] [--control=<file>]");return
 for opt in opts.slice(3):
  if opt=="--catacomb-sphere-audio" and not extra:extra=true
  elif opt=="--astra-foley" and not astra:astra=true
  elif opt.begins_with("--control=") and control.is_empty():control=opt.trim_prefix("--control=")
  else:
   stop("Unknown or repeated mix flag: "+opt);return
 outfile=opts[0]
 if not outfile.is_absolute_path() or ProjectSettings.localize_path(outfile).begins_with("res://") or outfile.begins_with("user://") or not outfile.ends_with(".wav") or FileAccess.file_exists(outfile):
  stop("Specify a new absolute .wav outside the project.");return
 begin=float(opts[1])
 end=float(opts[2])
 scene=load("res://main.tscn").instantiate()
 root.add_child(scene)
 await process_frame
 if not scene.has_method("jump_to") or begin<0. or end<=begin or end>scene.clip.get_length()+.001:
  stop("Invalid project or time interval.");return
 scene.quick=true
 scene.set_process(false)
 scene.set_physics_process(false)
 if extra:
  sphere_sound=preload("res://tools/wikiwalk360/catacomb_sphere_sound.gd").new()
  sphere_sound.attach(scene,begin)
 if astra:
  astra_foley=preload("res://tools/wikiwalk360/astra_foley1045.gd").new()
  astra_foley.attach(scene,begin)
 effect=AudioEffectRecord.new()
 effect.format=AudioStreamWAV.FORMAT_16_BITS
 AudioServer.add_bus_effect(AudioServer.get_bus_index("Master"),effect)
 effect.set_recording_active(true)
 scene.jump_to(begin)
 record_start_usec=Time.get_ticks_usec()
 _finish_from_clock()

func _finish_from_clock()->void:
 while true:
  await process_frame
  if not control.is_empty() and FileAccess.file_exists(control):
   var command:=FileAccess.get_file_as_string(control).strip_edges()
   if command in ["pause","cancel"]:
    effect.set_recording_active(false)
    quit(75);return
  var elapsed:float=(Time.get_ticks_usec()-record_start_usec)/1000000.
  var running:bool=scene.voice.playing
  if elapsed>=end-begin or elapsed>.3 and not running:break
  if running:
   scene.timer=clampf(scene.voice.get_playback_position()+AudioServer.get_time_since_last_mix()-AudioServer.get_output_latency(),begin,end)
   scene.draw_take(scene.timer)
   if sphere_sound:sphere_sound.sample(scene,scene.timer)
   if astra_foley:astra_foley.sample(scene.timer)
 effect.set_recording_active(false)
 var mix:=effect.get_recording()
 if not mix or mix.data.is_empty():
  stop("Master audio capture returned no samples; check the OS audio driver.");return
 var bytes_per_frame:=4 if mix.stereo else 2
 var target:=roundi((end-begin)*mix.mix_rate)*bytes_per_frame
 var pcm:=mix.data
 pcm.resize(target)
 mix.data=pcm
 if mix.save_to_wav(outfile)!=OK:
  stop("Could not write "+outfile);return
 print("MASTER WAV ",outfile," duration=",mix.get_length()," stereo=",mix.stereo," sample_rate=",mix.mix_rate)
 quit()
