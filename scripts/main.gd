extends Node3D

const PORT: int = 7777
const BROADCAST_PORT: int = 7778
const WIN_SCORE: int = 10
const STICKMAN_SCENE: PackedScene = preload("res://scenes/stickman.tscn")
const TOUCH_HUD_SCRIPT := preload("res://scripts/touch_hud.gd")
const SHANGHAI_MAP_SCRIPT := preload("res://scripts/map_shanghai.gd")

enum MapType { GRID, SHANGHAI }

const COLOR_LIST: Array[Color] = [
	Color(0.0, 0.92, 1.0),  # 0: Cyan
	Color(1.0, 0.9, 0.1),   # 1: Vàng
	Color(1.0, 0.25, 0.35), # 2: Đỏ
	Color(0.3, 1.0, 0.4),   # 3: Xanh lá
	Color(0.85, 0.35, 1.0), # 4: Tím
	Color(1.0, 0.55, 0.1)   # 5: Cam
]

const COLOR_NAMES: Array[String] = ["Cyan", "Vàng", "Đỏ", "Xanh lá", "Tím", "Cam"]
const MAP_NAMES: Array[String] = ["Sàn Grid", "Bến Thượng Hải"]
const HAT_NAMES: Array[String] = ["Không mũ", "Lưỡi trai", "Fedora", "Baker boy", "Công an"]

@onready var menu_ui: CanvasLayer = $MenuUI
@onready var ip_input: LineEdit = $MenuUI/VBoxContainer/IPInput
@onready var players_node: Node3D = $Players

var scores: Dictionary = {}
var nicknames: Dictionary = {}
var player_colors: Dictionary = {}
var player_hats: Dictionary = {}
var teams: Dictionary = {}
var match_over: bool = false

var selected_color_idx: int = 0
var color_btn_nodes: Array[Button] = []
var selected_hat_idx: int = 0
var hat_btn_nodes: Array[Button] = []

var selected_map_id: int = MapType.GRID
var map_btn_nodes: Array[Button] = []
var map_seed: int = 12345
var map_time: float = 0.0
var map_time_sync_timer: float = 0.0
var map_initialized: bool = false
var shanghai_map: Node3D

var name_input: LineEdit
var menu_status_label: Label
var score_panel: PanelContainer
var score_vbox: VBoxContainer
var fps_label: Label
var fps_ui_timer: float = 0.0
var mic_btn: Button
var exit_menu_btn: Button
var mic_enabled: bool = false

var invite_panel: PanelContainer
var invite_label: Label
var pending_inviter_id: int = 0

var win_panel: PanelContainer
var win_label: Label
var restart_btn: Button
var touch_hud: Control

var udp_broadcaster: PacketPeerUDP
var udp_listener: PacketPeerUDP
var broadcast_timer: float = 0.0
var is_hosting: bool = false
var found_room_btn: Button
var found_room_ip: String = ""

func _apply_mobile_viewport_scale() -> void:
	var root := get_tree().root
	var win_sz := DisplayServer.window_get_size()
	var target_h := 900
	var aspect := float(maxi(win_sz.x, 1)) / float(maxi(win_sz.y, 1))
	root.content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_EXPAND
	root.content_scale_size = Vector2i(maxi(roundi(float(target_h) * aspect), 480), target_h)
	root.content_scale_factor = float(target_h) / 640.0
	# Bật MSAA 2x với scaling_3d_scale = 1.0 để khử răng cưa trong tile-memory mà không bị leak RAM trên Mali/GLES3
	root.scaling_3d_scale = 1.0
	root.msaa_3d = Viewport.MSAA_2X

func _ready() -> void:
	var is_mobile := OS.has_feature("android") or OS.has_feature("ios")
	Engine.max_fps = 120
	if is_mobile:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
		_apply_mobile_viewport_scale()
		get_tree().root.size_changed.connect(_apply_mobile_viewport_scale)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)


	shanghai_map = SHANGHAI_MAP_SCRIPT.new()
	shanghai_map.name = "ShanghaiMap"
	shanghai_map.visible = false
	add_child(shanghai_map)
	shanghai_map.setup(
		get_node_or_null("WorldEnvironment") as WorldEnvironment,
		get_node_or_null("DirectionalLight3D") as DirectionalLight3D,
		get_node_or_null("Floor") as Node3D
	)

	_apply_grid_world()
	_setup_menu_mobile()
	_setup_hud()
	_setup_lan_listener()
	$MenuUI/VBoxContainer/HostButton.pressed.connect(_on_host_pressed)
	$MenuUI/VBoxContainer/JoinButton.pressed.connect(_on_join_pressed)

