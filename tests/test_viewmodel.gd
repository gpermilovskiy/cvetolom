extends GutTest
## Контракты вьюмодели: кандидаты/путь, явный оверрайд, удаление при отсутствующей
## модели, queue_free старого инстанса, поза/маска дула, тинт по цвету рамы.
## Не зависит от наличия GLB/tscn в assets: синтетические узлы создаются в тесте.

const MISSING := "res://assets/models/definitely_missing.tscn"

var _w: HitscanWeapon = null

func before_each() -> void:
	_w = HitscanWeapon.new()
	var mz := OmniLight3D.new()
	mz.name = "MuzzleLight"
	_w.add_child(mz)
	var rc := RayCast3D.new()
	rc.name = "RayCast3D"
	_w.add_child(rc)
	add_child(_w)

func after_each() -> void:
	if _w != null and is_instance_valid(_w):
		_w.free()
		_w = null

func _parts(barrel_viewmodel: String) -> Dictionary:
	var barrel := load("res://balance/parts/barrel_rifle.tres").duplicate() as WeaponPartDef
	barrel.viewmodel = barrel_viewmodel
	return {
		WeaponPartDef.Slot.BARREL: barrel,
		WeaponPartDef.Slot.FRAME: load("res://balance/parts/frame_bear.tres"),
		WeaponPartDef.Slot.GRIP: load("res://balance/parts/grip_semi.tres"),
		WeaponPartDef.Slot.MAG: load("res://balance/parts/mag_standard.tres"),
	}

func _fake_viewmodel(with_muzzle: bool, with_tint: bool) -> Node3D:
	var vm := Node3D.new()
	vm.name = "Viewmodel"
	if with_muzzle:
		var m := Node3D.new()
		m.name = "Muzzle"
		m.position = Vector3(-0.3, 0.0, 0.05)
		vm.add_child(m)
	if with_tint:
		var t := MeshInstance3D.new()
		t.name = "Tint"
		t.mesh = SphereMesh.new()
		vm.add_child(t)
	return vm

func test_candidates_explicit_goes_first() -> void:
	var c := HitscanWeapon.viewmodel_candidates(WeaponPartDef.BarrelKind.RIFLE, "x.tscn")
	assert_eq(c.size(), 1)
	assert_eq(String(c[0]), "x.tscn")

func test_candidates_convention_non_empty() -> void:
	var c := HitscanWeapon.viewmodel_candidates(WeaponPartDef.BarrelKind.RIFLE, "")
	assert_true(c.size() >= 1)

func test_path_missing_returns_empty() -> void:
	assert_eq(HitscanWeapon.viewmodel_path(WeaponPartDef.BarrelKind.RIFLE, MISSING), "")

func test_explicit_missing_removes_viewmodel() -> void:
	var vm := _fake_viewmodel(true, true)
	_w.add_child(vm)
	_w.viewmodel = vm
	vm.set_meta("source", "old")
	_w.equip(_parts(MISSING))
	assert_null(_w.viewmodel, "отсутствующая модель убирает вьюмодель")

func test_swap_queues_old_for_deletion() -> void:
	var vm := _fake_viewmodel(true, true)
	_w.add_child(vm)
	_w.viewmodel = vm
	_w._clear_viewmodel()
	assert_true(vm.is_queued_for_deletion(), "старый инстанс ставится в очередь удаления")
	assert_null(_w.viewmodel, "ссылка сброшена")

func test_muzzle_aligns_to_marker() -> void:
	var vm := _fake_viewmodel(true, false)
	_w.add_child(vm)
	_w.viewmodel = vm
	vm.position = _w.viewmodel_offset
	_w._align_muzzle()
	var marker := vm.get_node("Muzzle") as Node3D
	assert_almost_eq(_w.muzzle.global_position.x, marker.global_position.x, 0.001)
	assert_almost_eq(_w.muzzle.global_position.y, marker.global_position.y, 0.001)
	assert_almost_eq(_w.muzzle.global_position.z, marker.global_position.z, 0.001)

func test_tint_strip_gets_frame_color() -> void:
	var vm := _fake_viewmodel(false, true)
	_w.add_child(vm)
	_w.viewmodel = vm
	_w.stats = WeaponAssembler.assemble(_parts(""))
	_w._apply_viewmodel_tint()
	var tint := vm.get_node("Tint") as MeshInstance3D
	var mat := tint.material_override as StandardMaterial3D
	assert_not_null(mat, "тинт создан")
	assert_eq(mat.albedo_color, Palette.GAME_COLORS[_w.stats.color])
