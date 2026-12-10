extends Control

var move_vector: Vector2 = Vector2.ZERO
var camera_drag_delta: Vector2 = Vector2.ZERO

var attack_just_pressed: bool = false
var skill_just_pressed: bool = false
var jump_just_pressed: bool = false
var selected_weapon: int = -1

var joy_index: int = -1
var cam_index: int = -1
var joy_center: Vector2 = Vector2(145.0, 500.0)
var joy_knob: Vector2 = Vector2(145.0, 500.0)
var btn_touches: Dictionary = {}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reset_joy_pos()

func _reset_joy_pos() -> void:
	var sz := get_viewport_rect().size
	if sz.x <= 0 or sz.y <= 0:
		return
	joy_center = Vector2(145.0, sz.y - 145.0)
	joy_knob = joy_center

func _get_buttons() -> Array[Dictionary]:
	var sz := get_viewport_rect().size
	return [
		{"id": "attack", "label": "ĐÁNH", "pos": sz + Vector2(-130.0, -125.0), "r": 58.0, "col": Color(0.92, 0.25, 0.22, 0.55)},
		{"id": "skill", "label": "SKILL", "pos": sz + Vector2(-265.0, -95.0), "r": 46.0, "col": Color(0.95, 0.65, 0.1, 0.55)},
		{"id": "jump", "label": "NHẢY", "pos": sz + Vector2(-105.0, -255.0), "r": 44.0, "col": Color(0.18, 0.78, 0.35, 0.55)},
		{"id": "w0", "label": "KIẾM", "pos": Vector2(sz.x - 245.0, 55.0), "r": 34.0, "col": Color(0.25, 0.6, 0.95, 0.5)},
		{"id": "w1", "label": "BÚA", "pos": Vector2(sz.x - 160.0, 55.0), "r": 34.0, "col": Color(0.25, 0.6, 0.95, 0.5)},
		{"id": "w2", "label": "KHIÊN", "pos": Vector2(sz.x - 75.0, 55.0), "r": 34.0, "col": Color(0.25, 0.6, 0.95, 0.5)},
	]

func _input(event: InputEvent) -> void:
	if not visible:
		return
	var sz := get_viewport_rect().size

	if event is InputEventScreenTouch:
		if event.pressed:
			# 1. Kiểm tra chạm các nút hành động bên phải
			for b in _get_buttons():
				if event.position.distance_to(b["pos"]) <= float(b["r"]) + 12.0:
					btn_touches[event.index] = b["id"]
					match b["id"]:
						"attack": attack_just_pressed = true
						"skill": skill_just_pressed = true
						"jump": jump_just_pressed = true
						"w0": selected_weapon = 0
						"w1": selected_weapon = 1
						"w2": selected_weapon = 2
					queue_redraw()
					return

			# 2. Chạm nửa trái -> kích hoạt Joystick ảo
			if event.position.x < sz.x * 0.45 and joy_index == -1:
				joy_index = event.index
				joy_center = Vector2(
					clampf(event.position.x, 90.0, sz.x * 0.4),
					clampf(event.position.y, sz.y * 0.45, sz.y - 90.0)
				)
				joy_knob = joy_center
				move_vector = Vector2.ZERO
				queue_redraw()
			# 3. Chạm vùng trống bên phải -> xoay camera
			elif cam_index == -1:
				cam_index = event.index
		else:
			if event.index == joy_index:
				joy_index = -1
				move_vector = Vector2.ZERO
				_reset_joy_pos()
				queue_redraw()
			if event.index == cam_index:
				cam_index = -1
			if btn_touches.has(event.index):
				btn_touches.erase(event.index)
				queue_redraw()

	elif event is InputEventScreenDrag:
		if event.index == joy_index:
			var diff: Vector2 = event.position - joy_center
			var max_r := 70.0
			if diff.length() > max_r:
				diff = diff.normalized() * max_r
			joy_knob = joy_center + diff
			move_vector = diff / max_r
			queue_redraw()
		elif event.index == cam_index:
			camera_drag_delta += event.relative

func _draw() -> void:
	if joy_index == -1:
		_reset_joy_pos()

	# Vẽ vòng Joystick ảo
	draw_circle(joy_center, 72.0, Color(1.0, 1.0, 1.0, 0.16))
	draw_arc(joy_center, 72.0, 0.0, TAU, 36, Color(1.0, 1.0, 1.0, 0.45), 2.5)
	draw_circle(joy_knob, 32.0, Color(1.0, 1.0, 1.0, 0.65))

	# Vẽ các nút cảm ứng bên phải
	var font := ThemeDB.fallback_font
	var active_ids := btn_touches.values()
	for b in _get_buttons():
		var col: Color = b["col"]
		if active_ids.has(b["id"]):
			col.a = 0.9
		var pos: Vector2 = b["pos"]
		var r: float = b["r"]
		draw_circle(pos, r, col)
		draw_arc(pos, r, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, 0.75), 2.0)
		var fsize := 15 if r < 40.0 else 19
		draw_string(font, pos + Vector2(-60.0, fsize * 0.35), b["label"], HORIZONTAL_ALIGNMENT_CENTER, 120.0, fsize, Color.WHITE)
