extends GutTest
## Формат-строки панели сборки: литеральный процент не должен ломать форматирование (D8b).

func _panel() -> WeaponPanel:
	return load("res://src/ui/weapon_panel.gd").new() as WeaponPanel

func test_plasma_mag_description_formats() -> void:
	var panel := _panel()
	var part := load("res://balance/parts/mag_plasma.tres") as WeaponPartDef
	assert_not_null(part, "магазин плазмы на месте")
	var text := panel._part_description(part)
	assert_true(text.contains("100%"), "литеральный процент сохранён: " + text)
	assert_true(text.contains("2.5"), "кулдаун перегрева подставлен: " + text)
	panel.free()

func test_swap_mag_description_keeps_literal_30_percent() -> void:
	var panel := _panel()
	var part := load("res://balance/parts/mag_standard.tres") as WeaponPartDef
	var text := panel._part_description(part)
	assert_true(text.contains("30%"), "окно ускорения SWAP видно: " + text)
	panel.free()

func test_diff_line_signs() -> void:
	var panel := _panel()
	var better := panel._diff_line("Урон", 80.0, 90.0, "%.0f", false)
	assert_true(better.contains("+10"), "рост показан с плюсом: " + better)
	var worse := panel._diff_line("Разброс", 2.0, 1.0, "%.1f", true)
	assert_true(worse.contains("-1.0"), "улучшение по разбросу показано отрицательной дельтой: " + worse)
	assert_eq(panel._diff_line("Урон", 80.0, 80.0, "%.0f", false), "", "без изменений строки нет")
	panel.free()
