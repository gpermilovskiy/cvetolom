extends GutTest
func test_damage_scales_with_heat() -> void:
	assert_almost_eq(HitscanWeapon.plasma_damage(10.0, 0.0), 3.5, 0.001)
	assert_almost_eq(HitscanWeapon.plasma_damage(10.0, 1.0), 20.0, 0.001)
func test_heat_per_tick() -> void:
	var heat := 0.0
	for i in 20:
		heat = minf(1.0, heat + HitscanWeapon.PLASMA_HEAT_PER_SECOND * HitscanWeapon.BEAM_TICK)
	assert_almost_eq(heat, 0.30, 0.001)