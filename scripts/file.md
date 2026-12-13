# AI Context Bundle

- **Generated**: 2026-12-13 17:32:29
- **Total Files**: 6
- **Total Lines**: 2208
- **Estimated Tokens**: ~18710 (~74840 chars)

## Project Structure

```text
├── main.gd
├── main.gd.uid
├── player.gd
├── player.gd.uid
├── touch_hud.gd
├── touch_hud.gd.uid
```

## File: `main.gd`

```
extends Node3D

const PORT: int = 7777
const BROADCAST_PORT: int = 7778
const WIN_SCORE: int = 10
const STICKMAN_SCENE: PackedScene = preload("res://scenes/stickman.tscn")
const TOUCH_HUD_SCRIPT := preload("res://scripts/touch_hud.gd")

const COLOR_LIST: Array[Color] = [
	Color(0.0, 0.92, 1.0),  # 0: Cyan
	Color(1.0, 0.9, 0.1),   # 1: Vàng
	Color(1.0, 0.25, 0.35), # 2: Đỏ
	Color(0.3, 1.0, 0.4),   # 3: Xanh lá
	Color(0.85, 0.35, 1.0), # 4: Tím
	Color(1.0, 0.55, 0.1)   # 5: Cam
]

const COLOR_NAMES: Array[String] = ["Cyan", "Vàng", "Đỏ", "Xanh lá", "Tím", "Cam"]

@onready var menu_ui: CanvasLayer = $MenuUI
@onready var ip_input: LineEdit = $MenuUI/VBoxContainer/IPInput
@onready var players_node: Node3D = $Players

var scores: Dictionary = {}
var nicknames: Dictionary = {}
var player_colors: Dictionary = {}
var teams: Dictionary = {}
var match_over: bool = false

var selected_color_idx: int = 0
var color_btn_nodes: Array[Button] = []

var name_input: LineEdit
var score_panel: PanelContainer
var score_vbox: VBoxContainer
var fps_label: Label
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

func _ready() -> void:
	Engine.max_fps = 144
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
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
	vbox.offset_top = -220
	vbox.offset_right = 220
	vbox.offset_bottom = 220
	vbox.add_theme_constant_override("separation", 10)

	name_input = LineEdit.new()
	name_input.placeholder_text = "Nhập Nickname (trống = tên màu)"
	name_input.max_length = 16
	vbox.add_child(name_input)
	vbox.move_child(name_input, 0)

	# Bảng chọn màu trước khi vào trận
	var color_picker_box := VBoxContainer.new()
	color_picker_box.add_theme_constant_override("separation", 4)
	vbox.add_child(color_picker_box)
	vbox.move_child(color_picker_box, 1)

	var picker_label := Label.new()
	picker_label.text = "Chọn màu người que:"
	picker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	picker_label.add_theme_font_size_override("font_size", 16)
	color_picker_box.add_child(picker_label)

	var color_hbox := HBoxContainer.new()
	color_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	color_hbox.add_theme_constant_override("separation", 10)
	color_picker_box.add_child(color_hbox)

	color_btn_nodes.clear()
	for i in range(COLOR_LIST.size()):
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(46, 42)
		var _c := COLOR_LIST[i]
		btn.pressed.connect(func(): _select_color(i))
		color_hbox.add_child(btn)
		color_btn_nodes.append(btn)

	_select_color(0)

	for child in vbox.get_children():
		if child is Control and child != color_picker_box and child != name_input:
			child.custom_minimum_size.y = 52
			child.add_theme_font_size_override("font_size", 20)

	found_room_btn = Button.new()
	found_room_btn.custom_minimum_size.y = 54
	found_room_btn.add_theme_font_size_override("font_size", 18)
	found_room_btn.visible = false
	found_room_btn.pressed.connect(_on_found_room_pressed)
	vbox.add_child(found_room_btn)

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
	if fps_label:
		fps_label.text = "FPS: %d" % Engine.get_frames_per_second()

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
	fps_label.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	fps_label.offset_left = -130
	fps_label.offset_top = 12
	fps_label.offset_right = -14
	fps_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	fps_label.add_theme_font_size_override("font_size", 18)
	hud.add_child(fps_label)

	invite_panel = PanelContainer.new()
	invite_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	invite_panel.offset_left = -175
	invite_panel.offset_top = 14
	invite_panel.offset_right = 175
	invite_panel.offset_bottom = 106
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

	touch_hud.blocked_controls.assign([score_panel, invite_panel, win_panel])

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

	for pid in scores.keys():
		var ipid := int(pid)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		score_vbox.add_child(row)

		var p_team: int = int(teams.get(ipid, ipid))
		if ipid != my_id:
			var btn := Button.new()
			btn.custom_minimum_size = Vector2(74, 32)
			btn.add_theme_font_size_override("font_size", 14)
			if p_team == my_team:
				btn.text = "Hủy LM"
				btn.pressed.connect(func(): _leave_alliance.rpc_id(1))
			else:
				btn.text = "+ LM"
				btn.pressed.connect(func(): _send_ally_invite.rpc_id(1, ipid))
			row.add_child(btn)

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
	player_colors[1] = selected_color_idx
	nicknames[1] = my_nick if my_nick != "" else _get_color_name_by_idx(selected_color_idx)

	menu_ui.hide()
	score_panel.visible = true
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
		register_player_info.rpc_id(1, name_input.text.strip_edges(), selected_color_idx)
		menu_ui.hide()
		score_panel.visible = true
		touch_hud.visible = OS.has_feature("android") or OS.has_feature("ios")
	)
	multiplayer.connection_failed.connect(func():
		print("Kết nối thất bại! Chưa tìm thấy Host.")
	)

@rpc("any_peer", "reliable")
func register_player_info(nick: String, col_idx: int) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender == 0:
		sender = 1
	var clean := nick.strip_edges()
	player_colors[sender] = col_idx
	nicknames[sender] = clean if clean != "" else _get_color_name_by_idx(col_idx)
	_sync_all_meta.rpc(nicknames, teams, scores, player_colors)

	var spawned_p := players_node.get_node_or_null(str(sender))
	if spawned_p and spawned_p.has_method("set_player_color_idx"):
		spawned_p.set_player_color_idx.rpc(col_idx)

func _spawn_player(peer_id: int) -> void:
	if not multiplayer.is_server():
		return
	var player := STICKMAN_SCENE.instantiate()
	player.name = str(peer_id)
	player.position = Vector3(randf_range(-12.0, 12.0), 2.5, randf_range(-12.0, 12.0))
	players_node.add_child(player, true)

	if not player_colors.has(peer_id):
		player_colors[peer_id] = 0
	if not nicknames.has(peer_id):
		nicknames[peer_id] = _get_color_name_by_idx(player_colors[peer_id])
	teams[peer_id] = peer_id
	scores[peer_id] = 0
	_sync_all_meta.rpc(nicknames, teams, scores, player_colors)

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
	_sync_all_meta.rpc(nicknames, teams, scores, player_colors)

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
	_sync_all_meta.rpc(nicknames, teams, scores, player_colors)

@rpc("any_peer", "call_local", "reliable")
func _leave_alliance() -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender == 0:
		sender = 1
	teams[sender] = sender
	_sync_all_meta.rpc(nicknames, teams, scores, player_colors)

@rpc("authority", "call_local", "reliable")
func _sync_all_meta(new_nicks: Dictionary, new_teams: Dictionary, new_scores: Dictionary, new_colors: Dictionary) -> void:
	nicknames = new_nicks
	teams = new_teams
	scores = new_scores
	player_colors = new_colors
	_rebuild_scoreboard()
	for pid in player_colors.keys():
		var p_node := players_node.get_node_or_null(str(pid))
		if p_node and p_node.has_method("set_player_color_idx"):
			p_node.set_player_color_idx(int(player_colors[pid]))

@rpc("any_peer", "call_local", "reliable")
func register_kill(killer_id: int, victim_id: int) -> void:
	if not multiplayer.is_server() or match_over:
		return
	if killer_id > 0 and killer_id != victim_id and scores.has(killer_id) and not are_allies(killer_id, victim_id):
		scores[killer_id] += 1
		_sync_all_meta.rpc(nicknames, teams, scores, player_colors)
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
	_sync_all_meta.rpc(nicknames, teams, scores, player_colors)
	_hide_win_panel.rpc()
	for p in players_node.get_children():
		if p.has_method("reset_for_new_match"):
			p.reset_for_new_match.rpc()

@rpc("authority", "call_local", "reliable")
func _hide_win_panel() -> void:
	win_panel.visible = false
	invite_panel.visible = false
```

## File: `main.gd.uid`

```
uid://bi52y7el73xq8
```

## File: `player.gd`

