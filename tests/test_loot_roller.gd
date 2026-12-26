extends GutTest
## M2.5.5: правила ролла зафиксированы числами: диапазоны тиров, веса вверх,
## спред статов вокруг медианы, шанс стихии по этажу, детерминизм, редкость=тир.

func _rng(seed_val: int) -> RandomNumberGenerator:
	var r := RandomNumberGenerator.new()
	r.seed = seed_val
	return r

func _template(file: String) -> WeaponPartDef:
	return load("res://balance/parts/" + file) as WeaponPartDef

func _roll_many(file: String, floor_index: int, count: int, seed_val: int) -> Array[WeaponPartDef]:
	var out: Array[WeaponPartDef] = []
	var r := _rng(seed_val)
	var t := _template(file)
	for i in count:
		out.append(LootRoller.roll(t, floor_index, r))
	return out

func test_tier_range_table_and_fallback() -> void:
	assert_eq(LootRoller.tier_range(1), Vector2i(0, 1))
	assert_eq(LootRoller.tier_range(3), Vector2i(1, 3))
	assert_eq(LootRoller.tier_range(8), Vector2i(3, 5))
	assert_eq(LootRoller.tier_range(12), Vector2i(5, 5))

func test_roll_tier_stays_in_range() -> void:
	var floors: Array[int] = [1, 2, 3, 4, 5, 6]
	for floor_index in floors:
		var r := LootRoller.tier_range(floor_index)
		for inst in _roll_many("frame_bear.tres", floor_index, 120, 1000 + floor_index):
			assert_true(inst.tier >= r.x and inst.tier <= r.y)

func test_roll_tier_weighted_upward() -> void:
	var rolls := _roll_many("frame_bear.tres", 5, 400, 77)
	var sum := 0.0
	for inst in rolls:
		sum += float(inst.tier)
	var mean := sum / float(rolls.size())
	var r := LootRoller.tier_range(5)
	var uniform_mean := float(r.x + r.y) * 0.5
	assert_true(mean > uniform_mean, "веса смещают тир вверх: %f > %f" % [mean, uniform_mean])

func test_good_stat_within_spread_of_tier_median() -> void:
	var base := _template("frame_bear.tres")
	for inst in _roll_many("frame_bear.tres", 4, 60, 5):
		var median := base.damage_base * (1.0 + 0.25 * float(inst.tier))
		assert_true(inst.damage_base >= median * 0.84 and inst.damage_base <= median * 1.16)

func test_bad_stat_shrinks_with_tier() -> void:
	var base := _template("mag_standard.tres")
	for inst in _roll_many("mag_standard.tres", 4, 60, 6):
		var median := base.reload_s / (1.0 + 0.25 * float(inst.tier))
		assert_true(inst.reload_s >= median * 0.84 and inst.reload_s <= median * 1.16)

func test_element_chance_by_floor() -> void:
	var colored_low := 0
	for inst in _roll_many("frame_bear.tres", 1, 400, 11):
		if inst.color != Palette.WeaponColor.COLORLESS:
			colored_low += 1
	assert_true(colored_low >= 8 and colored_low <= 40, "этаж 1 ~5%%: %d/400" % colored_low)
	var colored_high := 0
	for inst in _roll_many("frame_bear.tres", 5, 400, 12):
		if inst.color != Palette.WeaponColor.COLORLESS:
			colored_high += 1
	assert_true(colored_high >= 40 and colored_high <= 100, "этаж 5 ~17%%: %d/400" % colored_high)

func test_non_frame_never_gets_element() -> void:
	for inst in _roll_many("barrel_rifle.tres", 5, 150, 13):
		assert_eq(inst.color, Palette.WeaponColor.COLORLESS)

func test_same_seed_same_rolls() -> void:
	var a := _roll_many("frame_bee.tres", 3, 40, 999)
	var b := _roll_many("frame_bee.tres", 3, 40, 999)
	for i in a.size():
		assert_eq(a[i].tier, b[i].tier)
		assert_eq(a[i].color, b[i].color)
		assert_almost_eq(a[i].damage_base, b[i].damage_base, 0.0001)
		assert_eq(a[i].affixes.size(), b[i].affixes.size())

func test_affix_count_and_scrap_scale() -> void:
	var base := _template("frame_bear.tres")
	for inst in _roll_many("frame_bear.tres", 6, 80, 21):
		assert_eq(inst.affixes.size(), mini(inst.tier, 5))
		assert_eq(inst.scrap_value, roundi(float(base.scrap_value) * (1.0 + 0.5 * float(inst.tier))))

func test_rarity_color_follows_tier() -> void:
	assert_eq(Palette.tier_color(0), Color("9a9a9a"))
	assert_eq(Palette.tier_color(1), Color("009e73"))
	assert_eq(Palette.tier_color(2), Color("56b4e9"))
	assert_eq(Palette.tier_color(9), Color("c9452f"))
	assert_eq(String(Palette.tier_name(4)), "Легендарный")