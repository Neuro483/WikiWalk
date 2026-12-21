"""Rebuild old-game sound-effects stem; original WAV files unchanged."""
from pathlib import Path
import math
import subprocess as sp
from array import array
import json
root = Path(__file__).resolve().parent
rate = 24000
length = int(round(1040.65 * rate))
mix = array('f', [0.]) * length
# first audible sample, source clip, peak dBFS after the Actions bus
cues = [
    (8.938, "Wesnoth-2005/lightning.wav", -38.0),
    (264.17, "Frozen-Bubble-2002/typewriter.wav", -40.5),
    (264.67, "Frozen-Bubble-2002/typewriter.wav", -44.0),
    (266.18, "Frozen-Bubble-2002/typewriter.wav", -41.0),
    (268.04, "Frozen-Bubble-2002/typewriter.wav", -44.0),
    (272.76, "Frozen-Bubble-2002/typewriter.wav", -41.0),
    (274.13, "Frozen-Bubble-2002/typewriter.wav", -42.0),
    (467.54, "Frozen-Bubble-2002/typewriter.wav", -41.0),
    (469.07, "Wesnoth-2005/bell.wav", -42.0),
    (915.57, "Frozen-Bubble-2002/typewriter.wav", -40.0),
    (916.69, "Frozen-Bubble-2002/typewriter.wav", -43.0),
    (917.20, "Wesnoth-2005/bell.wav", -44.0),
]
cached = {}
for t, name, post_db in cues:
    if name not in cached:
        raw = sp.check_output(['ffmpeg','-v','error','-i',str(root/name),
            '-af','highpass=f=75,lowpass=f=3500','-ar',str(rate),'-ac','1','-f','f32le','-'])
        source = array('f')
        source.frombytes(raw)
        cached[name] = source
    source = cached[name]
    peak = max(map(abs,source))
    gain = 10 ** ((post_db + 10) / 20) / peak
    i0 = round(t*rate)
    for n, s in enumerate(source):
        fade = min(1., n/74, (len(source)-1-n)/144)
        mix[i0+n] += gain*s*fade
dest=root.parent/'retro1358.stream'
sp.run(['ffmpeg','-y','-v','error','-f','f32le','-ar',str(rate),'-ac','1','-i','-',
        '-c:a','libvorbis','-q:a','5','-f','ogg',str(dest)],input=mix.tobytes(),check=True)
raw=sp.check_output(['ffmpeg','-v','error','-i',str(dest),'-f','f32le','-'])
v=array('f')
v.frombytes(raw)
assert abs(len(v)-length)<=64
assert 20*math.log10(max(map(abs,v)))-10 < -36.0
(root/'timing.json').write_text(json.dumps({
    'length_s':1040.65,'sample_rate':rate,'bus':'Actions','bus_gain_db':-10,
    'decoded_peak_post_bus_dbfs':round(20*math.log10(max(map(abs,v)))-10,2),
    'cues':[dict(at=t,source=n,target_post_bus_peak_dbfs=g) for t,n,g in cues]
},ensure_ascii=False,indent=2)+'\n')
