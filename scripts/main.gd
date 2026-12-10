extends Node3D

const PORT: int = 7777
const BROADCAST_PORT: int = 7778
const WIN_SCORE: int = 10
const STICKMAN_SCENE: PackedScene = preload("res://scenes/stickman.tscn")
const TOUCH_HUD_SCRIPT := preload("res://scripts/touch_hud.gd")

@onready var menu_ui: CanvasLayer = $MenuUI
@onready var ip_input: LineEdit = $MenuUI/VBoxContainer/IPInput
@onready var players_node: Node3D = $Players

var scores: Dictionary = {}
var nicknames: Dictionary = {}
var match_over: bool = false

var name_input: LineEdit
var score_label: Label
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

func _ready() -> void:
	_setup_world()
	_setup_menu_mobile()
	_setup_hud()
	_setup_lan_listener()
	$MenuUI/VBoxContainer/HostButton.pressed.connect(_on_host_pressed)
	$MenuUI/VBoxContainer/JoinButton.pressed.connect(_on_join_pressed)

func _setup_menu_mobile() -> void:
	var vbox := $MenuUI/VBoxContainer as VBoxContainer
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.custom_minimum_size = Vector2(440, 0)
	vbox.offset_left = -220
	vbox.offset_top = -200
	vbox.offset_right = 220
	vbox.offset_bottom = 200
	vbox.add_theme_constant_override("separation", 12)

	name_input = LineEdit.new()
	name_input.placeholder_text = "Nhập Nickname (trống = tên màu)"
	name_input.max_length = 16
	vbox.add_child(name_input)
	vbox.move_child(name_input, 0)

	for child in vbox.get_children():
		if child is Control:
			child.custom_minimum_size.y = 56
			child.add_theme_font_size_override("font_size", 22)

	found_room_btn = Button.new()
	found_room_btn.custom_minimum_size.y = 58
	found_room_btn.add_theme_font_size_override("font_size", 20)
	found_room_btn.visible = false
	found_room_btn.pressed.connect(_on_found_room_pressed)
	vbox.add_child(found_room_btn)

func _setup_lan_listener() -> void:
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

func _process(delta: float) -> void:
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

func _setup_world() -> void:
	var world_env := get_node_or_null("WorldEnvironment") as WorldEnvironment
	if world_env:
		var env := world_env.environment
		if env == null:
			env = Environment.new()
			world_env.environment = env

		var sky_mat := ProceduralSkyMaterial.new()
		sky_mat.sky_top_color = Color(0.20, 0.55, 0.95)
		sky_mat.sky_horizon_color = Color(0.72, 0.88, 1.0)
		sky_mat.ground_bottom_color = Color(0.32, 0.36, 0.42)
		sky_mat.ground_horizon_color = Color(0.72, 0.88, 1.0)

		var sky := Sky.new()
		sky.sky_material = sky_mat
		env.background_mode = Environment.BG_SKY
		env.sky = sky

		env.fog_enabled = true
		env.fog_light_color = Color(0.72, 0.88, 1.0)
		env.fog_density = 0.006

	var floor_mesh := get_node_or_null("Floor/MeshInstance3D") as MeshInstance3D
	if floor_mesh and floor_mesh.mesh is BoxMesh:
		(floor_mesh.mesh as BoxMesh).size = Vector3(600.0, 0.5, 600.0)
		var img := Image.create_empty(2, 2, false, Image.FORMAT_RGB8)
		var c1 := Color(0.82, 0.85, 0.88)
		var c2 := Color(0.72, 0.76, 0.80)
		img.set_pixel(0, 0, c1)
		img.set_pixel(1, 1, c1)
		img.set_pixel(1, 0, c2)
		img.set_pixel(0, 1, c2)
		var tex := ImageTexture.create_from_image(img)

		var mat := StandardMaterial3D.new()
		mat.albedo_texture = tex
		mat.uv1_triplanar = true
		mat.uv1_scale = Vector3(0.25, 0.25, 0.25)
		mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		floor_mesh.material_override = mat

	var floor_col := get_node_or_null("Floor/CollisionShape3D") as CollisionShape3D
	if floor_col and floor_col.shape is BoxShape3D:
		(floor_col.shape as BoxShape3D).size = Vector3(600.0, 0.5, 600.0)

func _setup_hud() -> void:
	var hud := CanvasLayer.new()
	hud.name = "GameHUD"
	add_child(hud)

	touch_hud = TOUCH_HUD_SCRIPT.new()
	touch_hud.name = "TouchHUD"
	touch_hud.visible = false
	hud.add_child(touch_hud)

	score_label = Label.new()
	score_label.position = Vector2(20, 16)
	score_label.add_theme_font_size_override("font_size", 22)
	score_label.add_theme_color_override("font_outline_color", Color.BLACK)
	score_label.add_theme_constant_override("outline_size", 4)
	score_label.visible = false
	hud.add_child(score_label)

	win_panel = PanelContainer.new()
	win_panel.set_anchors_preset(Control.PRESET_CENTER)
	win_panel.custom_minimum_size = Vector2(400, 180)
	win_panel.offset_left = -200
	win_panel.offset_top = -90
	win_panel.offset_right = 200
	win_panel.offset_bottom = 90
	win_panel.visible = false
	hud.add_child(win_panel)

	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 16)
	win_panel.add_child(vbox)

	win_label = Label.new()
	win_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	win_label.add_theme_font_size_override("font_size", 26)
	vbox.add_child(win_label)

	restart_btn = Button.new()
	restart_btn.text = "Chơi ván mới"
	restart_btn.custom_minimum_size.y = 54
	restart_btn.add_theme_font_size_override("font_size", 22)
	restart_btn.pressed.connect(_on_restart_pressed)
	vbox.add_child(restart_btn)

