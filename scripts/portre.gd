class_name Portre
extends TextureRect
## Menülerde 3B figür gösteren küçük pencere.

var fig: Figur
var canli := true
var t := 0.0
var _vp := SubViewport.new()

static func yap(tur: String, silah := {}, boy := Vector2i(300, 300), yakin := false, canli_ := true, giyim := "?") -> Portre:
	var p := Portre.new()
	p.canli = canli_
	p.expand_mode = EXPAND_IGNORE_SIZE
	p.stretch_mode = STRETCH_KEEP_ASPECT_CENTERED
	p.mouse_filter = MOUSE_FILTER_IGNORE
	p._vp.size = boy
	p._vp.own_world_3d = true
	p._vp.transparent_bg = true
	p._vp.msaa_3d = Viewport.MSAA_4X
	p._vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS if canli_ else SubViewport.UPDATE_ONCE
	p.add_child(p._vp)
	var we := WorldEnvironment.new()
	we.environment = ortam(Color(0, 0, 0, 0))
	p._vp.add_child(we)
	var l := DirectionalLight3D.new()
	l.rotation_degrees = Vector3(-42, -32, 0)
	l.light_energy = 0.7
	l.light_color = Color("fff1dc")
	p._vp.add_child(l)
	var hayvan: bool = Veri.HAYVANLAR.has(tur)
	var k := Camera3D.new()
	k.fov = 26
	var hedef := Vector3(0, (0.76 if tur in ["kul", "isil"] else 0.42) if hayvan else (0.72 if yakin else 0.66), 0)
	k.position = hedef + Vector3(0, 0.45, 2.5 if hayvan else (2.35 if yakin else 3.3))
	p._vp.add_child(k)
	k.look_at_from_position(k.position, hedef)
	p.fig = Figur.yap(tur, silah, giyim)
	p.fig.rotation.y = 0.42
	p._vp.add_child(p.fig)
	p.texture = p._vp.get_texture()
	p._oynat()
	return p

## Kamerayı figürün gerçek boyuna göre geri çeker; dev canavarlar da kareye sığar.
func sigdir() -> void:
	var k := AABB()
	for a in fig.par:
		var m: MeshInstance3D = fig.par[a]
		if m.mesh and m.mesh.get_surface_count() > 0:
			var x := Transform3D()
			var n: Node = m
			while n != fig:
				x = (n as Node3D).transform * x
				n = n.get_parent()
			k = x * m.mesh.get_aabb() if k.size == Vector3.ZERO else k.merge(x * m.mesh.get_aabb())
	var orta := k.get_center() * Vector3(0, 1, 0)
	var uz := maxf(k.size.y, maxf(k.size.x, k.size.z) * 0.92) * 0.5 / tan(deg_to_rad(13.0)) * 1.12 + k.size.z * 0.3
	kamera(orta + Vector3(0, 0.16, 1.0).normalized() * uz, orta)

func kamera(goz: Vector3, hedef: Vector3) -> void:
	for c in _vp.get_children():
		if c is Camera3D:
			c.look_at_from_position(goz, hedef)

static func ortam(arka: Color) -> Environment:
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = arka
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("aab4e6")
	e.ambient_light_energy = 0.75
	return e

func _oynat() -> void:
	if Veri.KAHRAMANLAR.has(fig.tur) or fig.tur == "zarife":
		fig.kahraman_anim({"faz": t * 5.0})
	else:
		fig.yuru_anim(t * 5.0, 0.0)
		fig.kanat_anim(t)

func _process(dt: float) -> void:
	if canli:
		t += dt
		_oynat()
