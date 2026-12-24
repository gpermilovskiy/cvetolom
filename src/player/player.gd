class_name Player
extends CharacterBody3D

@export var speed := 5.0
@export var dash_speed := 12.0
@export var mouse_sens := 0.0022
@export var pad_sens := 2.6

@onready var camera: Camera3D = $Head/Camera3D
@onready var flashlight: SpotLight3D = $Head/Camera3D/Flashlight
@onready var weapon: HitscanWeapon = $Head/Camera3D/Weapon

var _pitch := 0.0
var _dash_time := 0.0

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	weapon.hit_dealt.connect(func(dmg, crit, _p):
		print("Урон: %.0f | Крит: %s" % [dmg, crit]))

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_look(Vector2(-event.relative.x, -event.relative.y) * mouse_sens)
	if event.is_action_pressed("pause"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE \
			if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED else Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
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

	if Input.is_action_just_pressed("fire"):
		weapon.fire()
	if Input.is_action_just_pressed("flashlight"):
		flashlight.visible = not flashlight.visible

func _look(d: Vector2) -> void:
	rotate_y(d.x)
	_pitch = clampf(_pitch + d.y, -1.4, 1.4)
	camera.rotation.x = _pitch