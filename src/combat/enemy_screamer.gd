class_name EnemyScreamer
extends Enemy
## Крикун: дистанция до 14 м, замах 0.6 с, плевок-снаряд на 9.
func _strike(_dist: float) -> void:
	if target == null or not target.is_alive():
		return
	var parent := get_parent()
	if parent == null:
		return
	var from := global_position + Vector3(0, def.body_height * 0.85, 0)
	var to := target.global_position + Vector3(0, 1.2, 0)
	var shot := EnemyProjectile.new()
	shot.damage = def.damage
	parent.add_child(shot)
	shot.global_position = from
	shot.launch((to - from).normalized())

func _strike_kind() -> String:
	return "scream"
