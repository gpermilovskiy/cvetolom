@tool
extends EditorScript
## Генерирует данные врагов в balance/enemies/: Ползун, Крикун, Крючник-элита (M2.3.0).
## Запуск: редактор → Script → Run (файл открыт), либо вручную тем же набором полей.

const DIR := "res://balance/enemies/"

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	_save_crawler()
	_save_screamer()
	_save_hooker_elite()
	EditorInterface.get_resource_filesystem().scan()
	print("Данные врагов готовы: 3 файла.")

func _base(id: String, name_ru: String, hp: float, speed: float, dmg: float,
		range_m: float, windup: float, cooldown: float, r: float, h: float,
		body: Color, zone_off: Vector3, zone_r: float, zone_col: int) -> EnemyDef:
	var d := EnemyDef.new()
	d.id = id
	d.name_ru = name_ru
	d.max_hp = hp
	d.speed = speed
	d.damage = dmg
	d.attack_range = range_m
	d.attack_windup = windup
	d.attack_cooldown = cooldown
	d.body_radius = r
	d.body_height = h
	d.body_color = body
	d.zone_offset = zone_off
	d.zone_radius = zone_r
	d.zone_color = zone_col
	return d

func _save_crawler() -> void:
	var d := _base("crawler", "Ползун", 200.0, 4.2, 12.0, 1.7, 0.4, 1.0,
		0.42, 1.5, Color(0.22745098, 0.16470589, 0.1254902, 1), Vector3(0, 1.2, -0.4), 0.2, 0)
	ResourceSaver.save(d, DIR + "crawler.tres")
	print("crawler.tres -> OK")

func _save_screamer() -> void:
	var d := _base("screamer", "Крикун", 180.0, 3.2, 9.0, 14.0, 0.6, 2.5,
		0.34, 1.9, Color(0.16862746, 0.1882353, 0.1882353, 1), Vector3(0, 1.55, -0.33), 0.17, 1)
	ResourceSaver.save(d, DIR + "screamer.tres")
	print("screamer.tres -> OK")

func _save_hooker_elite() -> void:
	var d := _base("hooker_elite", "Крючник", 3200.0, 3.0, 24.0, 2.2, 0.7, 1.8,
		0.8, 2.4, Color(0.18039216, 0.12156863, 0.09803922, 1), Vector3(0, 1.15, -0.62), 0.42, 0)
	d.scrap_min = 4
	d.scrap_max = 7
	d.part_drop_pct = 0.35
	d.zone_phases = [Palette.WeaponColor.AMBER, Palette.WeaponColor.CYAN, Palette.WeaponColor.GREEN]
	d.phase_time = 4.0
	d.phase_telegraph = 0.5
	d.is_elite = true
	d.elite_loot_mult = 2.0
	ResourceSaver.save(d, DIR + "hooker_elite.tres")
	print("hooker_elite.tres -> OK")
