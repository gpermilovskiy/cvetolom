class_name LootRoller
extends RefCounted
## Ролл экземпляра из шаблона: тир по этажу (веса смещены вверх), статы вокруг медианы
## тира, стихия рамы редким шансом, аффиксы количеством = tier. Редкость (цвет сферы)
## выводится из тира в Palette, здесь не хранится. Детерминизм: весь рандом через rng.
const MAX_TIER := 5
const TIERS_CSV := "res://balance/loot_tiers.csv"
const STATS_CSV := "res://balance/loot_stats.csv"
const AFFIX_CSV := "res://balance/affix_pool.csv"

static func _load_tiers() -> Dictionary:
	var out := {}
	var f := FileAccess.open(TIERS_CSV, FileAccess.READ)
	if f == null:
		return out
	f.get_csv_line()
	while not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() < 3:
			continue
		out[int(row[0])] = Vector2i(int(row[1]), int(row[2]))
	return out

static func _load_stats() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var f := FileAccess.open(STATS_CSV, FileAccess.READ)
	if f == null:
		return out
	f.get_csv_line()
	while not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() < 4:
			continue
		out.append({"stat": row[0], "direction": row[1], "growth": row[2].to_float(), "spread": row[3].to_float()})
	return out

static func _load_affixes() -> Array[AffixDef]:
	var out: Array[AffixDef] = []
	var f := FileAccess.open(AFFIX_CSV, FileAccess.READ)
	if f == null:
		return out
	f.get_csv_line()
	while not f.eof_reached():
		var row := f.get_csv_line()
		if row.size() < 3:
			continue
		var a := AffixDef.new()
		a.stat = _stat_from_name(row[0])
		a.value = row[1].to_float()
		a.label_ru = row[2]
		out.append(a)
	return out

static func _stat_from_name(n: String) -> AffixDef.Stat:
	match n:
		"ROF_PCT": return AffixDef.Stat.ROF_PCT
		"PELLETS_PCT": return AffixDef.Stat.PELLETS_PCT
		"MAG_ADD": return AffixDef.Stat.MAG_ADD
		"RELOAD_PCT": return AffixDef.Stat.RELOAD_PCT
		"CRIT_PCT": return AffixDef.Stat.CRIT_PCT
	return AffixDef.Stat.DAMAGE_PCT

static func tier_range(floor_index: int) -> Vector2i:
	var tiers := _load_tiers()
	if tiers.has(floor_index):
		return tiers[floor_index]
	var min_t := mini(maxi(0, floor_index - 2), MAX_TIER)
	var max_t := mini(MAX_TIER, maxi(1, floor_index))
	if min_t > max_t:
		min_t = max_t
	return Vector2i(min_t, max_t)

static func roll_tier(floor_index: int, rng: RandomNumberGenerator) -> int:
	var r := tier_range(floor_index)
	var total := 0.0
	var weights: Array[float] = []
	for t in range(r.x, r.y + 1):
		var w := 1.0 + 0.3 * float(t - r.x) + 0.1 * float(floor_index)
		weights.append(w)
		total += w
	var roll := rng.randf() * total
	var acc := 0.0
	for i in weights.size():
		acc += weights[i]
		if roll <= acc:
			return r.x + i
	return r.y

static func scale_stat(base: float, tier: int, direction: String, growth: float, spread: float, rng: RandomNumberGenerator) -> float:
	var mult := 1.0 + growth * float(tier)
	if direction == "bad":
		mult = 1.0 / mult
	return base * mult * (1.0 + rng.randf_range(-spread, spread))

static func element_color_for(template: WeaponPartDef, floor_index: int, rng: RandomNumberGenerator) -> int:
	if template.slot != WeaponPartDef.Slot.FRAME:
		return Palette.WeaponColor.COLORLESS
	var p := minf(0.25, 0.05 + 0.03 * float(floor_index - 1))
	if rng.randf() >= p:
		return Palette.WeaponColor.COLORLESS
	var options: Array[int] = [
		Palette.WeaponColor.AMBER, Palette.WeaponColor.CYAN, Palette.WeaponColor.GREEN,
	]
	return options[rng.randi_range(0, options.size() - 1)]

static func roll(template: WeaponPartDef, floor_index: int, rng: RandomNumberGenerator) -> WeaponPartDef:
	if template == null:
		return null
	var stats := _load_stats()
	var inst := template.duplicate() as WeaponPartDef
	var tier := roll_tier(floor_index, rng)
	inst.tier = tier
	for row in stats:
		_apply_stat(inst, String(row["stat"]), tier, String(row["direction"]), float(row["growth"]), float(row["spread"]), rng)
	inst.color = element_color_for(template, floor_index, rng)
	inst.affixes = _roll_affixes(tier, rng)
	inst.scrap_value = roundi(float(template.scrap_value) * (1.0 + 0.5 * float(tier)))
	return inst

static func _roll_affixes(tier: int, rng: RandomNumberGenerator) -> Array[AffixDef]:
	var out: Array[AffixDef] = []
	var pool: Array[AffixDef] = _load_affixes()
	if pool.is_empty() or tier <= 0:
		return out
	for i in range(pool.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := pool[i]
		pool[i] = pool[j]
		pool[j] = tmp
	for i in mini(tier, pool.size()):
		out.append(pool[i])
	return out

static func _apply_stat(inst: WeaponPartDef, stat: String, tier: int, direction: String, growth: float, spread: float, rng: RandomNumberGenerator) -> void:
	var base := 0.0
	match stat:
		"damage_base": base = inst.damage_base
		"rof_base": base = inst.rof_base
		"barrel_mult": base = inst.barrel_mult
		"mag_size": base = float(inst.mag_size)
		"stability": base = inst.stability
		"accuracy": base = inst.accuracy
		"range_m": base = inst.range_m
		"perfect_window": base = inst.perfect_window
		"spread_deg": base = inst.spread_deg
		"reload_s": base = inst.reload_s
		"overheat_cooldown": base = inst.overheat_cooldown
		_: return
	if base <= 0.0:
		return
	var v := scale_stat(base, tier, direction, growth, spread, rng)
	match stat:
		"damage_base": inst.damage_base = v
		"rof_base": inst.rof_base = v
		"barrel_mult": inst.barrel_mult = v
		"mag_size": inst.mag_size = maxi(1, roundi(v))
		"stability": inst.stability = v
		"accuracy": inst.accuracy = v
		"range_m": inst.range_m = v
		"perfect_window": inst.perfect_window = v
		"spread_deg": inst.spread_deg = v
		"reload_s": inst.reload_s = v
		"overheat_cooldown": inst.overheat_cooldown = v
