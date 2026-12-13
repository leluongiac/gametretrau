extends Control

var move_vector: Vector2 = Vector2.ZERO
var camera_drag_delta: Vector2 = Vector2.ZERO

var attack_just_pressed: bool = false
var skill_just_pressed: bool = false
var jump_just_pressed: bool = false
var screen_tap_just_pressed: bool = false
var tap_screen_pos: Vector2 = Vector2.ZERO
var selected_weapon: int = -1

var current_weapon: int = 0
var prev_weapon: int = -1
var skill_cooldown: float = 0.0
var prev_cd_disp: int = -1
var is_shield_blocking: bool = false
var prev_shield_blocking: bool = false
var blocked_controls: Array[Control] = []

var joy_index: int = -1
var cam_index: int = -1
var joy_center: Vector2 = Vector2(145.0, 500.0)
var joy_knob: Vector2 = Vector2(145.0, 500.0)
var btn_touches: Dictionary = {}

var tap_start_pos: Vector2 = Vector2.ZERO
var tap_start_ms: int = 0
var tap_moved: float = 0.0

var cached_sz: Vector2 = Vector2.ZERO
var cached_buttons: Array[Dictionary] = []

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_update_cached_layout()

func _update_cached_layout() -> void:
	var sz := get_viewport_rect().size
	if sz == cached_sz and cached_buttons.size() > 0:
		return
	cached_sz = sz
	joy_center = Vector2(145.0, sz.y - 145.0)
	joy_knob = joy_center
	_rebuild_button_positions()

func _rebuild_button_positions() -> void:
	var sz := cached_sz
	cached_buttons = [
		{"id": "jump", "label": "NHẢY", "pos": sz + Vector2(-105.0, -255.0), "r": 44.0, "col": Color(0.18, 0.78, 0.35, 0.55)},
		{"id": "w0", "label": "KIẾM", "pos": Vector2(sz.x - 315.0, 52.0), "r": 32.0, "col": Color(0.25, 0.6, 0.95, 0.55)},
		{"id": "w1", "label": "BÚA", "pos": Vector2(sz.x - 235.0, 52.0), "r": 32.0, "col": Color(0.25, 0.6, 0.95, 0.55)},
		{"id": "w2", "label": "KHIÊN", "pos": Vector2(sz.x - 155.0, 52.0), "r": 32.0, "col": Color(0.25, 0.6, 0.95, 0.55)},
		{"id": "w3", "label": "LÁ BÀI", "pos": Vector2(sz.x - 75.0, 52.0), "r": 32.0, "col": Color(0.25, 0.6, 0.95, 0.55)},
	]

	# Luôn tạo lại nút ĐÁNH ngay khi chuyển sang Kiếm hoặc Búa
	if current_weapon == 0 or current_weapon == 1:
		cached_buttons.append({"id": "attack", "label": "ĐÁNH", "pos": sz + Vector2(-130.0, -125.0), "r": 58.0, "col": Color(0.92, 0.25, 0.22, 0.55)})

	if current_weapon != 3:
		var sk_lbl := "%.1fs" % skill_cooldown if skill_cooldown > 0.05 else ("THỦ" if current_weapon == 2 else "SKILL")
		if current_weapon == 2 and is_shield_blocking:
			sk_lbl = "HẠ"
		var sk_col := Color(0.35, 0.35, 0.35, 0.55) if skill_cooldown > 0.05 else Color(0.95, 0.65, 0.1, 0.55)
		cached_buttons.append({"id": "skill", "label": sk_lbl, "pos": sz + Vector2(-245.0, -105.0), "r": 46.0, "col": sk_col})

