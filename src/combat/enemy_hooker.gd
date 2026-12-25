class_name EnemyHooker
extends Enemy
## Крючник/Бугай — танк-элита, ближний бой, смена цвета зоны по фазам (M2.3 «Фазовый цвет»).
## Медленный и живучий: убивается игрой по цвету, не по прямому урону.
func _strike(_dist: float) -> void:
	if target == null or not target.is_alive():
		return
	if global_position.distance_to(target.global_position) <= def.attack_range * 1.4:
		target.take_damage(def.damage)
