extends CharacterBody3D
class_name Player

const SPEED := 6.0
const JUMP_VELOCITY := 5.0
const PICKUP_RAY_LENGTH := 3.0

# ASSUMPTION: имена узлов — сверить со сценой player.tscn.
@onready var pickup_prompt: Label = $HUD/PickupPrompt
@onready var _camera: Camera3D = $Camera3D
@onready var _pickup_ray: RayCast3D = $Camera3D/PickupRay

var _focused_pickup: Pickup = null
var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity", 9.8)


func _ready() -> void:
	_setup_pickup_ray()
	pickup_prompt.visible = false


func _setup_pickup_ray() -> void:
	# RayCast3D добавляется в player.tscn как дочерний к Camera3D.
	# Если узел создаётся кодом — см. альтернативу ниже в комментарии.
	_pickup_ray.enabled = true
	_pickup_ray.target_position = Vector3(0.0, 0.0, -PICKUP_RAY_LENGTH)
	_pickup_ray.collide_with_bodies = true
	_pickup_ray.collide_with_areas = true


func _physics_process(delta: float) -> void:
	# Существующее движение — ASSUMPTION: заменить на фактическую реализацию.
	if not is_on_floor():
		velocity.y -= _gravity * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction: Vector3 = (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	velocity.x = direction.x * SPEED if direction != Vector3.ZERO else move_toward(velocity.x, 0.0, SPEED)
	velocity.z = direction.z * SPEED if direction != Vector3.ZERO else move_toward(velocity.z, 0.0, SPEED)

	move_and_slide()

	_update_pickup_prompt()

	if Input.is_action_just_pressed("interact"):
		_try_pickup()


func _update_pickup_prompt() -> void:
	_pickup_ray.force_raycast_update()
	var found: Pickup = null
	if _pickup_ray.is_colliding():
		var col: Object = _pickup_ray.get_collider()
		if col is Pickup:
			found = col as Pickup

	if found == _focused_pickup:
		return

	_focused_pickup = found
	if _focused_pickup == null:
		pickup_prompt.visible = false
		return

	# pickup_prompt — Label: первая строка-действие + блок данных детали.
	pickup_prompt.text = "E — подобрать\n" + _focused_pickup.get_tooltip_text(false)
	pickup_prompt.visible = true


func _try_pickup() -> void:
	var target: Pickup = _focused_pickup
	if target == null:
		target = _find_pickup_in_radius()
	if target != null:
		target.pickup(self)


func _find_pickup_in_radius() -> Pickup:
	# ASSUMPTION: существующий метод поиска по радиусу.
	# Если его нет — временно вернуть null и оставить только ray-путь.
	return null


func pick_up(pickup_node: Pickup) -> void:
	if pickup_node == null or pickup_node.part == null:
		return
	add_part(pickup_node.part)
