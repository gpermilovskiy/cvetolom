class_name WeaponPanel
extends Control
## Панель сборки на ходу. Читает только вычисленные статы WeaponAssembler.

signal equip_requested(part: WeaponPartDef)
signal dismantle_requested(part: WeaponPartDef)
signal closed

var _inv: Array[WeaponPartDef] = []
var _equipped: Dictionary = {}
var _list: VBoxContainer
var _stats: Label

func _ready() -> void:
	visible = false
	set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	offset_left = -430
	offset_right = -16
	offset_top = -280
	offset_bottom = 280
	var bg := ColorRect.new()
	bg.color = Color(0.05, 0.04, 0.03, 0.94)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var vb := VBoxContainer.new()
	vb.set_anchors_preset(Control.PRESET_FULL_RECT)
	vb.offset_left = 12
	vb.offset_right = -12
	vb.offset_top = 12
	vb.offset_bottom = -12
	add_child(vb)
	var title := Label.new()
	title.text = "СБОРКА ОРУЖИЯ"
	vb.add_child(title)
	_stats = Label.new()
	_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(_stats)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	var close := Button.new()
	close.text = "Закрыть (Tab)"
	close.pressed.connect(func() -> void: closed.emit())
	vb.add_child(close)

func open(inv: Array[WeaponPartDef], equipped_dict: Dictionary, scrap: int) -> void:
	_inv = inv
	_equipped = equipped_dict
	refresh(scrap)
	visible = true

func refresh(scrap: int) -> void:
	for c in _list.get_children():
		c.free()
	var s := WeaponAssembler.assemble(_equipped)
	if s != null:
		var dmg_text := "Урон %.0f" % s.damage
		if s.pellets > 1:
			dmg_text += " (%.0f×%d)" % [s.damage_pellet, s.pellets]
		_stats.text = "%s · %s\n%s | Темп %.0f | Маг %d | Перез %.1f с\nРазброс %.1f° | Цвет %s | Лом %d" % [
			s.weapon_name, s.archetype, dmg_text, s.rof, s.mag,
			s.reload, s.spread, String(Palette.GAME_SHAPES[s.color]), scrap]
	var slots: Array[int] = [
		WeaponPartDef.Slot.BARREL, WeaponPartDef.Slot.FRAME, WeaponPartDef.Slot.GRIP,
		WeaponPartDef.Slot.MAG, WeaponPartDef.Slot.STOCK, WeaponPartDef.Slot.SIGHT]
	for slot in slots:
		var head := Label.new()
		head.text = "— %s —" % slot_name(slot)
		_list.add_child(head)
		var cur := _equipped.get(slot) as WeaponPartDef
		if cur != null:
			var eq := Label.new()
			eq.text = "Надето: " + cur.part_name
			_list.add_child(eq)
		for p in _inv:
			if p.slot != slot:
				continue
			var row := HBoxContainer.new()
			var b := Button.new()
			b.text = "%s [т%d]" % [p.part_name, p.tier]
			b.pressed.connect(func() -> void: equip_requested.emit(p))
			row.add_child(b)
			var d := Button.new()
			d.text = "Разобрать"
			d.pressed.connect(func() -> void: dismantle_requested.emit(p))
			row.add_child(d)
			_list.add_child(row)

static func slot_name(slot: int) -> String:
	match slot:
		WeaponPartDef.Slot.BARREL: return "Ствол"
		WeaponPartDef.Slot.FRAME: return "Рама"
		WeaponPartDef.Slot.GRIP: return "Рукоять"
		WeaponPartDef.Slot.MAG: return "Магазин"
		WeaponPartDef.Slot.STOCK: return "Приклад"
		WeaponPartDef.Slot.SIGHT: return "Прицел"
	return "Слот"
