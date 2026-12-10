extends CharacterBody3D

@export var speed: float = 6.8
@export var jump_velocity: float = 8.8
@export var hp: int = 100

enum Weapon { SWORD, HAMMER, SHIELD }

var gravity: float = 24.0
var mouse_sensitivity: float = 0.005

var weapon_id: int = Weapon.SWORD
var can_attack: bool = true
var can_skill: bool = true
var attack_active_timer: float = 0.0
var attack_is_crit: bool = false
var dash_timer: float = 0.0
var is_blocking: bool = false
var status_text: String = ""
var status_timer: float = 0.0
var hit_targets: Array = []
var auto_attack_test: bool = false

# Biến cho Khiên bay Boomerang
var shield_flying: bool = false
var shield_state: int = 0 # 0 = bay tới, 1 = quay về
var shield_world_pos: Vector3 = Vector3.ZERO
var shield_dir: Vector3 = Vector3.FORWARD
var shield_traveled: float = 0.0
var shield_return_hits: Array = []

var last_attacker_id: int = 0
var last_hit_time_ms: int = 0

var sync_timer: float = 0.0
var net_pos: Vector3 = Vector3.ZERO
var net_rot_y: float = 0.0
var has_net_state: bool = false

var anim_time: float = 0.0
var prev_pos: Vector3 = Vector3.ZERO
var prev_yaw: float = 0.0
var was_on_floor: bool = false
var punch_timer: float = 0.0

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
var flying_shield_vis: Node3D
var hp_bar_mat: ShaderMaterial
var sfx_player: AudioStreamPlayer
var sfx_bank: Dictionary = {}
var touch_hud: Control
var main_node: Node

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

	net_pos = global_position
	net_rot_y = rotation.y
	prev_pos = global_position
	prev_yaw = rotation.y
	_apply_stickman_style()
	_build_weapons()
	_build_hp_bar()
	_build_sounds()
	_update_weapon_visibility()
	touch_hud = get_node_or_null("/root/Main/GameHUD/TouchHUD")
	main_node = get_node_or_null("/root/Main")
	var spring := camera.get_parent() as SpringArm3D
	if spring:
		spring.add_excluded_object(get_rid())
		spring.collision_mask = 0

	if not is_multiplayer_authority():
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
		Color(0.0, 0.92, 1.0),  # Cyan
		Color(1.0, 0.9, 0.1),   # Vàng
		Color(1.0, 0.25, 0.35), # Đỏ
		Color(0.3, 1.0, 0.4),   # Xanh lá
		Color(0.85, 0.35, 1.0), # Tím
		Color(1.0, 0.55, 0.1)   # Cam
	]
	var id_num := name.to_int()
	var chosen_color: Color = colors[0] if id_num == 1 else colors[1 + (absi(id_num) % (colors.size() - 1))]
	var body_mat := _make_cartoon_mat(chosen_color, 0.025)

	for node in visuals.find_children("*", "MeshInstance3D", true, false):
		if node is MeshInstance3D:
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

func _build_weapons() -> void:
	weapon_holder = Node3D.new()
	weapon_holder.position = Vector3(0.0, -0.32, 0.0)
	elbow_right_pivot.add_child(weapon_holder)

	# 0: KIẾM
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

	# 1: BÚA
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

	# 2: KHIÊN cầm tay & KHIÊN bay Boomerang
	var shield := _make_shield_disc()
	shield.position = Vector3(-0.08, 0.0, 0.0)
	weapon_holder.add_child(shield)
	weapon_nodes.append(shield)

	flying_shield_vis = _make_shield_disc()
	flying_shield_vis.top_level = true
	flying_shield_vis.visible = false
	add_child(flying_shield_vis)

func _update_weapon_visibility() -> void:
	for i in range(weapon_nodes.size()):
		if i == Weapon.SHIELD:
			weapon_nodes[i].visible = (weapon_id == Weapon.SHIELD and not shield_flying)
		else:
			weapon_nodes[i].visible = (i == weapon_id)

func _unhandled_input(event: InputEvent) -> void:
	if not is_multiplayer_authority():
		return
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_rotate_camera(event.relative)

	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_1:
			_switch_weapon(Weapon.SWORD)
		elif event.keycode == KEY_2:
			_switch_weapon(Weapon.HAMMER)
		elif event.keycode == KEY_3:
			_switch_weapon(Weapon.SHIELD)
		elif event.keycode == KEY_F:
			auto_attack_test = not auto_attack_test
			_show_status.rpc("AUTO ON" if auto_attack_test else "AUTO OFF")