func _setup_menu_mobile() -> void:
	var vbox := $MenuUI/VBoxContainer as VBoxContainer
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.custom_minimum_size = Vector2(440, 0)
	vbox.offset_left = -250
	vbox.offset_top = -285
	vbox.offset_right = 250
	vbox.offset_bottom = 285
	vbox.add_theme_constant_override("separation", 8)

	name_input = LineEdit.new()
	name_input.placeholder_text = "Nhập Nickname (trống = tên màu)"
	name_input.max_length = 16
	vbox.add_child(name_input)
	vbox.move_child(name_input, 0)

	var color_picker_box := VBoxContainer.new()
	color_picker_box.add_theme_constant_override("separation", 4)
	vbox.add_child(color_picker_box)
	vbox.move_child(color_picker_box, 1)

	var picker_label := Label.new()
	picker_label.text = "Chọn màu người que:"
	picker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	picker_label.add_theme_font_size_override("font_size", 15)
	color_picker_box.add_child(picker_label)

	var color_hbox := HBoxContainer.new()
	color_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	color_hbox.add_theme_constant_override("separation", 10)
	color_picker_box.add_child(color_hbox)

	color_btn_nodes.clear()
	for i in range(COLOR_LIST.size()):
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(44, 38)
		btn.pressed.connect(func(): _select_color(i))
		color_hbox.add_child(btn)
		color_btn_nodes.append(btn)

	_select_color(0)

	var hat_picker_box := VBoxContainer.new()
	hat_picker_box.add_theme_constant_override("separation", 4)
	vbox.add_child(hat_picker_box)
	vbox.move_child(hat_picker_box, 2)

	var hat_label := Label.new()
	hat_label.text = "Chọn mũ:"
	hat_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hat_label.add_theme_font_size_override("font_size", 15)
	hat_picker_box.add_child(hat_label)

	var hat_hbox := HBoxContainer.new()
	hat_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hat_hbox.add_theme_constant_override("separation", 6)
	hat_picker_box.add_child(hat_hbox)

	hat_btn_nodes.clear()
	for i in range(HAT_NAMES.size()):
		var hbtn := Button.new()
		hbtn.text = HAT_NAMES[i]
		hbtn.custom_minimum_size = Vector2(92, 34)
		hbtn.add_theme_font_size_override("font_size", 13)
		hbtn.pressed.connect(func(): _select_hat(i))
		hat_hbox.add_child(hbtn)
		hat_btn_nodes.append(hbtn)

	_select_hat(0)

	var map_picker_box := VBoxContainer.new()
	map_picker_box.add_theme_constant_override("separation", 4)
	vbox.add_child(map_picker_box)
	vbox.move_child(map_picker_box, 3)

	var map_label := Label.new()
	map_label.text = "Chọn bản đồ (khi làm Host):"
	map_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	map_label.add_theme_font_size_override("font_size", 15)
	map_picker_box.add_child(map_label)

	var map_hbox := HBoxContainer.new()
	map_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	map_hbox.add_theme_constant_override("separation", 10)
	map_picker_box.add_child(map_hbox)

	map_btn_nodes.clear()
	for i in range(MAP_NAMES.size()):
		var mbtn := Button.new()
		mbtn.text = MAP_NAMES[i]
		mbtn.custom_minimum_size = Vector2(180, 40)
		mbtn.add_theme_font_size_override("font_size", 16)
		mbtn.pressed.connect(func(): _select_map(i))
		map_hbox.add_child(mbtn)
		map_btn_nodes.append(mbtn)

	_select_map(MapType.GRID)

	for child in vbox.get_children():
		if child is Control and child != color_picker_box and child != hat_picker_box and child != map_picker_box and child != name_input:
			child.custom_minimum_size.y = 48
			child.add_theme_font_size_override("font_size", 20)

	found_room_btn = Button.new()
	found_room_btn.custom_minimum_size.y = 50
	found_room_btn.add_theme_font_size_override("font_size", 18)
	found_room_btn.visible = false
	found_room_btn.pressed.connect(_on_found_room_pressed)
	vbox.add_child(found_room_btn)

	menu_status_label = Label.new()
	menu_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	menu_status_label.add_theme_font_size_override("font_size", 16)
	menu_status_label.add_theme_color_override("font_color", Color(1.0, 0.45, 0.45))
	menu_status_label.visible = false
	vbox.add_child(menu_status_label)

func _select_color(idx: int) -> void:
	selected_color_idx = idx
	for i in range(color_btn_nodes.size()):
		var btn := color_btn_nodes[i]
		var col := COLOR_LIST[i]
		var sb := StyleBoxFlat.new()
		sb.bg_color = col
		sb.corner_radius_top_left = 6
		sb.corner_radius_top_right = 6
		sb.corner_radius_bottom_left = 6
		sb.corner_radius_bottom_right = 6
		if i == selected_color_idx:
			sb.border_width_left = 3
			sb.border_width_top = 3
			sb.border_width_right = 3
			sb.border_width_bottom = 3
			sb.border_color = Color.WHITE
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("pressed", sb)

func _select_hat(idx: int) -> void:
	selected_hat_idx = idx
	for i in range(hat_btn_nodes.size()):
		var btn := hat_btn_nodes[i]
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.16, 0.48, 0.78) if i == selected_hat_idx else Color(0.18, 0.20, 0.26)
		sb.corner_radius_top_left = 6
		sb.corner_radius_top_right = 6
		sb.corner_radius_bottom_left = 6
		sb.corner_radius_bottom_right = 6
		if i == selected_hat_idx:
			sb.border_width_left = 2
			sb.border_width_top = 2
			sb.border_width_right = 2
			sb.border_width_bottom = 2
			sb.border_color = Color.WHITE
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("pressed", sb)

