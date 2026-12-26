extends GutTest
func test_intro_outro_block_fire() -> void:
	var w := HitscanWeapon.new()
	w.stats = WeaponAssembler.assemble(_parts())
	w.ammo = 3
	w.reload_phase = HitscanWeapon.ReloadPhase.DRUM_START
	assert_false(w.can_fire())
	w.reload_phase = HitscanWeapon.ReloadPhase.DRUM_END
	assert_false(w.can_fire())
	w.reload_phase = HitscanWeapon.ReloadPhase.DRUM_LOAD
	assert_true(w.can_fire())
	w.ammo = 0
	assert_false(w.can_fire())
	w.free()
func _parts() -> Dictionary:
	return {
		WeaponPartDef.Slot.BARREL: load("res://balance/parts/barrel_rifle.tres"),
		WeaponPartDef.Slot.FRAME: load("res://balance/parts/frame_bear.tres"),
		WeaponPartDef.Slot.GRIP: load("res://balance/parts/grip_semi.tres"),
		WeaponPartDef.Slot.MAG: load("res://balance/parts/mag_drum.tres"),
	}