func _switch_weapon(new_w: int) -> void:
	weapon_id = new_w
	is_blocking = false
	shield_flying = false
	_update_weapon_visibility()

func _rotate_camera(relative: Vector2) -> void:
	rotate_y(-relative.x * mouse_sensitivity)
	camera_pivot.rotate_x(-relative.y * mouse_sensitivity)
	camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, deg_to_rad(-55), deg_to_rad(15))

func _process(delta: float) -> void:
	if hp_bar_mat:
		hp_bar_mat.set_shader_parameter("hp_ratio", clampf(float(hp) / 100.0, 0.0, 1.0))

	var w_names := ["KIẾM", "BÚA", "KHIÊN"]
	var d_name: String = main_node.get_player_display_name(name.to_int()) if (main_node and main_node.has_method("get_player_display_name")) else name
	if status_timer > 0.0:
		status_timer -= delta
		hp_label.text = status_text
	elif is_blocking:
		hp_label.text = "%s [THỦ KHIÊN]" % d_name
	else:
		hp_label.text = "%s [%s]" % [d_name, w_names[weapon_id]]

	if is_multiplayer_authority() and touch_hud and touch_hud.camera_drag_delta != Vector2.ZERO:
		_rotate_camera(touch_hud.camera_drag_delta)
		touch_hud.camera_drag_delta = Vector2.ZERO

	# Hiển thị Khiên đang bay xoay tròn trên mọi máy
	if shield_flying:
		flying_shield_vis.visible = true
		flying_shield_vis.global_position = shield_world_pos
		flying_shield_vis.rotate_y(20.0 * delta)
	else:
		flying_shield_vis.visible = false
	_update_weapon_visibility()

	_animate_floppy_spring(delta)

func _physics_process(delta: float) -> void:
	if not is_multiplayer_authority():
		if has_net_state:
			global_position = global_position.lerp(net_pos, minf(1.0, 18.0 * delta))
			rotation.y = lerp_angle(rotation.y, net_rot_y, minf(1.0, 18.0 * delta))
		return

	if global_position.y < -8.0:
		_die_and_respawn()
		return

	var on_floor := is_on_floor()
	if on_floor and not was_on_floor:
		_play_land_squash.rpc()
	was_on_floor = on_floor

	if not on_floor:
		velocity.y -= gravity * delta

	var touch_jump := false
	var touch_attack := false
	var touch_skill := false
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
		if touch_hud.selected_weapon != -1:
			_switch_weapon(touch_hud.selected_weapon)
			touch_hud.selected_weapon = -1

	if (Input.is_key_pressed(KEY_SPACE) or touch_jump) and on_floor:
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

	if shield_flying:
		_step_flying_shield(delta)

	if attack_active_timer > 0.0:
		attack_active_timer -= delta
		_check_weapon_hit()

	var is_mobile := OS.has_feature("android") or OS.has_feature("ios")
	var pc_mouse_atk := (not is_mobile) and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)
	if (auto_attack_test or touch_attack or Input.is_key_pressed(KEY_J) or pc_mouse_atk) and can_attack:
		_attack()

	if (touch_skill or Input.is_key_pressed(KEY_K) or Input.is_key_pressed(KEY_E)) and can_skill:
		_use_skill()

	sync_timer += delta
	if sync_timer >= 0.033:
		sync_timer = 0.0
		if multiplayer.is_server():
			for pid in multiplayer.get_peers():
				_apply_net_state.rpc_id(pid, global_position, rotation.y, hp, weapon_id, is_blocking, shield_flying, shield_world_pos)
		else:
			_relay_state_to_host.rpc_id(1, global_position, rotation.y, hp, weapon_id, is_blocking, shield_flying, shield_world_pos)

