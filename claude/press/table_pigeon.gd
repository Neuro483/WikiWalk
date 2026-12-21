extends Node3D
# Real photos projected on hand-traced silhouettes. No raster matte or background.
const LEAN = [Vector2(29,154),Vector2(43,151),Vector2(52,142),Vector2(70,139),Vector2(83,144),Vector2(96,158),Vector2(105,174),Vector2(126,185),Vector2(167,209),Vector2(215,237),Vector2(256,260),Vector2(303,279),Vector2(351,299),Vector2(405,314),Vector2(434,326),Vector2(459,334),Vector2(470,340),Vector2(468,346),Vector2(422,343),Vector2(372,346),Vector2(333,353),Vector2(308,359),Vector2(292,369),Vector2(292,379),Vector2(299,392),Vector2(296,404),Vector2(291,398),Vector2(286,385),Vector2(279,391),Vector2(274,405),Vector2(269,404),Vector2(271,392),Vector2(277,371),Vector2(259,375),Vector2(243,381),Vector2(238,398),Vector2(229,405),Vector2(222,420),Vector2(214,429),Vector2(231,433),Vector2(227,436),Vector2(210,433),Vector2(199,438),Vector2(184,447),Vector2(174,455),Vector2(170,453),Vector2(180,439),Vector2(160,441),Vector2(142,442),Vector2(140,438),Vector2(171,431),Vector2(197,426),Vector2(210,416),Vector2(214,405),Vector2(209,391),Vector2(195,380),Vector2(177,372),Vector2(146,353),Vector2(122,335),Vector2(104,311),Vector2(94,279),Vector2(87,252),Vector2(81,222),Vector2(77,202),Vector2(71,184),Vector2(60,171),Vector2(48,163),Vector2(29,162)]
const FULL = [Vector2(67,167),Vector2(89,164),Vector2(81,149),Vector2(81,137),Vector2(90,134),Vector2(108,140),Vector2(124,155),Vector2(151,173),Vector2(171,178),Vector2(198,176),Vector2(205,174),Vector2(201,157),Vector2(198,136),Vector2(200,111),Vector2(203,84),Vector2(210,63),Vector2(226,41),Vector2(245,28),Vector2(265,24),Vector2(288,25),Vector2(304,37),Vector2(314,50),Vector2(315,64),Vector2(312,72),Vector2(326,78),Vector2(334,85),Vector2(332,90),Vector2(317,88),Vector2(317,98),Vector2(315,107),Vector2(334,116),Vector2(356,132),Vector2(376,156),Vector2(389,181),Vector2(405,200),Vector2(417,223),Vector2(425,248),Vector2(429,275),Vector2(428,297),Vector2(417,315),Vector2(405,334),Vector2(392,346),Vector2(378,355),Vector2(357,365),Vector2(342,375),Vector2(326,390),Vector2(312,399),Vector2(299,410),Vector2(285,429),Vector2(292,435),Vector2(306,437),Vector2(313,445),Vector2(314,456),Vector2(321,469),Vector2(318,475),Vector2(308,470),Vector2(301,461),Vector2(292,459),Vector2(282,454),Vector2(276,459),Vector2(267,463),Vector2(264,476),Vector2(263,490),Vector2(263,496),Vector2(259,496),Vector2(257,489),Vector2(256,476),Vector2(256,465),Vector2(254,458),Vector2(252,451),Vector2(243,448),Vector2(229,457),Vector2(226,453),Vector2(234,445),Vector2(252,439),Vector2(268,432),Vector2(267,420),Vector2(254,408),Vector2(239,398),Vector2(226,387),Vector2(212,371),Vector2(196,352),Vector2(185,331),Vector2(170,310),Vector2(151,296),Vector2(136,278),Vector2(124,259),Vector2(110,239),Vector2(101,219),Vector2(93,200),Vector2(82,182)]
var normal: MeshInstance3D
var full: MeshInstance3D
var shadow: MeshInstance3D
func _ready():
 normal=_profile(preload("res://art/table_pigeon.jpg"),LEAN,Vector2(197,455),.73,true)
 full=_profile(preload("res://art/king_photo.jpg"),FULL,Vector2(261,496),.90,false)
 var disc=PlaneMesh.new()
 disc.size=Vector2(.58,.42)
 shadow=MeshInstance3D.new()
 shadow.mesh=disc
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://press/table_pigeon_shadow.gdshader")
 shadow.material_override=mat
 shadow.position=Vector3(-.03,.004,-.016)
 add_child(shadow)
 full.hide()
func sample(t: float):
 var returned=t>=410.60
 normal.visible=not returned
 full.visible=returned
 var sway=.041*sin(t*2.35)
 normal.rotation.y=.095+sway
 full.rotation.y=.16+sway
 shadow.scale=Vector3.ONE*(1.12 if returned else 1.)
func _profile(tex: Texture2D, points: Array, foot: Vector2, height: float, left: bool) -> MeshInstance3D:
 var area=PackedVector2Array(points)
 var idx=Geometry2D.triangulate_polygon(area)
 assert(idx.size()>0)
 var mesh=SurfaceTool.new()
 mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
 var fy=foot.y
 var top=139. if left else 24.
 var aspect=float(tex.get_width())/float(tex.get_height())
 var step=height/(fy-top)
 for i in idx:
  var uv=area[i]
  var x=(uv.x-foot.x)*step*aspect
  if left:x=-x
  mesh.set_uv(uv/500.)
  mesh.set_normal(Vector3.BACK)
  mesh.add_vertex(Vector3(x,(fy-uv.y)*step,0.))
 var obj=MeshInstance3D.new()
 obj.mesh=mesh.commit()
 obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 var mat=StandardMaterial3D.new()
 mat.albedo_texture=tex
 mat.albedo_color=Color("dfd0c0")
 mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 mat.cull_mode=BaseMaterial3D.CULL_DISABLED
 mat.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 obj.material_override=mat
 add_child(obj)
 return obj
