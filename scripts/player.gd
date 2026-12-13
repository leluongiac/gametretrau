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

var shadow_ground_y: float = 0.25
var shadow_has_ground: bool = true
var shadow_ray_timer: float = 0.0
var last_platform_vel: Vector3 = Vector3.ZERO
var air_carry_vel: Vector3 = Vector3.ZERO
var train_platform_vel: Vector3 = Vector3.ZERO
var train_carry_timer: float = 0.0
var active_platform_vel: Vector3 = Vector3.ZERO

var mic_enabled: bool = false
var voice_3d: AudioStreamPlayer3D
var speaking_timer: float = 0.0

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
var hat_holder: Node3D
var hat_nodes: Array[Node3D] = []
var current_hat_idx: int = 0

var jumps_left: int = 2
var was_space_pressed: bool = false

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
	platform_on_leave = CharacterBody3D.PLATFORM_ON_LEAVE_DO_NOTHING
	floor_snap_length = 0.2
	floor_stop_on_slope = true
	collision_mask = 3
	platform_floor_layers = 1
	main_node = get_node_or_null("/root/Main")
	touch_hud = get_node_or_null("/root/Main/GameHUD/TouchHUD")

	camera.current = is_multiplayer_authority()
	if is_multiplayer_authority():
		if main_node and main_node.has_method("get_safe_spawn_position"):
			position = main_node.get_safe_spawn_position(self)
			main_node.force_update_map_around(position)
		else:
			position = Vector3(randf_range(-12.0, 12.0), 2.5, randf_range(-12.0, 12.0))
		card_color = randi() % 3

	net_pos = global_position
	net_rot_y = rotation.y
	prev_yaw = rotation.y
	_apply_stickman_style()
	_build_hats()
	if main_node and main_node.player_colors.has(name.to_int()):
		set_player_color_idx(int(main_node.player_colors[name.to_int()]))
	if main_node and main_node.player_hats.has(name.to_int()):
		set_player_hat_idx(int(main_node.player_hats[name.to_int()]))
	_build_voice_chat()
	_build_weapons()
	_build_hp_bar()
	_build_sounds()
	_build_blob_shadow()
	_build_tether_vis()
	_update_weapon_visibility()

	var spring := camera.get_parent() as SpringArm3D
	if spring:
		spring.add_excluded_object(get_rid())
		spring.collision_mask = 0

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
			if (weapon_holder and weapon_holder.is_ancestor_of(node)) or (hat_holder and hat_holder.is_ancestor_of(node)):
				continue
			node.material_override = body_mat

@rpc("authority", "call_local", "reliable")
func set_player_hat_idx(h_idx: int) -> void:
	current_hat_idx = clampi(h_idx, 0, 4)
	for i in range(hat_nodes.size()):
		hat_nodes[i].visible = (i == current_hat_idx - 1)


func _baker_crown_pt(u: float, theta: float) -> Dictionary:
	var seam := absf(sin(4.0 * theta))
	var front_w := maxf(0.0, cos(theta))
	var puff_u := sin(u * PI * 0.85)
	var rx := 0.252 * cos(u * PI * 0.5) + 0.056 * puff_u * (1.0 - 0.35 * u)
	var rz := 0.270 * cos(u * PI * 0.5) + 0.070 * puff_u * (1.0 - 0.28 * u)
	if u >= 0.999:
		rx = 0.0
		rz = 0.0
	var panel_scale := 1.0 + 0.028 * (seam - 0.4) * sin(u * PI)
	var x := rx * panel_scale * sin(theta)
	var z_off := -0.052 * (1.0 - u) * sin(u * PI * 0.75 + 0.15) + 0.028 * u
	var z := -rz * panel_scale * cos(theta) + z_off
	var y := 0.052 + 0.205 * sin(u * PI * 0.5) - 0.024 * front_w * (1.0 - u)
	var p := Vector3(x, y, z)
	# Giữ khoảng hở an toàn ngoài đầu + viền đen (r = 0.22 + 0.025 = 0.245) để không bị xuyên đầu
	var d := p.length()
	if d < 0.254 and d > 0.001:
		p = p * (0.254 / d)
	var shade := 0.82 + 0.22 * seam + 0.08 * u
	var col := Color(0.45 * shade, 0.26 * shade, 0.15 * shade, 1.0)
	return {"pos": p, "col": col}