func _process(_delta: float) -> void:
	if not visible:
		return

	var cur_sz := get_viewport_rect().size
	if cur_sz != cached_sz:
		_update_cached_layout()
		queue_redraw()
		return

	var need_rebuild := false
	if current_weapon != prev_weapon:
		prev_weapon = current_weapon
		need_rebuild = true

	if is_shield_blocking != prev_shield_blocking:
		prev_shield_blocking = is_shield_blocking
		need_rebuild = true

	var cur_cd_disp := int(skill_cooldown * 10.0)
	if cur_cd_disp != prev_cd_disp:
		prev_cd_disp = cur_cd_disp
		need_rebuild = true

	if need_rebuild:
		_rebuild_button_positions()
		queue_redraw()

func _is_over_blocked_ui(pos: Vector2) -> bool:
	for c in blocked_controls:
		if is_instance_valid(c) and c.visible and c.get_global_rect().has_point(pos):
			return true
	return false

func _input(event: InputEvent) -> void:
	if not visible:
		return
	var sz := cached_sz

	if event is InputEventScreenTouch:
		if event.pressed:
			if _is_over_blocked_ui(event.position):
				return

			for b in cached_buttons:
				if event.position.distance_to(b["pos"]) <= float(b["r"]) + 12.0:
					btn_touches[event.index] = b["id"]
					match b["id"]:
						"attack": attack_just_pressed = true
						"skill": skill_just_pressed = true
						"jump": jump_just_pressed = true
						"w0": selected_weapon = 0
						"w1": selected_weapon = 1
						"w2": selected_weapon = 2
						"w3": selected_weapon = 3
					queue_redraw()
					return

			if event.position.x < sz.x * 0.40 and event.position.y > sz.y * 0.35 and joy_index == -1:
				joy_index = event.index
				joy_center = Vector2(
					clampf(event.position.x, 90.0, sz.x * 0.36),
					clampf(event.position.y, sz.y * 0.45, sz.y - 90.0)
				)
				joy_knob = joy_center
				move_vector = Vector2.ZERO
				queue_redraw()
			elif cam_index == -1:
				cam_index = event.index
				tap_start_pos = event.position
				tap_start_ms = Time.get_ticks_msec()
				tap_moved = 0.0
		else:
			if event.index == joy_index:
				joy_index = -1
				move_vector = Vector2.ZERO
				joy_center = Vector2(145.0, sz.y - 145.0)
				joy_knob = joy_center
				queue_redraw()
			if event.index == cam_index:
				cam_index = -1
				if tap_moved < 20.0 and (Time.get_ticks_msec() - tap_start_ms) < 350:
					tap_screen_pos = event.position
					screen_tap_just_pressed = true
			if btn_touches.has(event.index):
				btn_touches.erase(event.index)
				queue_redraw()

	elif event is InputEventScreenDrag:
		if event.index == joy_index:
			var diff = event.position - joy_center
			var max_r := 70.0
			if diff.length() > max_r:
				diff = diff.normalized() * max_r
			joy_knob = joy_center + diff
			move_vector = diff / max_r
			queue_redraw()
		elif event.index == cam_index:
			tap_moved += event.relative.length()
			camera_drag_delta += event.relative

func _draw() -> void:
	draw_circle(joy_center, 72.0, Color(1.0, 1.0, 1.0, 0.16))
	draw_arc(joy_center, 72.0, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, 0.45), 2.5)
	draw_circle(joy_knob, 32.0, Color(1.0, 1.0, 1.0, 0.65))

	var font := ThemeDB.fallback_font
	var active_ids := btn_touches.values()
	for b in cached_buttons:
		var col: Color = b["col"]
		if b["id"] == "w" + str(current_weapon):
			col = Color(0.1, 0.85, 0.95, 0.8)
		if active_ids.has(b["id"]):
			col.a = 0.95
		var pos: Vector2 = b["pos"]
		var r: float = b["r"]
		draw_circle(pos, r, col)
		draw_arc(pos, r, 0.0, TAU, 28, Color(1.0, 1.0, 1.0, 0.8), 2.0)
		var fsize := 14 if r < 40.0 else 18
		draw_string(font, pos + Vector2(-60.0, fsize * 0.35), b["label"], HORIZONTAL_ALIGNMENT_CENTER, 120.0, fsize, Color.WHITE)
