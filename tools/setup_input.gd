@tool
extends EditorScript
## Регистрирует input map: клавиатура + геймпад (Steam Deck).

func _run() -> void:
	_key("move_forward", KEY_W); _key("move_back", KEY_S)
	_key("move_left", KEY_A);    _key("move_right", KEY_D)
	_joy_axis("move_forward", JOY_AXIS_LEFT_Y, -1.0); _joy_axis("move_back", JOY_AXIS_LEFT_Y, 1.0)
	_joy_axis("move_left", JOY_AXIS_LEFT_X, -1.0);    _joy_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
	_joy_axis("look_left", JOY_AXIS_RIGHT_X, -1.0);   _joy_axis("look_right", JOY_AXIS_RIGHT_X, 1.0)
	_joy_axis("look_up", JOY_AXIS_RIGHT_Y, -1.0);     _joy_axis("look_down", JOY_AXIS_RIGHT_Y, 1.0)
	_key("jump", KEY_SPACE);   _joy_btn("jump", JOY_BUTTON_A)
	_key("dash", KEY_SHIFT);   _joy_btn("dash", JOY_BUTTON_B)
	_mouse("fire", MOUSE_BUTTON_LEFT);  _joy_axis("fire", JOY_AXIS_TRIGGER_RIGHT, 0.5)
	_mouse("aim", MOUSE_BUTTON_RIGHT);  _joy_axis("aim", JOY_AXIS_TRIGGER_LEFT, 0.5)
	_key("reload", KEY_R);     _joy_btn("reload", JOY_BUTTON_X)
	_key("interact", KEY_E);   _joy_btn("interact", JOY_BUTTON_Y)
	_key("flashlight", KEY_F); _joy_btn("flashlight", JOY_BUTTON_DPAD_UP)
	_key("drop", KEY_G);       _joy_btn("drop", JOY_BUTTON_DPAD_DOWN)
	_key("weapon_menu", KEY_TAB); _joy_btn("weapon_menu", JOY_BUTTON_BACK)
	_key("pause", KEY_ESCAPE);    _joy_btn("pause", JOY_BUTTON_START)
	ProjectSettings.save()
	InputMap.load_from_project_settings()
	print("Input map готов.")

func _add(action: String, ev: InputEvent) -> void:
	if not ProjectSettings.has_setting("input/" + action):
		ProjectSettings.set_setting("input/" + action, {"deadzone": 0.2, "events": []})
	var cfg: Dictionary = ProjectSettings.get_setting("input/" + action)
	cfg["events"].append(ev)
	ProjectSettings.set_setting("input/" + action, cfg)

func _key(a: String, k: int) -> void:
	var e := InputEventKey.new(); e.physical_keycode = k; _add(a, e)
func _mouse(a: String, b: int) -> void:
	var e := InputEventMouseButton.new(); e.button_index = b; _add(a, e)
func _joy_btn(a: String, b: int) -> void:
	var e := InputEventJoypadButton.new(); e.button_index = b; _add(a, e)
func _joy_axis(a: String, axis: int, v: float) -> void:
	var e := InputEventJoypadMotion.new(); e.axis = axis; e.axis_value = v; _add(a, e)
