extends GutTest
func test_window_center() -> void:
	assert_true(HitscanWeapon.swap_success(1.0, 2.0, 0.3))
	assert_false(HitscanWeapon.swap_success(0.2, 2.0, 0.3))
	assert_false(HitscanWeapon.swap_success(1.8, 2.0, 0.3))