func _build_baker_boy_crown_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 12
	var segs := 32
	for i in range(rings):
		var u0 := float(i) / float(rings)
		var u1 := float(i + 1) / float(rings)
		for j in range(segs):
			var t0 := (float(j) / float(segs)) * TAU
			var t1 := (float(j + 1) / float(segs)) * TAU
			var p00 := _baker_crown_pt(u0, t0)
			var p10 := _baker_crown_pt(u1, t0)
			var p01 := _baker_crown_pt(u0, t1)
			var p11 := _baker_crown_pt(u1, t1)
			# CW winding cho mặt ngoài của Godot
			st.set_color(p00["col"]); st.add_vertex(p00["pos"])
			st.set_color(p01["col"]); st.add_vertex(p01["pos"])
			st.set_color(p10["col"]); st.add_vertex(p10["pos"])
			st.set_color(p01["col"]); st.add_vertex(p01["pos"])
			st.set_color(p11["col"]); st.add_vertex(p11["pos"])
			st.set_color(p10["col"]); st.add_vertex(p10["pos"])
	st.generate_normals()
	return st.commit()

func _build_baker_boy_brim_mesh() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segs := 14
	var max_ang := deg_to_rad(62.0)
	var thick := 0.015
	for j in range(segs):
		var t0 := lerpf(-max_ang, max_ang, float(j) / float(segs))
		var t1 := lerpf(-max_ang, max_ang, float(j + 1) / float(segs))
		var ext0 := 0.075 * pow(maxf(0.0, cos(t0 * 1.4)), 0.72)
		var ext1 := 0.075 * pow(maxf(0.0, cos(t1 * 1.4)), 0.72)
		var r_in := 0.244
		var r_out0 := r_in + ext0
		var r_out1 := r_in + ext1
		var y_in := 0.042
		var y_out0 := 0.024 + 0.016 * (1.0 - cos(t0 * 1.4))
		var y_out1 := 0.024 + 0.016 * (1.0 - cos(t1 * 1.4))
		var i0_t := Vector3(r_in * sin(t0), y_in, -r_in * cos(t0) - 0.015)
		var i1_t := Vector3(r_in * sin(t1), y_in, -r_in * cos(t1) - 0.015)
		var o0_t := Vector3(r_out0 * sin(t0), y_out0, -r_out0 * cos(t0) - 0.015)
		var o1_t := Vector3(r_out1 * sin(t1), y_out1, -r_out1 * cos(t1) - 0.015)
		var i0_b := i0_t - Vector3(0.0, thick, 0.0)
		var i1_b := i1_t - Vector3(0.0, thick, 0.0)
		var o0_b := o0_t - Vector3(0.0, thick, 0.0)
		var o1_b := o1_t - Vector3(0.0, thick, 0.0)
		# Top (CW từ trên nhìn xuống)
		st.add_vertex(i0_t); st.add_vertex(o0_t); st.add_vertex(i1_t)
		st.add_vertex(o0_t); st.add_vertex(o1_t); st.add_vertex(i1_t)
		# Bottom
		st.add_vertex(i0_b); st.add_vertex(i1_b); st.add_vertex(o0_b)
		st.add_vertex(i1_b); st.add_vertex(o1_b); st.add_vertex(o0_b)
		# Front edge
		st.add_vertex(o0_t); st.add_vertex(o0_b); st.add_vertex(o1_t)
		st.add_vertex(o0_b); st.add_vertex(o1_b); st.add_vertex(o1_t)
	st.generate_normals()
	return st.commit()

func _add_hat_part(parent: Node3D, mesh: Mesh, pos: Vector3, mat: Material, rot_deg: Vector3 = Vector3.ZERO) -> void:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.rotation_degrees = rot_deg
	mi.material_override = mat
	parent.add_child(mi)