# Tìm đối thủ gần tâm màn hình nhất trong tầm nhìn (chỉ chọn hướng để quơ vào, không auto trúng)
func _find_best_aim_target(max_dist: float, max_angle_deg: float) -> Node3D:
	var cam_pos := camera.global_position
	var cam_fwd := -camera.global_transform.basis.z
	var min_dot := cos(deg_to_rad(max_angle_deg))
	var best_dot := min_dot
	var best_target: Node3D = null

	for other in get_parent().get_children():
		if other is CharacterBody3D and other != self:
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
	var dt := minf(maxf(delta, 0.001), 0.05)
	var actual_vel := (global_position - prev_pos) / dt
	prev_pos = global_position

	var local_vel := global_transform.basis.inverse() * actual_vel
	var horiz_speed := Vector2(local_vel.x, local_vel.z).length()

	var yaw_diff := angle_difference(prev_yaw, rotation.y)
	prev_yaw = rotation.y
	var turn_rate := clampf(yaw_diff / dt, -10.0, 10.0)

	punch_timer = maxf(0.0, punch_timer - dt)
	if horiz_speed > 0.4:
		anim_time += dt * (8.5 + horiz_speed * 0.7)
	else:
		anim_time += dt * 2.5

	var run_ratio := clampf(horiz_speed / speed, 0.0, 1.2)

	var target_pitch := clampf(local_vel.z * 0.03, -0.25, 0.25)
	var target_roll := clampf(-local_vel.x * 0.04 + turn_rate * 0.03, -0.3, 0.3)
	var target_bob := sin(anim_time * 2.0) * 0.025 * run_ratio + sin(anim_time) * 0.01

	sp_pitch = _spring(sp_pitch, target_pitch, 120.0, 8.0, dt)
	sp_roll = _spring(sp_roll, target_roll, 120.0, 8.0, dt)
	sp_yaw_twist = _spring(sp_yaw_twist, clampf(-turn_rate * 0.03, -0.35, 0.35), 120.0, 7.5, dt)
	sp_bob_y = _spring(sp_bob_y, target_bob, 150.0, 8.5, dt)

	sp_pitch.x = clampf(sp_pitch.x, -0.35, 0.35)
	sp_roll.x = clampf(sp_roll.x, -0.35, 0.35)

	visuals.rotation = Vector3(sp_pitch.x, sp_yaw_twist.x, sp_roll.x)
	visuals.position.y = clampf(sp_bob_y.x, -0.25, 0.15)

	sp_head_x = _spring(sp_head_x, -sp_pitch.x + sin(anim_time) * 0.05, 95.0, 6.5, dt)
	sp_head_z = _spring(sp_head_z, -sp_roll.x, 95.0, 6.5, dt)
	head_pivot.rotation = Vector3(clampf(sp_head_x.x, -0.4, 0.4), 0.0, clampf(sp_head_z.x, -0.4, 0.4))

	var leg_swing := sin(anim_time) * 0.75 * run_ratio
	var tgt_leg_l := leg_swing
	var tgt_leg_r := -leg_swing
	var tgt_knee_l := -clampf(sin(anim_time + 0.5), 0.0, 1.0) * 0.65 * run_ratio - 0.08
	var tgt_knee_r := -clampf(sin(anim_time + PI + 0.5), 0.0, 1.0) * 0.65 * run_ratio - 0.08

	sp_leg_l_x = _spring(sp_leg_l_x, tgt_leg_l, 135.0, 7.5, dt)
	sp_leg_r_x = _spring(sp_leg_r_x, tgt_leg_r, 135.0, 7.5, dt)
	sp_knee_l = _spring(sp_knee_l, tgt_knee_l, 135.0, 7.5, dt)
	sp_knee_r = _spring(sp_knee_r, tgt_knee_r, 135.0, 7.5, dt)

	leg_left_pivot.rotation = Vector3(sp_leg_l_x.x, 0.0, -0.10 - sp_roll.x * 0.3)
	leg_right_pivot.rotation = Vector3(sp_leg_r_x.x, 0.0, 0.10 - sp_roll.x * 0.3)
	knee_left_pivot.rotation.x = clampf(sp_knee_l.x, -1.1, 0.0)
	knee_right_pivot.rotation.x = clampf(sp_knee_r.x, -1.1, 0.0)

	var spin_flail := clampf(turn_rate * 0.09, -0.8, 0.8)
	var tgt_arm_l_x := -leg_swing * 0.8 + sin(anim_time) * 0.08
	var tgt_arm_l_z := -0.28 + spin_flail
	var tgt_elbow_l := 0.35 + maxf(0.0, -leg_swing) * 0.5

	var tgt_arm_r_x := 0.55 + leg_swing * 0.45
	var tgt_arm_r_z := 0.25 + spin_flail
	var tgt_elbow_r := 0.45

	if weapon_id == Weapon.SHIELD and not shield_flying:
		tgt_arm_r_x = 1.05
		tgt_arm_r_z = -0.35
		tgt_elbow_r = 0.45

	if is_blocking:
		tgt_arm_r_x = 1.25
		tgt_arm_r_z = -0.55
		tgt_elbow_r = 0.35
	elif punch_timer > 0.0:
		tgt_arm_r_x = 1.65
		tgt_arm_r_z = -0.15
		tgt_elbow_r = 0.1

	sp_arm_l_x = _spring(sp_arm_l_x, tgt_arm_l_x, 120.0, 7.0, dt)
	sp_arm_l_z = _spring(sp_arm_l_z, tgt_arm_l_z, 100.0, 6.5, dt)
	sp_elbow_l = _spring(sp_elbow_l, tgt_elbow_l, 120.0, 7.0, dt)

	var r_stiff := 220.0 if punch_timer > 0.0 else 120.0
	sp_arm_r_x = _spring(sp_arm_r_x, tgt_arm_r_x, r_stiff, 7.5, dt)
	sp_arm_r_z = _spring(sp_arm_r_z, tgt_arm_r_z, r_stiff, 7.0, dt)
	sp_elbow_r = _spring(sp_elbow_r, tgt_elbow_r, r_stiff, 7.5, dt)

	arm_left_pivot.rotation = Vector3(sp_arm_l_x.x, 0.0, sp_arm_l_z.x)
	arm_right_pivot.rotation = Vector3(sp_arm_r_x.x, 0.0, sp_arm_r_z.x)
	elbow_left_pivot.rotation.x = clampf(sp_elbow_l.x, 0.0, 1.8)
	elbow_right_pivot.rotation.x = clampf(sp_elbow_r.x, 0.0, 1.8)

