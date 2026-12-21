"""Typographic plates for the night dispensary."""
from PIL import Image,ImageDraw,ImageFont
from pathlib import Path
base=Path(__file__).resolve().parents[1]/'light'
f='/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf'
im=Image.new('RGBA',(256,256),'#c69150')
d=ImageDraw.Draw(im)
for i,s in enumerate(['ARNICA','МЯТА','ROSA','MEL','IRIS','АЛТЕЙ','AQUA','LILIUM']):
 x=(i%2)*128;y=i//2*64
 ink=['#521926','#142b30'][i%2]
 d.rectangle((x,y,x+127,y+63),fill='#d6ae71')
 d.rectangle((x+5,y+5,x+122,y+58),outline=ink,width=2)
 d.rectangle((x+9,y+9,x+118,y+54),outline=ink)
 for ix in [11,117]:
  for iy in [10,53]:d.ellipse((x+ix-4,y+iy-4,x+ix+4,y+iy+4),fill=ink)
 d.text((x+64,y+31),s,font=ImageFont.truetype(f,18),anchor='mm',fill=ink)
 d.text((x+64,y+46),'N°  0'+str(i+1),font=ImageFont.truetype(f,8),anchor='mm',fill=ink)
 d.line((x+36,y+16,x+92,y+16),fill=ink,width=2)
im.save(base/'type.raw',format='PNG')
im=Image.new('RGBA',(384,128))
d=ImageDraw.Draw(im)
for s in [-1,1]:
 def poly(points,c):d.polygon([(192+s*x,y) for x,y in points],fill=c)
 for i in range(4):
  y=13+i*14;x=176-i*21
  poly([(37,y+24),(x,y),(x-16,y+17),(40,y+41)],'#492221')
  poly([(45,y+24),(x-6,y+3),(x-21,y+13),(42,y+37)],'#dda651')
  poly([(45,y+24),(x-6,y+3),(x-21,y+8),(42,y+29)],'#ffe2a1')
for r,c in [(59,'#281524'),(55,'#dda751'),(49,'#492133'),(45,'#142342'),(42,'#d9ac60'),(40,'#1d253c')]:
 d.ellipse((192-r,64-r,192+r,64+r),fill=c)
d.text((192,61),'W',fill='#ffdb92',font=ImageFont.truetype(f,59),anchor='mm')
im.save(base/'seal.raw',format='PNG')
