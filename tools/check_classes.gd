@tool
extends EditorScript
## v4: реестр классов + честная load-проверка каждого скрипта.
## Кэш .godot/global_script_class_cache.cfg может устареть и врать — load() не врёт.
const PATHS := {
	"Palette": "res://src/core/palette.gd",
	"CombatMath": "res://src/core/combat_math.gd",
	"WeakZone": "res://src/combat/weak_zone.gd",
	"HitscanWeapon": "res://src/combat/hitscan_weapon.gd",
	"GutTest": "res://addons/gut/test.gd",
	"Player": "res://src/player/player.gd",
	"GameDirector": "res://src/core/game_director.gd",
	"Sfx": "res://src/core/sfx.gd",
	"ShotFx": "res://src/combat/shot_fx.gd",
	"WeaponPanel": "res://src/ui/weapon_panel.gd",
	"DummyTarget": "res://src/combat/dummy_target.gd",
	"Arena": "res://src/world/arena.gd",
	"SpawnDirector": "res://src/world/spawn_director.gd",
	"Enemy": "res://src/combat/enemy.gd",
	"EnemyDef": "res://src/combat/enemy_def.gd",
	"EnemyCrawler": "res://src/combat/enemy_crawler.gd",
	"EnemyScreamer": "res://src/combat/enemy_screamer.gd",
	"EnemyProjectile": "res://src/combat/enemy_projectile.gd",
	"SceneFactory": "res://tools/scene_factory.gd",
}

func _run() -> void:
	var bad := 0
	for cls in PATHS:
		var path := String(PATHS[cls])
		var s: Script = load(path) if ResourceLoader.exists(path) else null
		if s == null:
			print("FAIL %s -> %s (не загрузился)" % [cls, path])
			bad += 1
		elif String(s.get_global_name()) != String(cls):
			print("FAIL %s -> %s (global_name='%s')" % [cls, path, String(s.get_global_name())])
			bad += 1
		else:
			print("OK   %s -> %s" % [cls, path])
	print("Битых скриптов: %d" % bad)