func _attack() -> void:
	# Đang ném khiên chưa về thì không đánh tiếp được
	if weapon_id == Weapon.SHIELD and shield_flying:
		return

	is_blocking = false
	can_attack = false

	if weapon_id == Weapon.SHIELD:
		_throw_shield()
		await get_tree().create_timer(0.35).timeout
		can_attack = true
		return

	# Kiếm & Búa: xoay mặt về phía đối thủ gần tâm màn hình nhất để quơ vào
	var aim_target := _find_best_aim_target(4.5, 55.0)
	if aim_target:
		_face_toward_point(aim_target.global_position)

	# Crit kiểu Minecraft: đang rơi từ trên không xuống
	attack_is_crit = (not is_on_floor() and velocity.y < -1.5)
	hit_targets.clear()
	attack_active_timer = 0.20
	_play_punch_anim.rpc()
	_play_sfx("swing")

	var cooldown := 0.55 if weapon_id == Weapon.HAMMER else 0.35
	await get_tree().create_timer(cooldown).timeout
	can_attack = true

func _throw_shield() -> void:
	var aim_target := _find_best_aim_target(15.0, 50.0)
	var start := global_position + Vector3(0.0, 0.3, 0.0)
	var dir: Vector3
	if aim_target:
		_face_toward_point(aim_target.global_position)
		dir = ((aim_target.global_position + Vector3(0.0, 0.25, 0.0)) - start).normalized()
	else:
		dir = (-camera.global_transform.basis.z).normalized()

	shield_flying = true
	shield_state = 0
	shield_world_pos = start + dir * 0.6
	shield_dir = dir
	shield_traveled = 0.0
	shield_return_hits.clear()
	_play_punch_anim.rpc()
	_play_sfx("swing")

func _dist_point_to_segment(p: Vector3, a: Vector3, b: Vector3) -> float:
	var ab := b - a
	var len_sq := ab.length_squared()
	if len_sq < 0.0001:
		return p.distance_to(a)
	var t := clampf((p - a).dot(ab) / len_sq, 0.0, 1.0)
	return p.distance_to(a + ab * t)