func _get_default_name(pid: int) -> String:
	var color_names := ["Cyan", "Vàng", "Đỏ", "Xanh lá", "Tím", "Cam"]
	var idx: int = 0 if pid == 1 else (1 + (absi(pid) % (color_names.size() - 1)))
	return color_names[idx]

func get_player_display_name(pid: int) -> String:
	if nicknames.has(pid) and str(nicknames[pid]) != "":
		return str(nicknames[pid])
	return _get_default_name(pid)

func _on_host_pressed() -> void:
	var peer := ENetMultiplayerPeer.new()
	var err := peer.create_server(PORT, 32)
	if err != OK:
		push_error("Không thể tạo phòng: ", err)
		return

	multiplayer.multiplayer_peer = peer
	multiplayer.peer_connected.connect(_spawn_player)
	multiplayer.peer_disconnected.connect(_despawn_player)

	if udp_listener:
		udp_listener.close()
		udp_listener = null
	udp_broadcaster = PacketPeerUDP.new()
	udp_broadcaster.set_broadcast_enabled(true)
	is_hosting = true

	var my_nick := name_input.text.strip_edges()
	nicknames[1] = my_nick if my_nick != "" else _get_default_name(1)

	menu_ui.hide()
	score_label.visible = true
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
	multiplayer.connected_to_server.connect(func():
		print("Đã kết nối tới Host thành công!")
		if udp_listener:
			udp_listener.close()
			udp_listener = null
		register_nickname.rpc_id(1, name_input.text.strip_edges())
		menu_ui.hide()
		score_label.visible = true
		touch_hud.visible = OS.has_feature("android") or OS.has_feature("ios")
	)
	multiplayer.connection_failed.connect(func():
		print("Kết nối thất bại! Chưa tìm thấy Host.")
	)

@rpc("any_peer", "reliable")
func register_nickname(nick: String) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender == 0:
		sender = 1
	var clean := nick.strip_edges()
	nicknames[sender] = clean if clean != "" else _get_default_name(sender)
	_sync_nicknames.rpc(nicknames)
	_sync_scores.rpc(scores)

func _spawn_player(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var player := STICKMAN_SCENE.instantiate()
	player.name = str(peer_id)
	player.position = Vector3(randf_range(-12.0, 12.0), 2.5, randf_range(-12.0, 12.0))
	players_node.add_child(player, true)

	if not nicknames.has(peer_id):
		nicknames[peer_id] = _get_default_name(peer_id)
	scores[peer_id] = 0
	_sync_nicknames.rpc(nicknames)
	_sync_scores.rpc(scores)

func _despawn_player(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var player := players_node.get_node_or_null(str(peer_id))
	if player:
		player.queue_free()
	scores.erase(peer_id)
	nicknames.erase(peer_id)
	_sync_nicknames.rpc(nicknames)
	_sync_scores.rpc(scores)

@rpc("authority", "call_local", "reliable")
func _sync_nicknames(new_nicks: Dictionary) -> void:
	nicknames = new_nicks

@rpc("any_peer", "call_local", "reliable")
func register_kill(killer_id: int, victim_id: int) -> void:
	if not multiplayer.is_server() or match_over:
		return
	if killer_id > 0 and killer_id != victim_id and scores.has(killer_id):
		scores[killer_id] += 1
		_sync_scores.rpc(scores)
		if scores[killer_id] >= WIN_SCORE:
			match_over = true
			_announce_winner.rpc(killer_id)

@rpc("authority", "call_local", "reliable")
func _sync_scores(new_scores: Dictionary) -> void:
	scores = new_scores
	var lines: PackedStringArray = ["MỤC TIÊU: %d ĐIỂM" % WIN_SCORE]
	for pid in scores.keys():
		var pname := get_player_display_name(int(pid))
		var me_tag := " (Bạn)" if int(pid) == multiplayer.get_unique_id() else ""
		lines.append("• %s%s: %d" % [pname, me_tag, scores[pid]])
	score_label.text = "\n".join(lines)

@rpc("authority", "call_local", "reliable")
func _announce_winner(winner_id: int) -> void:
	var wname := get_player_display_name(winner_id)
	win_label.text = "🏆 %s CHIẾN THẮNG! (%d điểm)" % [wname.to_upper(), WIN_SCORE]
	win_panel.visible = true
	restart_btn.visible = multiplayer.is_server()

func _on_restart_pressed() -> void:
	if not multiplayer.is_server():
		return
	match_over = false
	for pid in scores.keys():
		scores[pid] = 0
	_sync_scores.rpc(scores)
	_hide_win_panel.rpc()
	for p in players_node.get_children():
		if p.has_method("reset_for_new_match"):
			p.reset_for_new_match.rpc()

@rpc("authority", "call_local", "reliable")
func _hide_win_panel() -> void:
	win_panel.visible = false
