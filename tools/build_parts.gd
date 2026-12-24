@tool
extends EditorScript
## Генерирует каталог деталей M1 в balance/parts/. Запуск: Файл > Запустить.

const DIR := "res://balance/parts/"

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	var a_dmg := _affix(AffixDef.Stat.DAMAGE_PCT, 0.15, "+15% урона")
	var a_rof := _affix(AffixDef.Stat.ROF_PCT, 0.10, "+10% темпа")
	var a_pel := _affix(AffixDef.Stat.PELLETS_PCT, 100.0, "+1 снаряд")
	var a_mag := _affix(AffixDef.Stat.MAG_ADD, 4.0, "+4 патрона")
	var a_rel := _affix(AffixDef.Stat.RELOAD_PCT, -0.20, "-20% перезарядки")
	var a_crit := _affix(AffixDef.Stat.CRIT_PCT, 0.25, "+25% крит")

	_save(_barrel("Крушитель", 0, WeaponPartDef.BarrelKind.SHOTGUN, 2.5, 6, 6.0, 12.0, []), "barrel_shotgun")
	_save(_barrel("Нарезной", 0, WeaponPartDef.BarrelKind.RIFLE, 1.0, 1, 1.2, 40.0, []), "barrel_rifle")
	_save(_barrel("Длинный", 1, WeaponPartDef.BarrelKind.LONG, 1.8, 1, 0.4, 70.0, [a_dmg]), "barrel_long")
	_save(_frame("Медведь", 0, 40.0, 120.0, []), "frame_bear")
	_save(_frame("Пчела", 1, 22.0, 420.0, [a_rof]), "frame_bee")
	_save(_grip("Спуск", 0, WeaponPartDef.FireMode.SEMI, []), "grip_semi")
	_save(_grip("Шептало", 1, WeaponPartDef.FireMode.AUTO, [a_rof]), "grip_auto")
	_save(_mag("Ампула ржавчины", 0, Palette.WeaponColor.AMBER, 8, 2.0, []), "mag_amber")
	_save(_mag("Ампула стужи", 0, Palette.WeaponColor.CYAN, 8, 2.0, []), "mag_cyan")
	_save(_mag("Ампула гнили", 0, Palette.WeaponColor.GREEN, 8, 2.0, []), "mag_green")
	_save(_mag("Лёгкая ржавчина", 1, Palette.WeaponColor.AMBER, 6, 1.4, [a_rel]), "mag_amber_light")
	_save(_mag("Стужа объёмная", 2, Palette.WeaponColor.CYAN, 12, 2.4, [a_mag, a_crit]), "mag_cyan_big")

	var stock := WeaponPartDef.new()
	stock.slot = WeaponPartDef.Slot.STOCK
	stock.part_name = "Доска"
	stock.tier = 0
	stock.stability = 1.0
	stock.scrap_value = 4
	_save(stock, "stock_wood")

	var sight := WeaponPartDef.new()
	sight.slot = WeaponPartDef.Slot.SIGHT
	sight.part_name = "Мушка"
	sight.tier = 1
	sight.accuracy = 0.6
	sight.scrap_value = 6
	sight.affixes = [a_dmg]
	_save(sight, "sight_iron")

	EditorInterface.get_resource_filesystem().scan()
	print("Каталог деталей готов: 14 файлов.")

func _affix(stat: AffixDef.Stat, value: float, label: String) -> AffixDef:
	var a := AffixDef.new()
	a.stat = stat
	a.value = value
	a.label_ru = label
	return a

func _barrel(pname: String, tier: int, kind: WeaponPartDef.BarrelKind, mult: float, pellets: int, spread: float, range_m: float, affixes: Array[AffixDef]) -> WeaponPartDef:
	var p := WeaponPartDef.new()
	p.slot = WeaponPartDef.Slot.BARREL
	p.part_name = pname
	p.tier = tier
	p.barrel_kind = kind
	p.barrel_mult = mult
	p.pellets = pellets
	p.spread_deg = spread
	p.range_m = range_m
	p.scrap_value = 8 + tier * 4
	p.affixes = affixes
	return p

func _frame(pname: String, tier: int, dmg: float, rof: float, affixes: Array[AffixDef]) -> WeaponPartDef:
	var p := WeaponPartDef.new()
	p.slot = WeaponPartDef.Slot.FRAME
	p.part_name = pname
	p.tier = tier
	p.damage_base = dmg
	p.rof_base = rof
	p.scrap_value = 10 + tier * 5
	p.affixes = affixes
	return p

func _grip(pname: String, tier: int, mode: WeaponPartDef.FireMode, affixes: Array[AffixDef]) -> WeaponPartDef:
	var p := WeaponPartDef.new()
	p.slot = WeaponPartDef.Slot.GRIP
	p.part_name = pname
	p.tier = tier
	p.fire_mode = mode
	p.scrap_value = 6 + tier * 3
	p.affixes = affixes
	return p

func _mag(pname: String, tier: int, color: Palette.WeaponColor, size: int, reload: float, affixes: Array[AffixDef]) -> WeaponPartDef:
	var p := WeaponPartDef.new()
	p.slot = WeaponPartDef.Slot.MAG
	p.part_name = pname
	p.tier = tier
	p.color = color
	p.mag_size = size
	p.reload_s = reload
	p.scrap_value = 5 + tier * 3
	p.affixes = affixes
	return p

func _save(p: WeaponPartDef, file: String) -> void:
	var err := ResourceSaver.save(p, DIR + file + ".tres")
	print("%s -> %s" % [file, "OK" if err == OK else "ОШИБКА %d" % err])
