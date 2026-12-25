extends GutTest
## Вьюмодель оружия: путь по конвенции вида ствола, подмена и удаление, спрайт, дульце, тинт рамы.
## Спрайтовые вьюмодели лежат в assets/models/ (источник — пак, см. docs/ASSETS_LICENSES.md).
## Файла нет — вьюмодели нет, игра работает как раньше.

func _barrel(kind: WeaponPartDef.BarrelKind, viewmodel: String) -> WeaponPartDef:
	var p := WeaponPartDef.new()
	p.slot = WeaponPartDef.Slot.BARREL
	p.barrel_kind = kind
	p.barrel_mult = 1.0
	p.viewmodel = viewmodel
	return p

func _frame(color: Palette.WeaponColor) -> WeaponPartDef:
	var p := WeaponPartDef.new()
	p.slot = WeaponPartDef.Slot.FRAME
	p.damage_base = 40.0
	p.rof_base = 120.0
	p.color = color
	return p

func _grip() -> WeaponPartDef:
	var p := WeaponPartDef.new()
	p.slot = WeaponPartDef.Slot.GRIP
	p.fire_mode = WeaponPartDef.FireMode.SEMI
	return p

func _mag() -> WeaponPartDef:
	var p := WeaponPartDef.new()
	p.slot = WeaponPartDef.Slot.MAG
	p.mag_size = 8
	p.reload_s = 1.0
	p.reload_kind = WeaponPartDef.ReloadKind.SWAP
	return p

func _parts(barrel: WeaponPartDef) -> Dictionary:
	return {
		WeaponPartDef.Slot.BARREL: barrel,
		WeaponPartDef.Slot.FRAME: _frame(Palette.WeaponColor.AMBER),
		WeaponPartDef.Slot.GRIP: _grip(),
		WeaponPartDef.Slot.MAG: _mag(),
	}

func test_candidates_cover_scene_and_glb() -> void:
	assert_eq(HitscanWeapon.viewmodel_candidates(WeaponPartDef.BarrelKind.SHOTGUN, ""),
		PackedStringArray(["res://assets/models/viewmodel_shotgun.tscn", "res://assets/models/viewmodel_shotgun.glb"]),
		"сначала сцена, потом внешняя модель")
	assert_eq(HitscanWeapon.viewmodel_candidates(WeaponPartDef.BarrelKind.LONG, ""),
		PackedStringArray(["res://assets/models/viewmodel_long.tscn", "res://assets/models/viewmodel_long.glb"]))

func test_existing_viewmodel_is_resolved() -> void:
	for kind in [WeaponPartDef.BarrelKind.SHOTGUN, WeaponPartDef.BarrelKind.RIFLE, WeaponPartDef.BarrelKind.LONG]:
		var path := HitscanWeapon.viewmodel_path(kind, "")
		assert_eq(path.ends_with(".tscn"), true, "вьюмодель в проекте найдена: " + path)
		assert_true(ResourceLoader.exists(path), "файл существует: " + path)

func test_explicit_missing_path_is_not_replaced_by_convention() -> void:
	assert_eq(HitscanWeapon.viewmodel_path(WeaponPartDef.BarrelKind.RIFLE, "res://assets/models/nope.glb"), "",
		"явный путь не подменяется конвенцией")

func test_missing_model_leaves_no_viewmodel() -> void:
	var w := HitscanWeapon.new()
	w.equip(_parts(_barrel(WeaponPartDef.BarrelKind.RIFLE, "res://assets/models/nope.glb")))
	assert_null(w.viewmodel, "нет файла — нет вьюмодели, игра не падает")
	w.free()

func test_real_viewmodels_load_with_imported_mesh_and_muzzle() -> void:
	for kind in [WeaponPartDef.BarrelKind.SHOTGUN, WeaponPartDef.BarrelKind.RIFLE, WeaponPartDef.BarrelKind.LONG]:
		var w := HitscanWeapon.new()
		w.equip(_parts(_barrel(kind, "")))
		assert_not_null(w.viewmodel, "вьюмодель подхвачена для вида ствола %d" % int(kind))
		var imported := w.viewmodel.get_node_or_null("ImportedModel") as Node3D
		assert_not_null(imported, "импортированная GLB присутствует")
		var meshes := imported.find_children("*", "MeshInstance3D", true, false)
		assert_eq(meshes.size(), 1, "GLB содержит меш оружия")
		var mesh_node := meshes[0] as MeshInstance3D
		assert_not_null(mesh_node.mesh, "меш загружен")
		assert_not_null(mesh_node.get_active_material(0), "материал с текстурой импортирован")
		var marker := w.viewmodel.get_node_or_null("Muzzle") as Marker3D
		assert_not_null(marker, "дульце отмечено")
		assert_true(marker.position.z < 0.0, "muzzle лежит на оси ствола по -Z")
		w.free()

func test_each_kind_uses_matching_cc0_model() -> void:
	var expected := {
		WeaponPartDef.BarrelKind.SHOTGUN: "Switchyard.glb",
		WeaponPartDef.BarrelKind.RIFLE: "Transit.glb",
		WeaponPartDef.BarrelKind.LONG: "Timber.glb",
	}
	for kind in expected:
		var w := HitscanWeapon.new()
		w.equip(_parts(_barrel(kind, "")))
		assert_not_null(w.viewmodel, "модель подхвачена")
		var imported := w.viewmodel.get_node_or_null("ImportedModel") as Node3D
		assert_not_null(imported, "в сцене инстанцирована GLB")
		var expected_file := String(expected[kind])
		var expected_path := "res://assets/models/Night-Shift-10-Free-CC0/Standard/"
		if kind == WeaponPartDef.BarrelKind.SHOTGUN:
			expected_path += "Shotguns & sport/" + expected_file
		elif kind == WeaponPartDef.BarrelKind.RIFLE:
			expected_path += "Automatics/" + expected_file
		else:
			expected_path += "Rifles/" + expected_file
		assert_eq(imported.scene_file_path, expected_path, "вид ствола связан с нужной CC0-моделью")
		assert_not_null(w.viewmodel.get_node_or_null("Muzzle") as Marker3D, "дульце отмечено")
		w.free()