func _select_map(idx: int) -> void:
	selected_map_id = idx
	for i in range(map_btn_nodes.size()):
		var btn := map_btn_nodes[i]
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.16, 0.48, 0.78) if i == selected_map_id else Color(0.18, 0.20, 0.26)
		sb.corner_radius_top_left = 6
		sb.corner_radius_top_right = 6
		sb.corner_radius_bottom_left = 6
		sb.corner_radius_bottom_right = 6
		if i == selected_map_id:
			sb.border_width_left = 2
			sb.border_width_top = 2
			sb.border_width_right = 2
			sb.border_width_bottom = 2
			sb.border_color = Color.WHITE
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("pressed", sb)

func _setup_lan_listener() -> void:
	if udp_listener:
		udp_listener.close()
	udp_listener = PacketPeerUDP.new()
	var err := udp_listener.bind(BROADCAST_PORT)
	if err != OK:
		udp_listener = null

func _get_broadcast_targets() -> PackedStringArray:
	var targets: PackedStringArray = ["255.255.255.255"]
	for ip in IP.get_local_addresses():
		if "." in ip and not ip.begins_with("127."):
			var parts := ip.split(".")
			if parts.size() == 4:
				var bcast := "%s.%s.%s.255" % [parts[0], parts[1], parts[2]]
				if not targets.has(bcast):
					targets.append(bcast)
	return targets

func _get_local_focus_pos() -> Vector3:
	if multiplayer.has_multiplayer_peer():
		var my_p := players_node.get_node_or_null(str(multiplayer.get_unique_id())) as Node3D
		if my_p:
			return my_p.global_position
	return Vector3.ZERO

func _process(delta: float) -> void:
	if fps_label:
		fps_ui_timer += delta
		if fps_ui_timer >= 0.25:
			fps_ui_timer = 0.0
			fps_label.text = "FPS: %d" % Engine.get_frames_per_second()

	if selected_map_id == MapType.SHANGHAI and shanghai_map and shanghai_map.active:
		shanghai_map.update_visuals(_get_local_focus_pos(), map_time)
		if multiplayer.has_multiplayer_peer() and multiplayer.is_server():
			map_time_sync_timer += delta
			if map_time_sync_timer >= 3.0:
				map_time_sync_timer = 0.0
				_sync_map_time.rpc(map_time)

	if is_hosting and udp_broadcaster:
		broadcast_timer += delta
		if broadcast_timer >= 1.0:
			broadcast_timer = 0.0
			var pkt := "STICKMAN_LAN_HOST".to_utf8_buffer()
			for addr in _get_broadcast_targets():
				udp_broadcaster.set_dest_address(addr, BROADCAST_PORT)
				udp_broadcaster.put_packet(pkt)

	if menu_ui.visible and udp_listener and udp_listener.get_available_packet_count() > 0:
		var msg := udp_listener.get_packet().get_string_from_utf8()
		var sender_ip := udp_listener.get_packet_ip()
		if msg == "STICKMAN_LAN_HOST" and sender_ip != "":
			found_room_ip = sender_ip
			found_room_btn.text = "Vào phòng tìm thấy (%s)" % found_room_ip
			found_room_btn.visible = true

func _physics_process(delta: float) -> void:
	if selected_map_id == MapType.SHANGHAI and shanghai_map and shanghai_map.active:
		map_time += delta
		var my_p: Node3D = null
		if multiplayer.has_multiplayer_peer():
			my_p = players_node.get_node_or_null(str(multiplayer.get_unique_id())) as Node3D
		var focus := my_p.global_position if my_p else Vector3.ZERO
		shanghai_map.step_physics(focus, delta, map_time, my_p, players_node.get_children())

func _unhandled_input(event: InputEvent) -> void:
	if not menu_ui.visible and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_M:
			_on_toggle_mic()

