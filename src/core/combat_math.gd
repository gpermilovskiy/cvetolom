class_name CombatMath
extends RefCounted
## Чистая математика боя. Единый источник статов — UI читает только отсюда.

const BODY_MULT := 1.0
const ZONE_MULT := 1.5
const CRIT_MULT := 3.0

static func multiplier(zone_hit: bool, color_match: bool) -> float:
	if not zone_hit:
		return BODY_MULT            # цвет без попадания в зону НЕ критует
	return CRIT_MULT if color_match else ZONE_MULT

static func damage(base: float, zone_hit: bool, color_match: bool) -> float:
	return base * multiplier(zone_hit, color_match)