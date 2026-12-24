@tool
extends EditorScript
## v2: кэш классов Godot 4 лежит в .godot/global_script_class_cache.cfg.
## Дополнительно проверяем каждый скрипт через load() и get_global_name().
func _run() -> void:
	var cfg := ConfigFile.new()
	var reg := {}
	if cfg.load("res://.godot/global_script_class_cache.cfg") == OK:
		for c in cfg.get_value("", "list", []):
			reg[String(c["class"])] = String(c["path"])
	for want in ["Palette", "CombatMath", "WeakZone", "HitscanWeapon", "GutTest"]:
		if reg.has(want):
			print("OK   %s -> %s" % [want, reg[want]])
		else:
			print("НЕТ  %s (в кэше редактора)" % want)
	for path in ["res://src/core/palette.gd", "res://src/core/combat_math.gd",
			"res://src/combat/weak_zone.gd", "res://src/combat/hitscan_weapon.gd"]:
		var s: Script = load(path)
		var gname := "НЕ ЗАГРУЗИЛСЯ"
		if s != null:
			gname = String(s.get_global_name())
		print("%s -> global_name='%s'" % [path, gname])
