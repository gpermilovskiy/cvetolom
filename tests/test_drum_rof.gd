extends GutTest
func test_drum_semi_no_delay_between_clicks() -> void:
	var s := WeaponAssembler.assemble(_parts(WeaponPartDef.ReloadKind.SINGLE, WeaponPartDef.FireMode.SEMI))
	assert_almost_eq(HitscanWeapon._fire_cooldown(s), 0.0, 0.001)
func test_drum_auto_fast_but_finite() -> void:
	var s := WeaponAssembler.assemble(_parts(WeaponPartDef.ReloadKind.SINGLE, WeaponPartDef.FireMode.AUTO))
	assert_eq(s.fire_mode, WeaponPartDef.FireMode.AUTO)
	assert_almost_eq(HitscanWeapon._fire_cooldown(s), 60.0 / s.rof, 0.001)
func test_standard_semi_uses_rof_interval() -> void:
	var s := WeaponAssembler.assemble(_parts(WeaponPartDef.ReloadKind.SWAP, WeaponPartDef.FireMode.SEMI))
	assert_almost_eq(HitscanWeapon._fire_cooldown(s), 60.0 / s.rof, 0.001)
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
