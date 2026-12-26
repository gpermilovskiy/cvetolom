extends GutTest
## M2.3 «Фазовый цвет»: цикл цвета зоны элиты, телеграф, регресс статичной зоны (M2.1).

func _def(phases: Array[int], phase_time: float, telegraph: float) -> EnemyDef:
	var d := EnemyDef.new()
	d.id = "test"
	d.zone_color = Palette.WeaponColor.AMBER
	d.zone_phases = phases
	d.phase_time = phase_time
	d.phase_telegraph = telegraph
	return d

func test_static_zone_without_phases() -> void:
	var d := _def([], 4.0, 0.5)
	assert_false(d.has_phases())
	assert_eq(d.zone_color_at(0.0), Palette.WeaponColor.AMBER)
	assert_eq(d.zone_color_at(37.0), Palette.WeaponColor.AMBER)
	assert_false(d.in_telegraph_at(3.9))
	assert_eq(d.phase_index_at(9.0), 0)

func test_single_phase_is_static() -> void:
	var d := _def([2], 4.0, 0.5)
	assert_false(d.has_phases())
	assert_eq(d.zone_color_at(5.0), Palette.WeaponColor.AMBER)

func test_phase_cycle_order() -> void:
	var d := _def([0, 1, 2], 4.0, 0.5)
	assert_eq(d.zone_color_at(0.0), Palette.WeaponColor.AMBER)
	assert_eq(d.zone_color_at(3.99), Palette.WeaponColor.AMBER)
	assert_eq(d.zone_color_at(4.01), Palette.WeaponColor.CYAN)
	assert_eq(d.zone_color_at(8.01), Palette.WeaponColor.GREEN)
	assert_eq(d.zone_color_at(12.01), Palette.WeaponColor.AMBER)
	assert_eq(d.phase_index_at(8.01), 2)

func test_phase_zero_time_is_static() -> void:
	var d := _def([0, 1, 2], 0.0, 0.5)
	assert_false(d.has_phases())
	assert_eq(d.phase_index_at(9.0), 0)

func test_telegraph_window() -> void:
	var d := _def([0, 1, 2], 4.0, 0.5)
	assert_false(d.in_telegraph_at(0.2))
	assert_false(d.in_telegraph_at(3.4))
	assert_true(d.in_telegraph_at(3.5))
	assert_true(d.in_telegraph_at(3.9))
	assert_false(d.in_telegraph_at(4.1))
	assert_almost_eq(d.cycle_time(), 12.0, 0.001)

func test_elite_chance_caps() -> void:
	assert_almost_eq(SpawnDirector.elite_chance(1), 0.05, 0.0001)
	assert_almost_eq(SpawnDirector.elite_chance(4), 0.20, 0.0001)
	assert_almost_eq(SpawnDirector.elite_chance(20), 0.35, 0.0001)

func test_enemy_zone_switches_color_on_phase_tick() -> void:
	var elite := load("res://balance/enemies/hooker_elite.tres") as EnemyDef
	var e := EnemyHooker.new()
	e.def = elite
	add_child(e)
	var zone := e.get_node_or_null("Zone") as WeakZone
	assert_not_null(zone, "зона элиты построена")
	assert_eq(zone.color_id, Palette.WeaponColor.AMBER, "первая фаза — amber")
	e._tick_phase(1.0)
	assert_eq(zone.color_id, Palette.WeaponColor.AMBER, "внутри фазы цвет не меняется")
	e._tick_phase(3.2)
	assert_eq(zone.color_id, Palette.WeaponColor.CYAN, "после 4.2 с — cyan")
	e._tick_phase(4.0)
	assert_eq(zone.color_id, Palette.WeaponColor.GREEN, "после 8.2 с — green")
	assert_eq(e.color_switches(), 2, "счётчик переключений")
	assert_almost_eq(zone.shape_radius(), 0.42, 0.001, "радиус зоны из EnemyDef")
	e.free()