func test_swap_reinstances_and_removes_viewmodel() -> void:
	var w := HitscanWeapon.new()
	# в роли моделей — существующие сцены: проверяем сам механизм подмены, не арт
	w.equip(_parts(_barrel(WeaponPartDef.BarrelKind.RIFLE, "res://src/combat/pickup.tscn")))
	assert_not_null(w.viewmodel, "модель добавлена")
	var first := w.viewmodel
	w.equip(_parts(_barrel(WeaponPartDef.BarrelKind.SHOTGUN, "res://src/combat/mannequin.tscn")))
	assert_not_null(w.viewmodel, "после свапа ствола модель на месте")
	assert_ne(w.viewmodel, first, "инстанс заменён")
	assert_true(first.is_queued_for_deletion(), "старый инстанс удаляется")
	w.equip(_parts(_barrel(WeaponPartDef.BarrelKind.SHOTGUN, "")))
	assert_null(w.viewmodel, "ствол без модели убирает вьюмодель")
	w.free()

func test_tint_strip_gets_frame_color() -> void:
	var w := HitscanWeapon.new()
	var barrel := _barrel(WeaponPartDef.BarrelKind.RIFLE, "")
	var parts := _parts(barrel)
	(parts[WeaponPartDef.Slot.FRAME] as WeaponPartDef).color = Palette.WeaponColor.CYAN
	w.equip(parts)
	var holder := Node3D.new()
	var tint := MeshInstance3D.new()
	tint.name = "Tint"
	tint.mesh = BoxMesh.new()
	holder.add_child(tint)
	w.add_child(holder)
	w.viewmodel = holder
	w._apply_viewmodel_tint()
	var mat := tint.material_override as StandardMaterial3D
	assert_not_null(mat, "полоса получила материал")
	assert_true(mat.emission_enabled, "цвет рамы — только эмиссия (GDD §11)")
	assert_eq(mat.emission, Palette.GAME_COLORS[Palette.WeaponColor.CYAN])
	w.free()

func test_instanced_model_gets_pose() -> void:
	var w := HitscanWeapon.new()
	w.viewmodel_offset = Vector3(0.25, -0.2, -0.4)
	w.viewmodel_rotation_deg = Vector3(0.0, -6.0, 2.0)
	w.viewmodel_scale = 0.5
	w.equip(_parts(_barrel(WeaponPartDef.BarrelKind.LONG, "res://src/combat/mannequin.tscn")))
	assert_not_null(w.viewmodel, "модель добавлена")
	assert_eq(w.viewmodel.position, Vector3(0.25, -0.2, -0.4), "поза из экспортов, не из кода")
	assert_eq(w.viewmodel.rotation_degrees, Vector3(0.0, -6.0, 2.0))
	assert_eq(w.viewmodel.scale, Vector3(0.5, 0.5, 0.5), "масштаб под единицы пака")
	w.free()

func test_muzzle_aim_uses_actual_model_bore_axis() -> void:
	var w := HitscanWeapon.new()
	w.equip(_parts(_barrel(WeaponPartDef.BarrelKind.RIFLE, "")))
	var marker := w.viewmodel.get_node("Muzzle") as Marker3D
	assert_almost_eq(marker.position.y, 0.09904, 0.001, "muzzle высота среза Transit, а не центр меша")
	var weapon_scene := load("res://src/player/player.tscn") as PackedScene
	var player := weapon_scene.instantiate() as Node3D
	get_tree().root.add_child(player)
	await get_tree().process_frame
	var scene_weapon := player.get_node("Head/Camera3D/Weapon") as HitscanWeapon
	var actual_marker := scene_weapon.viewmodel.get_node("Muzzle") as Marker3D
	var bore_forward := -actual_marker.global_transform.basis.z
	var aim_forward := scene_weapon.aim_direction_from_muzzle()
	assert_almost_eq(bore_forward.dot(aim_forward), 1.0, 0.001, "наведённая ось muzzle совпадает с aim")
	get_tree().root.remove_child(player)
	player.free()
	w.free()

func test_muzzle_light_moves_to_marker() -> void:
	var w := HitscanWeapon.new()
	w.equip(_parts(_barrel(WeaponPartDef.BarrelKind.RIFLE, "")))
	var holder := Node3D.new()
	holder.position = Vector3(0.19, -0.15, -0.34)
	var marker := Node3D.new()
	marker.name = "Muzzle"
	marker.position = Vector3(0.0, 0.02, -0.18)
	holder.add_child(marker)
	var light := OmniLight3D.new()
	light.name = "MuzzleLight"
	w.add_child(light)
	w.add_child(holder)
	w.viewmodel = holder
	w.muzzle = light
	w._align_muzzle()
	assert_almost_eq(light.position.x, 0.19, 0.001, "вспышка у дульного среза по X")
	assert_almost_eq(light.position.y, -0.13, 0.001, "вспышка у дульного среза по Y")
	assert_almost_eq(light.position.z, -0.52, 0.001, "вспышка вынесена вперёд по стволу")
	w.free()
