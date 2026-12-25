extends GutTest

func _parts(reload_kind: WeaponPartDef.ReloadKind, fire_mode: WeaponPartDef.FireMode) -> Dictionary:
	var barrel := WeaponPartDef.new()
	barrel.slot = WeaponPartDef.Slot.BARREL
	barrel.barrel_kind = WeaponPartDef.BarrelKind.RIFLE
	barrel.barrel_mult = 1.0
	barrel.damage_base = 40.0
	barrel.range_m = 40.0
	var frame := WeaponPartDef.new()
	frame.slot = WeaponPartDef.Slot.FRAME
	frame.damage_base = 40.0
	frame.rof_base = 60.0
	var grip := WeaponPartDef.new()
	grip.slot = WeaponPartDef.Slot.GRIP
	grip.fire_mode = fire_mode
	var mag := WeaponPartDef.new()
	mag.slot = WeaponPartDef.Slot.MAG
	mag.mag_size = 6
	mag.reload_kind = reload_kind
	mag.reload_s = 0.28
	mag.overheat_cooldown = 2.0
	return {
		WeaponPartDef.Slot.BARREL: barrel,
		WeaponPartDef.Slot.FRAME: frame,
		WeaponPartDef.Slot.GRIP: grip,
		WeaponPartDef.Slot.MAG: mag,
	}

func test_semi_weapon_uses_rof_interval() -> void:
	var stats := WeaponAssembler.assemble(_parts(WeaponPartDef.ReloadKind.SWAP, WeaponPartDef.FireMode.SEMI))
	assert_almost_eq(HitscanWeapon._fire_cooldown(stats), 1.0, 0.001)

func test_drum_semi_has_no_rof_delay_between_clicks() -> void:
	var stats := WeaponAssembler.assemble(_parts(WeaponPartDef.ReloadKind.SINGLE, WeaponPartDef.FireMode.SEMI))
	assert_almost_eq(HitscanWeapon._fire_cooldown(stats), 0.0, 0.001)
	assert_almost_eq(stats.damage_mult, 0.85, 0.001)

func test_drum_auto_has_fast_but_finite_interval() -> void:
	var stats := WeaponAssembler.assemble(_parts(WeaponPartDef.ReloadKind.SINGLE, WeaponPartDef.FireMode.AUTO))
	assert_almost_eq(HitscanWeapon._fire_cooldown(stats), 60.0 / 420.0, 0.001)

func test_auto_standard_barrel_uses_assembled_rof() -> void:
	var stats := WeaponAssembler.assemble(_parts(WeaponPartDef.ReloadKind.SWAP, WeaponPartDef.FireMode.AUTO))
	assert_almost_eq(HitscanWeapon._fire_cooldown(stats), 1.0, 0.001)
