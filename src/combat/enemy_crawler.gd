class_name EnemyCrawler
extends Enemy
## Ползун: ближний бой, замах 0.4 с, удар 12. Вид атаки задаёт база через _strike_kind.
func _strike(_dist: float) -> void:
	if target == null or not target.is_alive():
		return
	if global_position.distance_to(target.global_position) <= def.attack_range * 1.3:
		target.take_damage(def.damage)
