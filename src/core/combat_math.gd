class_name CombatMath
extends RefCounted

const BODY_MULT := 1.0
const ZONE_MULT := 1.5
const CRIT_MULT := 3.0

static func multiplier(zone_hit: bool, color_match: bool, crit_mult: float = CRIT_MULT) -> float:
	if not zone_hit:
		return BODY_MULT
	return crit_mult if color_match else ZONE_MULT

static func damage(base: float, zone_hit: bool, color_match: bool, crit_mult: float = CRIT_MULT) -> float:
	return base * multiplier(zone_hit, color_match, crit_mult)