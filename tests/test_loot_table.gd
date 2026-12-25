extends GutTest
## D8 «лут не выпадал»: выбор детали по этажу и самосохранение объекта подбора.

func _part(tier: int, part_name: String) -> WeaponPartDef:
	var p := WeaponPartDef.new()
	p.tier = tier
	p.part_name = part_name
	return p

func _pool() -> Array[WeaponPartDef]:
	var out: Array[WeaponPartDef] = [
		_part(0, "Тир0"), _part(1, "Тир1"), _part(2, "Тир2"), _part(2, "Тир2-б"),
	]
	return out

func _rng(seed_value: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = seed_value
	return r

func test_tier_cap_by_floor() -> void:
	assert_eq(LootTable.tier_cap(1), 1)
	assert_eq(LootTable.tier_cap(2), 2)
	assert_eq(LootTable.tier_cap(7), 2)

func test_floor_one_never_drops_tier_two() -> void:
	var pool := _pool()
	var rng := _rng(11)
	for i in 300:
		var p := LootTable.pick(pool, 1, rng)
		assert_not_null(p)
		assert_true(p.tier <= 1, "этаж 1 не роняет тир 2")

func test_floor_two_drops_all_tiers() -> void:
	var pool := _pool()
	var rng := _rng(5)
	var seen: Array[int] = []
	for i in 300:
		var p := LootTable.pick(pool, 2, rng)
		if not seen.has(p.tier):
			seen.append(p.tier)
	assert_true(seen.has(0) and seen.has(1) and seen.has(2), "этаж 2 роняет тиры 0–2")

func test_pick_returns_own_instance() -> void:
	var pool := _pool()
	var p := LootTable.pick(pool, 2, _rng(1))
	assert_not_null(p)
	assert_false(p == pool[0], "выпавшая деталь — отдельный объект, не ссылка на .tres")
	assert_false(p == pool[2], "выпавшая деталь — отдельный объект (тир 2)")

func test_empty_pool_returns_null() -> void:
	var empty: Array[WeaponPartDef] = []
	assert_null(LootTable.pick(empty, 1, _rng(1)))

func test_high_tier_only_pool_is_not_empty() -> void:
	var pool: Array[WeaponPartDef] = [_part(2, "Только тир2")]
	assert_not_null(LootTable.pick(pool, 1, _rng(3)), "если под кап ничего нет — пул не пустеет")

func test_pickup_with_part_survives_ready() -> void:
	var scene := load("res://src/combat/pickup.tscn") as PackedScene
	var pickup := scene.instantiate() as Pickup
	var part := WeaponPartDef.new()
	part.part_name = "Тестовая деталь"
	part.color = Palette.WeaponColor.CYAN
	pickup.part = part
	add_child(pickup)
	assert_false(pickup.is_queued_for_deletion(), "подбор с деталью не самоуничтожается (D8)")
	var mesh := pickup.get_node("Mesh") as MeshInstance3D
	assert_not_null(mesh.material_override, "меш окрашен в цвет рамы детали")
	pickup.free()

func test_pickup_without_part_removes_itself() -> void:
	var scene := load("res://src/combat/pickup.tscn") as PackedScene
	var pickup := scene.instantiate() as Pickup
	add_child(pickup)
	assert_true(pickup.is_queued_for_deletion(), "пустой подбор убирает себя (защита от мусора)")
	pickup.free()

func test_pickup_collected_in_range() -> void:
	var scene := load("res://src/combat/pickup.tscn") as PackedScene
	var pickup := scene.instantiate() as Pickup
	pickup.part = _part(0, "Тестовая деталь")
	add_child(pickup)
	var player := Player.new()
	assert_true(pickup.try_pickup(player, Vector3.ZERO), "подбор берётся в радиусе 1.5 м")
	assert_true(pickup.is_queued_for_deletion(), "подобранная деталь убирается со сцены")
	player.free()
	pickup.free()

func test_pickup_out_of_range_is_not_collected() -> void:
	var scene := load("res://src/combat/pickup.tscn") as PackedScene
	var pickup := scene.instantiate() as Pickup
	pickup.part = _part(0, "Тестовая деталь")
	add_child(pickup)
	pickup.global_position = Vector3(5.0, 0.0, 0.0)
	var player := Player.new()
	assert_false(pickup.try_pickup(player, Vector3.ZERO), "дальше 1.5 м подбор не берётся")
	player.free()
	pickup.free()

func test_player_add_part_puts_in_inventory_and_signals() -> void:
	var player := Player.new()
	var seen: Array[String] = []
	player.loot_gained.connect(func(part_name: String) -> void: seen.append(part_name))
	var part := _part(0, "Тестовая деталь")
	player.add_part(part)
	assert_true(player.inventory.has(part), "деталь в инвентаре")
	assert_eq(seen.size(), 1, "сигнал добычи один")
	assert_eq(seen[0], "Тестовая деталь")
	player.add_part(null)
	assert_eq(player.inventory.size(), 1, "пустой лут не добавляется")
	player.free()
