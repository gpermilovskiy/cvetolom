extends GutTest
func test_semi_weapon_uses_rof_interval() -> void:
	var stats := WeaponAssembler.assemble(_parts(WeaponPartDef.ReloadKind.SWAP, WeaponPartDef.FireMode.SEMI))
	assert_almost_eq(HitscanWeapon._fire_cooldown(stats), 60.0 / stats.rof, 0.001)
func test_drum_semi_has_no_rof_delay_between_clicks() -> void:
	var stats := WeaponAssembler.assemble(_parts(WeaponPartDef.ReloadKind.SINGLE, WeaponPartDef.FireMode.SEMI))
	assert_almost_eq(HitscanWeapon._fire_cooldown(stats), 0.0, 0.001)
	assert_almost_eq(stats.damage_mult, 0.85, 0.001)
func test_drum_auto_has_fast_but_finite_interval() -> void:
	var stats := WeaponAssembler.assemble(_parts(WeaponPartDef.ReloadKind.SINGLE, WeaponPartDef.FireMode.AUTO))
	assert_eq(stats.fire_mode, WeaponPartDef.FireMode.AUTO)
	assert_almost_eq(HitscanWeapon._fire_cooldown(stats), 60.0 / stats.rof, 0.001)
func test_auto_hold_not_applied_to_drum() -> void:
	var stats := WeaponAssembler.assemble(_parts(WeaponPartDef.ReloadKind.SINGLE, WeaponPartDef.FireMode.AUTO))
	assert_eq(stats.reload_kind, WeaponPartDef.ReloadKind.SINGLE)
func _parts(kind: WeaponPartDef.ReloadKind, mode: WeaponPartDef.FireMode) -> Dictionary:
	var mag := load("res://balance/parts/mag_standard.tres").duplicate() as WeaponPartDef
	mag.reload_kind = kind
	var grip := load("res://balance/parts/grip_semi.tres").duplicate() as WeaponPartDef
	grip.fire_mode = mode
	return {
		WeaponPartDef.Slot.BARREL: load("res://balance/parts/barrel_rifle.tres"),
		WeaponPartDef.Slot.FRAME: load("res://balance/parts/frame_bear.tres"),
		WeaponPartDef.Slot.GRIP: grip,
		WeaponPartDef.Slot.MAG: mag,
	}
