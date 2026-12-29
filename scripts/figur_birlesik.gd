class_name FigurBirlesik
extends MeshInstance3D
## Figürün bütün parçalarını tek ağda çizer: her parça bir "kemik" olur, dönüşümleri her karede parça düğümlerinden okunur.
## Böylece on parçalı figür on yerine tek çizim çağrısı (kontur ve gölge için birer tane daha) ister.
## Parça düğümleri (Figur.par) aynen durur; animasyon kodunun bundan haberi olmaz. Silah ve süsler ayrı çizilir.

static var _depo := {}  # figür anahtarı -> birleşik ağ
const GIZLI := Transform3D(Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO)
var _iskelet: RID
var _parca: Array[MeshInstance3D] = []
var _ust := PackedInt32Array()
var _yer: Array[Transform3D] = []
var _acik: Array[bool] = []

static func kur(f) -> void:
	var b := FigurBirlesik.new()
	var adlar: Array = f.par.keys()
	for ad in adlar:
		var p: MeshInstance3D = f.par[ad]
		b._ust.append(b._parca.find(p.get_parent()) if p.get_parent() is MeshInstance3D else -1)  # üst parça listede hep önce gelir
		b._parca.append(p)
		b._yer.append(Transform3D.IDENTITY)
		b._acik.append(true)
	if not _depo.has(f.anahtar):
		_depo[f.anahtar] = _birlestir(b)
	b.mesh = _depo[f.anahtar][0]
	b.custom_aabb = _depo[f.anahtar][1]
	b.material_override = Kalip.malzeme()
	f.add_child(b)
	f.birlesik = b
	for p in b._parca:  # parça düğümü ağını bilir ama kendisi çizilmez
		RenderingServer.instance_set_base(p.get_instance(), RID())

static func _birlestir(b: FigurBirlesik) -> Array:
	var st := SurfaceTool.new()
	var ke := PackedInt32Array()
	var ag := PackedFloat32Array()
	var kutu := AABB()
	for i in b._parca.size():
		b._yer[i] = (b._yer[b._ust[i]] if b._ust[i] >= 0 else Transform3D.IDENTITY) * b._parca[i].transform
		var m := b._parca[i].mesh
		if m == null or m.get_surface_count() == 0:
			continue
		st.append_from(m, 0, Transform3D.IDENTITY)
		var n: int = m.surface_get_array_len(0) * 4
		var pk := PackedInt32Array([i, 0, 0, 0])
		var pa := PackedFloat32Array([1.0, 0.0, 0.0, 0.0])
		while pk.size() < n:  # ikiye katlayarak doldurmak tek tek eklemekten çok hızlı
			pk.append_array(pk)
			pa.append_array(pa)
		ke.append_array(pk.slice(0, n))
		ag.append_array(pa.slice(0, n))
		kutu = b._yer[i] * m.get_aabb() if kutu.size == Vector3.ZERO else kutu.merge(b._yer[i] * m.get_aabb())
	var o := st.commit_to_arrays()
	o[Mesh.ARRAY_TANGENT] = null
	o[Mesh.ARRAY_BONES] = ke
	o[Mesh.ARRAY_WEIGHTS] = ag
	var y := ArrayMesh.new()
	y.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, o)
	return [y, kutu.grow(maxf(0.5, kutu.size.length() * 0.45))]  # kol, bacak ve sıçrama payı

func _ready() -> void:
	_iskelet = RenderingServer.skeleton_create()
	RenderingServer.skeleton_allocate_data(_iskelet, _parca.size())
	RenderingServer.instance_attach_skeleton(get_instance(), _iskelet)
	guncelle()

func _process(_dt: float) -> void:
	if is_visible_in_tree():
		guncelle()

func guncelle() -> void:
	for i in _parca.size():
		var p := _parca[i]
		var u := _ust[i]
		if not p.visible or (u >= 0 and not _acik[u]):
			_acik[i] = false
			RenderingServer.skeleton_bone_set_transform(_iskelet, i, GIZLI)
			continue
		_acik[i] = true
		_yer[i] = p.transform if u < 0 else _yer[u] * p.transform
		RenderingServer.skeleton_bone_set_transform(_iskelet, i, _yer[i])

func _notification(n: int) -> void:
	if n == NOTIFICATION_PREDELETE and _iskelet.is_valid():
		RenderingServer.free_rid(_iskelet)
