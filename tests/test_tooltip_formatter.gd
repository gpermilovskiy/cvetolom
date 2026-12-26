extends GutTest


func _make_part() -> WeaponPartDef:
	var p := WeaponPartDef.new()
	# ASSUMPTION: имена полей — сверить.
	p.part_name = "Тестовый ствол"
	p.tier = 2
	p.slot = WeaponPartDef.Slot.BARREL
	p.color = 1
	p.description = "Описание"
	p.scrap_value = 7
	# Аффиксы добавить по фактическому конструктору, пример:
	# var a := AffixDef.new()
	# a.label_ru = "Мощный"
	# p.affixes = [a]
	return p


func test_format_contains_all_fields_plain() -> void:
	var part := _make_part()
	var text: String = TooltipFormatter.format_part(part, false)
	assert_string_contains(text, part.part_name)
	assert_string_contains(text, "т2")
	assert_string_contains(text, "Ствол")
	assert_string_contains(text, "Лом за разбор: 7")


func test_format_contains_scrap_bbcode() -> void:
	var part := _make_part()
	var text: String = TooltipFormatter.format_part(part, true)
	assert_string_contains(text, "Лом за разбор: 7")
	assert_string_contains(text, "#d4a017")


func test_format_null_is_empty() -> void:
	assert_eq(TooltipFormatter.format_part(null, true), "")


func test_pickup_tooltip_not_empty() -> void:
	var pickup := Pickup.new()
	pickup.part = _make_part()
	assert_ne(pickup.get_tooltip_text(), "")
	pickup.free()