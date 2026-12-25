class_name Player
extends CharacterBody3D

signal menu_requested
signal scrap_changed(value: int)
signal loot_gained(part_name: String)
signal health_changed(hp: float, max_hp: float)
signal damaged(amount: float)
signal died

@export var speed := 5.0
@export var dash_speed := 12.0
@export var mouse_sens := 0.0022
@export var pad_sens := 2.6
@export var max_hp := 100.0

@onready var camera: Camera3D = $Head/Camera3D
@onready var flashlight: SpotLight3D = $Head/Camera3D/Flashlight
@onready var weapon: HitscanWeapon = $Head/Camera3D/Weapon

var inventory: Array[WeaponPartDef] = []
var equipped: Dictionary = {}
var scrap: int = 0
var catalog: Array[WeaponPartDef] = []
var controls_locked: bool = false
var hp: float = 100.0
var dead: bool = false
var _pitch := 0.0
var _kick := 0.0
var _dash_time := 0.0

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	hp = max_hp
	_load_catalog()
	weapon.player_body = self
	equipped = {
		WeaponPartDef.Slot.BARREL: _part("barrel_rifle.tres"),
		WeaponPartDef.Slot.FRAME: _part("frame_bear.tres"),
		WeaponPartDef.Slot.GRIP: _part("grip_semi.tres"),
		WeaponPartDef.Slot.MAG: _part("mag_standard.tres"),
	}
	inventory = [
		_part("mag_drum.tres"), _part("mag_plasma.tres"),
		_part("barrel_shotgun.tres"), _part("grip_auto.tres"),
		_part("stock_wood.tres"), _part("sight_iron.tres"),
	]
	weapon.equip(equipped)
	health_changed.emit(hp, max_hp)

func _part(file: String) -> WeaponPartDef:
	return load("res://balance/parts/" + file) as WeaponPartDef

func _load_catalog() -> void:
	var dir := DirAccess.open("res://balance/parts")
	if dir == null:
		return
	for f in dir.get_files():
		if f.ends_with(".tres"):
			var p := load("res://balance/parts/" + f) as WeaponPartDef
			if p != null:
				catalog.append(p)

func is_alive() -> bool:
	return not dead

func take_damage(amount: float) -> void:
	if dead:
		return
	hp = maxf(0.0, hp - amount)
	damaged.emit(amount)
	health_changed.emit(hp, max_hp)
	if hp <= 0.0:
		dead = true
		controls_locked = true
		died.emit()

func heal(amount: float) -> void:
	if dead:
		return
	hp = minf(max_hp, hp + amount)
	health_changed.emit(hp, max_hp)

func add_scrap(value: int) -> void:
	scrap += value
	scrap_changed.emit(scrap)

func add_part(part: WeaponPartDef) -> void:
	if part == null:
		return
	inventory.append(part)
	loot_gained.emit(part.part_name)

func equip_part(part: WeaponPartDef) -> void:
	if not inventory.has(part):
		return
	inventory.erase(part)
	var old := equipped.get(part.slot) as WeaponPartDef
	if old != null:
		inventory.append(old)
	equipped[part.slot] = part
	weapon.equip(equipped)

func dismantle(part: WeaponPartDef) -> void:
	inventory.erase(part)
	scrap += part.scrap_value
	scrap_changed.emit(scrap)

func kick(amount: float) -> void:
	_kick += amount

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not controls_locked:
		_look(Vector2(-event.relative.x, -event.relative.y) * mouse_sens)
	if event.is_action_pressed("pause"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE \
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED
	if event.is_action_pressed("weapon_menu"):
		menu_requested.emit()

func _physics_process(delta: float) -> void:
	_kick = lerpf(_kick, 0.0, 12.0 * delta)
	camera.rotation.x = _pitch + _kick
	# Движение работает всегда, кроме смерти
	if dead:
		velocity.x = 0.0
		velocity.z = 0.0
		move_and_slide()
		return
	var look := Input.get_vector("look_left", "look_right", "look_up", "look_down")
	if look != Vector2.ZERO:
		_look(Vector2(-look.x, -look.y) * pad_sens * delta)
	var input2 := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := (global_transform.basis * Vector3(input2.x, 0, input2.y)).normalized()
	if not is_on_floor():
		velocity.y -= 20.0 * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = 6.0
	if Input.is_action_just_pressed("dash"):
		_dash_time = 0.15
	_dash_time = maxf(0.0, _dash_time - delta)
	var h := dir * (dash_speed if _dash_time > 0.0 else speed)
	velocity.x = h.x
	velocity.z = h.z
	move_and_slide()
	if Input.is_action_just_pressed("flashlight"):
		flashlight.visible = not flashlight.visible
	if Input.is_action_just_pressed("reload"):
		weapon.start_reload()

func _look(d: Vector2) -> void:
	rotate_y(d.x)
	_pitch = clampf(_pitch + d.y, -1.4, 1.4)
	camera.rotation.x = _pitch + _kick