func _step_flying_shield(delta: float) -> void:
	var prev_shield := shield_world_pos
	if shield_state == 0:
		# Bay tới tối đa 8.5m
		var step := 20.0 * delta
		shield_world_pos += shield_dir * step
		shield_traveled += step

		for other in get_parent().get_children():
			if other is CharacterBody3D and other != self:
				var center: Vector3 = other.global_position + Vector3(0.0, 0.25, 0.0)
				if _dist_point_to_segment(center, prev_shield, shield_world_pos) <= 0.9:
					var push_dir := shield_dir
					push_dir.y = 0
					push_dir = push_dir.normalized()
					# Khiên KHÔNG có Crit, gây 22 dmg và lập tức quay về
					other.take_damage.rpc_id(other.get_multiplayer_authority(), 14, push_dir, get_path(), name.to_int(), false, false, prev_shield)
					shield_state = 1
					shield_return_hits.append(other)
					break

		if shield_state == 0 and shield_traveled >= 8.5:
			shield_state = 1
	else:
		# Bay về tay & xuyên qua gây sát thương mọi kẻ đứng giữa đường
		var home := global_position + Vector3(0.0, 0.3, 0.0)
		var to_home := home - shield_world_pos
		var dist := to_home.length()
		var step := 22.0 * delta
		if dist <= step + 0.75:
			shield_flying = false
			return

		var ret_dir := to_home / dist
		shield_world_pos += ret_dir * step

		for other in get_parent().get_children():
			if other is CharacterBody3D and other != self and not shield_return_hits.has(other):
				var center: Vector3 = other.global_position + Vector3(0.0, 0.25, 0.0)
				if _dist_point_to_segment(center, prev_shield, shield_world_pos) <= 0.9:
					shield_return_hits.append(other)
					var push_dir := ret_dir
					push_dir.y = 0
					push_dir = push_dir.normalized() if push_dir.length_squared() > 0.01 else -global_transform.basis.z
					other.take_damage.rpc_id(other.get_multiplayer_authority(), 14, push_dir, get_path(), name.to_int(), false, false, prev_shield)

func _use_skill() -> void:
	if weapon_id == Weapon.SHIELD:
		if shield_flying:
			return
		is_blocking = not is_blocking
		_show_status.rpc("GUARD ON" if is_blocking else "GUARD OFF")
		can_skill = false
		await get_tree().create_timer(0.25).timeout
		can_skill = true
		return

	can_skill = false

	if weapon_id == Weapon.SWORD:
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
		# Đập đất sát thương lớn (40) + hất xa + phá thủ Khiên!
		velocity.y = 4.2
		_play_punch_anim.rpc()
		_spawn_shockwave.rpc()
		for other in get_parent().get_children():
			if other is CharacterBody3D and other != self:
				if global_position.distance_to(other.global_position) <= 4.6:
					var push: Vector3 = other.global_position - global_position
					push.y = 0
					push = (push.normalized() if push.length_squared() > 0.01 else -global_transform.basis.z)
					other.take_damage.rpc_id(other.get_multiplayer_authority(), 50, push * 2.1, get_path(), name.to_int(), false, true, global_position)

	await get_tree().create_timer(2.0).timeout
	can_skill = true

func _check_weapon_hit() -> void:
	for body in hitbox.get_overlapping_bodies():
		if body is CharacterBody3D and body != self and not hit_targets.has(body):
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

			body.take_damage.rpc_id(body.get_multiplayer_authority(), base_dmg, push_dir, get_path(), name.to_int(), attack_is_crit, false, global_position)

func _die_and_respawn() -> void:
	var killer := 0
	if last_attacker_id > 0 and (Time.get_ticks_msec() - last_hit_time_ms) <= 7000:
		killer = last_attacker_id
	var main_node := get_node_or_null("/root/Main")
	if main_node:
		main_node.register_kill.rpc_id(1, killer, name.to_int())
	_respawn()

func _respawn() -> void:
	hp = 100
	is_blocking = false
	shield_flying = false
	last_attacker_id = 0
	velocity = Vector3.ZERO
	position = Vector3(randf_range(-12.0, 12.0), 3.0, randf_range(-12.0, 12.0))

@rpc("authority", "call_local", "reliable")
func reset_for_new_match() -> void:
	if is_multiplayer_authority():
		_respawn()

@rpc("any_peer", "reliable")
func _request_state_from_host() -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender > 0:
		_apply_net_state.rpc_id(sender, global_position, rotation.y, hp, weapon_id, is_blocking, shield_flying, shield_world_pos)

@rpc("any_peer", "unreliable_ordered")
func _relay_state_to_host(pos: Vector3, rot_y: float, cur_hp: int, cur_weapon: int, blocking: bool, s_flying: bool, s_pos: Vector3) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender != get_multiplayer_authority():
		return
	_set_puppet_state(pos, rot_y, cur_hp, cur_weapon, blocking, s_flying, s_pos)
	for pid in multiplayer.get_peers():
		if pid != sender:
			_apply_net_state.rpc_id(pid, pos, rot_y, cur_hp, cur_weapon, blocking, s_flying, s_pos)

