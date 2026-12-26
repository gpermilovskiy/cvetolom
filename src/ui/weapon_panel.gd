class_name WeaponPanel
extends Control
signal equip_requested(part: WeaponPartDef)
signal dismantle_requested(part: WeaponPartDef)
signal closed
const TOOLTIP_W := 360.0
var _inv: Array[WeaponPartDef] = []
var _equipped: Dictionary = {}
var _list: VBoxContainer
var _stats: Label
var _tooltip: PanelContainer
var _tooltip_label: RichTextLabel
var _hovered_part: WeaponPartDef = null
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
	_build_tooltip()
func _build_tooltip() -> void:
	_tooltip = PanelContainer.new()
	_tooltip.name = "Tooltip"
	_tooltip.visible = false
	_tooltip.z_index = 100
	_tooltip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.02, 0.02, 0.02, 0.96)
	sb.border_width_left = 1
	sb.border_width_right = 1
	sb.border_width_top = 1
	sb.border_width_bottom = 1
	sb.border_color = Color(0.45, 0.45, 0.45)
	sb.content_margin_left = 10.0
	sb.content_margin_right = 10.0
	sb.content_margin_top = 8.0
	sb.content_margin_bottom = 8.0
	_tooltip.add_theme_stylebox_override("panel", sb)
	add_child(_tooltip)
	_tooltip_label = RichTextLabel.new()
	_tooltip_label.name = "Text"
	_tooltip_label.bbcode_enabled = true
	_tooltip_label.fit_content = true
	_tooltip_label.custom_minimum_size = Vector2(TOOLTIP_W, 80.0)
	_tooltip_label.scroll_active = false
	_tooltip_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tooltip.add_child(_tooltip_label)
func open(inv: Array[WeaponPartDef], equipped_dict: Dictionary, scrap: int) -> void:
	_inv = inv
	_equipped = equipped_dict
	refresh(scrap)
	visible = true
func refresh(scrap: int) -> void:
	_hide_tooltip()
	for c in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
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
			eq.add_theme_color_override("font_color", Palette.tier_color(cur.tier))
			eq.mouse_filter = Control.MOUSE_FILTER_STOP
			eq.mouse_entered.connect(func() -> void: _show_tooltip(cur))
			eq.mouse_exited.connect(func() -> void: _hide_tooltip())
			_list.add_child(eq)
		for p in _inv:
			if p.slot != slot:
				continue
			var row := HBoxContainer.new()
			var b := Button.new()
			b.text = "%s [т%d]" % [p.part_name, p.tier]
			b.add_theme_color_override("font_color", Palette.tier_color(p.tier))
			b.pressed.connect(func() -> void: equip_requested.emit(p))
			b.mouse_entered.connect(func() -> void: _show_tooltip(p))
			b.mouse_exited.connect(func() -> void: _hide_tooltip())
			row.add_child(b)
			var d := Button.new()
			d.text = "Разобрать"
			d.pressed.connect(func() -> void: dismantle_requested.emit(p))
			row.add_child(d)
			_list.add_child(row)
func _show_tooltip(part: WeaponPartDef) -> void:
	_hovered_part = part
	var new_equipped := _equipped.duplicate()
	new_equipped[part.slot] = part
	var base := WeaponAssembler.assemble(_equipped)
	var next := WeaponAssembler.assemble(new_equipped)
	var text := "[b]%s[/b] [color=#9a9a9a][т%d · %s][/color]\n" % [part.part_name, part.tier, slot_name(part.slot)]
	text += "[color=white]%s[/color]\n" % _part_description(part)
	if not part.affixes.is_empty():
		text += "\n[color=white]Аффиксы:[/color]\n"
		for a in part.affixes:
			text += "[color=white]  · %s[/color]\n" % a.label_ru
	if base != null and next != null and _equipped.get(part.slot) != part:
		var diffs := ""
		diffs += _diff_line("Урон", base.damage, next.damage, "%.0f", false)
		diffs += _diff_line("Темп", base.rof, next.rof, "%.0f", false)
		diffs += _diff_line("Магазин", float(base.mag), float(next.mag), "%.0f", false)
		diffs += _diff_line("Перезарядка", base.reload, next.reload, "%.1f с", true)
		diffs += _diff_line("Разброс", base.spread, next.spread, "%.1f°", true)
		diffs += _diff_line("Крит", base.crit_mult, next.crit_mult, "%.2f×", false)
		if not diffs.is_empty():
			text += "\n" + diffs
	_tooltip_label.text = text
	_tooltip.visible = true
	var mouse := get_global_mouse_position()
	var vp := get_viewport_rect().size
	var tw := TOOLTIP_W + 20.0
	var th := _tooltip_label.get_combined_minimum_size().y + 16.0
	var pos := Vector2(mouse.x + 16.0, mouse.y - th * 0.5)
	pos.x = clampf(pos.x, 8.0, maxf(8.0, vp.x - tw - 8.0))
	pos.y = clampf(pos.y, 8.0, maxf(8.0, vp.y - th - 8.0))
	_tooltip.global_position = pos
