extends GutTest

func test_body_no_crit() -> void:
	assert_eq(CombatMath.damage(25.0, false, false), 25.0)

func test_body_color_match_no_crit() -> void:
	assert_eq(CombatMath.damage(25.0, false, true), 25.0, "Цвет без зоны не критует")

func test_zone_mismatch() -> void:
	assert_eq(CombatMath.damage(25.0, true, false), 37.5)

func test_zone_match_crit() -> void:
	assert_eq(CombatMath.damage(25.0, true, true), 75.0)