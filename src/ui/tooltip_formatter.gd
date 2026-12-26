class_name TooltipFormatter
extends RefCounted

const COLOR_SCRAP := "#d4a017"
const COLOR_MUTED := "#9a9a9a"

## Форматирует деталь для тултипа.
## use_bbcode = true  — для RichTextLabel (панель сборки, если pickup_prompt — RichTextLabel).
## use_bbcode = false — для обычного Label.
static func format_part(part: WeaponPartDef, use_bbcode: bool = true) -> String:
	if part == null:
		return ""
	var slot_text: String = _slot_name(part.slot)
	var elem_text: String = _element_name(part.color)
	var lines: PackedStringArray = []

	# Заголовок: название + тир + слот + стихия
	if use_bbcode:
		lines.append("[b]%s[/b] [color=%s][т%d · %s · %s][/color]" % [
			part.part_name, COLOR_MUTED, part.tier, slot_text, elem_text
		])
	else:
		lines.append("%s [т%d · %s · %s]" % [
			part.part_name, part.tier, slot_text, elem_text
		])

	# Описание
	lines.append(_part_description(part))

	# Аффиксы
	if not part.affixes.is_empty():
		lines.append("Аффиксы:")
		for a in part.affixes:
			lines.append(" · %s" % a.label_ru)

	# Лом за разбор
	var scrap_line: String = "Лом за разбор: %d" % part.scrap_value
	if use_bbcode:
		scrap_line = "[color=%s]%s[/color]" % [COLOR_SCRAP, scrap_line]
	lines.append(scrap_line)

	return "\n".join(lines)

# --- helpers: перенести из weapon_panel.gd без изменений ---

static func _slot_name(slot: WeaponPartDef.Slot) -> String:
	# TODO: скопировать тело из weapon_panel.gd::_slot_name
	match slot:
		WeaponPartDef.Slot.BARREL: return "Ствол"
		WeaponPartDef.Slot.MAGAZINE: return "Магазин"
		WeaponPartDef.Slot.MODULE: return "Модуль"
		_: return "?"

static func _element_name(color: int) -> String:
	# TODO: если в проекте есть каноничный enum стихий (Palette.ELEMENTS / Element),
	# заменить на него. Сейчас — безопасный фолбэк.
	return "стихия %d" % color

static func _part_description(part: WeaponPartDef) -> String:
	# TODO: скопировать тело из weapon_panel.gd::_part_description
	return part.description