func _build_hats() -> void:
	hat_holder = Node3D.new()
	hat_holder.name = "HatHolder"
	head_pivot.add_child(hat_holder)
	hat_nodes.clear()

	# 1. Mũ lưỡi trai (Baseball cap)
	var cap := Node3D.new()
	var cap_mat := _make_cartoon_mat(Color(0.14, 0.36, 0.85), 0.015)
	var cap_brim_mat := _make_cartoon_mat(Color(0.10, 0.25, 0.65), 0.015)
	var cap_btn_mat := _make_cartoon_mat(Color(0.95, 0.95, 0.98), 0.012)
	var cap_crown := SphereMesh.new()
	cap_crown.radius = 0.23
	cap_crown.height = 0.26
	_add_hat_part(cap, cap_crown, Vector3(0.0, 0.11, 0.0), cap_mat)
	var cap_brim := BoxMesh.new()
	cap_brim.size = Vector3(0.30, 0.028, 0.24)
	_add_hat_part(cap, cap_brim, Vector3(0.0, 0.11, -0.22), cap_brim_mat, Vector3(8.0, 0.0, 0.0))
	var cap_btn := SphereMesh.new()
	cap_btn.radius = 0.032
	cap_btn.height = 0.045
	_add_hat_part(cap, cap_btn, Vector3(0.0, 0.245, 0.0), cap_btn_mat)
	cap.visible = false
	hat_holder.add_child(cap)
	hat_nodes.append(cap)

	# 2. Mũ Fedora
	var fedora := Node3D.new()
	var fed_mat := _make_cartoon_mat(Color(0.24, 0.20, 0.18), 0.015)
	var fed_band_mat := _make_cartoon_mat(Color(0.68, 0.14, 0.16), 0.012)
	var fed_brim := CylinderMesh.new()
	fed_brim.top_radius = 0.38
	fed_brim.bottom_radius = 0.39
	fed_brim.height = 0.026
	_add_hat_part(fedora, fed_brim, Vector3(0.0, 0.145, 0.0), fed_mat)
	var fed_crown := CylinderMesh.new()
	fed_crown.top_radius = 0.185
	fed_crown.bottom_radius = 0.23
	fed_crown.height = 0.18
	_add_hat_part(fedora, fed_crown, Vector3(0.0, 0.24, 0.0), fed_mat)
	var fed_band := CylinderMesh.new()
	fed_band.top_radius = 0.233
	fed_band.bottom_radius = 0.235
	fed_band.height = 0.042
	_add_hat_part(fedora, fed_band, Vector3(0.0, 0.175, 0.0), fed_band_mat)
	fedora.visible = false
	hat_holder.add_child(fedora)
	hat_nodes.append(fedora)

	# 3. Mũ Baker boy 8 múi (phong cách Peaky Blinders / Bóng ma Anh Quốc)
	var baker := Node3D.new()
	baker.position = Vector3(0.0, 0.015, 0.0)
	baker.rotation_degrees = Vector3(-8.0, 0.0, 0.0)
	var bak_outline := StandardMaterial3D.new()
	bak_outline.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bak_outline.albedo_color = Color.BLACK
	bak_outline.cull_mode = BaseMaterial3D.CULL_FRONT
	bak_outline.grow = true
	bak_outline.grow_amount = 0.012
	var bak_mat := StandardMaterial3D.new()
	bak_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	bak_mat.vertex_color_use_as_albedo = true
	bak_mat.next_pass = bak_outline
	var bak_brim_mat := _make_cartoon_mat(Color(0.34, 0.19, 0.11), 0.011)
	_add_hat_part(baker, _build_baker_boy_crown_mesh(), Vector3.ZERO, bak_mat)
	_add_hat_part(baker, _build_baker_boy_brim_mesh(), Vector3.ZERO, bak_brim_mat)
	var bak_btn := SphereMesh.new()
	bak_btn.radius = 0.024
	bak_btn.height = 0.018
	_add_hat_part(baker, bak_btn, Vector3(0.0, 0.258, 0.028), bak_brim_mat)
	baker.visible = false
	hat_holder.add_child(baker)
	hat_nodes.append(baker)

	# 4. Mũ Công an (Kê-pi xanh rêu, lưỡi trai đen, viền & sao vàng)
	var police := Node3D.new()
	var pol_mat := _make_cartoon_mat(Color(0.14, 0.34, 0.18), 0.015)
	var pol_band_mat := _make_cartoon_mat(Color(0.75, 0.14, 0.14), 0.012)
	var pol_gold_mat := _make_cartoon_mat(Color(1.0, 0.82, 0.18), 0.012)
	var pol_visor_mat := _make_cartoon_mat(Color(0.08, 0.08, 0.10), 0.014)
	var pol_base := CylinderMesh.new()
	pol_base.top_radius = 0.228
	pol_base.bottom_radius = 0.228
	pol_base.height = 0.075
	_add_hat_part(police, pol_base, Vector3(0.0, 0.15, 0.0), pol_band_mat)
	var pol_top := CylinderMesh.new()
	pol_top.top_radius = 0.295
	pol_top.bottom_radius = 0.228
	pol_top.height = 0.105
	_add_hat_part(police, pol_top, Vector3(0.0, 0.235, 0.015), pol_mat, Vector3(7.0, 0.0, 0.0))
	var pol_cord := CylinderMesh.new()
	pol_cord.top_radius = 0.234
	pol_cord.bottom_radius = 0.234
	pol_cord.height = 0.022
	_add_hat_part(police, pol_cord, Vector3(0.0, 0.125, 0.0), pol_gold_mat)
	var pol_visor := BoxMesh.new()
	pol_visor.size = Vector3(0.30, 0.026, 0.20)
	_add_hat_part(police, pol_visor, Vector3(0.0, 0.11, -0.21), pol_visor_mat, Vector3(12.0, 0.0, 0.0))
	var pol_badge := CylinderMesh.new()
	pol_badge.top_radius = 0.048
	pol_badge.bottom_radius = 0.048
	pol_badge.height = 0.024
	_add_hat_part(police, pol_badge, Vector3(0.0, 0.215, -0.245), pol_gold_mat, Vector3(90.0, 0.0, 0.0))
	police.visible = false
	hat_holder.add_child(police)
	hat_nodes.append(police)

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
	sfx_bank["splash"] = _make_wav(0.24, 300.0, 80.0, 0.85)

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
	_step_voice_chat(delta)
	if speaking_timer > 0.0:
		speaking_timer = maxf(0.0, speaking_timer - delta)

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
	var mic_tag := " [ĐANG NÓI]" if speaking_timer > 0.0 else ""
	if status_timer > 0.0:
		status_timer -= delta
		hp_label.text = status_text
	elif bind_mode == 1:
		hp_label.text = "%s [TRÓI CHÂN]%s" % [cached_display_name, mic_tag]
	elif bind_mode == 2:
		hp_label.text = "%s [TRÓI TAY]%s" % [cached_display_name, mic_tag]
	elif is_blocking:
		hp_label.text = "%s [THỦ KHIÊN]%s" % [cached_display_name, mic_tag]
	elif weapon_id == Weapon.CARD:
		var c_names := ["ĐỎ", "XANH", "TÍM"]
		hp_label.text = "%s [BÀI %s]%s" % [cached_display_name, c_names[card_color] if card_respawn_timer <= 0.0 else "...", mic_tag]
	else:
		hp_label.text = "%s [%s]%s" % [cached_display_name, w_names[weapon_id], mic_tag]

	if not is_multiplayer_authority() and has_net_state:
		if global_position.distance_squared_to(net_pos) > 400.0:
			global_position = net_pos
		else:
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
		blob_shadow.visible = shadow_has_ground
		if shadow_has_ground:
			blob_shadow.global_position = Vector3(global_position.x, shadow_ground_y + 0.02, global_position.z)
			var h := maxf(0.0, global_position.y - (shadow_ground_y + 0.90))
			var sc := clampf(1.0 - h * 0.14, 0.35, 1.0)
			blob_shadow.scale = Vector3(sc, 1.0, sc)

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