@rpc("any_peer", "unreliable_ordered")
func _apply_net_state(pos: Vector3, rot_y: float, cur_hp: int, cur_weapon: int, blocking: bool, s_flying: bool, s_pos: Vector3) -> void:
	if is_multiplayer_authority():
		return
	_set_puppet_state(pos, rot_y, cur_hp, cur_weapon, blocking, s_flying, s_pos)

func _set_puppet_state(pos: Vector3, rot_y: float, cur_hp: int, cur_weapon: int, blocking: bool, s_flying: bool, s_pos: Vector3) -> void:
	net_pos = pos
	net_rot_y = rot_y
	hp = cur_hp
	is_blocking = blocking
	shield_flying = s_flying
	shield_world_pos = s_pos
	if weapon_id != cur_weapon:
		weapon_id = cur_weapon
		_update_weapon_visibility()
	if not has_net_state:
		has_net_state = true
		global_position = pos
		prev_pos = pos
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
	punch_timer = 0.25
	sp_arm_r_x.y -= 10.0
	sp_yaw_twist.y += 10.0

@rpc("any_peer", "call_local", "unreliable")
func _play_hit_wobble() -> void:
	_play_sfx("hit")
	sp_pitch.y -= 5.0
	sp_head_x.y += 8.0
	sp_arm_l_z.y -= 8.0
	sp_arm_r_z.y += 8.0

@rpc("any_peer", "call_local", "unreliable")
func _spawn_shockwave() -> void:
	_play_sfx("slam")
	if not is_inside_tree():
		return
	var ring := MeshInstance3D.new()
	var mesh := TorusMesh.new()
	mesh.inner_radius = 0.7
	mesh.outer_radius = 1.0
	ring.mesh = mesh
	ring.material_override = _make_cartoon_mat(Color(1.0, 0.55, 0.1), 0.0)
	ring.position = global_position + Vector3(0, -0.7, 0)
	ring.scale = Vector3(0.5, 0.2, 0.5)
	get_parent().add_child(ring)

	var tw := create_tween()
	tw.tween_property(ring, "scale", Vector3(4.8, 0.2, 4.8), 0.32)
	tw.tween_callback(ring.queue_free)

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
func take_damage(amount: int, push_dir: Vector3, attacker_path: NodePath, attacker_id: int = 0, is_crit: bool = false, is_unblockable: bool = false, hit_origin: Vector3 = Vector3.ZERO) -> void:
	if not is_multiplayer_authority():
		return

	var attacker := get_node_or_null(attacker_path)

	# Kiểm tra xem đòn đánh có đi vào mặt trước (chỗ Khiên đang che) không
	var my_fwd := -global_transform.basis.z
	my_fwd.y = 0
	my_fwd = my_fwd.normalized()
	var from_hit := hit_origin - global_position
	from_hit.y = 0
	var is_front_hit := true
	if from_hit.length_squared() > 0.01:
		is_front_hit = my_fwd.dot(from_hit.normalized()) >= 0.55

	# 1. Thủ Khiên: chặn đc đòn trước mặt, NHƯNG thua Crit, Skill Búa và đòn đánh sau lưng/eo!
	if is_blocking:
		if (not is_crit) and (not is_unblockable) and is_front_hit:
			velocity += push_dir * 2.5
			_play_sfx("parry")
			_show_status.rpc("PARRY!")
			if attacker and attacker.has_method("take_damage_parry_bounce"):
				# Phản lại đúng sát thương gây ra + 6 máu
				attacker.take_damage_parry_bounce(-push_dir.normalized(), amount + 6, name.to_int())
			return
		else:
			# Bị phá thủ!
			is_blocking = false
			_show_status.rpc("BREAK!")

	# 2. Clash 2 vũ khí vung cùng lúc
	if attack_active_timer > 0.0 and not is_unblockable:
		velocity += push_dir * 5.5 + Vector3.UP * 2.0
		_play_sfx("parry")
		_show_status.rpc("CLASH!")
		if attacker and attacker.has_method("take_damage_parry_bounce"):
			attacker.take_damage_parry_bounce(-push_dir.normalized(), 0, name.to_int())
		return

	# 3. Trúng đòn thật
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