func _apply_grid_world() -> void:
	if shanghai_map:
		shanghai_map.deactivate()

	var world_env := get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env:
		var env := world_env.environment
		if env == null:
			env = Environment.new()
			world_env.environment = env

		var sky_sh := Shader.new()
		sky_sh.code = """
shader_type sky;
void sky() {
	float t = clamp(EYEDIR.y * 2.5, 0.0, 1.0);
	COLOR = mix(vec3(0.72, 0.88, 1.0), vec3(0.20, 0.55, 0.95), t);
}
"""
		var sky_mat := ShaderMaterial.new()
		sky_mat.shader = sky_sh
		var sky := Sky.new()
		sky.sky_material = sky_mat
		env.background_mode = Environment.BG_SKY
		env.sky = sky
		env.fog_enabled = false
		env.glow_enabled = false

	var dir_light := get_node_or_null("DirectionalLight3D") as DirectionalLight3D
	if dir_light:
		dir_light.shadow_enabled = false
		dir_light.light_color = Color.WHITE
		dir_light.light_energy = 1.0

	var floor_mesh := get_node_or_null("Floor/MeshInstance3D") as MeshInstance3D
	if floor_mesh and floor_mesh.mesh is BoxMesh:
		(floor_mesh.mesh as BoxMesh).size = Vector3(600.0, 0.5, 600.0)
		var floor_sh := Shader.new()
		floor_sh.code = """
shader_type spatial;
render_mode unshaded;
varying vec3 world_pos;
void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 cell = abs(fract(world_pos.xz * 0.25 - 0.5) - 0.5);
	float line = min(cell.x, cell.y);
	float grid = 1.0 - smoothstep(0.012, 0.04, line);
	float fade = clamp(length(world_pos.xz) / 95.0, 0.0, 1.0);
	vec3 base_col = mix(vec3(0.85, 0.88, 0.91), vec3(0.73, 0.77, 0.82), grid * 0.7);
	ALBEDO = mix(base_col, vec3(0.72, 0.88, 1.0), fade * fade);
}
"""
		var fmat := ShaderMaterial.new()
		fmat.shader = floor_sh
		floor_mesh.material_override = fmat

	var floor_col := get_node_or_null("Floor/CollisionShape3D") as CollisionShape3D
	if floor_col and floor_col.shape is BoxShape3D:
		(floor_col.shape as BoxShape3D).size = Vector3(600.0, 0.5, 600.0)

func is_shanghai_map() -> bool:
	return selected_map_id == MapType.SHANGHAI

func force_update_map_around(world_pos: Vector3) -> void:
	if selected_map_id == MapType.SHANGHAI and shanghai_map and shanghai_map.active:
		shanghai_map.force_update_at(world_pos)

func get_safe_spawn_position(exclude_node: Node3D = null) -> Vector3:
	if selected_map_id == MapType.GRID:
		return Vector3(randf_range(-12.0, 12.0), 2.5, randf_range(-12.0, 12.0))

	var alive_positions: Array[Vector3] = []
	for p in players_node.get_children():
		if p is CharacterBody3D and p != exclude_node and p.global_position.y > 0.0:
			alive_positions.append(p.global_position)

	var anchor := Vector3.ZERO
	if alive_positions.size() > 0:
		anchor = alive_positions[randi() % alive_positions.size()]

	if shanghai_map:
		return shanghai_map.get_safe_spawn_near(anchor)
	return Vector3(0.0, 2.5, 0.0)

func _setup_hud() -> void:
	var hud := CanvasLayer.new()
	hud.name = "GameHUD"
	add_child(hud)

	touch_hud = TOUCH_HUD_SCRIPT.new()
	touch_hud.name = "TouchHUD"
	touch_hud.visible = false
	hud.add_child(touch_hud)

	score_panel = PanelContainer.new()
	score_panel.position = Vector2(12, 12)
	score_panel.visible = false
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.0, 0.0, 0.0, 0.35)
	sb.corner_radius_top_left = 8
	sb.corner_radius_top_right = 8
	sb.corner_radius_bottom_left = 8
	sb.corner_radius_bottom_right = 8
	sb.content_margin_left = 10
	sb.content_margin_right = 12
	sb.content_margin_top = 8
	sb.content_margin_bottom = 8
	score_panel.add_theme_stylebox_override("panel", sb)
	hud.add_child(score_panel)

	score_vbox = VBoxContainer.new()
	score_vbox.add_theme_constant_override("separation", 6)
	score_panel.add_child(score_vbox)

	fps_label = Label.new()
	fps_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	fps_label.offset_left = -80
	fps_label.offset_top = 8
	fps_label.offset_right = 80
	fps_label.offset_bottom = 32
	fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	fps_label.add_theme_font_size_override("font_size", 18)
	hud.add_child(fps_label)

	mic_btn = Button.new()
	mic_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	mic_btn.offset_left = -132
	mic_btn.offset_top = 96
	mic_btn.offset_right = -14
	mic_btn.offset_bottom = 134
	mic_btn.add_theme_font_size_override("font_size", 15)
	mic_btn.focus_mode = Control.FOCUS_NONE
	mic_btn.visible = false
	mic_btn.pressed.connect(_on_toggle_mic)
	hud.add_child(mic_btn)
	_refresh_mic_button()

	exit_menu_btn = Button.new()
	exit_menu_btn.text = "Thoát Menu"
	exit_menu_btn.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	exit_menu_btn.offset_left = -132
	exit_menu_btn.offset_top = 142
	exit_menu_btn.offset_right = -14
	exit_menu_btn.offset_bottom = 180
	exit_menu_btn.add_theme_font_size_override("font_size", 15)
	exit_menu_btn.focus_mode = Control.FOCUS_NONE
	exit_menu_btn.visible = false
	var ex_sb := StyleBoxFlat.new()
	ex_sb.bg_color = Color(0.55, 0.14, 0.16, 0.80)
	ex_sb.corner_radius_top_left = 6
	ex_sb.corner_radius_top_right = 6
	ex_sb.corner_radius_bottom_left = 6
	ex_sb.corner_radius_bottom_right = 6
	var ex_hover := ex_sb.duplicate() as StyleBoxFlat
	ex_hover.bg_color = Color(0.72, 0.18, 0.20, 0.92)
	exit_menu_btn.add_theme_stylebox_override("normal", ex_sb)
	exit_menu_btn.add_theme_stylebox_override("hover", ex_hover)
	exit_menu_btn.add_theme_stylebox_override("pressed", ex_hover)
	exit_menu_btn.pressed.connect(_on_exit_menu_pressed)
	hud.add_child(exit_menu_btn)

	invite_panel = PanelContainer.new()
	invite_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	invite_panel.offset_left = -175
	invite_panel.offset_top = 38
	invite_panel.offset_right = 175
	invite_panel.offset_bottom = 130
	invite_panel.visible = false
	hud.add_child(invite_panel)

	var iv_box := VBoxContainer.new()
	iv_box.alignment = BoxContainer.ALIGNMENT_CENTER
	iv_box.add_theme_constant_override("separation", 8)
	invite_panel.add_child(iv_box)

	invite_label = Label.new()
	invite_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	invite_label.add_theme_font_size_override("font_size", 18)
	iv_box.add_child(invite_label)

	var iv_btns := HBoxContainer.new()
	iv_btns.alignment = BoxContainer.ALIGNMENT_CENTER
	iv_btns.add_theme_constant_override("separation", 14)
	iv_box.add_child(iv_btns)

	var acc_btn := Button.new()
	acc_btn.text = "Đồng ý"
	acc_btn.custom_minimum_size = Vector2(110, 38)
	acc_btn.pressed.connect(_on_accept_ally)
	iv_btns.add_child(acc_btn)

	var dec_btn := Button.new()
	dec_btn.text = "Từ chối"
	dec_btn.custom_minimum_size = Vector2(110, 38)
	dec_btn.pressed.connect(func(): invite_panel.visible = false)
	iv_btns.add_child(dec_btn)

	win_panel = PanelContainer.new()
	win_panel.set_anchors_preset(Control.PRESET_CENTER)
	win_panel.custom_minimum_size = Vector2(440, 180)
	win_panel.offset_left = -220
	win_panel.offset_top = -90
	win_panel.offset_right = 220
	win_panel.offset_bottom = 90
	win_panel.visible = false
	hud.add_child(win_panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 16)
	win_panel.add_child(vbox)

	win_label = Label.new()
	win_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	win_label.add_theme_font_size_override("font_size", 24)
	vbox.add_child(win_label)

	restart_btn = Button.new()
	restart_btn.text = "Chơi ván mới"
	restart_btn.custom_minimum_size.y = 54
	restart_btn.add_theme_font_size_override("font_size", 22)
	restart_btn.pressed.connect(_on_restart_pressed)
	vbox.add_child(restart_btn)

	touch_hud.blocked_controls.assign([score_panel, invite_panel, win_panel, mic_btn, exit_menu_btn])