func _update_shadow_ground(delta: float, is_shanghai: bool) -> void:
	if not is_shanghai:
		shadow_has_ground = global_position.y > 0.0
		shadow_ground_y = 0.25
		return

	if is_multiplayer_authority() and is_on_floor():
		shadow_has_ground = true
		shadow_ground_y = global_position.y - 0.90
		return

	shadow_ray_timer -= delta
	if shadow_ray_timer > 0.0:
		return
	shadow_ray_timer = 0.05

	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(global_position, global_position + Vector3(0.0, -8.0, 0.0))
	q.exclude = [get_rid()]
	q.collision_mask = 3
	var res := space.intersect_ray(q)
	if not res.is_empty() and float(res["position"].y) > -0.1:
		shadow_has_ground = true
		shadow_ground_y = float(res["position"].y)
	else:
		shadow_has_ground = false

func _physics_process(delta: float) -> void:
	var is_shanghai: bool = main_node != null and main_node.has_method("is_shanghai_map") and main_node.is_shanghai_map()
	_update_shadow_ground(delta, is_shanghai)

	if not is_multiplayer_authority():
		return

	var death_y: float = -0.20 if is_shanghai else -8.0
	if global_position.y < death_y:
		if is_shanghai:
			_spawn_water_splash.rpc()
		_die_and_respawn(is_shanghai)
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
	if on_floor:
		jumps_left = 2
	elif was_on_floor and jumps_left == 2:
		jumps_left = 1

	if train_carry_timer > 0.0:
		train_carry_timer = maxf(0.0, train_carry_timer - delta)
		if on_floor:
			last_platform_vel = train_platform_vel
			air_carry_vel = Vector3.ZERO
	elif on_floor:
		var pv := get_platform_velocity()
		pv.y = 0.0
		last_platform_vel = pv if pv.length_squared() > 0.25 else Vector3.ZERO
		air_carry_vel = Vector3.ZERO

	if on_floor and not was_on_floor:
		air_carry_vel = Vector3.ZERO
		_play_land_squash.rpc()
	elif was_on_floor and not on_floor and velocity.y <= 0.0 and last_platform_vel.length_squared() > 0.25:
		air_carry_vel = last_platform_vel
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

	var space_now := Input.is_key_pressed(KEY_SPACE)
	var space_just := space_now and not was_space_pressed
	was_space_pressed = space_now

	if (space_just or touch_jump) and bind_mode != 1 and jumps_left > 0:
		var is_first_jump := on_floor or train_carry_timer > 0.0
		jumps_left -= 1
		velocity.y = jump_velocity if is_first_jump else jump_velocity * 0.92
		if is_first_jump and last_platform_vel.length_squared() > 0.25:
			air_carry_vel = last_platform_vel
			train_carry_timer = 0.0
			on_floor = false
		elif not is_first_jump:
			_play_land_squash.rpc()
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
		var carry := Vector3.ZERO
		if on_floor and train_carry_timer > 0.0:
			carry = train_platform_vel
		elif not on_floor:
			carry = air_carry_vel

		var rel_vx := velocity.x - active_platform_vel.x
		var rel_vz := velocity.z - active_platform_vel.z
		var accel := (11.0 if direction else 7.5) if on_floor else (6.0 if direction else (1.5 if carry.length_squared() > 0.25 else 3.5))
		rel_vx = move_toward(rel_vx, direction.x * cur_speed, cur_speed * accel * delta)
		rel_vz = move_toward(rel_vz, direction.z * cur_speed, cur_speed * accel * delta)
		velocity.x = rel_vx + carry.x
		velocity.z = rel_vz + carry.z
		active_platform_vel = carry
	else:
		active_platform_vel = Vector3.ZERO

	move_and_slide()

	if is_shanghai and main_node and main_node.shanghai_map and main_node.shanghai_map.has_method("wrap_world_pos"):
		var wrapped: Vector3 = main_node.shanghai_map.wrap_world_pos(global_position)
		if wrapped != global_position:
			var delta_wrap := wrapped - global_position
			global_position = wrapped
			reset_physics_interpolation()
			if bind_mode > 0:
				bind_anchor += delta_wrap
			if shield_flying:
				shield_world_pos += delta_wrap
			if card_flying:
				card_world_pos += delta_wrap
			main_node.shanghai_map.update_visuals(global_position, main_node.map_time)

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
		var net_vel := velocity - active_platform_vel
		if multiplayer.is_server():
			for pid in multiplayer.get_peers():
				_apply_net_state.rpc_id(pid, global_position, net_vel, rotation.y, hp, weapon_id, is_blocking, am_air, shield_flying, shield_world_pos, card_color, card_flying, card_world_pos, c_hid, bind_mode, bind_anchor)
		else:
			_relay_state_to_host.rpc_id(1, global_position, net_vel, rotation.y, hp, weapon_id, is_blocking, am_air, shield_flying, shield_world_pos, card_color, card_flying, card_world_pos, c_hid, bind_mode, bind_anchor)