func _hide_tooltip() -> void:
	_hovered_part = null
	_tooltip.visible = false
func _diff_line(label: String, old_val: float, new_val: float, fmt: String, lower_is_better: bool) -> String:
	if is_equal_approx(old_val, new_val):
		return ""
	var diff := new_val - old_val
	var better: bool = (diff > 0.0) != lower_is_better
	var color := "green" if better else "red"
	var sign_text := "+" if diff > 0.0 else ""
	return "[color=%s]%s: %s → %s  (%s%s)[/color]\n" % [
		color, label, fmt % old_val, fmt % new_val, sign_text, fmt % diff]
func _part_description(part: WeaponPartDef) -> String:
	match part.slot:
		WeaponPartDef.Slot.BARREL:
			match part.barrel_kind:
				WeaponPartDef.BarrelKind.SHOTGUN: return "Дробовой ствол: много дробин, малая дальность, большой разброс"
				WeaponPartDef.BarrelKind.RIFLE: return "Нарезной ствол: баланс урона, темпа и дальности"
				WeaponPartDef.BarrelKind.LONG: return "Длинный ствол: высокий урон и дальность, медленный"
		WeaponPartDef.Slot.FRAME:
			return "Рама: базовый урон и скорострельность. Цвет выстрела: %s" % _color_name(part.color)
		WeaponPartDef.Slot.GRIP:
			match part.fire_mode:
				WeaponPartDef.FireMode.SEMI: return "Рукоять: одиночный огонь (семи)"
				WeaponPartDef.FireMode.AUTO: return "Рукоять: автоматический огонь"
		WeaponPartDef.Slot.MAG:
			match part.reload_kind:
				WeaponPartDef.ReloadKind.SINGLE: return "Барабан: попатронная загрузка, выстрел прерывает и добавляет патрон"
				WeaponPartDef.ReloadKind.SWAP: return "Магазин: замена целиком, повторное R в последние 30% таймера ускоряет на 40%"
				WeaponPartDef.ReloadKind.NONE: return "Плазма: без перезарядки, но греется — при 100%% перегрев на %.1f с" % part.overheat_cooldown
		WeaponPartDef.Slot.STOCK: return "Приклад: стабильность (меньше разброс)"
		WeaponPartDef.Slot.SIGHT: return "Прицел: точность (меньше разброс)"
	return ""
static func slot_name(slot: int) -> String:
	match slot:
		WeaponPartDef.Slot.BARREL: return "Ствол"
		WeaponPartDef.Slot.FRAME: return "Рама"
		WeaponPartDef.Slot.GRIP: return "Рукоять"
		WeaponPartDef.Slot.MAG: return "Магазин"
		WeaponPartDef.Slot.STOCK: return "Приклад"
		WeaponPartDef.Slot.SIGHT: return "Прицел"
	return "Слот"
	
	
static func _color_name(c: int) -> String:
	match c:
		Palette.WeaponColor.AMBER: return "AMBER ▲"
		Palette.WeaponColor.CYAN: return "CYAN ●"
		Palette.WeaponColor.GREEN: return "GREEN ■"
	return "— (бесцветное, крит невозможен)"