func _on_toggle_mic() -> void:
	if not ProjectSettings.get_setting("audio/driver/enable_input", false):
		push_error("LỖI MIC: Chưa bật audio/driver/enable_input trong Project Settings!")
		return
	if OS.has_feature("android") and not mic_enabled:
		if not OS.get_granted_permissions().has("android.permission.RECORD_AUDIO"):
			OS.request_permission("android.permission.RECORD_AUDIO")
			return
	mic_enabled = not mic_enabled
	if multiplayer.has_multiplayer_peer():
		var my_p := players_node.get_node_or_null(str(multiplayer.get_unique_id()))
		if my_p and my_p.has_method("set_mic_enabled"):
			my_p.set_mic_enabled(mic_enabled)
			mic_enabled = my_p.mic_enabled
	_refresh_mic_button()

func _refresh_mic_button() -> void:
	if not mic_btn:
		return
	var sb := StyleBoxFlat.new()
	sb.corner_radius_top_left = 6
	sb.corner_radius_top_right = 6
	sb.corner_radius_bottom_left = 6
	sb.corner_radius_bottom_right = 6
	if mic_enabled:
		mic_btn.text = "Mic: BẬT [M]"
		sb.bg_color = Color(0.14, 0.65, 0.28, 0.85)
	else:
		mic_btn.text = "Mic: TẮT [M]"
		sb.bg_color = Color(0.18, 0.18, 0.22, 0.72)
	mic_btn.add_theme_stylebox_override("normal", sb)
	mic_btn.add_theme_stylebox_override("hover", sb)
	mic_btn.add_theme_stylebox_override("pressed", sb)

func _get_color_name_by_idx(idx: int) -> String:
	return COLOR_NAMES[clampi(idx, 0, COLOR_NAMES.size() - 1)]

func get_player_display_name(pid: int) -> String:
	if nicknames.has(pid) and str(nicknames[pid]) != "":
		return str(nicknames[pid])
	var c_idx: int = int(player_colors.get(pid, 0))
	return _get_color_name_by_idx(c_idx)

func are_allies(id1: int, id2: int) -> bool:
	if id1 == id2:
		return true
	var t1: int = int(teams.get(id1, id1))
	var t2: int = int(teams.get(id2, id2))
	return t1 == t2

