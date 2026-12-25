class_name LootTable
extends RefCounted
## Пул лута: выбор выпадающей детали по глубине этажа (M2_PLAN §M2.2 п.4 «тир лута по N»).
## Пул — каталог деталей из balance/parts/*.tres (Player.catalog); правило тира видимое,
## скрытых порогов нет: этаж 1 роняет тиры 0–1, этаж 2 и глубже — тиры 0–2.

const MAX_TIER := 2

static func tier_cap(floor_index: int) -> int:
	return clampi(floor_index, 1, MAX_TIER)

static func allowed(pool: Array[WeaponPartDef], floor_index: int) -> Array[WeaponPartDef]:
	var cap := tier_cap(floor_index)
	var out: Array[WeaponPartDef] = []
	for part in pool:
		if part != null and part.tier <= cap:
			out.append(part)
	if out.is_empty():
		for part in pool:
			if part != null:
				out.append(part)
	return out

static func pick(pool: Array[WeaponPartDef], floor_index: int, rng: RandomNumberGenerator) -> WeaponPartDef:
	var candidates := allowed(pool, floor_index)
	if candidates.is_empty():
		return null
	var chosen := candidates[rng.randi_range(0, candidates.size() - 1)]
	return chosen.duplicate() as WeaponPartDef
