"""Mux one approved WAV to ordered WikiWalk frames, then add Google spherical tags."""
import argparse,json,os,subprocess,sys
from pathlib import Path
p=argparse.ArgumentParser(description=__doc__)
p.add_argument("frames",type=Path);p.add_argument("wav",type=Path);p.add_argument("mp4",type=Path)
p.add_argument("--fps",type=int,required=True)
p.add_argument("--encoded",action="store_true",help="First argument is a verified FFconcat file of silent encoded segments.")
p.add_argument("--video-frames",type=int,help="Exact overall frame count when using --encoded.")
p.add_argument("--audio-offset",type=float,default=0.,help="For a range only, source WAV time of the first frame.")
p.add_argument("--allow-longer-audio",action="store_true",help="Explicitly allow trimming a full WAV down to a test excerpt at --audio-offset.")
p.add_argument("--flat",action="store_true",help="Standard 16:9 video, no spherical metadata.")
p.add_argument("--google",type=Path,help="Path to the downloaded google/spatial-media repo directory.")
a=p.parse_args()
def run(cmd,**kw):
 return subprocess.run(cmd,check=True,**kw)
def probe(path):
 return json.loads(run(["ffprobe","-v","error","-show_streams","-show_format","-of","json",str(path)],capture_output=True,text=True).stdout)
if not (1<=a.fps<=60) or a.audio_offset<0: p.error("Invalid FPS/audio offset.")
if a.mp4.suffix.lower()!=".mp4" or a.mp4.exists():p.error("Use a new MP4 output path.")
if not a.flat and (a.google is None or not (a.google/"spatialmedia"/"__main__.py").is_file()):p.error("--google must point to official google/spatial-media repo")
if a.encoded:
 if not a.frames.is_file() or a.video_frames is None or a.video_frames <= 0:
  p.error("Encoded segments require an FFconcat file and an exact positive --video-frames.")
 total=a.video_frames
 args=["-f","concat","-safe","1","-i",str(a.frames)]
else:
 frames=sorted(a.frames.glob("frame_*.png"))
 if not frames or any(n.name!=f"frame_{i:06}.png" for i,n in enumerate(frames)):
  p.error("Missing/nonconsecutive PNG frames; expected frame_000000.png onward.")
 total=len(frames)
 first=probe(frames[0])["streams"][0]
 if a.flat and int(first["width"])*9!=int(first["height"])*16:p.error("Not 16:9.")
 if not a.flat and int(first["width"])!=2*int(first["height"]):p.error("Not 2:1 equirectangular.")
 args=["-framerate",str(a.fps),"-i",str(a.frames/"frame_%06d.png")]
audio=probe(a.wav)
s=next((x for x in audio.get("streams",[]) if x.get("codec_type")=="audio"),None)
if not s or int(s.get("channels",0))!=2:p.error("The approved Master WAV must be stereo.")
duration=float(s.get("duration") or audio["format"]["duration"])-a.audio_offset
video=total/a.fps
tol=max(.05,1/a.fps)
if duration<video-tol or duration>video+tol and not a.allow_longer_audio:
 p.error(f"AV duration mismatch: frames={video:.3f}s and WAV after offset={duration:.3f}s. Fix origin/range instead of silently cutting.")
if abs(duration-video)>.001:print(f"Explicit WAV alignment: {duration:.3f}s → {video:.3f}s.")
a.mp4.parent.mkdir(parents=True,exist_ok=True)
plain=a.mp4 if a.flat else a.mp4.with_name(a.mp4.stem+".plain.mp4")
if plain.exists():p.error(f"Intermediate already exists: {plain}")
encoding=["-c:v","copy"] if a.encoded else ["-c:v","libx264","-crf","18","-preset","fast","-pix_fmt","yuv420p"]
run(["ffmpeg","-v","warning","-nostdin","-n",*args,
     "-ss",str(a.audio_offset),"-i",str(a.wav),"-map","0:v:0","-map","1:a:0",*encoding,
     "-c:a","aac","-b:a","256k","-af","apad","-t",f"{video:.9f}",str(plain)])
if a.flat:
 print("Standard 16:9 MP4:",a.mp4);sys.exit(0)
run([sys.executable,"-m","spatialmedia","-i","--v2","--projection","equirectangular","--stereo","none",str(plain.resolve()),str(a.mp4.resolve())],
    cwd=a.google)
assert a.mp4.stat().st_size>0
result=probe(a.mp4)
if not any(x.get("side_data_type")=="Spherical Mapping" and x.get("projection")=="equirectangular"
           for stream in result["streams"] if stream.get("codec_type")=="video" for x in stream.get("side_data_list",[])):
 p.error("MP4 made, but ffprobe did not confirm spherical equirectangular mapping; do not upload this file.")
print("Spherical equirectangular MP4:",a.mp4)