func _get_team_score(team_id: int) -> int:
	var total := 0
	for pid in scores.keys():
		if int(teams.get(pid, pid)) == team_id:
			total += int(scores[pid])
	return total

func _rebuild_scoreboard() -> void:
	for child in score_vbox.get_children():
		child.queue_free()

	var header := Label.new()
	header.text = "MỤC TIÊU: %d ĐIỂM" % WIN_SCORE
	header.add_theme_font_size_override("font_size", 18)
	score_vbox.add_child(header)

	var my_id := multiplayer.get_unique_id()
	var my_team: int = int(teams.get(my_id, my_id))
	var am_server := multiplayer.is_server()

	for pid in scores.keys():
		var ipid := int(pid)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		score_vbox.add_child(row)

		var p_team: int = int(teams.get(ipid, ipid))
		if ipid != my_id:
			var btn := Button.new()
			btn.custom_minimum_size = Vector2(72, 32)
			btn.add_theme_font_size_override("font_size", 14)
			btn.focus_mode = Control.FOCUS_NONE
			if p_team == my_team:
				btn.text = "Hủy LM"
				btn.pressed.connect(func(): _leave_alliance.rpc_id(1))
			else:
				btn.text = "+ LM"
				btn.pressed.connect(func(): _send_ally_invite.rpc_id(1, ipid))
			row.add_child(btn)

			if am_server:
				var kbtn := Button.new()
				kbtn.text = "Kick"
				kbtn.custom_minimum_size = Vector2(54, 32)
				kbtn.add_theme_font_size_override("font_size", 14)
				kbtn.focus_mode = Control.FOCUS_NONE
				var ksb := StyleBoxFlat.new()
				ksb.bg_color = Color(0.75, 0.16, 0.18, 0.85)
				ksb.corner_radius_top_left = 4
				ksb.corner_radius_top_right = 4
				ksb.corner_radius_bottom_left = 4
				ksb.corner_radius_bottom_right = 4
				kbtn.add_theme_stylebox_override("normal", ksb)
				kbtn.add_theme_stylebox_override("hover", ksb)
				kbtn.add_theme_stylebox_override("pressed", ksb)
				kbtn.pressed.connect(func(): _kick_player(ipid))
				row.add_child(kbtn)

		var lbl := Label.new()
		lbl.add_theme_font_size_override("font_size", 18)
		var pname := get_player_display_name(ipid)
		var tags := ""
		if ipid == my_id:
			tags += " (Bạn)"
		elif p_team == my_team:
			tags += " [ĐM]"
			lbl.add_theme_color_override("font_color", Color(0.45, 1.0, 0.55))

		var team_cnt := 0
		for k in teams.keys():
			if int(teams[k]) == p_team:
				team_cnt += 1
		var team_str := " (Team: %d)" % _get_team_score(p_team) if team_cnt > 1 else ""
		lbl.text = "%s%s: %d%s" % [pname, tags, int(scores[pid]), team_str]
		row.add_child(lbl)

func _kick_player(target_id: int) -> void:
	if not multiplayer.is_server() or target_id <= 1:
		return
	if multiplayer.get_peers().has(target_id):
		_notify_kicked.rpc_id(target_id)
		await get_tree().create_timer(0.10).timeout
		if multiplayer.multiplayer_peer and multiplayer.get_peers().has(target_id):
			multiplayer.multiplayer_peer.disconnect_peer(target_id)
	_despawn_player(target_id)

@rpc("authority", "reliable")
func _notify_kicked() -> void:
	_return_to_menu("Bạn đã bị chủ phòng Kick khỏi trận!")

func _on_exit_menu_pressed() -> void:
	if udp_broadcaster:
		udp_broadcaster.close()
		udp_broadcaster = null
	if multiplayer.has_multiplayer_peer() and multiplayer.multiplayer_peer:
		multiplayer.multiplayer_peer.close()
	_return_to_menu()

func _return_to_menu(msg: String = "") -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	AudioServer.set_input_device_active(false)
	mic_enabled = false
	_refresh_mic_button()
	mic_btn.visible = false
	exit_menu_btn.visible = false
	score_panel.visible = false
	invite_panel.visible = false
	win_panel.visible = false
	touch_hud.visible = false
	is_hosting = false
	match_over = false
	map_initialized = false

	for c in players_node.get_children():
		c.queue_free()
	scores.clear()
	nicknames.clear()
	teams.clear()
	player_colors.clear()
	player_hats.clear()

	_apply_grid_world()
	selected_map_id = MapType.GRID
	_select_map(MapType.GRID)
	multiplayer.multiplayer_peer = null
	_setup_lan_listener()
	menu_ui.show()
	if menu_status_label:
		menu_status_label.text = msg
		menu_status_label.visible = (msg != "")

