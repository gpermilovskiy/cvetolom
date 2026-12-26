extends GutTest
## M2.5.2: старт пуст — только надетое базовое оружие; всё остальное добывается лутом.

func test_start_inventory_empty() -> void:
	var scene := load("res://src/player/player.tscn") as PackedScene
	var p := scene.instantiate() as Player
	add_child(p)
	assert_eq(p.inventory.size(), 0, "стартовый инвентарь пуст")
	assert_eq(p.equipped.size(), 4, "надеты 4 обязательных слота")
	assert_not_null(p.weapon.stats, "базовое оружие собрано")
	assert_eq(p.weapon.stats.color, Palette.WeaponColor.COLORLESS, "база бесцветна")
	remove_child(p)
	p.free()

func test_add_part_goes_to_inventory() -> void:
	var scene := load("res://src/player/player.tscn") as PackedScene
	var p := scene.instantiate() as Player
	add_child(p)
	var part := load("res://balance/parts/mag_drum.tres") as WeaponPartDef
	p.add_part(part)
	assert_eq(p.inventory.size(), 1, "лут падает в инвентарь")
	assert_true(p.inventory.has(part))
	remove_child(p)
	p.free()