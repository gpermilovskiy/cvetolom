extends Control

const COLOR_DIFF_POS := "#4caf50"
const COLOR_DIFF_NEG := "#e53935"

# ASSUMPTION: имена узлов в weapon_panel.tscn — сверить.
# Если узел называется иначе, поправить @onready-строки.
@onready var _tooltip: RichTextLabel = $Tooltip
@onready var _slots_container: VBoxContainer = $Slots


func _ready() -> void:
	_tooltip.visible = false


func _on_slot_hovered(part: WeaponPartDef) -> void:
	_show_tooltip(part)


func _on_slot_unhovered() -> void:
	_tooltip.visible = false


func _show_tooltip(part: WeaponPartDef) -> void:
	if part == null:
		_tooltip.visible = false
		return

	# Базовый блок (название, тир, слот, стихия, описание, аффиксы, лом) — из форматтера.
	var text: String = TooltipFormatter.format_part(part, true)

	# Diff по статам — локальный, зависит от текущей сборки.
	var diff: String = _build_stat_diff(part)
	if diff != "":
		text += "\n\n" + diff

	_tooltip.text = text
	_tooltip.visible = true


## Собирает блок разницы статов «текущее → новое».
## ASSUMPTION: подправить под фактический API WeaponAssembler/CombatMath.
func _build_stat_diff(part: WeaponPartDef) -> String:
	# Пример: берём текущую деталь в этом слоте и считаем дельту.
	# Если в проекте уже есть такая функция — оставить её как есть,
	# а эту обёртку удалить и вызывать напрямую из _show_tooltip.
	var current: WeaponPartDef = _current_part_for_slot(part.slot)
	if current == null:
		return ""

	var lines: PackedStringArray = []
	lines.append("При замене:")
	# ASSUMPTION: имена статов — сверить с WeaponAssembler.
	for stat_name in ["damage", "fire_rate", "magazine"]:
		var before: float = current.get(stat_name) if current.get(stat_name) != null else 0.0
		var after: float = part.get(stat_name) if part.get(stat_name) != null else 0.0
		var delta: float = after - before
		if is_equal_approx(delta, 0.0):
			continue
		var color: String = COLOR_DIFF_POS if delta > 0.0 else COLOR_DIFF_NEG
		lines.append("[color=%s]  %s: %+.2f[/color]" % [color, stat_name, delta])

	if lines.size() <= 1:
		return ""
	return "\n".join(lines)


# ASSUMPTION: способ получить текущую деталь в слоте — сверить.
# Если в проекте уже есть такой метод (например, в RunState/WeaponAssembler) — использовать его.
func _current_part_for_slot(slot: int) -> WeaponPartDef:
	return null
