class_name Kalip
extends RefCounted
## Basit şekilleri renkleriyle tek bir ağda (mesh) birleştirir. Bütün 3B modeller bununla kurulur.

static var _malz: StandardMaterial3D
static var _parlak: StandardMaterial3D
static var _temel := {}
var v := PackedVector3Array()
var n := PackedVector3Array()
var c := PackedColorArray()
var i := PackedInt32Array()
var kure_ad := "kure"

static func malzeme(kontur := true) -> StandardMaterial3D:
	if _malz == null:
		_malz = _yeni_malz()
		var k := StandardMaterial3D.new()
		k.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		k.albedo_color = Color("20244a")
		k.cull_mode = BaseMaterial3D.CULL_FRONT
		k.grow = true
		k.grow_amount = 0.014
		_malz.next_pass = k
		_parlak = _yeni_malz()
	return _malz if kontur else _parlak

static func _yeni_malz() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	m.roughness = 0.9
	return m

static func _prim(ad: String) -> Array:
	if _temel.has(ad):
		return _temel[ad]
	if not _temel.has(ad):
		var m: PrimitiveMesh
		match ad:
			"kure":
				m = SphereMesh.new(); m.radius = 1.0; m.height = 2.0; m.radial_segments = 18; m.rings = 9
			"kure_az":
				m = SphereMesh.new(); m.radius = 1.0; m.height = 2.0; m.radial_segments = 12; m.rings = 5
			"kutu":
				m = BoxMesh.new(); m.size = Vector3.ONE
			"silindir":
				m = CylinderMesh.new(); m.top_radius = 1.0; m.bottom_radius = 1.0; m.height = 1.0; m.radial_segments = 18; m.rings = 0
			"koni":
				m = CylinderMesh.new(); m.top_radius = 0.0; m.bottom_radius = 1.0; m.height = 1.0; m.radial_segments = 14; m.rings = 0; m.cap_top = false
			"kristal":
				m = CylinderMesh.new(); m.top_radius = 0.0; m.bottom_radius = 1.0; m.height = 1.0; m.radial_segments = 5; m.rings = 0; m.cap_top = false
			"etek":
				m = CylinderMesh.new(); m.top_radius = 0.45; m.bottom_radius = 1.0; m.height = 1.0; m.radial_segments = 18; m.rings = 0
			"halka":
				m = TorusMesh.new(); m.inner_radius = 0.8; m.outer_radius = 1.2; m.rings = 22; m.ring_segments = 8
			"kalin_halka":
				m = TorusMesh.new(); m.inner_radius = 0.55; m.outer_radius = 1.35; m.rings = 20; m.ring_segments = 10
		_temel[ad] = m.get_mesh_arrays()
	return _temel[ad]

## ad şeklini p konumuna, s ölçeğiyle, r (derece) dönüşüyle ekler.
func ekle(ad: String, p: Vector3, s: Vector3, renk: Color, r := Vector3.ZERO) -> Kalip:
	var a := _prim(ad)
	var b := Basis.from_euler(r * PI / 180.0) * Basis.from_scale(s)
	var nb := b.inverse().transposed()
	var ilk := v.size()
	var pv: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var pn: PackedVector3Array = a[Mesh.ARRAY_NORMAL]
	for j in pv.size():
		v.append(b * pv[j] + p)
		n.append((nb * pn[j]).normalized())
		c.append(renk)
	for j in a[Mesh.ARRAY_INDEX]:
		i.append(ilk + j)
	return self

func kure(p: Vector3, s, renk: Color, r := Vector3.ZERO) -> Kalip:
	return ekle(kure_ad, p, s if s is Vector3 else Vector3.ONE * s, renk, r)

func kutu(p: Vector3, s: Vector3, renk: Color, r := Vector3.ZERO) -> Kalip:
	return ekle("kutu", p, s, renk, r)

func boru(p: Vector3, yc: float, boy: float, renk: Color, r := Vector3.ZERO) -> Kalip:
	return ekle("silindir", p, Vector3(yc, boy, yc), renk, r)

func koni(p: Vector3, yc: float, boy: float, renk: Color, r := Vector3.ZERO) -> Kalip:
	return ekle("koni", p, Vector3(yc, boy, yc), renk, r)

func kristal(p: Vector3, yc: float, boy: float, renk: Color, r := Vector3.ZERO) -> Kalip:
	return ekle("kristal", p, Vector3(yc, boy, yc), renk, r)

func etek(p: Vector3, yc: float, boy: float, renk: Color) -> Kalip:
	return ekle("etek", p, Vector3(yc, boy, yc), renk)

func halka(p: Vector3, yc: float, renk: Color, r := Vector3.ZERO, kalin := 1.0) -> Kalip:
	return ekle("halka", p, Vector3(yc, yc * kalin, yc), renk, r)

## Köşeli, düzensiz kaya. tohum şekli belirler.
func kaya(p: Vector3, s: Vector3, renk: Color, tohum := 0) -> Kalip:
	var an := "kaya%d" % (tohum % 6)
	if not _temel.has(an):
		var m := SphereMesh.new()
		m.radius = 1.0; m.height = 2.0; m.radial_segments = 8; m.rings = 4
		var a := m.get_mesh_arrays()
		var kv: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
		var ki: PackedInt32Array = a[Mesh.ARRAY_INDEX]
		var ov := PackedVector3Array()
		var on := PackedVector3Array()
		var oi := PackedInt32Array()
		var sek := func(q: Vector3) -> Vector3:
			var h := q.snapped(Vector3.ONE * 0.01)
			var f := fposmod(sin(h.x * 91.3 + h.y * 47.7 + h.z * 133.1 + tohum * 7.3) * 4375.5, 1.0)
			return q * lerpf(0.74, 1.12, f)
		for j in range(0, ki.size(), 3):
			var q0: Vector3 = sek.call(kv[ki[j]])
			var q1: Vector3 = sek.call(kv[ki[j + 1]])
			var q2: Vector3 = sek.call(kv[ki[j + 2]])
			var no := (q2 - q0).cross(q1 - q0)
			if no.length() < 0.0001:
				continue
			no = no.normalized()
			for q in [q0, q1, q2]:
				oi.append(ov.size()); ov.append(q); on.append(no)
		var o := []
		o.resize(Mesh.ARRAY_MAX)
		o[Mesh.ARRAY_VERTEX] = ov
		o[Mesh.ARRAY_NORMAL] = on
		o[Mesh.ARRAY_INDEX] = oi
		_temel[an] = o
	return ekle(an, p, s, renk, Vector3(0, tohum * 53.0, 0))

func dortgen(a: Vector3, b: Vector3, d: Vector3, e: Vector3, normal: Vector3, renk: Color) -> void:
	var ilk := v.size()
	for q in [a, b, d, e]:
		v.append(q); n.append(normal); c.append(renk)
	i.append_array(PackedInt32Array([ilk, ilk + 1, ilk + 2, ilk, ilk + 2, ilk + 3]))

func bitir() -> ArrayMesh:
	var m := ArrayMesh.new()
	if v.is_empty():
		return m
	var a := []
	a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = v
	a[Mesh.ARRAY_NORMAL] = n
	a[Mesh.ARRAY_COLOR] = c
	a[Mesh.ARRAY_INDEX] = i
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	return m
