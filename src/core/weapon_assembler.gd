class_name WeaponAssembler
extends RefCounted
## Единственный источник истины по статам. damage — урон за выстрел целиком.
class Stats extends RefCounted:
	var damage: float = 0.0
	var damage_pellet: float = 0.0
	var pellets: int = 1
	var rof: float = 120.0
	var mag: int = 1
	var reload: float = 2.0
	var reload_kind: WeaponPartDef.ReloadKind = WeaponPartDef.ReloadKind.SWAP
	var damage_mult: float = 1.0
	var overheat_cooldown: float = 2.0
	var perfect_window: float = 0.3
	var spread: float = 1.0
	var range_m: float = 40.0
	var color: Palette.WeaponColor = Palette.WeaponColor.AMBER
	var fire_mode: WeaponPartDef.FireMode = WeaponPartDef.FireMode.SEMI
	var barrel_kind: WeaponPartDef.BarrelKind = WeaponPartDef.BarrelKind.RIFLE
	var archetype: String = ""
	var weapon_name: String = ""
	var crit_mult: float = 3.0
	var scrap: int = 0

const ARCHETYPES := {
	"0_0": "Помповый дробовик", "0_1": "Автодробовик",
	"1_0": "Винтовка", "1_1": "Штурмовая винтовка",
	"2_0": "Снайперская", "2_1": "Пулемёт",
}

static func assemble(parts: Dictionary) -> Stats:
	var barrel := parts.get(WeaponPartDef.Slot.BARREL) as WeaponPartDef
	var frame := parts.get(WeaponPartDef.Slot.FRAME) as WeaponPartDef
	var grip := parts.get(WeaponPartDef.Slot.GRIP) as WeaponPartDef
	var mag := parts.get(WeaponPartDef.Slot.MAG) as WeaponPartDef
	if barrel == null or frame == null or grip == null or mag == null:
		return null
	var s := Stats.new()
	var dmg_pct := 0.0
	var rof_pct := 0.0
	var pel_pct := 0.0
	var mag_add := 0.0
	var rel_pct := 0.0
	var crit_pct := 0.0
	for slot in parts:
		var p := parts[slot] as WeaponPartDef
		if p == null:
			continue
		for a in p.affixes:
			match a.stat:
				AffixDef.Stat.DAMAGE_PCT: dmg_pct += a.value
				AffixDef.Stat.ROF_PCT: rof_pct += a.value
				AffixDef.Stat.PELLETS_PCT: pel_pct += a.value
				AffixDef.Stat.MAG_ADD: mag_add += a.value
				AffixDef.Stat.RELOAD_PCT: rel_pct += a.value
				AffixDef.Stat.CRIT_PCT: crit_pct += a.value
	s.damage = frame.damage_base * (1.0 + barrel.barrel_mult) * (1.0 + dmg_pct)
	s.pellets = maxi(1, barrel.pellets + int(floor(pel_pct / 100.0)))
	s.damage_pellet = s.damage / float(s.pellets)
	s.rof = frame.rof_base * (1.0 + rof_pct)
	s.mag = mag.mag_size + int(mag_add)
	s.reload = mag.reload_s * (1.0 + rel_pct)
	s.reload_kind = mag.reload_kind
	s.damage_mult = 0.85 if mag.reload_kind == WeaponPartDef.ReloadKind.SINGLE else 1.0
	s.overheat_cooldown = mag.overheat_cooldown
	s.perfect_window = mag.perfect_window
	var stock := parts.get(WeaponPartDef.Slot.STOCK) as WeaponPartDef
	var sight := parts.get(WeaponPartDef.Slot.SIGHT) as WeaponPartDef
	var stab := 0.0
	var acc := 0.0
	if stock != null:
		stab = stock.stability
	if sight != null:
		acc = sight.accuracy
	s.spread = maxf(0.15, barrel.spread_deg - acc - stab * 0.5)
	s.range_m = barrel.range_m
	s.color = frame.color
	s.fire_mode = grip.fire_mode
	s.barrel_kind = barrel.barrel_kind
	s.archetype = String(ARCHETYPES.get("%d_%d" % [barrel.barrel_kind, grip.fire_mode], "Самопал"))
	s.weapon_name = frame.part_name + " " + barrel.part_name
	s.crit_mult = 3.0 * (1.0 + crit_pct)
	for slot2 in parts:
		var pp := parts[slot2] as WeaponPartDef
		if pp != null:
			s.scrap += pp.scrap_value
	return s