func _on_host_pressed() -> void:
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(PORT, 32)
	if err != OK:
		push_error("Không thể tạo phòng: ", err)
		return

	multiplayer.multiplayer_peer = peer
	if not multiplayer.peer_connected.is_connected(_spawn_player):
		multiplayer.peer_connected.connect(_spawn_player)
	if not multiplayer.peer_disconnected.is_connected(_despawn_player):
		multiplayer.peer_disconnected.connect(_despawn_player)

	if udp_listener:
		udp_listener.close()
		udp_listener = null
	udp_broadcaster = PacketPeerUDP.new()
	udp_broadcaster.set_broadcast_enabled(true)
	is_hosting = true

	randomize()
	map_seed = randi()
	map_time = 0.0
	_sync_map_config(selected_map_id, map_seed, map_time)

	var my_nick := name_input.text.strip_edges()
	player_colors[1] = selected_color_idx
	player_hats[1] = selected_hat_idx
	nicknames[1] = my_nick if my_nick != "" else _get_color_name_by_idx(selected_color_idx)

	if menu_status_label:
		menu_status_label.visible = false
	menu_ui.hide()
	score_panel.visible = true
	mic_btn.visible = true
	exit_menu_btn.visible = true
	touch_hud.visible = OS.has_feature("android") or OS.has_feature("ios")
	_spawn_player(1)

func _on_found_room_pressed() -> void:
	ip_input.text = found_room_ip
	_on_join_pressed()

func _on_join_pressed() -> void:
	var peer := ENetMultiplayerPeer.new()
	var ip := ip_input.text.strip_edges()
	var err := peer.create_client(ip, PORT)
	if err != OK:
		push_error("Không thể kết nối: ", err)
		return

	multiplayer.multiplayer_peer = peer
	if not multiplayer.connected_to_server.is_connected(_on_connected_to_server):
		multiplayer.connected_to_server.connect(_on_connected_to_server)
	if not multiplayer.connection_failed.is_connected(_on_connection_failed):
		multiplayer.connection_failed.connect(_on_connection_failed)
	if not multiplayer.server_disconnected.is_connected(_on_server_disconnected):
		multiplayer.server_disconnected.connect(_on_server_disconnected)

func _on_connected_to_server() -> void:
	print("Đã kết nối tới Host thành công!")
	if udp_listener:
		udp_listener.close()
		udp_listener = null
	register_player_info.rpc_id(1, name_input.text.strip_edges(), selected_color_idx, selected_hat_idx)
	if menu_status_label:
		menu_status_label.visible = false
	menu_ui.hide()
	score_panel.visible = true
	mic_btn.visible = true
	exit_menu_btn.visible = true
	touch_hud.visible = OS.has_feature("android") or OS.has_feature("ios")

func _on_connection_failed() -> void:
	print("Kết nối thất bại! Chưa tìm thấy Host.")
	if menu_status_label:
		menu_status_label.text = "Kết nối thất bại! Chưa tìm thấy Host."
		menu_status_label.visible = true

func _on_server_disconnected() -> void:
	if menu_ui.visible:
		return
	_return_to_menu("Đã rời phòng / mất kết nối tới Host.")

@rpc("authority", "call_local", "reliable")
func _sync_map_config(new_map_id: int, new_seed: int, new_time: float) -> void:
	var changed := (not map_initialized) or (selected_map_id != new_map_id) or (map_seed != new_seed)
	map_initialized = true
	selected_map_id = new_map_id
	map_seed = new_seed
	map_time = new_time

	if changed:
		if selected_map_id == MapType.SHANGHAI:
			shanghai_map.activate(map_seed)
			shanghai_map.force_update_at(_get_local_focus_pos())
		else:
			_apply_grid_world()

@rpc("authority", "unreliable")
func _sync_map_time(server_time: float) -> void:
	if absf(map_time - server_time) > 0.15:
		map_time = server_time

@rpc("any_peer", "reliable")
func register_player_info(nick: String, col_idx: int, hat_idx: int = 0) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender == 0:
		sender = 1
	var clean := nick.strip_edges()
	player_colors[sender] = col_idx
	player_hats[sender] = hat_idx
	nicknames[sender] = clean if clean != "" else _get_color_name_by_idx(col_idx)
	if sender != 1:
		_sync_map_config.rpc_id(sender, selected_map_id, map_seed, map_time)
	_sync_all_meta.rpc(nicknames, teams, scores, player_colors, player_hats)

	var spawned_p := players_node.get_node_or_null(str(sender))
	if spawned_p and spawned_p.has_method("set_player_color_idx"):
		spawned_p.set_player_color_idx.rpc(col_idx)
	if spawned_p and spawned_p.has_method("set_player_hat_idx"):
		spawned_p.set_player_hat_idx.rpc(hat_idx)

