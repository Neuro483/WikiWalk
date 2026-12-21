extends RefCounted
## A single aisle through the keeper's room. The chair, document and
## clock are stations in the same geography, not separately reset shots.
const PATH = [
 [793.40, Vector3(-2.21,15.93,-6.49), Vector3(-2,15.17,-9.1), 55.],
 [797.46, Vector3(-1.41,16.19,-7.44), Vector3(-2,15.10,-8.94), 58.],
 [800.20, Vector3(-1.38,16.46,-8.37), Vector3(-2,15.06,-8.94), 52.],
 [803.05, Vector3(-1.41,16.37,-8.31), Vector3(-2,15.06,-8.94), 53.],
 [806.24, Vector3(-2.87,16.25,-7.72), Vector3(-4.05,16.0,-10.28), 61.],
 [810.76, Vector3(-2.31,16.25,-7.68), Vector3(-2.91,16.03,-10.64), 61.],
 [816.32, Vector3(-.42,16.29,-7.76), Vector3(2.94,16.55,-11.2), 63.],
 [820.25, Vector3(.32,16.25,-7.68), Vector3(2.94,16.55,-11.2), 61.],
 [823.55, Vector3(.32,16.25,-7.68), Vector3(2.94,16.46,-11.2), 60.],
 [827.75, Vector3(.62,16.32,-7.72), Vector3(2.94,16.50,-11.2), 53.], # the year goes round before we look away
 [829.05, Vector3(.20,16.14,-7.02), Vector3(.62,16.,-11.02), 63.],
 [830.35, Vector3(.12,16.00,-7.36), Vector3(-2.9,15.5,-11.), 64.],
 [832.00, Vector3(-.28,15.88,-7.55), Vector3(-2,15.0,-9), 61.],
 [836.35, Vector3(.43,16.62,-7.30), Vector3(-1.64,15.50,-9.6), 65.],
 [842.10, Vector3(.62,17.22,-6.19), Vector3(-.85,15.64,-10), 66.],
 [845.38, Vector3(.45,16.62,-7.43), Vector3(1.46,16.17,-10.73), 65.],
 [846.36, Vector3(-.72,16.60,-7.97), Vector3(-1.35,16.79,-10.73), 57.],
 [847.38, Vector3(-1.43,16.77,-8.58), Vector3(-2.78,17.41,-10.69), 47.],
 [848.35, Vector3(-1.85,16.96,-8.96), Vector3(-2.90,17.53,-10.70), 44.],
 [851.66, Vector3(.16,15.65,-7.), Vector3(2.94,16.55,-11), 62.],
]

static func weight(t: float) -> float:
 return smoothstep(795.,797.12,t)*(1.-smoothstep(849.20,851.65,t))

static func shot(t: float) -> Array:
 for i in range(1,PATH.size()):
  var b: Array=PATH[i]
  if t<=b[0]:
   var a: Array=PATH[i-1]
   var f := smoothstep(float(a[0]),float(b[0]),t)
   return [a[1].lerp(b[1],f),a[2].lerp(b[2],f),lerpf(a[3],b[3],f)]
 var last: Array=PATH.back()
 return [last[1],last[2],last[3]]
