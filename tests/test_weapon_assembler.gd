extends GutTest
## Формулы WeaponAssembler и перенос патронов при свапе (D1/D2 из M2.0).

func _parts() -> Dictionary:
	return _parts_with_mag(8)

func _parts_with_mag(size: int) -> Dictionary:
	var barrel := WeaponPartDef.new()
	barrel.slot = WeaponPartDef.Slot.BARREL
	barrel.barrel_kind = WeaponPartDef.BarrelKind.SHOTGUN
	barrel.barrel_mult = 2.5
	barrel.pellets = 6
	barrel.spread_deg = 6.0
	barrel.range_m = 12.0
	barrel.part_name = "Крушитель"
	var frame := WeaponPartDef.new()
	frame.slot = WeaponPartDef.Slot.FRAME
	frame.damage_base = 40.0
	frame.rof_base = 120.0
	frame.part_name = "Медведь"
	var grip := WeaponPartDef.new()
	grip.slot = WeaponPartDef.Slot.GRIP
	grip.fire_mode = WeaponPartDef.FireMode.SEMI
	var mag := WeaponPartDef.new()
	mag.slot = WeaponPartDef.Slot.MAG
	mag.color = Palette.WeaponColor.CYAN
	mag.mag_size = size
	mag.reload_s = 2.0
	return {
		WeaponPartDef.Slot.BARREL: barrel,
		WeaponPartDef.Slot.FRAME: frame,
		WeaponPartDef.Slot.GRIP: grip,
		WeaponPartDef.Slot.MAG: mag,
	}

func test_damage_pipeline() -> void:
	var s := WeaponAssembler.assemble(_parts())
	assert_eq(s.damage, 140.0)
	assert_eq(s.pellets, 6)

func test_damage_pellet_is_share_of_shot() -> void:
	var s := WeaponAssembler.assemble(_parts())
	assert_almost_eq(s.damage_pellet, 140.0 / 6.0, 0.001)

func test_damage_pellet_tracks_pellets() -> void:
	var p := _parts()
	var a := AffixDef.new()
	a.stat = AffixDef.Stat.PELLETS_PCT
	a.value = 100.0
	(p[WeaponPartDef.Slot.BARREL] as WeaponPartDef).affixes.append(a)
	var s := WeaponAssembler.assemble(p)
	assert_eq(s.pellets, 7)
	assert_almost_eq(s.damage_pellet, 140.0 / 7.0, 0.001)

func test_archetype_shotgun_semi() -> void:
	var s := WeaponAssembler.assemble(_parts())
	assert_eq(s.archetype, "Помповый дробовик")

func test_archetype_rifle_auto() -> void:
	var p := _parts()
	(p[WeaponPartDef.Slot.BARREL] as WeaponPartDef).barrel_kind = WeaponPartDef.BarrelKind.RIFLE
	(p[WeaponPartDef.Slot.GRIP] as WeaponPartDef).fire_mode = WeaponPartDef.FireMode.AUTO
	var s := WeaponAssembler.assemble(p)
	assert_eq(s.archetype, "Штурмовая винтовка")

func test_color_from_frame() -> void:
	var p := _parts()
	(p[WeaponPartDef.Slot.FRAME] as WeaponPartDef).color = Palette.WeaponColor.CYAN
	var s := WeaponAssembler.assemble(p)
	assert_eq(s.color, Palette.WeaponColor.CYAN)	

func test_pellets_threshold() -> void:
	var p := _parts()
	var a := AffixDef.new()
	a.stat = AffixDef.Stat.PELLETS_PCT
	a.value = 69.0
	(p[WeaponPartDef.Slot.BARREL] as WeaponPartDef).affixes.append(a)
	var s := WeaponAssembler.assemble(p)
	assert_eq(s.pellets, 6)
	a.value = 169.0
	s = WeaponAssembler.assemble(p)
	assert_eq(s.pellets, 7)

func test_missing_required_null() -> void:
	var p := _parts()
	p.erase(WeaponPartDef.Slot.MAG)
	assert_null(WeaponAssembler.assemble(p))

func test_crit_affix() -> void:
	var p := _parts()
	var a := AffixDef.new()
	a.stat = AffixDef.Stat.CRIT_PCT
	a.value = 0.25
	(p[WeaponPartDef.Slot.FRAME] as WeaponPartDef).affixes.append(a)
	var s := WeaponAssembler.assemble(p)
	assert_eq(s.crit_mult, 3.75)

func test_first_equip_fills_mag() -> void:
	var w := HitscanWeapon.new()
	w.equip(_parts_with_mag(8))
	assert_eq(w.ammo, 8)
	w.free()

func test_swap_keeps_ammo() -> void:
	var w := HitscanWeapon.new()
	w.equip(_parts_with_mag(8))
	w.ammo = 3
	w.equip(_parts_with_mag(12))
	assert_eq(w.ammo, 3)
	w.free()

func test_swap_clamps_ammo_to_new_mag() -> void:
	var w := HitscanWeapon.new()
	w.equip(_parts_with_mag(12))
	w.ammo = 9
	w.equip(_parts_with_mag(6))
	assert_eq(w.ammo, 6)
	w.free()

func test_swap_cancels_reload_without_refill() -> void:
	var w := HitscanWeapon.new()
	w.equip(_parts_with_mag(8))
	w.ammo = 2
	w.start_reload()
	assert_gt(w.reloading, 0.0)
	w.equip(_parts_with_mag(8))
	assert_eq(w.reloading, 0.0)
	assert_eq(w.ammo, 2)
	w.free()