```
extends CharacterBody3D

@export var speed: float = 6.8
@export var jump_velocity: float = 8.8
@export var hp: int = 100

enum Weapon { SWORD, HAMMER, SHIELD, CARD }
enum CardColor { RED, GREEN, PURPLE }

var gravity: float = 24.0
var mouse_sensitivity: float = 0.005

var weapon_id: int = Weapon.SWORD
var can_attack: bool = true
var attack_active_timer: float = 0.0
var attack_is_crit: bool = false
var dash_timer: float = 0.0
var is_blocking: bool = false
var status_text: String = ""
var status_timer: float = 0.0
var hit_targets: Array = []
var auto_attack_test: bool = false

var skill_cd: Dictionary = {
	Weapon.SWORD: 0.0,
	Weapon.HAMMER: 0.0,
	Weapon.SHIELD: 0.0,
}

var shield_flying: bool = false
var shield_state: int = 0
var shield_world_pos: Vector3 = Vector3.ZERO
var shield_dir: Vector3 = Vector3.FORWARD
var shield_traveled: float = 0.0
var shield_return_hits: Array = []

var card_color: int = CardColor.RED
var card_flying: bool = false
var card_respawn_timer: float = 0.0
var card_world_pos: Vector3 = Vector3.ZERO
var card_dir: Vector3 = Vector3.FORWARD
var card_traveled: float = 0.0

var bind_mode: int = 0
var bind_timer: float = 0.0
var bind_anchor: Vector3 = Vector3.ZERO

var last_attacker_id: int = 0
var last_hit_time_ms: int = 0

var sync_timer: float = 0.0
var net_pos: Vector3 = Vector3.ZERO
var net_rot_y: float = 0.0
var has_net_state: bool = false
var puppet_vel: Vector3 = Vector3.ZERO
var puppet_in_air: bool = false

var anim_time: float = 0.0
var prev_yaw: float = 0.0
var was_on_floor: bool = false
var punch_timer: float = 0.0
var smooth_vel: Vector3 = Vector3.ZERO
var slash_pending: bool = false

var sp_pitch := Vector2.ZERO
var sp_roll := Vector2.ZERO
var sp_yaw_twist := Vector2.ZERO
var sp_bob_y := Vector2.ZERO
var sp_head_x := Vector2.ZERO
var sp_head_z := Vector2.ZERO

var sp_arm_l_x := Vector2.ZERO
var sp_arm_l_z := Vector2(-0.28, 0.0)
var sp_elbow_l := Vector2(0.35, 0.0)

var sp_arm_r_x := Vector2.ZERO
var sp_arm_r_z := Vector2(0.28, 0.0)
var sp_elbow_r := Vector2(0.35, 0.0)

var sp_leg_l_x := Vector2.ZERO
var sp_knee_l := Vector2(-0.08, 0.0)
var sp_leg_r_x := Vector2.ZERO
var sp_knee_r := Vector2(-0.08, 0.0)

var weapon_holder: Node3D
var weapon_nodes: Array[Node3D] = []
var hand_card_meshes: Array[MeshInstance3D] = []
var fly_card_meshes: Array[MeshInstance3D] = []
var flying_shield_vis: Node3D
var flying_card_vis: Node3D
var tether_vis: MeshInstance3D
var blob_shadow: MeshInstance3D
var hp_bar_mat: ShaderMaterial
var sfx_player: AudioStreamPlayer
var sfx_bank: Dictionary = {}
var touch_hud: Control
var main_node: Node

var cached_display_name: String = ""
var cached_is_ally: bool = false
var name_cache_timer: float = 0.0

var current_body_color: Color = Color(0.0, 0.92, 1.0)

@onready var camera_pivot: Node3D = $CameraPivot
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D
@onready var hitbox: Area3D = $Hitbox
@onready var hp_label: Label3D = $HPLabel

@onready var visuals: Node3D = $Visuals
@onready var head_pivot: Node3D = $Visuals/HeadPivot
@onready var arm_left_pivot: Node3D = $Visuals/ArmLeftPivot
@onready var elbow_left_pivot: Node3D = $Visuals/ArmLeftPivot/ElbowLeftPivot
@onready var arm_right_pivot: Node3D = $Visuals/ArmRightPivot
@onready var elbow_right_pivot: Node3D = $Visuals/ArmRightPivot/ElbowRightPivot
@onready var leg_left_pivot: Node3D = $Visuals/LegLeftPivot
@onready var knee_left_pivot: Node3D = $Visuals/LegLeftPivot/KneeLeftPivot
@onready var leg_right_pivot: Node3D = $Visuals/LegRightPivot
@onready var knee_right_pivot: Node3D = $Visuals/LegRightPivot/KneeRightPivot

func _enter_tree() -> void:
	set_multiplayer_authority(name.to_int())

func _ready() -> void:
	camera.current = is_multiplayer_authority()
	if is_multiplayer_authority():
		position = Vector3(randf_range(-12.0, 12.0), 2.5, randf_range(-12.0, 12.0))
		card_color = randi() % 3

	net_pos = global_position
	net_rot_y = rotation.y
	prev_yaw = rotation.y
	_apply_stickman_style()
	if main_node and main_node.player_colors.has(name.to_int()):
		set_player_color_idx(int(main_node.player_colors[name.to_int()]))
	_build_weapons()
	_build_hp_bar()
	_build_sounds()
	_build_blob_shadow()
	_build_tether_vis()
	_update_weapon_visibility()

	touch_hud = get_node_or_null("/root/Main/GameHUD/TouchHUD")
	main_node = get_node_or_null("/root/Main")
	var spring := camera.get_parent() as SpringArm3D
	if spring:
		spring.add_excluded_object(get_rid())
		spring.collision_mask = 0

	# Chỉ có Client thật mới gọi RPC yêu cầu dữ liệu từ Host (tránh lỗi RPC on yourself trên Host)
	if not is_multiplayer_authority() and not multiplayer.is_server():
		_request_state_from_host.rpc_id(1)

func _make_cartoon_mat(col: Color, outline_size: float = 0.022) -> StandardMaterial3D:
	var outline := StandardMaterial3D.new()
	outline.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	outline.albedo_color = Color.BLACK
	outline.cull_mode = BaseMaterial3D.CULL_FRONT
	outline.grow = true
	outline.grow_amount = outline_size

	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = col
	mat.next_pass = outline
	return mat

func _apply_stickman_style() -> void:
	var colors := [
		Color(0.0, 0.92, 1.0),
		Color(1.0, 0.9, 0.1),
		Color(1.0, 0.25, 0.35),
		Color(0.3, 1.0, 0.4),
		Color(0.85, 0.35, 1.0),
		Color(1.0, 0.55, 0.1)
	]
	var id_num := name.to_int()
	var chosen_color: Color = colors[0] if id_num == 1 else colors[1 + (absi(id_num) % (colors.size() - 1))]
	var body_mat := _make_cartoon_mat(chosen_color, 0.025)

	for node in visuals.find_children("*", "MeshInstance3D", true, false):
		if node is MeshInstance3D:
			node.material_override = body_mat
			
@rpc("authority", "call_local", "reliable")
func set_player_color_idx(c_idx: int) -> void:
	var color_list: Array[Color] = [
		Color(0.0, 0.92, 1.0),
		Color(1.0, 0.9, 0.1),
		Color(1.0, 0.25, 0.35),
		Color(0.3, 1.0, 0.4),
		Color(0.85, 0.35, 1.0),
		Color(1.0, 0.55, 0.1)
	]
	var chosen_color := color_list[clampi(c_idx, 0, color_list.size() - 1)]
	current_body_color = chosen_color
	var body_mat := _make_cartoon_mat(chosen_color, 0.025)
	for node in visuals.find_children("*", "MeshInstance3D", true, false):
		if node is MeshInstance3D:
			if weapon_holder and weapon_holder.is_ancestor_of(node):
				continue
			node.material_override = body_mat

func _build_hp_bar() -> void:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, cull_disabled;
uniform float hp_ratio : hint_range(0.0, 1.0) = 1.0;
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	if (UV.x < 0.025 || UV.x > 0.975 || UV.y < 0.14 || UV.y > 0.86) {
		ALBEDO = vec3(0.0);
	} else {
		ALBEDO = (UV.x <= hp_ratio) ? vec3(0.12, 0.92, 0.25) : vec3(0.92, 0.15, 0.15);
	}
}
"""
	hp_bar_mat = ShaderMaterial.new()
	hp_bar_mat.shader = sh

	var bar := MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(1.15, 0.16)
	bar.mesh = qm
	bar.material_override = hp_bar_mat
	bar.position = Vector3(0.0, 1.32, 0.0)
	add_child(bar)

	hp_label.position.y = 1.54

func _build_sounds() -> void:
	sfx_player = AudioStreamPlayer.new()
	sfx_player.max_polyphony = 4
	sfx_player.volume_db = -8.0
	add_child(sfx_player)

	sfx_bank["swing"] = _make_wav(0.11, 420.0, 130.0, 0.25)
	sfx_bank["hit"] = _make_wav(0.14, 180.0, 45.0, 0.65)
	sfx_bank["parry"] = _make_wav(0.20, 1350.0, 1800.0, 0.15)
	sfx_bank["slam"] = _make_wav(0.30, 140.0, 32.0, 0.5)
	sfx_bank["jump"] = _make_wav(0.10, 260.0, 620.0, 0.0)

func _make_wav(dur: float, f_start: float, f_end: float, noise_mix: float) -> AudioStreamWAV:
	var rate := 22050
	var total := int(dur * rate)
	var data := PackedByteArray()
	data.resize(total * 2)
	var phase := 0.0
	for i in range(total):
		var t := float(i) / float(total)
		var freq := lerpf(f_start, f_end, t)
		phase += TAU * freq / float(rate)
		var env := (1.0 - t) * (1.0 - t)
		var s := sin(phase) * (1.0 - noise_mix) + randf_range(-1.0, 1.0) * noise_mix
		var sample := clampf(s * env * 0.7, -1.0, 1.0)
		data.encode_s16(i * 2, int(sample * 32767.0))

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav

func _play_sfx(key: String) -> void:
	if sfx_player and sfx_bank.has(key):
		sfx_player.stream = sfx_bank[key]
		sfx_player.play()

func _make_shield_disc() -> Node3D:
	var shield := Node3D.new()
	var outer := MeshInstance3D.new()
	var outer_mesh := CylinderMesh.new()
	outer_mesh.top_radius = 0.45
	outer_mesh.bottom_radius = 0.45
	outer_mesh.height = 0.05
	outer.mesh = outer_mesh
	outer.material_override = _make_cartoon_mat(Color(0.1, 0.4, 0.95), 0.02)
	shield.add_child(outer)

	var inner := MeshInstance3D.new()
	var inner_mesh := CylinderMesh.new()
	inner_mesh.top_radius = 0.26
	inner_mesh.bottom_radius = 0.26
	inner_mesh.height = 0.065
	inner.mesh = inner_mesh
	inner.material_override = _make_cartoon_mat(Color(0.95, 0.95, 0.98), 0.0)
	shield.add_child(inner)

	var core := MeshInstance3D.new()
	var core_mesh := CylinderMesh.new()
	core_mesh.top_radius = 0.13
	core_mesh.bottom_radius = 0.13
	core_mesh.height = 0.075
	core.mesh = core_mesh
	core.material_override = _make_cartoon_mat(Color(0.95, 0.2, 0.25), 0.0)
	shield.add_child(core)
	return shield

func _make_card_group(target_arr: Array[MeshInstance3D], scale_mult: float) -> Node3D:
	var grp := Node3D.new()
	var card_colors := [Color(0.95, 0.18, 0.22), Color(0.16, 0.92, 0.35), Color(0.75, 0.22, 0.98)]
	var box := BoxMesh.new()
	box.size = Vector3(0.24 * scale_mult, 0.022 * scale_mult, 0.34 * scale_mult)
	for c in card_colors:
		var m := MeshInstance3D.new()
		m.mesh = box
		m.material_override = _make_cartoon_mat(c, 0.014)
		grp.add_child(m)
		target_arr.append(m)
	return grp

func _build_weapons() -> void:
	weapon_holder = Node3D.new()
	weapon_holder.position = Vector3(0.0, -0.32, 0.0)
	weapon_holder.rotation.x = deg_to_rad(-40.0)
	elbow_right_pivot.add_child(weapon_holder)

	var sword := Node3D.new()
	var hilt := MeshInstance3D.new()
	var hilt_mesh := BoxMesh.new()
	hilt_mesh.size = Vector3(0.05, 0.05, 0.22)
	hilt.mesh = hilt_mesh
	hilt.material_override = _make_cartoon_mat(Color(0.45, 0.28, 0.15), 0.015)
	sword.add_child(hilt)

	var guard := MeshInstance3D.new()
	var guard_mesh := BoxMesh.new()
	guard_mesh.size = Vector3(0.24, 0.06, 0.05)
	guard.mesh = guard_mesh
	guard.position = Vector3(0, 0, -0.12)
	guard.material_override = _make_cartoon_mat(Color(0.95, 0.78, 0.2), 0.015)
	sword.add_child(guard)

	var blade := MeshInstance3D.new()
	var blade_mesh := BoxMesh.new()
	blade_mesh.size = Vector3(0.04, 0.10, 0.92)
	blade.mesh = blade_mesh
	blade.position = Vector3(0, 0, -0.60)
	blade.material_override = _make_cartoon_mat(Color(0.88, 0.95, 1.0), 0.018)
	sword.add_child(blade)
	weapon_holder.add_child(sword)
	weapon_nodes.append(sword)

	var hammer := Node3D.new()
	var handle := MeshInstance3D.new()
	var handle_mesh := BoxMesh.new()
	handle_mesh.size = Vector3(0.055, 0.055, 0.85)
	handle.mesh = handle_mesh
	handle.position = Vector3(0, 0, -0.40)
	handle.material_override = _make_cartoon_mat(Color(0.55, 0.32, 0.15), 0.015)
	hammer.add_child(handle)

	var head := MeshInstance3D.new()
	var head_mesh := BoxMesh.new()
	head_mesh.size = Vector3(0.36, 0.26, 0.24)
	head.mesh = head_mesh
	head.position = Vector3(0, 0, -0.82)
	head.material_override = _make_cartoon_mat(Color(0.55, 0.6, 0.68), 0.02)
	hammer.add_child(head)
	weapon_holder.add_child(hammer)
	weapon_nodes.append(hammer)

	var shield := _make_shield_disc()
	shield.position = Vector3(-0.08, 0.0, 0.0)
	weapon_holder.add_child(shield)
	weapon_nodes.append(shield)

	var card_hand := _make_card_group(hand_card_meshes, 1.0)
	card_hand.position = Vector3(0.0, 0.0, -0.15)
	weapon_holder.add_child(card_hand)
	weapon_nodes.append(card_hand)

	flying_shield_vis = _make_shield_disc()
	flying_shield_vis.top_level = true
	flying_shield_vis.visible = false
	add_child(flying_shield_vis)

	flying_card_vis = _make_card_group(fly_card_meshes, 1.35)
	flying_card_vis.top_level = true
	flying_card_vis.visible = false
	add_child(flying_card_vis)

func _build_blob_shadow() -> void:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never;
void fragment() {
	float d = distance(UV, vec2(0.5)) * 2.0;
	ALPHA = clamp(1.0 - smoothstep(0.15, 1.0, d), 0.0, 1.0) * 0.38;
	ALBEDO = vec3(0.0);
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	blob_shadow = MeshInstance3D.new()
	var qm := QuadMesh.new()
	qm.size = Vector2(1.15, 1.15)
	blob_shadow.mesh = qm
	blob_shadow.rotation.x = deg_to_rad(-90.0)
	blob_shadow.material_override = mat
	blob_shadow.top_level = true
	add_child(blob_shadow)

func _build_tether_vis() -> void:
	tether_vis = MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.04
	cm.bottom_radius = 0.04
	cm.height = 1.0
	tether_vis.mesh = cm
	tether_vis.material_override = _make_cartoon_mat(Color(0.16, 0.95, 0.35), 0.01)
	tether_vis.top_level = true
	tether_vis.visible = false
	add_child(tether_vis)

func _update_weapon_visibility() -> void:
	for i in range(weapon_nodes.size()):
		if i == Weapon.SHIELD:
			weapon_nodes[i].visible = (weapon_id == Weapon.SHIELD and not shield_flying)
		elif i == Weapon.CARD:
			weapon_nodes[i].visible = (weapon_id == Weapon.CARD and not card_flying and card_respawn_timer <= 0.0)
		else:
			weapon_nodes[i].visible = (i == weapon_id)

	# Cập nhật chính xác 100% màu lá bài trên tay và lúc bay
	for i in range(hand_card_meshes.size()):
		hand_card_meshes[i].visible = (weapon_id == Weapon.CARD and not card_flying and card_respawn_timer <= 0.0 and i == card_color)
	for i in range(fly_card_meshes.size()):
		fly_card_meshes[i].visible = (card_flying and i == card_color)

func _unhandled_input(event: InputEvent) -> void:
	if not is_multiplayer_authority():
		return
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_rotate_camera(event.relative)

	var is_mobile := OS.has_feature("android") or OS.has_feature("ios")
	if not is_mobile and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if weapon_id == Weapon.SHIELD or weapon_id == Weapon.CARD:
			_throw_projectile_to_screen(get_viewport().get_mouse_position())

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_1:
			_switch_weapon(Weapon.SWORD)
		elif event.keycode == KEY_2:
			_switch_weapon(Weapon.HAMMER)
		elif event.keycode == KEY_3:
			_switch_weapon(Weapon.SHIELD)
		elif event.keycode == KEY_4:
			_switch_weapon(Weapon.CARD)
		elif event.keycode == KEY_F:
			auto_attack_test = not auto_attack_test
			_show_status.rpc("AUTO ON" if auto_attack_test else "AUTO OFF")

func _switch_weapon(new_w: int) -> void:
	weapon_id = new_w
	is_blocking = false
	_update_weapon_visibility()

func _rotate_camera(relative: Vector2) -> void:
	rotate_y(-relative.x * mouse_sensitivity)
	camera_pivot.rotate_x(-relative.y * mouse_sensitivity)
	camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-55), deg_to_rad(15))

func _process(delta: float) -> void:
	if hp_bar_mat:
		hp_bar_mat.set_shader_parameter("hp_ratio", clampf(float(hp) / 100.0, 0.0, 1.0))

	for k in skill_cd.keys():
		skill_cd[k] = maxf(0.0, float(skill_cd[k]) - delta)

	if is_multiplayer_authority() and touch_hud:
		touch_hud.current_weapon = weapon_id
		touch_hud.skill_cooldown = float(skill_cd.get(weapon_id, 0.0))
		touch_hud.is_shield_blocking = is_blocking
		if touch_hud.camera_drag_delta != Vector2.ZERO:
			_rotate_camera(touch_hud.camera_drag_delta)
			touch_hud.camera_drag_delta = Vector2.ZERO

	name_cache_timer -= delta
	if name_cache_timer <= 0.0:
		name_cache_timer = 0.4
		if main_node and main_node.has_method("get_player_display_name"):
			cached_display_name = main_node.get_player_display_name(name.to_int())
		if not is_multiplayer_authority() and main_node and main_node.has_method("are_allies"):
			cached_is_ally = main_node.are_allies(name.to_int(), multiplayer.get_unique_id())
			hp_label.modulate = Color(0.45, 1.0, 0.55) if cached_is_ally else Color.WHITE

	var w_names := ["KIẾM", "BÚA", "KHIÊN", "LÁ BÀI"]
	if status_timer > 0.0:
		status_timer -= delta
		hp_label.text = status_text
	elif bind_mode == 1:
		hp_label.text = "%s [TRÓI CHÂN]" % cached_display_name
	elif bind_mode == 2:
		hp_label.text = "%s [TRÓI TAY]" % cached_display_name
	elif is_blocking:
		hp_label.text = "%s [THỦ KHIÊN]" % cached_display_name
	elif weapon_id == Weapon.CARD:
		var c_names := ["ĐỎ", "XANH", "TÍM"]
		hp_label.text = "%s [BÀI %s]" % [cached_display_name, c_names[card_color] if card_respawn_timer <= 0.0 else "..."]
	else:
		hp_label.text = "%s [%s]" % [cached_display_name, w_names[weapon_id]]

	if not is_multiplayer_authority() and has_net_state:
		global_position = global_position.lerp(net_pos, minf(1.0, 18.0 * delta))
		rotation.y = lerp_angle(rotation.y, net_rot_y, minf(1.0, 18.0 * delta))

	if shield_flying:
		flying_shield_vis.visible = true
		flying_shield_vis.global_position = shield_world_pos
		flying_shield_vis.rotate_y(20.0 * delta)
	elif flying_shield_vis.visible:
		flying_shield_vis.visible = false

	if card_flying:
		flying_card_vis.visible = true
		flying_card_vis.global_position = card_world_pos
		flying_card_vis.rotate_y(22.0 * delta)
	elif flying_card_vis.visible:
		flying_card_vis.visible = false

	if bind_mode > 0:
		_update_tether_visual()
	elif tether_vis and tether_vis.visible:
		tether_vis.visible = false

	if blob_shadow:
		blob_shadow.global_position = Vector3(global_position.x, 0.27, global_position.z)
		var h := maxf(0.0, global_position.y - 1.15)
		var sc := clampf(1.0 - h * 0.14, 0.35, 1.0)
		blob_shadow.scale = Vector3(sc, 1.0, sc)
		blob_shadow.visible = (global_position.y > 0.0)

	_animate_floppy_spring(delta)

func _update_tether_visual() -> void:
	if not tether_vis:
		return
	var start_pt := bind_anchor
	var end_pt := (global_position + Vector3(0.0, -0.55, 0.0)) if bind_mode == 1 else elbow_right_pivot.global_position
	var diff := end_pt - start_pt
	var dist := diff.length()
	if dist > 0.05:
		tether_vis.visible = true
		tether_vis.global_position = (start_pt + end_pt) * 0.5
		var dir := diff / dist
		var up := Vector3.FORWARD if absf(dir.y) > 0.95 else Vector3.UP
		tether_vis.look_at(end_pt, up)
		tether_vis.rotate_object_local(Vector3.RIGHT, deg_to_rad(90.0))
		tether_vis.scale = Vector3(1.0, dist, 1.0)
	else:
		tether_vis.visible = false

func _physics_process(delta: float) -> void:
	if not is_multiplayer_authority():
		return

	if global_position.y < -8.0:
		_die_and_respawn()
		return

	if bind_mode > 0:
		bind_timer -= delta
		if bind_timer <= 0.0:
			bind_mode = 0

	if card_respawn_timer > 0.0:
		card_respawn_timer -= delta
		if card_respawn_timer <= 0.0:
			card_color = randi() % 3
			_update_weapon_visibility()

	var on_floor := is_on_floor()
	if on_floor and not was_on_floor:
		_play_land_squash.rpc()
	was_on_floor = on_floor

	if not on_floor:
		velocity.y -= gravity * delta

	var touch_jump := false
	var touch_attack := false
	var touch_skill := false
	var touch_tap := false
	var tap_pos := Vector2.ZERO
	if touch_hud:
		if touch_hud.jump_just_pressed:
			touch_jump = true
			touch_hud.jump_just_pressed = false
		if touch_hud.attack_just_pressed:
			touch_attack = true
			touch_hud.attack_just_pressed = false
		if touch_hud.skill_just_pressed:
			touch_skill = true
			touch_hud.skill_just_pressed = false
		if touch_hud.screen_tap_just_pressed:
			touch_tap = true
			tap_pos = touch_hud.tap_screen_pos
			touch_hud.screen_tap_just_pressed = false
		if touch_hud.selected_weapon != -1:
			_switch_weapon(touch_hud.selected_weapon)
			touch_hud.selected_weapon = -1

	if (Input.is_key_pressed(KEY_SPACE) or touch_jump) and on_floor and bind_mode != 1:
		velocity.y = jump_velocity
		_play_sfx("jump")

	var input_dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_W): input_dir.y -= 1
	if Input.is_key_pressed(KEY_S): input_dir.y += 1
	if Input.is_key_pressed(KEY_A): input_dir.x -= 1
	if Input.is_key_pressed(KEY_D): input_dir.x += 1
	if touch_hud and touch_hud.move_vector.length() > 0.1:
		input_dir = touch_hud.move_vector
	else:
		input_dir = input_dir.normalized()

	dash_timer = maxf(0.0, dash_timer - delta)
	if dash_timer <= 0.0:
		var cur_speed := speed * (0.6 if is_blocking else 1.0)
		var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		if direction:
			velocity.x = move_toward(velocity.x, direction.x * cur_speed, cur_speed * 11.0 * delta)
			velocity.z = move_toward(velocity.z, direction.z * cur_speed, cur_speed * 11.0 * delta)
		else:
			velocity.x = move_toward(velocity.x, 0, cur_speed * 7.5 * delta)
			velocity.z = move_toward(velocity.z, 0, cur_speed * 7.5 * delta)

	move_and_slide()

	if bind_mode > 0:
		var flat_off := Vector2(global_position.x - bind_anchor.x, global_position.z - bind_anchor.z)
		if flat_off.length() > 1.0:
			var clamped := flat_off.normalized() * 1.0
			global_position.x = bind_anchor.x + clamped.x
			global_position.z = bind_anchor.z + clamped.y
			velocity.x = 0.0
			velocity.z = 0.0

	if shield_flying:
		_step_flying_shield(delta)
	if card_flying:
		_step_flying_card(delta)

	if attack_active_timer > 0.0:
		attack_active_timer -= delta
		_check_weapon_hit()

	if touch_tap and (weapon_id == Weapon.SHIELD or weapon_id == Weapon.CARD):
		_throw_projectile_to_screen(tap_pos)

	var is_mobile := OS.has_feature("android") or OS.has_feature("ios")
	var pc_mouse_atk := (not is_mobile) and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) and (weapon_id == Weapon.SWORD or weapon_id == Weapon.HAMMER)
	if (auto_attack_test or touch_attack or Input.is_key_pressed(KEY_J) or pc_mouse_atk) and can_attack:
		_attack()

	if (touch_skill or Input.is_key_pressed(KEY_K) or Input.is_key_pressed(KEY_E)):
		_use_skill()

	sync_timer += delta
	if sync_timer >= 0.033:
		sync_timer = 0.0
		var am_air := not on_floor
		var c_hid := card_respawn_timer > 0.0
		if multiplayer.is_server():
			for pid in multiplayer.get_peers():
				_apply_net_state.rpc_id(pid, global_position, velocity, rotation.y, hp, weapon_id, is_blocking, am_air, shield_flying, shield_world_pos, card_color, card_flying, card_world_pos, c_hid, bind_mode, bind_anchor)
		else:
			_relay_state_to_host.rpc_id(1, global_position, velocity, rotation.y, hp, weapon_id, is_blocking, am_air, shield_flying, shield_world_pos, card_color, card_flying, card_world_pos, c_hid, bind_mode, bind_anchor)

func _get_aim_point_from_screen(screen_pos: Vector2) -> Vector3:
	var space := get_world_3d().direct_space_state
	var ray_orig := camera.project_ray_origin(screen_pos)
	var ray_dir := camera.project_ray_normal(screen_pos)
	var query := PhysicsRayQueryParameters3D.create(ray_orig, ray_orig + ray_dir * 60.0)
	query.exclude = [get_rid()]
	var hit := space.intersect_ray(query)
	if not hit.is_empty():
		var col_obj: Object = hit["collider"]
		var hit_pos: Vector3 = hit["position"]
		if col_obj is CharacterBody3D:
			return hit_pos
		return Vector3(hit_pos.x, maxf(hit_pos.y + 0.65, 0.9), hit_pos.z)
	return ray_orig + ray_dir * 25.0

func _throw_projectile_to_screen(screen_pos: Vector2) -> void:
	if bind_mode == 2 or not can_attack:
		return
	if weapon_id == Weapon.SHIELD:
		if shield_flying:
			return
		is_blocking = false
		can_attack = false
		var aim_pt := _get_aim_point_from_screen(screen_pos)
		_face_toward_point(aim_pt)
		var start := global_position + Vector3(0.0, 0.3, 0.0)
		shield_flying = true
		shield_state = 0
		shield_world_pos = start
		shield_dir = (aim_pt - start).normalized()
		shield_traveled = 0.0
		shield_return_hits.clear()
		_update_weapon_visibility()
		_play_punch_anim.rpc()
		_play_sfx("swing")
		await get_tree().create_timer(0.30).timeout
		can_attack = true
	elif weapon_id == Weapon.CARD:
		if card_flying or card_respawn_timer > 0.0:
			return
		can_attack = false
		var aim_pt := _get_aim_point_from_screen(screen_pos)
		_face_toward_point(aim_pt)
		var start := global_position + Vector3(0.0, 0.3, 0.0)
		card_flying = true
		card_world_pos = start
		card_dir = (aim_pt - start).normalized()
		card_traveled = 0.0
		_update_weapon_visibility()
		_play_punch_anim.rpc()
		_play_sfx("swing")
		await get_tree().create_timer(0.25).timeout
		can_attack = true

func _find_best_aim_target(max_dist: float, max_angle_deg: float) -> Node3D:
	var cam_pos := camera.global_position
	var cam_fwd := -camera.global_transform.basis.z
	var min_dot := cos(deg_to_rad(max_angle_deg))
	var best_dot := min_dot
	var best_target: Node3D = null

	var players_container := get_parent()
	if not players_container:
		return null

	for other in players_container.get_children():
		if other is CharacterBody3D and other != self:
			if main_node and main_node.has_method("are_allies") and main_node.are_allies(name.to_int(), other.name.to_int()):
				continue
			var dist := global_position.distance_to(other.global_position)
			if dist <= max_dist:
				var aim_pt: Vector3 = other.global_position + Vector3(0.0, 0.25, 0.0)
				var dir_from_cam: Vector3 = (aim_pt - cam_pos).normalized()
				var dot := cam_fwd.dot(dir_from_cam)
				if dot > best_dot:
					best_dot = dot
					best_target = other
	return best_target

func _face_toward_point(target_pos: Vector3) -> void:
	var flat_dir := Vector3(target_pos.x - global_position.x, 0.0, target_pos.z - global_position.z)
	if flat_dir.length_squared() > 0.01:
		rotation.y = atan2(-flat_dir.x, -flat_dir.z)

func _spring(s: Vector2, target: float, stiffness: float, damping: float, dt: float) -> Vector2:
	var force := (target - s.x) * stiffness
	s.y = (s.y + force * dt) * exp(-damping * dt)
	s.x += s.y * dt
	return s

func _animate_floppy_spring(delta: float) -> void:
	var dt := minf(maxf(delta, 0.0004), 0.05)

	var target_vel := velocity if is_multiplayer_authority() else puppet_vel
	smooth_vel = smooth_vel.lerp(target_vel, minf(1.0, 18.0 * dt))

	var local_vel := global_transform.basis.inverse() * smooth_vel
	var horiz_speed := Vector2(local_vel.x, local_vel.z).length()
	var in_air := (not is_on_floor()) if is_multiplayer_authority() else puppet_in_air

	var yaw_diff := angle_difference(prev_yaw, rotation.y)
	prev_yaw = rotation.y
	var turn_rate := clampf(yaw_diff / maxf(dt, 0.004), -12.0, 12.0)

	punch_timer = maxf(0.0, punch_timer - dt)
	if slash_pending and punch_timer <= 0.21:
		slash_pending = false
		if weapon_id == Weapon.SWORD or weapon_id == Weapon.HAMMER:
			var scol := current_body_color
			scol.a = 0.85
			_spawn_slash_arc(scol)

	if horiz_speed > 0.4:
		anim_time += dt * (10.0 + horiz_speed * 0.8)
	else:
		anim_time += dt * 3.5

	var run_ratio := clampf(horiz_speed / speed, 0.0, 1.25)

	var atk_twist := 0.0
	if punch_timer > 0.21:
		atk_twist = -0.55
	elif punch_timer > 0.0:
		atk_twist = 0.65

	var step_rock := sin(anim_time) * 0.16 * run_ratio
	var target_pitch := clampf(local_vel.z * 0.055, -0.38, 0.38)
	var target_roll := clampf(-local_vel.x * 0.08 + turn_rate * 0.05 + step_rock, -0.42, 0.42)
	var idle_twist := 0.22 if run_ratio < 0.2 else sin(anim_time) * 0.26 * run_ratio
	var target_bob := (absf(sin(anim_time)) * 0.07 * run_ratio) if run_ratio > 0.2 else (sin(anim_time) * 0.025 - 0.03)

	sp_pitch = _spring(sp_pitch, target_pitch, 85.0, 4.0, dt)
	sp_roll = _spring(sp_roll, target_roll, 85.0, 4.0, dt)
	sp_yaw_twist = _spring(sp_yaw_twist, clampf(idle_twist + atk_twist - turn_rate * 0.04, -0.85, 0.85), 130.0, 6.0, dt)
	sp_bob_y = _spring(sp_bob_y, target_bob, 140.0, 6.5, dt)

	sp_pitch.x = clampf(sp_pitch.x, -0.42, 0.42)
	sp_roll.x = clampf(sp_roll.x, -0.45, 0.45)

	visuals.rotation = Vector3(sp_pitch.x, sp_yaw_twist.x, sp_roll.x)
	visuals.position.y = clampf(sp_bob_y.x, -0.25, 0.15)

	sp_head_x = _spring(sp_head_x, -sp_pitch.x * 1.3 + sin(anim_time) * 0.12, 65.0, 3.2, dt)
	sp_head_z = _spring(sp_head_z, -sp_roll.x * 1.4, 65.0, 3.2, dt)
	head_pivot.rotation = Vector3(clampf(sp_head_x.x, -0.55, 0.55), -sp_yaw_twist.x * 0.45, clampf(sp_head_z.x, -0.55, 0.55))

	var leg_swing := sin(anim_time) * 1.0 * run_ratio
	var tgt_leg_l := leg_swing if run_ratio > 0.15 else 0.24
	var tgt_leg_r := -leg_swing if run_ratio > 0.15 else -0.24
	var tgt_knee_l := -clampf(sin(anim_time + 0.5), 0.0, 1.0) * 0.82 * run_ratio - (0.22 if run_ratio <= 0.15 else 0.1)
	var tgt_knee_r := -clampf(sin(anim_time + PI + 0.5), 0.0, 1.0) * 0.82 * run_ratio - (0.18 if run_ratio <= 0.15 else 0.1)

	if in_air:
		tgt_leg_l = 0.60
		tgt_knee_l = -0.85
		tgt_leg_r = -0.35
		tgt_knee_r = -0.30
	elif bind_mode == 1:
		tgt_leg_l = 0.15 + sin(anim_time * 3.0) * 0.15
		tgt_leg_r = -0.15 - sin(anim_time * 3.0) * 0.15
		tgt_knee_l = -0.45
		tgt_knee_r = -0.45

	sp_leg_l_x = _spring(sp_leg_l_x, tgt_leg_l, 130.0, 6.0, dt)
	sp_leg_r_x = _spring(sp_leg_r_x, tgt_leg_r, 130.0, 6.0, dt)
	sp_knee_l = _spring(sp_knee_l, tgt_knee_l, 130.0, 6.0, dt)
	sp_knee_r = _spring(sp_knee_r, tgt_knee_r, 130.0, 6.0, dt)

	leg_left_pivot.rotation = Vector3(sp_leg_l_x.x, 0.0, -0.09 - sp_roll.x * 0.45)
	leg_right_pivot.rotation = Vector3(sp_leg_r_x.x, 0.0, 0.09 - sp_roll.x * 0.45)
	knee_left_pivot.rotation.x = clampf(sp_knee_l.x, -1.15, 0.0)
	knee_right_pivot.rotation.x = clampf(sp_knee_r.x, -1.15, 0.0)

	var strafe_flail := clampf(-local_vel.x * 0.07, -0.5, 0.5)
	var spin_flail := clampf(turn_rate * 0.18, -1.1, 1.1)
	var tgt_arm_l_x := (0.45 + sin(anim_time) * 0.12 if run_ratio < 0.2 else -leg_swing * 0.95)
	var tgt_arm_l_z := (-0.75 if in_air else -0.35) + spin_flail + strafe_flail
	var tgt_elbow_l := 0.70 + maxf(0.0, -leg_swing) * 0.55

	var tgt_arm_r_x := 0.35 + leg_swing * 0.65
	var tgt_arm_r_z := (0.75 if in_air else 0.48) + spin_flail + strafe_flail
	var tgt_elbow_r := 0.55 + maxf(0.0, leg_swing) * 0.35

	if weapon_id == Weapon.SHIELD and not shield_flying:
		tgt_arm_r_x = 1.05
		tgt_arm_r_z = -0.35 + spin_flail * 0.3
		tgt_elbow_r = 0.45
	elif weapon_id == Weapon.CARD:
		tgt_arm_r_x = 0.75
		tgt_arm_r_z = 0.35 + spin_flail * 0.3
		tgt_elbow_r = 0.55

	if bind_mode == 2:
		tgt_arm_r_x = -0.15 + sin(anim_time * 3.0) * 0.15
		tgt_arm_r_z = 0.15
		tgt_elbow_r = 0.05
		tgt_arm_l_x = -0.1
		tgt_arm_l_z = -0.2
	elif is_blocking:
		tgt_arm_r_x = 1.25
		tgt_arm_r_z = -0.55
		tgt_elbow_r = 0.35
	elif punch_timer > 0.21:
		tgt_arm_r_x = 1.85
		tgt_arm_r_z = 0.95
		tgt_elbow_r = 0.65
	elif punch_timer > 0.0:
		tgt_arm_r_x = 1.25
		tgt_arm_r_z = -0.95
		tgt_elbow_r = 0.15
		tgt_arm_l_x = -0.55
		tgt_arm_l_z = -0.85

	sp_arm_l_x = _spring(sp_arm_l_x, tgt_arm_l_x, 90.0, 3.8, dt)
	sp_arm_l_z = _spring(sp_arm_l_z, tgt_arm_l_z, 75.0, 3.5, dt)
	sp_elbow_l = _spring(sp_elbow_l, tgt_elbow_l, 95.0, 4.2, dt)

	var r_stiff := 260.0 if punch_timer > 0.0 else 95.0
	var r_damp := 8.0 if punch_timer > 0.0 else 4.2
	sp_arm_r_x = _spring(sp_arm_r_x, tgt_arm_r_x, r_stiff, r_damp, dt)
	sp_arm_r_z = _spring(sp_arm_r_z, tgt_arm_r_z, r_stiff, r_damp, dt)
	sp_elbow_r = _spring(sp_elbow_r, tgt_elbow_r, r_stiff, r_damp, dt)

	arm_left_pivot.rotation = Vector3(sp_arm_l_x.x, 0.0, sp_arm_l_z.x)
	arm_right_pivot.rotation = Vector3(sp_arm_r_x.x, 0.0, sp_arm_r_z.x)
	elbow_left_pivot.rotation.x = clampf(sp_elbow_l.x, 0.0, 1.8)
	elbow_right_pivot.rotation.x = clampf(sp_elbow_r.x, 0.0, 1.8)

func _attack() -> void:
	if bind_mode == 2:
		return
	if weapon_id == Weapon.SHIELD or weapon_id == Weapon.CARD:
		var forward_pt := global_position + (-global_transform.basis.z * 12.0) + Vector3(0.0, 0.3, 0.0)
		_throw_projectile_to_screen(camera.unproject_position(forward_pt))
		return

	is_blocking = false
	can_attack = false

	var aim_target := _find_best_aim_target(4.5, 55.0)
	if aim_target:
		_face_toward_point(aim_target.global_position)

	attack_is_crit = (not is_on_floor() and velocity.y < -1.5)
	hit_targets.clear()
	attack_active_timer = 0.20
	_play_punch_anim.rpc()
	_play_sfx("swing")

	var cooldown := 0.55 if weapon_id == Weapon.HAMMER else 0.35
	await get_tree().create_timer(cooldown).timeout
	can_attack = true

func _dist_point_to_segment(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab := b - a
	var len_sq := ab.length_squared()
	if len_sq < 0.0001:
		return p.distance_to(a)
	var t := clampf((p - a).dot(ab) / len_sq, 0.0, 1.0)
	return p.distance_to(a + ab * t)

func _is_ally(other: Node) -> bool:
	return main_node != null and main_node.has_method("are_allies") and main_node.are_allies(name.to_int(), other.name.to_int())

func _step_flying_shield(delta: float) -> void:
	var prev_shield := shield_world_pos
	var players_container := get_parent()
	if not players_container:
		return

	if shield_state == 0:
		var step := 22.0 * delta
		shield_world_pos += shield_dir * step
		shield_traveled += step

		for other in players_container.get_children():
			if other is CharacterBody3D and other != self and not _is_ally(other):
				var center: Vector3 = other.global_position + Vector3(0.0, 0.25, 0.0)
				if _dist_point_to_segment(center, prev_shield, shield_world_pos) <= 0.95:
					var push_dir := shield_dir
					push_dir.y = 0
					push_dir = push_dir.normalized() if push_dir.length_squared() > 0.01 else -global_transform.basis.z
					other.take_damage.rpc_id(other.get_multiplayer_authority(), 14, push_dir, get_path(), name.to_int(), false, false, prev_shield, true)
					shield_state = 1
					shield_return_hits.append(other)
					break

		if shield_state == 0 and shield_traveled >= 9.5:
			shield_state = 1
	else:
		var home := global_position + Vector3(0.0, 0.3, 0.0)
		var to_home := home - shield_world_pos
		var dist := to_home.length()
		var step := 24.0 * delta
		if dist <= step + 0.75:
			shield_flying = false
			_update_weapon_visibility()
			return

		var ret_dir := to_home / dist
		shield_world_pos += ret_dir * step

		for other in players_container.get_children():
			if other is CharacterBody3D and other != self and not _is_ally(other) and not shield_return_hits.has(other):
				var center: Vector3 = other.global_position + Vector3(0.0, 0.25, 0.0)
				if _dist_point_to_segment(center, prev_shield, shield_world_pos) <= 0.95:
					shield_return_hits.append(other)
					var push_dir := ret_dir
					push_dir.y = 0
					push_dir = push_dir.normalized() if push_dir.length_squared() > 0.01 else -global_transform.basis.z
					other.take_damage.rpc_id(other.get_multiplayer_authority(), 14, push_dir, get_path(), name.to_int(), false, false, prev_shield, true)

func _step_flying_card(delta: float) -> void:
	var prev_c := card_world_pos
	var step := 25.0 * delta
	card_world_pos += card_dir * step
	card_traveled += step

	var players_container := get_parent()
	if not players_container:
		return

	for other in players_container.get_children():
		if other is CharacterBody3D and other != self and not _is_ally(other):
			var center: Vector3 = other.global_position + Vector3(0.0, 0.25, 0.0)
			if _dist_point_to_segment(center, prev_c, card_world_pos) <= 0.9:
				var hit_y_local: float = card_world_pos.y - other.global_position.y
				var push_dir := card_dir
				push_dir.y = 0
				push_dir = push_dir.normalized() if push_dir.length_squared() > 0.01 else -global_transform.basis.z
				other.apply_card_hit.rpc_id(other.get_multiplayer_authority(), card_color, push_dir, get_path(), name.to_int(), prev_c, global_position, hit_y_local)
				card_flying = false
				card_color = randi() % 3
				_update_weapon_visibility()
				return

	if card_traveled >= 32.0 or card_world_pos.y < -3.0:
		card_flying = false
		card_respawn_timer = 1.6
		_update_weapon_visibility()

func _use_skill() -> void:
	if bind_mode == 2 or weapon_id == Weapon.CARD:
		return
	if float(skill_cd.get(weapon_id, 0.0)) > 0.0:
		return

	if weapon_id == Weapon.SHIELD:
		if shield_flying:
			return
		is_blocking = not is_blocking
		skill_cd[Weapon.SHIELD] = 0.25
		_show_status.rpc("GUARD ON" if is_blocking else "GUARD OFF")
		return

	if weapon_id == Weapon.SWORD:
		skill_cd[Weapon.SWORD] = 2.2
		var aim_target := _find_best_aim_target(10.0, 50.0)
		if aim_target:
			_face_toward_point(aim_target.global_position)
		var forward := -global_transform.basis.z
		forward.y = 0.0
		forward = forward.normalized() if forward.length_squared() > 0.01 else Vector3.FORWARD
		dash_timer = 0.26
		velocity = forward * 22.0 + Vector3.UP * 2.2
		attack_is_crit = false
		hit_targets.clear()
		attack_active_timer = 0.30
		_play_punch_anim.rpc()
		_play_sfx("swing")
		_show_status.rpc("DASH!")

	elif weapon_id == Weapon.HAMMER:
		skill_cd[Weapon.HAMMER] = 3.0
		velocity.y = 4.2
		_play_punch_anim.rpc()
		_spawn_shockwave.rpc()
		var players_container := get_parent()
		if players_container:
			for other in players_container.get_children():
				if other is CharacterBody3D and other != self and not _is_ally(other):
					if global_position.distance_to(other.global_position) <= 4.6:
						var push: Vector3 = other.global_position - global_position
						push.y = 0
						push = (push.normalized() if push.length_squared() > 0.01 else -global_transform.basis.z)
						other.take_damage.rpc_id(other.get_multiplayer_authority(), 50, push * 2.1, get_path(), name.to_int(), false, true, global_position, false)

func _check_weapon_hit() -> void:
	for body in hitbox.get_overlapping_bodies():
		if body is CharacterBody3D and body != self and not _is_ally(body) and not hit_targets.has(body):
			hit_targets.append(body)

			var base_dmg := 20 if weapon_id == Weapon.SWORD else 38
			var push_mult := 1.0 if weapon_id == Weapon.SWORD else 1.65

			if attack_is_crit:
				base_dmg = int(base_dmg * 1.5)
				push_mult += 0.4

			var push_dir: Vector3 = body.global_position - global_position
			push_dir.y = 0
			if push_dir.length_squared() < 0.01:
				push_dir = -global_transform.basis.z
			push_dir = push_dir.normalized() * push_mult

			body.take_damage.rpc_id(body.get_multiplayer_authority(), base_dmg, push_dir, get_path(), name.to_int(), attack_is_crit, false, global_position, false)

func _die_and_respawn() -> void:
	var killer := 0
	if last_attacker_id > 0 and (Time.get_ticks_msec() - last_hit_time_ms) <= 7000:
		killer = last_attacker_id
	if not main_node:
		main_node = get_node_or_null("/root/Main")
	if main_node:
		main_node.register_kill.rpc_id(1, killer, name.to_int())
	_respawn()

func _respawn() -> void:
	hp = 100
	is_blocking = false
	shield_flying = false
	card_flying = false
	card_respawn_timer = 0.0
	bind_mode = 0
	last_attacker_id = 0
	velocity = Vector3.ZERO
	position = Vector3(randf_range(-12.0, 12.0), 3.0, randf_range(-12.0, 12.0))
	_update_weapon_visibility()

@rpc("authority", "call_local", "reliable")
func reset_for_new_match() -> void:
	if is_multiplayer_authority():
		for k in skill_cd.keys():
			skill_cd[k] = 0.0
		_respawn()

@rpc("any_peer", "reliable")
func _request_state_from_host() -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender > 0:
		_apply_net_state.rpc_id(sender, global_position, velocity, rotation.y, hp, weapon_id, is_blocking, not is_on_floor(), shield_flying, shield_world_pos, card_color, card_flying, card_world_pos, card_respawn_timer > 0.0, bind_mode, bind_anchor)

@rpc("any_peer", "unreliable_ordered")
func _relay_state_to_host(pos: Vector3, vel: Vector3, rot_y: float, cur_hp: int, cur_weapon: int, blocking: bool, air: bool, s_flying: bool, s_pos: Vector3, c_col: int, c_flying: bool, c_pos: Vector3, c_hid: bool, b_mode: int, b_anchor: Vector3) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender != get_multiplayer_authority():
		return
	_set_puppet_state(pos, vel, rot_y, cur_hp, cur_weapon, blocking, air, s_flying, s_pos, c_col, c_flying, c_pos, c_hid, b_mode, b_anchor)
	for pid in multiplayer.get_peers():
		if pid != sender:
			_apply_net_state.rpc_id(pid, pos, vel, rot_y, cur_hp, cur_weapon, blocking, air, s_flying, s_pos, c_col, c_flying, c_pos, c_hid, b_mode, b_anchor)

@rpc("any_peer", "unreliable_ordered")
func _apply_net_state(pos: Vector3, vel: Vector3, rot_y: float, cur_hp: int, cur_weapon: int, blocking: bool, air: bool, s_flying: bool, s_pos: Vector3, c_col: int, c_flying: bool, c_pos: Vector3, c_hid: bool, b_mode: int, b_anchor: Vector3) -> void:
	if is_multiplayer_authority():
		return
	_set_puppet_state(pos, vel, rot_y, cur_hp, cur_weapon, blocking, air, s_flying, s_pos, c_col, c_flying, c_pos, c_hid, b_mode, b_anchor)

func _set_puppet_state(pos: Vector3, vel: Vector3, rot_y: float, cur_hp: int, cur_weapon: int, blocking: bool, air: bool, s_flying: bool, s_pos: Vector3, c_col: int, c_flying: bool, c_pos: Vector3, c_hid: bool, b_mode: int, b_anchor: Vector3) -> void:
	net_pos = pos
	puppet_vel = vel
	net_rot_y = rot_y
	hp = cur_hp
	is_blocking = blocking
	puppet_in_air = air
	shield_flying = s_flying
	shield_world_pos = s_pos

	card_color = c_col
	card_flying = c_flying
	card_world_pos = c_pos
	card_respawn_timer = 1.0 if c_hid else 0.0
	bind_mode = b_mode
	bind_anchor = b_anchor
	weapon_id = cur_weapon

	# Luôn cập nhật hiển thị mô hình 3D trên tay (ném bài/khiên là ẩn ngay trên mọi máy)
	_update_weapon_visibility()

	if not has_net_state:
		has_net_state = true
		global_position = pos
		rotation.y = rot_y

@rpc("any_peer", "call_local", "unreliable")
func _show_status(txt: String) -> void:
	status_text = txt
	status_timer = 0.7

@rpc("any_peer", "call_local", "unreliable")
func _play_land_squash() -> void:
	sp_bob_y.y -= 2.2
	sp_leg_l_x.y += 4.5
	sp_leg_r_x.y += 4.5
	sp_knee_l.y -= 7.0
	sp_knee_r.y -= 7.0

@rpc("any_peer", "call_local", "unreliable")
func _play_punch_anim() -> void:
	punch_timer = 0.28
	slash_pending = true

@rpc("any_peer", "call_local", "unreliable")
func _play_hit_wobble() -> void:
	_play_sfx("hit")
	sp_pitch.y -= 5.0
	sp_head_x.y += 8.0
	sp_arm_l_z.y -= 8.0
	sp_arm_r_z.y += 8.0
	_spawn_hit_sparks(Color(1.0, 0.85, 0.2))

func _spawn_slash_arc(col: Color) -> void:
	if not is_inside_tree() or not get_parent():
		return
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix;
uniform vec4 col : source_color = vec4(0.2, 0.9, 1.0, 0.85);
uniform float fade = 1.0;
varying vec3 vp;
void vertex() { vp = VERTEX; }
void fragment() {
	float arc = clamp(-vp.z * 2.2, 0.0, 1.0);
	ALBEDO = col.rgb;
	ALPHA = arc * col.a * fade;
}
"""
	var mat := ShaderMaterial.new()
	mat.shader = sh
	mat.set_shader_parameter("col", col)

	var slash := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.85
	tm.outer_radius = 1.25
	slash.mesh = tm
	slash.material_override = mat
	slash.top_level = true
	get_parent().add_child(slash)
	slash.global_position = global_position + Vector3(0.0, 0.25, 0.0)
	slash.rotation = Vector3(0.0, rotation.y + deg_to_rad(25.0), deg_to_rad(-24.0))
	slash.scale = Vector3(0.7, 0.15, 0.7)

	var tw := create_tween().set_parallel(true)
	tw.tween_property(slash, "scale", Vector3(1.25, 0.15, 1.25), 0.15)
	tw.tween_property(slash, "rotation:y", slash.rotation.y - deg_to_rad(55.0), 0.15)
	tw.tween_method(func(v: float): mat.set_shader_parameter("fade", v), 1.0, 0.0, 0.15)
	tw.chain().tween_callback(slash.queue_free)

func _spawn_hit_sparks(col: Color) -> void:
	if not is_inside_tree() or not get_parent():
		return
	var spark_mat := StandardMaterial3D.new()
	spark_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark_mat.albedo_color = col
	var box := BoxMesh.new()
	box.size = Vector3(0.11, 0.11, 0.11)

	var nodes: Array[MeshInstance3D] = []
	var tw := create_tween().set_parallel(true)
	var start := global_position + Vector3(0.0, 0.25, 0.0)
	for i in range(5):
		var sp := MeshInstance3D.new()
		sp.mesh = box
		sp.material_override = spark_mat
		sp.top_level = true
		get_parent().add_child(sp)
		sp.global_position = start
		nodes.append(sp)
		var end_pos := start + Vector3(randf_range(-1.3, 1.3), randf_range(-0.1, 1.2), randf_range(-1.3, 1.3))
		tw.tween_property(sp, "global_position", end_pos, 0.22)
		tw.tween_property(sp, "scale", Vector3.ZERO, 0.22)
	tw.chain().tween_callback(func():
		for n in nodes:
			if is_instance_valid(n):
				n.queue_free()
	)

@rpc("any_peer", "call_local", "unreliable")
func _spawn_shockwave() -> void:
	_play_sfx("slam")
	if not is_inside_tree() or not get_parent():
		return
	var ring := MeshInstance3D.new()
	var mesh := TorusMesh.new()
	mesh.inner_radius = 0.7
	mesh.outer_radius = 1.0
	ring.mesh = mesh
	ring.material_override = _make_cartoon_mat(Color(1.0, 0.55, 0.1), 0.0)
	ring.top_level = true
	get_parent().add_child(ring)
	ring.global_position = global_position + Vector3(0, -0.7, 0)
	ring.scale = Vector3(0.5, 0.2, 0.5)

	var tw := create_tween()
	tw.tween_property(ring, "scale", Vector3(4.8, 0.2, 4.8), 0.32)
	tw.tween_callback(ring.queue_free)

@rpc("any_peer", "reliable")
func apply_card_hit(c_col: int, push_dir: Vector3, attacker_path: NodePath, attacker_id: int, hit_origin: Vector3, thrower_pos: Vector3, hit_y_local: float) -> void:
	if not is_multiplayer_authority():
		return

	var attacker := get_node_or_null(attacker_path)

	var my_fwd := -global_transform.basis.z
	my_fwd.y = 0
	my_fwd = my_fwd.normalized()
	var from_hit := hit_origin - global_position
	from_hit.y = 0
	var is_front_hit := true
	if from_hit.length_squared() > 0.01:
		is_front_hit = my_fwd.dot(from_hit.normalized()) >= 0.55

	if is_blocking:
		if is_front_hit:
			velocity += push_dir * 1.5
			_play_sfx("parry")
			_show_status.rpc("BLOCKED!")
			return
		else:
			is_blocking = false
			_show_status.rpc("BREAK!")

	if c_col == CardColor.RED:
		hp -= 17
		last_attacker_id = attacker_id
		last_hit_time_ms = Time.get_ticks_msec()
		velocity += push_dir * 6.5 + Vector3.UP * 3.0
		_play_hit_wobble.rpc()
		if hp <= 0:
			_die_and_respawn()

	elif c_col == CardColor.GREEN:
		bind_mode = 1 if hit_y_local < 0.05 else 2
		bind_timer = 2.0
		bind_anchor = Vector3(global_position.x, 0.27, global_position.z)
		is_blocking = false
		_play_hit_wobble.rpc()
		_show_status.rpc("TRÓI CHÂN!" if bind_mode == 1 else "TRÓI TAY!")

	elif c_col == CardColor.PURPLE:
		var my_old_pos := global_position
		global_position = thrower_pos
		velocity = Vector3.ZERO
		_play_sfx("parry")
		_show_status.rpc("SWAP!")
		if attacker and attacker.has_method("complete_card_swap"):
			attacker.complete_card_swap.rpc_id(attacker.get_multiplayer_authority(), my_old_pos)

@rpc("any_peer", "reliable")
func complete_card_swap(new_pos: Vector3) -> void:
	if not is_multiplayer_authority():
		return
	global_position = new_pos
	velocity = Vector3.ZERO
	_play_sfx("parry")
	_show_status.rpc("SWAP!")

@rpc("any_peer", "reliable")
func _on_parried(bounce_dir: Vector3, recoil_dmg: int, blocker_id: int) -> void:
	if not is_multiplayer_authority():
		return
	_play_sfx("parry")
	velocity += bounce_dir * 8.0 + Vector3.UP * 3.0
	if recoil_dmg > 0:
		hp -= recoil_dmg
		last_attacker_id = blocker_id
		last_hit_time_ms = Time.get_ticks_msec()
		_play_hit_wobble.rpc()
		if hp <= 0:
			_die_and_respawn()
	_show_status.rpc("PARRIED!")

@rpc("any_peer", "reliable")
func take_damage(amount: int, push_dir: Vector3, attacker_path: NodePath, attacker_id: int = 0, is_crit: bool = false, is_unblockable: bool = false, hit_origin: Vector3 = Vector3.ZERO, is_projectile: bool = false) -> void:
	if not is_multiplayer_authority():
		return

	var attacker := get_node_or_null(attacker_path)

	var my_fwd := -global_transform.basis.z
	my_fwd.y = 0
	my_fwd = my_fwd.normalized()
	var from_hit := hit_origin - global_position
	from_hit.y = 0
	var is_front_hit := true
	if from_hit.length_squared() > 0.01:
		is_front_hit = my_fwd.dot(from_hit.normalized()) >= 0.55

	if is_blocking:
		if (not is_crit) and (not is_unblockable) and is_front_hit:
			velocity += push_dir * 2.0
			_play_sfx("parry")
			if is_projectile:
				_show_status.rpc("BLOCKED!")
				return
			else:
				_show_status.rpc("PARRY!")
				if attacker and attacker.has_method("take_damage_parry_bounce"):
					attacker.take_damage_parry_bounce(-push_dir.normalized(), amount + 6, name.to_int())
				return
		else:
			is_blocking = false
			_show_status.rpc("BREAK!")

	if attack_active_timer > 0.0 and not is_unblockable:
		velocity += push_dir * 5.5 + Vector3.UP * 2.0
		_play_sfx("parry")
		_show_status.rpc("CLASH!")
		if attacker and attacker.has_method("take_damage_parry_bounce"):
			attacker.take_damage_parry_bounce(-push_dir.normalized(), 0, name.to_int())
		return

	hp -= amount
	last_attacker_id = attacker_id
	last_hit_time_ms = Time.get_ticks_msec()
	var lift := 6.5 if is_unblockable else 4.2
	velocity += push_dir * 8.0 + Vector3.UP * lift
	_play_hit_wobble.rpc()

	if is_crit:
		_show_status.rpc("CRIT!")

	if hp <= 0:
		_die_and_respawn()

func take_damage_parry_bounce(bounce_dir: Vector3, recoil_dmg: int, blocker_id: int = 0) -> void:
	_on_parried.rpc_id(get_multiplayer_authority(), bounce_dir, recoil_dmg, blocker_id)
```

## File: `player.gd.uid`

```
uid://cm47c5st4u51m
```

## File: `touch_hud.gd`

```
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
```

## File: `touch_hud.gd.uid`

```
uid://b5t35j5g5tckt
```

