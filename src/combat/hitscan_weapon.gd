class_name HitscanWeapon
extends Node3D
## M0: пушка-заглушка. В M1 заменяется сборкой из деталей.

signal hit_dealt(damage: float, is_crit: bool, point: Vector3)

@export var base_damage := 25.0
@export var weapon_color: Palette.WeaponColor = Palette.WeaponColor.AMBER
@onready var ray: RayCast3D = $RayCast3D

func fire() -> void:
	ray.force_raycast_update()
	if not ray.is_colliding():
		return
	var zone := ray.get_collider() as WeakZone
	var color_match := zone != null and zone.color_id == weapon_color
	var dmg := CombatMath.damage(base_damage, zone != null, color_match)
	hit_dealt.emit(dmg, zone != null and color_match, ray.get_collision_point())