func _spawn_player(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	if peer_id != 1:
		_sync_map_config.rpc_id(peer_id, selected_map_id, map_seed, map_time)

	var player := STICKMAN_SCENE.instantiate()
	player.name = str(peer_id)
	player.position = get_safe_spawn_position(player)
	players_node.add_child(player, true)

	if not player_colors.has(peer_id):
		player_colors[peer_id] = 0
	if not player_hats.has(peer_id):
		player_hats[peer_id] = 0
	if not nicknames.has(peer_id):
		nicknames[peer_id] = _get_color_name_by_idx(player_colors[peer_id])
	teams[peer_id] = peer_id
	scores[peer_id] = 0
	_sync_all_meta.rpc(nicknames, teams, scores, player_colors, player_hats)

func _despawn_player(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var player := players_node.get_node_or_null(str(peer_id))
	if player:
		player.queue_free()
	scores.erase(peer_id)
	nicknames.erase(peer_id)
	teams.erase(peer_id)
	player_colors.erase(peer_id)
	player_hats.erase(peer_id)
	_sync_all_meta.rpc(nicknames, teams, scores, player_colors, player_hats)

@rpc("any_peer", "call_local", "reliable")
func _send_ally_invite(target_id: int) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender == 0:
		sender = 1
	if sender == target_id or not scores.has(target_id):
		return
	_receive_ally_invite.rpc_id(target_id, sender)

@rpc("authority", "call_local", "reliable")
func _receive_ally_invite(inviter_id: int) -> void:
	pending_inviter_id = inviter_id
	invite_label.text = "🤝 %s mời bạn Liên Minh!" % get_player_display_name(inviter_id)
	invite_panel.visible = true

func _on_accept_ally() -> void:
	invite_panel.visible = false
	if pending_inviter_id > 0:
		_accept_ally_on_server.rpc_id(1, pending_inviter_id)
		pending_inviter_id = 0

@rpc("any_peer", "call_local", "reliable")
func _accept_ally_on_server(inviter_id: int) -> void:
	if not multiplayer.is_server():
		return
	var accepter_id := multiplayer.get_remote_sender_id()
	if accepter_id == 0:
		accepter_id = 1
	if not scores.has(inviter_id) or not scores.has(accepter_id):
		return

	var target_team: int = int(teams.get(inviter_id, inviter_id))
	var old_team: int = int(teams.get(accepter_id, accepter_id))
	for pid in teams.keys():
		if int(teams[pid]) == old_team:
			teams[pid] = target_team
	_sync_all_meta.rpc(nicknames, teams, scores, player_colors, player_hats)

@rpc("any_peer", "call_local", "reliable")
func _leave_alliance() -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender == 0:
		sender = 1
	teams[sender] = sender
	_sync_all_meta.rpc(nicknames, teams, scores, player_colors, player_hats)

@rpc("authority", "call_local", "reliable")
func _sync_all_meta(new_nicks: Dictionary, new_teams: Dictionary, new_scores: Dictionary, new_colors: Dictionary, new_hats: Dictionary = {}) -> void:
	nicknames = new_nicks
	teams = new_teams
	scores = new_scores
	player_colors = new_colors
	player_hats = new_hats
	_rebuild_scoreboard()
	for pid in player_colors.keys():
		var p_node := players_node.get_node_or_null(str(pid))
		if p_node and p_node.has_method("set_player_color_idx"):
			p_node.set_player_color_idx(int(player_colors[pid]))
		if p_node and p_node.has_method("set_player_hat_idx"):
			p_node.set_player_hat_idx(int(player_hats.get(pid, 0)))

@rpc("any_peer", "call_local", "reliable")
func register_kill(killer_id: int, victim_id: int, fell_in_water: bool = false) -> void:
	if not multiplayer.is_server() or match_over:
		return
	var changed := false
	if fell_in_water and scores.has(victim_id):
		scores[victim_id] = int(scores[victim_id]) - 1
		changed = true
	if killer_id > 0 and killer_id != victim_id and scores.has(killer_id) and not are_allies(killer_id, victim_id):
		scores[killer_id] = int(scores[killer_id]) + 1
		changed = true
	if changed:
		_sync_all_meta.rpc(nicknames, teams, scores, player_colors, player_hats)
		if killer_id > 0 and not are_allies(killer_id, victim_id):
			var win_team: int = int(teams.get(killer_id, killer_id))
			if _get_team_score(win_team) >= WIN_SCORE:
				match_over = true
				_announce_winner.rpc(win_team)

@rpc("authority", "call_local", "reliable")
func _announce_winner(win_team: int) -> void:
	var winners: PackedStringArray = []
	for pid in scores.keys():
		if int(teams.get(pid, pid)) == win_team:
			winners.append(get_player_display_name(int(pid)))
	if winners.size() > 1:
		win_label.text = "🏆 LIÊN MINH %s THẮNG!" % " & ".join(winners).to_upper()
	else:
		win_label.text = "🏆 %s CHIẾN THẮNG!" % winners[0].to_upper()
	win_panel.visible = true
	restart_btn.visible = multiplayer.is_server()

func _on_restart_pressed() -> void:
	if not multiplayer.is_server():
		return
	match_over = false
	for pid in scores.keys():
		scores[pid] = 0
		teams[pid] = int(pid)
	if selected_map_id == MapType.SHANGHAI:
		map_seed = randi()
		map_time = 0.0
		_sync_map_config.rpc(selected_map_id, map_seed, map_time)
	_sync_all_meta.rpc(nicknames, teams, scores, player_colors, player_hats)
	_hide_win_panel.rpc()
	for p in players_node.get_children():
		if p.has_method("reset_for_new_match"):
			p.reset_for_new_match.rpc()

@rpc("authority", "call_local", "reliable")
func _hide_win_panel() -> void:
	win_panel.visible = false
	invite_panel.visible = false
