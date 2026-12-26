extends Area3D
class_name Pickup

# ASSUMPTION: поле называется part (в earlier-сообщениях фигурировало).
# Если иначе (item/def/resource) — переименовать здесь и во всех ссылках.
@export var part: WeaponPartDef


## Текст тултипа для отображения в pickup_prompt игрока.
## use_bbcode = false по умолчанию — pickup_prompt это Label.
## Если pickup_prompt окажется RichTextLabel — передавать true.
func get_tooltip_text(use_bbcode: bool = false) -> String:
	return TooltipFormatter.format_part(part, use_bbcode)


## Существующий метод подбора. ASSUMPTION: подправить под фактическую сигнатуру.
func pickup(player: Node) -> void:
	if player == null or part == null:
		return
	# ASSUMPTION: как именно игрок забирает деталь — сверить.
	# Обычно: player.add_part(part) или player.pick_up(self).
	player.pick_up(self)
	queue_free()