func apply_vehicle_knockback(push_vel: Vector3) -> void:
	if not is_multiplayer_authority():
		return
	air_carry_vel = Vector3.ZERO
	last_platform_vel = Vector3.ZERO
	active_platform_vel = Vector3.ZERO
	train_carry_timer = 0.0
	velocity = push_vel
	_play_hit_wobble.rpc()
	_show_status.rpc("LENG KENG!")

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

	var target_vel := (velocity - active_platform_vel) if is_multiplayer_authority() else puppet_vel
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
		air_carry_vel = Vector3.ZERO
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

func _die_and_respawn(fell_in_water: bool = false) -> void:
	var killer := 0
	if last_attacker_id > 0 and (Time.get_ticks_msec() - last_hit_time_ms) <= 7000:
		killer = last_attacker_id
	if not main_node:
		main_node = get_node_or_null("/root/Main")
	if main_node:
		main_node.register_kill.rpc_id(1, killer, name.to_int(), fell_in_water)
	_respawn()

func _respawn() -> void:
	hp = 100
	is_blocking = false
	shield_flying = false
	card_flying = false
	card_respawn_timer = 0.0
	bind_mode = 0
	last_attacker_id = 0
	air_carry_vel = Vector3.ZERO
	last_platform_vel = Vector3.ZERO
	active_platform_vel = Vector3.ZERO
	train_carry_timer = 0.0
	velocity = Vector3.ZERO
	if main_node and main_node.has_method("get_safe_spawn_position"):
		position = main_node.get_safe_spawn_position(self)
		main_node.force_update_map_around(position)
	else:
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

