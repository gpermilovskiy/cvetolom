extends GutTest
## M2.5.1: COLORLESS — бесцветная рама не критует ни по одной зоне; палитра полна.

func test_frame_templates_are_colorless() -> void:
	var s := WeaponAssembler.assemble(_parts())
	assert_eq(s.color, Palette.WeaponColor.COLORLESS)

func test_colorless_never_crits_any_zone() -> void:
	var s := WeaponAssembler.assemble(_parts())
	var zones: Array[int] = [
		Palette.WeaponColor.AMBER, Palette.WeaponColor.CYAN, Palette.WeaponColor.GREEN,
	]
	for z in zones:
		var is_match := z == s.color and s.color != Palette.WeaponColor.COLORLESS
		assert_false(is_match)
		assert_almost_eq(
			CombatMath.damage(s.damage_pellet, true, is_match, s.crit_mult),
			s.damage_pellet * 1.5, 0.001)

func test_palette_has_colorless_entries() -> void:
	assert_true(Palette.GAME_COLORS.has(Palette.WeaponColor.COLORLESS))
	assert_true(Palette.GAME_SHAPES.has(Palette.WeaponColor.COLORLESS))
	assert_eq(String(Palette.GAME_SHAPES[Palette.WeaponColor.COLORLESS]), "◇")

func _parts() -> Dictionary:
	return {
		WeaponPartDef.Slot.BARREL: load("res://balance/parts/barrel_rifle.tres"),
		WeaponPartDef.Slot.FRAME: load("res://balance/parts/frame_bear.tres"),
		WeaponPartDef.Slot.GRIP: load("res://balance/parts/grip_semi.tres"),
		WeaponPartDef.Slot.MAG: load("res://balance/parts/mag_standard.tres"),
	}