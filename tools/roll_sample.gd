extends SceneTree
## Смоук роллера: распределение тиров и стихии по этажам (seed фиксирован).
func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var template := load("res://balance/parts/frame_bear.tres") as WeaponPartDef
	for floor_index in [1, 3, 5]:
		var tiers := {}
		var colored := 0
		for i in 200:
			var inst := LootRoller.roll(template, floor_index, rng)
			tiers[inst.tier] = tiers.get(inst.tier, 0) + 1
			if inst.color != Palette.WeaponColor.COLORLESS:
				colored += 1
		print("этаж %d | тиры %s | цветных %d/200" % [floor_index, str(tiers), colored])
	quit(0)