@rpc("any_peer", "call_local", "unreliable")
func _spawn_water_splash() -> void:
	_play_sfx("splash")
	_spawn_hit_sparks(Color(0.55, 0.90, 1.0))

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
		air_carry_vel = Vector3.ZERO
		velocity += push_dir * 6.5 + Vector3.UP * 3.0
		_play_hit_wobble.rpc()
		if hp <= 0:
			_die_and_respawn(false)

	elif c_col == CardColor.GREEN:
		bind_mode = 1 if hit_y_local < 0.05 else 2
		bind_timer = 2.0
		bind_anchor = Vector3(global_position.x, shadow_ground_y + 0.02, global_position.z)
		is_blocking = false
		_play_hit_wobble.rpc()
		_show_status.rpc("TRÓI CHÂN!" if bind_mode == 1 else "TRÓI TAY!")

	elif c_col == CardColor.PURPLE:
		var my_old_pos := global_position
		global_position = thrower_pos
		reset_physics_interpolation()
		air_carry_vel = Vector3.ZERO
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
	reset_physics_interpolation()
	air_carry_vel = Vector3.ZERO
	velocity = Vector3.ZERO
	_play_sfx("parry")
	_show_status.rpc("SWAP!")

@rpc("any_peer", "reliable")
func _on_parried(bounce_dir: Vector3, recoil_dmg: int, blocker_id: int) -> void:
	if not is_multiplayer_authority():
		return
	_play_sfx("parry")
	air_carry_vel = Vector3.ZERO
	velocity += bounce_dir * 8.0 + Vector3.UP * 3.0
	if recoil_dmg > 0:
		hp -= recoil_dmg
		last_attacker_id = blocker_id
		last_hit_time_ms = Time.get_ticks_msec()
		_play_hit_wobble.rpc()
		if hp <= 0:
			_die_and_respawn(false)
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
	air_carry_vel = Vector3.ZERO
	velocity += push_dir * 8.0 + Vector3.UP * lift
	_play_hit_wobble.rpc()

	if is_crit:
		_show_status.rpc("CRIT!")

	if hp <= 0:
		_die_and_respawn(false)

