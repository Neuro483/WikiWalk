# Rebuild adaptation from included native Warzone data. The converted data remains GPL-2.0-or-later.
import math, struct, json, re
from pathlib import Path
o=Path(__file__).parent
r=o/"source"
(o/"GLB").mkdir(exist_ok=True)
def norm(a,b,c):
 u=[b[i]-a[i] for i in range(3)];v=[c[i]-a[i] for i in range(3)]
 n=[u[1]*v[2]-u[2]*v[1],u[2]*v[0]-u[0]*v[2],u[0]*v[1]-u[1]*v[0]]
 mag=math.hypot(*n)
 return tuple(i/mag for i in n) if mag else (0.,1.,0.)
def glm(name,vertices,faces,tex,mask):
 buf=bytearray();views=[];acc=[]
 def view(b,target=None):
  i=len(views); off=len(buf);buf.extend(b);buf.extend(b'\0'*((-len(buf))%4))
  v={'buffer':0,'byteOffset':off,'byteLength':len(b)}
  if target:v['target']=target
  views.append(v);return i
 def accessor(values,ty):
  data=b''.join(struct.pack('<'+'f'*len(v),*v) for v in values)
  j={'bufferView':view(data,34962),'componentType':5126,'count':len(values),'type':ty}
  if ty=='VEC3' and not acc:
   j.update(min=[min(x[i] for x in values) for i in range(3)],max=[max(x[i] for x in values) for i in range(3)])
  i=len(acc);acc.append(j);return i
 pts=[];ns=[];uv=[]
 for ix,coord in faces:
  a,b,c=(vertices[i] for i in ix);pts.extend((a,b,c));ns.extend([norm(a,b,c)]*3);uv.extend(coord)
 g={'asset':{'version':'2.0','generator':'WikiWalk native geometry conversion'},'scene':0,'scenes':[{'nodes':[0]}],'nodes':[{'mesh':0,'name':name}],'meshes':[{'primitives':[{'attributes':{'POSITION':accessor(pts,'VEC3'),'NORMAL':accessor(ns,'VEC3'),'TEXCOORD_0':accessor(uv,'VEC2')},'material':0}]}]}
 mat={'name':tex.name,'doubleSided':True,'pbrMetallicRoughness':{'baseColorTexture':{'index':0},'roughnessFactor':1,'metallicFactor':0}}
 if mask:mat.update(alphaMode='MASK',alphaCutoff=.45)
 g['materials']=[mat];g['images']=[{'bufferView':view(tex.read_bytes()),'mimeType':'image/png' if tex.suffix=='.png' else 'image/jpeg'}]
 g['textures']=[{'source':0,'sampler':0}];g['samplers']=[{'magFilter':9728,'minFilter':9984,'wrapS':10497,'wrapT':10497}]
 g['buffers']=[{'byteLength':len(buf)}];g['bufferViews']=views;g['accessors']=acc
 j=json.dumps(g,separators=(',',':')).encode();j+=b' '*((-len(j))%4)
 return struct.pack('<4sII',b'glTF',2,12+8+len(j)+8+len(buf))+struct.pack('<I4s',len(j),b'JSON')+j+struct.pack('<I4s',len(buf),b'BIN\0')+buf
t={'mibuild1':'City-skyscraper','miblucar':'Blue-car','mipickup':'Pickup','miruin1':'Ruins','mipylon':'Pylon','mifactry':'Old-factory','mipipe':'Pipe'}
out=[]
for k,label in t.items():
 f=r/'features'/(k+'.pie'); text=f.read_text()
 lines=[s.strip() for s in text.splitlines() if s.strip()]
 assert lines[0]=='PIE 2'
 q=next(l for l in lines if l.startswith('TEXTURE '))
 match=re.fullmatch(r'TEXTURE\s+0\s+(.+)\s+(\d+)\s+(\d+)',q)
 tex_name,width,height=match[1].lower(),int(match[2]),int(match[3]); tex=r/'texpages'/tex_name
 start=next(i for i,s in enumerate(lines) if s.startswith('POINTS '))
 n=int(lines[start].split()[1]); vv=[tuple(map(float,s.split())) for s in lines[start+1:start+1+n]]
 ymin=min(x[1] for x in vv); vv=[(.06*x,.06*(y-ymin),.06*z) for x,y,z in vv]
 start=next(i for i,s in enumerate(lines) if s.startswith('POLYGONS ')); n=int(lines[start].split()[1]);faces=[]
 for l in lines[start+1:start+1+n]:
  p=l.split();m=int(p[1]);ix=list(map(int,p[2:2+m]));uv=list(map(float,p[2+m:]))
  assert len(uv)==2*m and max(ix)<len(vv)
  coord=[(uv[i]/width,uv[i+1]/height) for i in range(0,len(uv),2)]
  for i in range(1,len(ix)-1):
   faces.append(((ix[0],ix[i],ix[i+1]),(coord[0],coord[i],coord[i+1])))
 dst=o/'GLB'/(label+'.glb')
 dst.write_bytes(glm(label,vv,faces,tex,True))
 out.append({'file':dst.name,'source_path':'data/features/'+f.name,'texture_path':'data/texpages/'+tex.name,'polygons':n,'triangles':len(faces),'tag':'v2.0.10'})