func take_damage_parry_bounce(bounce_dir: Vector3, recoil_dmg: int, blocker_id: int = 0) -> void:
	_on_parried.rpc_id(get_multiplayer_authority(), bounce_dir, recoil_dmg, blocker_id)

func _exit_tree() -> void:
	if is_multiplayer_authority() and mic_enabled:
		AudioServer.set_input_device_active(false)

func _build_voice_chat() -> void:
	if is_multiplayer_authority():
		print("Input devices: ", AudioServer.get_input_device_list(), " | Current: ", AudioServer.input_device)
	else:
		voice_3d = AudioStreamPlayer3D.new()
		var gen := AudioStreamGenerator.new()
		var in_rate := AudioServer.get_input_mix_rate()
		gen.mix_rate = (in_rate if in_rate > 0.0 else AudioServer.get_mix_rate()) / 4.0
		gen.buffer_length = 0.25
		voice_3d.stream = gen
		voice_3d.unit_size = 8.0
		voice_3d.max_distance = 32.0
		voice_3d.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		voice_3d.volume_db = 4.0
		add_child(voice_3d)
		voice_3d.play()

func set_mic_enabled(enabled: bool) -> void:
	if not is_multiplayer_authority():
		mic_enabled = enabled
		return
	if enabled and AudioServer.input_device == "":
		AudioServer.input_device = "Default"
	var err := AudioServer.set_input_device_active(enabled)
	if enabled and err != OK:
		push_error("Không thể mở mic (mã lỗi: %d)" % err)
		mic_enabled = false
	else:
		mic_enabled = enabled
		if enabled:
			var stale := AudioServer.get_input_frames_available()
			if stale > 0:
				AudioServer.get_input_frames(stale)

func _step_voice_chat(_delta: float) -> void:
	if not is_multiplayer_authority() or not mic_enabled:
		return
	var avail := AudioServer.get_input_frames_available()
	if avail < 480:
		return
	var take := mini(avail, 4800)
	var raw: PackedVector2Array = AudioServer.get_input_frames(take)
	var ds_count: int = raw.size() >> 2
	if ds_count <= 0:
		return

	var pcm := PackedByteArray()
	pcm.resize(ds_count * 2)
	var sum_sq := 0.0
	for i in range(ds_count):
		var b := i * 4
		var s := 0.0
		for k in range(4):
			var fr := raw[b + k]
			s += (fr.x + fr.y) * 0.5
		s *= 0.25
		sum_sq += s * s
		pcm.encode_s16(i * 2, int(clampf(s, -1.0, 1.0) * 32767.0))

	var rms := sqrt(sum_sq / float(ds_count))
	if rms < 0.0015:
		return

	speaking_timer = 0.22
	if multiplayer.has_multiplayer_peer():
		if multiplayer.is_server():
			for pid in multiplayer.get_peers():
				_apply_voice_packet.rpc_id(pid, pcm)
		else:
			_relay_voice_to_host.rpc_id(1, pcm)

@rpc("any_peer", "unreliable")
func _relay_voice_to_host(pcm: PackedByteArray) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender != get_multiplayer_authority():
		return
	_push_voice_to_3d(pcm)
	for pid in multiplayer.get_peers():
		if pid != sender:
			_apply_voice_packet.rpc_id(pid, pcm)

@rpc("any_peer", "unreliable")
func _apply_voice_packet(pcm: PackedByteArray) -> void:
	if is_multiplayer_authority():
		return
	_push_voice_to_3d(pcm)

func _push_voice_to_3d(pcm: PackedByteArray) -> void:
	if not voice_3d:
		return
	if not voice_3d.playing:
		voice_3d.play()
	var pb := voice_3d.get_stream_playback() as AudioStreamGeneratorPlayback
	if not pb:
		return
	var n: int = pcm.size() >> 1
	if n <= 0 or pb.get_frames_available() < n:
		return
	var frames := PackedVector2Array()
	frames.resize(n)
	for i in range(n):
		var v := float(pcm.decode_s16(i * 2)) / 32767.0
		frames[i] = Vector2(v, v)
	pb.push_buffer(frames)
	speaking_timer = 0.25
