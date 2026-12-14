extends Node3D

const CHUNK_SIZE: float = 44.0
const ASSET_DIR: String = "res://assets/shanghai/"

# Vòng ray khép kín 88m x 132m (bo góc bán kính 16m, chu vi ~412.5m)
# Đoạn thẳng Bắc chạy dọc z = 0 xuyên qua Quảng trường xuất phát!
const LOOP_X_HALF: float = 44.0
const LOOP_Z_MIN: float = 0.0
const LOOP_Z_MAX: float = 132.0
const LOOP_R: float = 16.0
const LOOP_STRAIGHT_X: float = 56.0
const LOOP_STRAIGHT_Z: float = 100.0
const LOOP_ARC: float = PI * 0.5 * 16.0
const LOOP_LEN: float = 2.0 * LOOP_STRAIGHT_X + 2.0 * LOOP_STRAIGHT_Z + 4.0 * LOOP_ARC
const TRAIN_SPEED: float = 11.5

# Không gian hình xuyến (Torus Wrap) 5x6 chunk (~220m x 264m) bao quanh vòng ray
const WRAP_CX_MIN: int = -2
const WRAP_NX: int = 5
const WRAP_CZ_MIN: int = -1
const WRAP_NZ: int = 6
const WRAP_W: float = float(WRAP_NX) * CHUNK_SIZE
const WRAP_D: float = float(WRAP_NZ) * CHUNK_SIZE
const WRAP_X_MIN: float = (float(WRAP_CX_MIN) - 0.5) * CHUNK_SIZE
const WRAP_X_MAX: float = WRAP_X_MIN + WRAP_W
const WRAP_Z_MIN: float = (float(WRAP_CZ_MIN) - 0.5) * CHUNK_SIZE
const WRAP_Z_MAX: float = WRAP_Z_MIN + WRAP_D

enum ChunkType {
	PLAZA,
	TRAM_STREET,
	TRAM_BRIDGE,
	HARBOR_PIER,
	WAIBAIDU_BRIDGE,
	HISTORIC_BUND,
	LANTERN_ALLEY,
	LOOP_CORNER,
	LOOP_STRAIGHT_NS
}

enum FitMode {
	UNIFORM,
	STRETCH
}

var world_env: WorldEnvironment
var dir_light: DirectionalLight3D
var floor_node: Node3D

var active: bool = false
var map_seed: int = 12345
var cur_center_cx: int = 999999
var cur_center_cz: int = 999999
var has_pending_chunks: bool = false

var chunks_root: Node3D
var trams_root: Node3D
var loop_tracks_root: Node3D
var crowd_root: Node3D
var water_plane: MeshInstance3D
var skyline_ring: Node3D

var loaded_chunks: Dictionary = {}
var chunk_boats: Array[Dictionary] = []
var loop_train_cars: Array[Dictionary] = []
var loop_track_nodes: Array[Node3D] = []
var crowd_npcs: Array[Dictionary] = []
var crowd_mmi: MultiMeshInstance3D
var crowd_mm: MultiMesh
var crowd_mesh: ArrayMesh
const CROWD_TOTAL_COUNT: int = 1440
const CROWD_MAX_VISIBLE: int = 240
var crowd_vis_cap: int = 240
var tram_hit_cd: float = 0.0

var glb_cache: Dictionary = {}
var converted_mat_cache: Dictionary = {}

var solid_fog_shader: Shader
var glb_fog_shader: Shader

var mat_asphalt: ShaderMaterial
var mat_stone: ShaderMaterial
var mat_wood_pier: ShaderMaterial
var mat_crate: ShaderMaterial
var mat_building_tan: ShaderMaterial
var mat_building_dark: ShaderMaterial
var mat_gold_lit: ShaderMaterial
var mat_lantern_red: ShaderMaterial
var mat_lantern_halo: ShaderMaterial
var mat_steel: ShaderMaterial
var mat_wire: ShaderMaterial
var mat_rail: ShaderMaterial
var mat_amber_trim: ShaderMaterial
var mat_tram_body: ShaderMaterial
var mat_boat_hull: ShaderMaterial
var mat_boat_deck: ShaderMaterial

var shared_crate_box: BoxMesh
var shared_lantern_mesh: SphereMesh
var shared_halo_quad: QuadMesh

func setup(p_env: WorldEnvironment, p_light: DirectionalLight3D, p_floor: Node3D) -> void:
	world_env = p_env
	dir_light = p_light
	floor_node = p_floor
	_init_shared_resources()

func _make_unshaded_mat(col: Color, no_fog: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = col
	m.disable_fog = no_fog
	return m

func _make_fog_col_mat(col: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = solid_fog_shader
	m.set_shader_parameter("col", col)
	return m

func _make_halo_mat(col: Color) -> ShaderMaterial:
	var halo_sh := Shader.new()
	halo_sh.code = """
shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
uniform vec4 col : source_color = vec4(1.0, 0.35, 0.12, 0.50);
void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(INV_VIEW_MATRIX[0], INV_VIEW_MATRIX[1], INV_VIEW_MATRIX[2], MODEL_MATRIX[3]);
}
void fragment() {
	float d = distance(UV, vec2(0.5)) * 2.0;
	float a = clamp(1.0 - d, 0.0, 1.0);
	ALBEDO = col.rgb;
	ALPHA = a * a * col.a;
}
"""
	var m := ShaderMaterial.new()
	m.shader = halo_sh
	m.set_shader_parameter("col", col)
	return m

func _make_stone_tile_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded;
varying vec3 world_pos;
void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 uv = world_pos.xz * vec2(0.9, 1.3);
	float row = floor(uv.y);
	uv.x += mod(row, 2.0) * 0.5;
	vec2 cell = fract(uv);
	float seam = min(min(cell.x, 1.0 - cell.x), min(cell.y, 1.0 - cell.y));
	float mortar = 1.0 - smoothstep(0.03, 0.075, seam);
	float rnd = fract(sin(dot(floor(uv), vec2(12.9898, 78.233))) * 43758.5453);
	vec3 brick = mix(vec3(0.20, 0.17, 0.16), vec3(0.27, 0.23, 0.20), rnd);
	vec3 base = mix(brick, vec3(0.08, 0.07, 0.07), mortar * 0.85);
	float fog = smoothstep(20.0, 38.0, length(VERTEX));
	ALBEDO = mix(base, vec3(0.025, 0.018, 0.045), fog);
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	return m

func _make_asphalt_road_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded;
varying vec3 world_pos;
void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 uv = world_pos.xz * 1.4;
	vec2 cell = fract(uv);
	float seam = min(min(cell.x, 1.0 - cell.x), min(cell.y, 1.0 - cell.y));
	float mortar = 1.0 - smoothstep(0.02, 0.06, seam);
	float rnd = fract(sin(dot(floor(uv), vec2(17.13, 91.7))) * 15731.743);
	vec3 road = mix(vec3(0.11, 0.10, 0.11), vec3(0.15, 0.13, 0.14), rnd);
	vec3 base = mix(road, vec3(0.06, 0.05, 0.06), mortar * 0.7);
	float fog = smoothstep(20.0, 38.0, length(VERTEX));
	ALBEDO = mix(base, vec3(0.025, 0.018, 0.045), fog);
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	return m

func _make_wood_plank_mat() -> ShaderMaterial:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded;
varying vec3 world_pos;
void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 uv = world_pos.xz * vec2(0.45, 2.2);
	float row = floor(uv.y);
	uv.x += mod(row, 2.0) * 0.35;
	vec2 cell = fract(uv);
	float seam_y = min(cell.y, 1.0 - cell.y);
	float seam_x = min(cell.x, 1.0 - cell.x);
	float line = max(1.0 - smoothstep(0.03, 0.08, seam_y), 1.0 - smoothstep(0.015, 0.035, seam_x));
	float rnd = fract(sin(dot(floor(uv), vec2(27.1, 63.7))) * 43758.54);
	vec3 wood = mix(vec3(0.24, 0.14, 0.08), vec3(0.32, 0.19, 0.11), rnd);
	vec3 base = mix(wood, vec3(0.08, 0.05, 0.03), line * 0.85);
	float fog = smoothstep(20.0, 38.0, length(VERTEX));
	ALBEDO = mix(base, vec3(0.025, 0.018, 0.045), fog);
}
"""
	var m := ShaderMaterial.new()
	m.shader = sh
	return m

func _init_shared_resources() -> void:
	if mat_stone != null:
		return

	solid_fog_shader = Shader.new()
	solid_fog_shader.code = """
shader_type spatial;
render_mode unshaded;
uniform vec4 col : source_color = vec4(1.0);
void fragment() {
	float fog = smoothstep(20.0, 38.0, length(VERTEX));
	ALBEDO = mix(col.rgb, vec3(0.025, 0.018, 0.045), fog);
}
"""

	glb_fog_shader = Shader.new()
	glb_fog_shader.code = """
shader_type spatial;
render_mode unshaded;
uniform vec4 albedo_col : source_color = vec4(1.0);
uniform sampler2D albedo_tex : source_color, filter_linear_mipmap;
uniform float has_tex = 0.0;
void fragment() {
	vec3 tex_c = mix(vec3(1.0), texture(albedo_tex, UV).rgb, has_tex);
	vec3 base = albedo_col.rgb * tex_c;
	float fog = smoothstep(20.0, 38.0, length(VERTEX));
	ALBEDO = mix(base, vec3(0.025, 0.018, 0.045), fog);
}
"""

	mat_stone = _make_stone_tile_mat()
	mat_asphalt = _make_asphalt_road_mat()
	mat_wood_pier = _make_wood_plank_mat()
	mat_crate = _make_fog_col_mat(Color(0.50, 0.32, 0.15))
	mat_building_tan = _make_fog_col_mat(Color(0.30, 0.23, 0.18))
	mat_building_dark = _make_fog_col_mat(Color(0.18, 0.15, 0.16))
	mat_gold_lit = _make_fog_col_mat(Color(1.0, 0.78, 0.28))
	mat_lantern_red = _make_fog_col_mat(Color(1.0, 0.18, 0.10))
	mat_steel = _make_fog_col_mat(Color(0.32, 0.35, 0.40))
	mat_wire = _make_fog_col_mat(Color(0.07, 0.07, 0.08))
	mat_rail = _make_fog_col_mat(Color(0.50, 0.50, 0.54))
	mat_amber_trim = _make_fog_col_mat(Color(1.0, 0.58, 0.15))
	mat_tram_body = _make_fog_col_mat(Color(0.18, 0.38, 0.24))
	mat_boat_hull = _make_fog_col_mat(Color(0.22, 0.14, 0.09))
	mat_boat_deck = _make_fog_col_mat(Color(0.42, 0.28, 0.16))

	mat_lantern_halo = _make_halo_mat(Color(1.0, 0.25, 0.10, 0.48))

	shared_crate_box = BoxMesh.new()
	shared_crate_box.size = Vector3(1.1, 1.0, 1.1)

	shared_lantern_mesh = SphereMesh.new()
	shared_lantern_mesh.radius = 0.24
	shared_lantern_mesh.height = 0.44
	shared_lantern_mesh.radial_segments = 8
	shared_lantern_mesh.rings = 4

	shared_halo_quad = QuadMesh.new()
	shared_halo_quad.size = Vector2(1.35, 1.35)

	chunks_root = Node3D.new()
	chunks_root.name = "Chunks"
	add_child(chunks_root)

	loop_tracks_root = Node3D.new()
	loop_tracks_root.name = "LoopTracks"
	add_child(loop_tracks_root)

	trams_root = Node3D.new()
	trams_root.name = "Trams"
	add_child(trams_root)

	crowd_root = Node3D.new()
	crowd_root.name = "Crowd"
	add_child(crowd_root)

	_build_water_plane()
	_build_skyline_ring()

func _build_water_plane() -> void:
	var sh := Shader.new()
	sh.code = """
shader_type spatial;
render_mode unshaded;
varying vec3 world_pos;
void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}
void fragment() {
	vec2 p = world_pos.xz;
	float w1 = sin(p.x * 0.45 + TIME * 1.4) * cos(p.y * 0.55 - TIME * 1.1);
	float w2 = sin((p.x + p.y) * 0.30 - TIME * 1.8);
	float shimmer = smoothstep(0.55, 0.98, w1 * 0.5 + w2 * 0.5 + 0.35);
	vec3 water_dark = vec3(0.025, 0.035, 0.075);
	vec3 water_glow = mix(vec3(0.65, 0.36, 0.10), vec3(0.75, 0.18, 0.10), clamp(sin(p.x * 0.09 + p.y * 0.07) * 0.5 + 0.5, 0.0, 1.0));
	vec3 base = mix(water_dark, water_glow, shimmer * 0.50);
	float fog = smoothstep(20.0, 38.0, length(VERTEX));
	ALBEDO = mix(base, vec3(0.025, 0.018, 0.045), fog);
}
"""
	var wmat := ShaderMaterial.new()
	wmat.shader = sh
	water_plane = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(84.0, 84.0)
	water_plane.mesh = pm
	water_plane.material_override = wmat
	water_plane.position = Vector3(0.0, -0.35, 0.0)
	water_plane.visible = false
	add_child(water_plane)

func _build_skyline_ring() -> void:
	skyline_ring = Node3D.new()
	skyline_ring.name = "SkylineRing"
	skyline_ring.visible = false
	add_child(skyline_ring)

	var tower_mid := _make_unshaded_mat(Color(0.11, 0.08, 0.14), true)
	var pearl_pink := _make_unshaded_mat(Color(0.95, 0.30, 0.40), true)
	var gold_strip := _make_unshaded_mat(Color(1.0, 0.78, 0.32), true)

	var pearl := Node3D.new()
	pearl.position = Vector3(76.0, -4.0, -14.0)
	skyline_ring.add_child(pearl)

	var shaft := MeshInstance3D.new()
	var sm := CylinderMesh.new()
	sm.top_radius = 1.1
	sm.bottom_radius = 2.4
	sm.height = 46.0
	shaft.mesh = sm
	shaft.position.y = 22.0
	shaft.material_override = tower_mid
	pearl.add_child(shaft)

	for s_info in [[11.0, 4.4], [27.0, 3.0], [38.0, 1.4]]:
		var sph := MeshInstance3D.new()
		var spm := SphereMesh.new()
		spm.radius = float(s_info[1])
		spm.height = float(s_info[1]) * 2.0
		spm.radial_segments = 10
		spm.rings = 5
		sph.mesh = spm
		sph.position.y = float(s_info[0])
		sph.material_override = pearl_pink
		pearl.add_child(sph)

	var spire := MeshInstance3D.new()
	var sp_cyl := CylinderMesh.new()
	sp_cyl.top_radius = 0.15
	sp_cyl.bottom_radius = 0.45
	sp_cyl.height = 14.0
	spire.mesh = sp_cyl
	spire.position.y = 45.0
	spire.material_override = gold_strip
	pearl.add_child(spire)

	var cnt := 24
	var mm_towers := MultiMesh.new()
	mm_towers.transform_format = MultiMesh.TRANSFORM_3D
	mm_towers.use_colors = true
	var t_box := BoxMesh.new()
	t_box.size = Vector3.ONE
	mm_towers.mesh = t_box
	mm_towers.instance_count = cnt

	var mm_strips := MultiMesh.new()
	mm_strips.transform_format = MultiMesh.TRANSFORM_3D
	mm_strips.use_colors = true
	var s_box := BoxMesh.new()
	s_box.size = Vector3.ONE
	mm_strips.mesh = s_box
	mm_strips.instance_count = cnt

	var rng := RandomNumberGenerator.new()
	rng.seed = 202604
	for i in range(cnt):
		var ang := float(i) * (TAU / float(cnt))
		var rad := rng.randf_range(72.0, 82.0)
		var h := rng.randf_range(16.0, 36.0)
		var w := rng.randf_range(4.5, 9.5)
		var pos := Vector3(cos(ang) * rad, h * 0.5 - 8.0, sin(ang) * rad)
		var t_rot := Basis(Vector3.UP, -ang)
		mm_towers.set_instance_transform(i, Transform3D(t_rot.scaled(Vector3(w, h, w)), pos))
		mm_towers.set_instance_color(i, Color(0.06, 0.045, 0.09) if i % 2 == 0 else Color(0.09, 0.07, 0.12))

		var spos := Vector3(pos.x, pos.y + h * 0.36, pos.z)
		mm_strips.set_instance_transform(i, Transform3D(t_rot.scaled(Vector3(w + 0.25, 0.9, w + 0.25)), spos))
		mm_strips.set_instance_color(i, Color(1.0, 0.78, 0.32) if i % 4 != 0 else Color(0.95, 0.30, 0.40))

	var vc_mat := StandardMaterial3D.new()
	vc_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vc_mat.vertex_color_use_as_albedo = true
	vc_mat.disable_fog = true

	var mmi_t := MultiMeshInstance3D.new()
	mmi_t.multimesh = mm_towers
	mmi_t.material_override = vc_mat
	skyline_ring.add_child(mmi_t)

	var mmi_s := MultiMeshInstance3D.new()
	mmi_s.multimesh = mm_strips
	mmi_s.material_override = vc_mat
	skyline_ring.add_child(mmi_s)

func activate(p_seed: int) -> void:
	map_seed = p_seed
	active = true
	cur_center_cx = 999999
	cur_center_cz = 999999
	_clear_all_chunks()

	if floor_node:
		floor_node.visible = false
		var col := floor_node.get_node_or_null("CollisionShape3D") as CollisionShape3D
		if col:
			col.disabled = true

	_apply_night_environment()
	_build_loop_tracks()
	_build_20_car_train()
	_build_crowd_npcs()
	water_plane.visible = true
	skyline_ring.visible = true
	visible = true

func deactivate() -> void:
	active = false
	visible = false
	water_plane.visible = false
	skyline_ring.visible = false
	_clear_all_chunks()

	if floor_node:
		floor_node.visible = true
		var col := floor_node.get_node_or_null("CollisionShape3D") as CollisionShape3D
		if col:
			col.disabled = false

func _apply_night_environment() -> void:
	if world_env:
		var env := world_env.environment
		if env == null:
			env = Environment.new()
			world_env.environment = env

		var sky_sh := Shader.new()
		sky_sh.code = """
shader_type sky;
void sky() {
	float t = clamp(EYEDIR.y * 2.0, 0.0, 1.0);
	vec3 col = mix(vec3(0.025, 0.018, 0.045), vec3(0.005, 0.004, 0.014), t);
	float star = fract(sin(dot(floor(EYEDIR.xz * 260.0), vec2(12.9898, 78.233))) * 43758.5453);
	if (star > 0.9965 && EYEDIR.y > 0.08) {
		col += vec3(1.0, 0.90, 0.72) * (EYEDIR.y * 1.4);
	}
	COLOR = col;
}
"""
		var sky_mat := ShaderMaterial.new()
		sky_mat.shader = sky_sh
		var sky := Sky.new()
		sky.sky_material = sky_mat
		env.background_mode = Environment.BG_SKY
		env.sky = sky
		env.glow_enabled = false
		env.fog_enabled = false

	if dir_light:
		dir_light.shadow_enabled = false
		dir_light.light_color = Color(1.0, 0.86, 0.65)
		dir_light.light_energy = 0.65

func _clear_all_chunks() -> void:
	for k in loaded_chunks.keys():
		var node: Variant = loaded_chunks[k]
		if is_instance_valid(node):
			(node as Node3D).queue_free()
	loaded_chunks.clear()
	chunk_boats.clear()
	for tc in loop_train_cars:
		var n: Variant = tc.get("node")
		if is_instance_valid(n):
			(n as Node3D).queue_free()
	loop_train_cars.clear()
	for tr in loop_track_nodes:
		if is_instance_valid(tr):
			tr.queue_free()
	loop_track_nodes.clear()
	crowd_npcs.clear()
	if crowd_mm:
		crowd_mm.visible_instance_count = 0

func _hash2i(cx: int, cz: int) -> int:
	var h := (cx * 374761393 + cz * 668265263 + map_seed * 1442695041)
	h = (h ^ (h >> 13)) * 1274126177
	return absi(h ^ (h >> 16))

func _wrap_chunk_x(cx: int) -> int:
	return posmod(cx - WRAP_CX_MIN, WRAP_NX) + WRAP_CX_MIN

func _wrap_chunk_z(cz: int) -> int:
	return posmod(cz - WRAP_CZ_MIN, WRAP_NZ) + WRAP_CZ_MIN

func wrap_world_pos(p: Vector3) -> Vector3:
	var out := p
	if out.x > WRAP_X_MAX:
		out.x -= WRAP_W
	elif out.x < WRAP_X_MIN:
		out.x += WRAP_W
	if out.z > WRAP_Z_MAX:
		out.z -= WRAP_D
	elif out.z < WRAP_Z_MIN:
		out.z += WRAP_D
	return out

func _get_chunk_type(cx: int, cz: int) -> int:
	var wcx := _wrap_chunk_x(cx)
	var wcz := _wrap_chunk_z(cz)
	if wcx == 0 and wcz == 0:
		return ChunkType.PLAZA
	if absi(wcx) == 1 and (wcz == 0 or wcz == 3):
		return ChunkType.LOOP_CORNER
	if absi(wcx) == 1 and (wcz == 1 or wcz == 2):
		return ChunkType.LOOP_STRAIGHT_NS
	if wcx == 0 and wcz == 3:
		return ChunkType.WAIBAIDU_BRIDGE

	var h := _hash2i(wcx, wcz)
	if absi(wcz) % 3 == 0:
		return ChunkType.TRAM_BRIDGE if (h % 4 == 0) else ChunkType.TRAM_STREET
	var pick := h % 4
	match pick:
		0: return ChunkType.HARBOR_PIER
		1: return ChunkType.WAIBAIDU_BRIDGE
		2: return ChunkType.HISTORIC_BUND
		_: return ChunkType.LANTERN_ALLEY

# ==================== VÒNG RAY KHÉP KÍN 88m x 132m ====================

func _sample_loop(s_in: float) -> Dictionary:
	var s := fposmod(s_in, LOOP_LEN)
	var x_in := LOOP_X_HALF - LOOP_R # 28.0
	var z_top_in := LOOP_Z_MIN + LOOP_R # 16.0
	var z_bot_in := LOOP_Z_MAX - LOOP_R # 116.0

	# 1. Cạnh Bắc (z = 0, đi +X)
	if s < LOOP_STRAIGHT_X:
		return {"pos": Vector3(-x_in + s, 0.0, LOOP_Z_MIN), "dir": Vector3(1.0, 0.0, 0.0)}
	s -= LOOP_STRAIGHT_X

	# 2. Góc Đông Bắc
	if s < LOOP_ARC:
		var ang := -PI * 0.5 + (s / LOOP_R)
		return {
			"pos": Vector3(x_in + cos(ang) * LOOP_R, 0.0, z_top_in + sin(ang) * LOOP_R),
			"dir": Vector3(-sin(ang), 0.0, cos(ang))
		}
	s -= LOOP_ARC

	# 3. Cạnh Đông (x = +44, đi +Z)
	if s < LOOP_STRAIGHT_Z:
		return {"pos": Vector3(LOOP_X_HALF, 0.0, z_top_in + s), "dir": Vector3(0.0, 0.0, 1.0)}
	s -= LOOP_STRAIGHT_Z

	# 4. Góc Đông Nam
	if s < LOOP_ARC:
		var ang := (s / LOOP_R)
		return {
			"pos": Vector3(x_in + cos(ang) * LOOP_R, 0.0, z_bot_in + sin(ang) * LOOP_R),
			"dir": Vector3(-sin(ang), 0.0, cos(ang))
		}
	s -= LOOP_ARC

	# 5. Cạnh Nam (z = 132, đi -X)
	if s < LOOP_STRAIGHT_X:
		return {"pos": Vector3(x_in - s, 0.0, LOOP_Z_MAX), "dir": Vector3(-1.0, 0.0, 0.0)}
	s -= LOOP_STRAIGHT_X

	# 6. Góc Tây Nam
	if s < LOOP_ARC:
		var ang := PI * 0.5 + (s / LOOP_R)
		return {
			"pos": Vector3(-x_in + cos(ang) * LOOP_R, 0.0, z_bot_in + sin(ang) * LOOP_R),
			"dir": Vector3(-sin(ang), 0.0, cos(ang))
		}
	s -= LOOP_ARC

	# 7. Cạnh Tây (x = -44, đi -Z)
	if s < LOOP_STRAIGHT_Z:
		return {"pos": Vector3(-LOOP_X_HALF, 0.0, z_bot_in - s), "dir": Vector3(0.0, 0.0, -1.0)}
	s -= LOOP_STRAIGHT_Z

	# 8. Góc Tây Bắc
	var ang := PI + (s / LOOP_R)
	return {
		"pos": Vector3(-x_in + cos(ang) * LOOP_R, 0.0, z_top_in + sin(ang) * LOOP_R),
		"dir": Vector3(-sin(ang), 0.0, cos(ang))
	}

func _build_loop_tracks() -> void:
	# Rải đường ray thật (track-detailed.glb) vừa khít chiều rộng tàu (~3.5m) quanh vòng ray 412.5m
	var seg_count := 96
	var seg_len := LOOP_LEN / float(seg_count) + 0.12
	for i in range(seg_count):
		var s := (float(i) + 0.5) * (LOOP_LEN / float(seg_count))
		var sample := _sample_loop(s)
		var pos: Vector3 = sample["pos"]
		var dir: Vector3 = sample["dir"]
		var glb := _instantiate_glb_fit(["train/track.glb"], Vector3(3.55, 0.24, seg_len), FitMode.STRETCH, false)
		var track_node: Node3D
		if glb["ok"]:
			track_node = glb["node"] as Node3D
		else:
			track_node = Node3D.new()
			_add_visual_box(track_node, Vector3(-1.15, 0.05, 0.0), Vector3(0.16, 0.08, seg_len), mat_rail)
			_add_visual_box(track_node, Vector3(1.15, 0.05, 0.0), Vector3(0.16, 0.08, seg_len), mat_rail)
			_add_visual_box(track_node, Vector3(0.0, 0.02, 0.0), Vector3(3.2, 0.04, seg_len * 0.4), mat_wood_pier)
		track_node.position = Vector3(pos.x, 0.252, pos.z)
		track_node.rotation.y = atan2(dir.x, dir.z)
		loop_tracks_root.add_child(track_node)
		loop_track_nodes.append(track_node)

func _build_20_car_train() -> void:
	# Toàn bộ model tàu của Kenney có trục dài theo Z: target = Vector3(rộng X, cao Y, dài Z)
	var cars_spec := [
		{"files": ["tram.glb", "train/tram.glb"], "target": Vector3(3.1, 2.75, 6.2), "fallback": Vector3(3.0, 2.70, 6.0), "mat": mat_tram_body, "is_head": true},
		{"files": ["train/carriage_flatbed.glb"], "target": Vector3(3.05, 1.15, 6.4), "fallback": Vector3(2.95, 1.10, 6.2), "mat": mat_wood_pier, "is_head": false},
		{"files": ["train/container_blue.glb", "train/carriage_box.glb"], "target": Vector3(3.05, 2.65, 6.8), "fallback": Vector3(2.95, 2.60, 6.6), "mat": mat_building_dark, "is_head": false},
		{"files": ["train/container_red.glb", "train/carriage_box.glb"], "target": Vector3(3.05, 2.65, 6.8), "fallback": Vector3(2.95, 2.60, 6.6), "mat": mat_lantern_red, "is_head": false},
		{"files": ["train/container_green.glb", "train/carriage_box.glb"], "target": Vector3(3.05, 2.65, 6.8), "fallback": Vector3(2.95, 2.60, 6.6), "mat": mat_tram_body, "is_head": false},
		{"files": ["train/container_blue.glb", "train/carriage_box.glb"], "target": Vector3(3.05, 2.65, 6.8), "fallback": Vector3(2.95, 2.60, 6.6), "mat": mat_building_dark, "is_head": false},
		{"files": ["train/carriage_flatbed.glb"], "target": Vector3(3.05, 1.15, 6.4), "fallback": Vector3(2.95, 1.10, 6.2), "mat": mat_wood_pier, "is_head": false},
		{"files": ["train/carriage_box.glb"], "target": Vector3(3.05, 2.65, 6.8), "fallback": Vector3(2.95, 2.60, 6.6), "mat": mat_building_tan, "is_head": false},
		{"files": ["train/container_red.glb", "train/carriage_box.glb"], "target": Vector3(3.05, 2.65, 6.8), "fallback": Vector3(2.95, 2.60, 6.6), "mat": mat_lantern_red, "is_head": false},
		{"files": ["train/carriage_box.glb"], "target": Vector3(3.05, 2.65, 6.8), "fallback": Vector3(2.95, 2.60, 6.6), "mat": mat_building_tan, "is_head": false},
		{"files": ["train/carriage_flatbed.glb"], "target": Vector3(3.05, 1.15, 6.4), "fallback": Vector3(2.95, 1.10, 6.2), "mat": mat_wood_pier, "is_head": false},
		{"files": ["train/container_green.glb", "train/carriage_box.glb"], "target": Vector3(3.05, 2.65, 6.8), "fallback": Vector3(2.95, 2.60, 6.6), "mat": mat_tram_body, "is_head": false},
		{"files": ["train/container_blue.glb", "train/carriage_box.glb"], "target": Vector3(3.05, 2.65, 6.8), "fallback": Vector3(2.95, 2.60, 6.6), "mat": mat_building_dark, "is_head": false},
		{"files": ["train/container_red.glb", "train/carriage_box.glb"], "target": Vector3(3.05, 2.65, 6.8), "fallback": Vector3(2.95, 2.60, 6.6), "mat": mat_lantern_red, "is_head": false},
		{"files": ["train/container_green.glb", "train/carriage_box.glb"], "target": Vector3(3.05, 2.65, 6.8), "fallback": Vector3(2.95, 2.60, 6.6), "mat": mat_tram_body, "is_head": false},
		{"files": ["train/carriage_flatbed.glb"], "target": Vector3(3.05, 1.15, 6.4), "fallback": Vector3(2.95, 1.10, 6.2), "mat": mat_wood_pier, "is_head": false},
		{"files": ["train/carriage_box.glb"], "target": Vector3(3.05, 2.65, 6.8), "fallback": Vector3(2.95, 2.60, 6.6), "mat": mat_building_tan, "is_head": false},
		{"files": ["train/container_blue.glb", "train/carriage_box.glb"], "target": Vector3(3.05, 2.65, 6.8), "fallback": Vector3(2.95, 2.60, 6.6), "mat": mat_building_dark, "is_head": false},
		{"files": ["train/carriage_box.glb"], "target": Vector3(3.05, 2.65, 6.8), "fallback": Vector3(2.95, 2.60, 6.6), "mat": mat_building_tan, "is_head": false},
		{"files": ["train/carriage_flatbed.glb"], "target": Vector3(3.05, 1.15, 6.4), "fallback": Vector3(2.95, 1.10, 6.2), "mat": mat_wood_pier, "is_head": false}
	]

	var cur_s_offset := 0.0
	var gap := 0.45
	for spec in cars_spec:
		var car := AnimatableBody3D.new()
		car.sync_to_physics = false
		car.collision_layer = 2
		car.collision_mask = 1

		var glb := _instantiate_glb_fit(spec["files"], spec["target"], FitMode.UNIFORM, false, true)
		var fsize: Vector3 = spec["fallback"]
		if glb["ok"]:
			fsize = glb["size"]
			car.add_child(_bake_node_to_single_mesh(glb["node"] as Node3D))
		else:
			_add_visual_box(car, Vector3(0.0, fsize.y * 0.5, 0.0), fsize, spec["mat"])

		if bool(spec["is_head"]):
			_add_visual_box(car, Vector3(0.0, 0.70, fsize.z * 0.5 + 0.05), Vector3(1.05, 0.34, 0.14), mat_gold_lit)

		var col := CollisionShape3D.new()
		var bshape := BoxShape3D.new()
		bshape.size = fsize
		col.shape = bshape
		col.position = Vector3(0.0, fsize.y * 0.5, 0.0)
		car.add_child(col)

		var s_center := cur_s_offset - fsize.z * 0.5
		cur_s_offset -= (fsize.z + gap)

		trams_root.add_child(car)
		var init_sample := _sample_loop(s_center)
		var init_p: Vector3 = init_sample["pos"]
		var init_d: Vector3 = init_sample["dir"]
		var init_pos := Vector3(init_p.x, 0.34, init_p.z)
		car.global_transform = Transform3D(Basis(Vector3.UP, atan2(init_d.x, init_d.z)), init_pos)
		loop_train_cars.append({
			"node": car,
			"col": col,
			"s_offset": s_center,
			"half_len": fsize.z * 0.5,
			"half_w": fsize.x * 0.5,
			"height": fsize.y,
			"prev_pos": init_pos,
			"prev_yaw": atan2(init_d.x, init_d.z)
		})

func _append_part_to_st(st: SurfaceTool, mesh: Mesh, offset: Vector3, limb_id: float, pivot_y: float) -> void:
	var mdt := MeshDataTool.new()
	if mesh is ArrayMesh:
		mdt.create_from_surface(mesh as ArrayMesh, 0)
	else:
		var am := ArrayMesh.new()
		am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh.get_mesh_arrays())
		mdt.create_from_surface(am, 0)

	var uv_tag := Vector2(limb_id, pivot_y)
	for f in range(mdt.get_face_count()):
		for k in range(3):
			var vi := mdt.get_face_vertex(f, k)
			var v := mdt.get_vertex(vi) + offset
			var n := mdt.get_vertex_normal(vi)
			st.set_normal(n)
			st.set_uv(uv_tag)
			st.add_vertex(v)

func _ensure_crowd_resources() -> void:
	if crowd_mmi != null:
		return

	# Gộp stickman thành 1 ArrayMesh liền khối (đầu, thân, tay, chân gắn khít không hở)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var torso := CapsuleMesh.new()
	torso.radius = 0.11
	torso.height = 0.85
	torso.radial_segments = 8
	torso.rings = 2
	_append_part_to_st(st, torso, Vector3(0.0, 1.05, 0.0), 0.0, 1.05)

	var head := SphereMesh.new()
	head.radius = 0.22
	head.height = 0.44
	head.radial_segments = 10
	head.rings = 5
	_append_part_to_st(st, head, Vector3(0.0, 1.63, 0.0), 0.0, 1.05)

	var arm := CapsuleMesh.new()
	arm.radius = 0.055
	arm.height = 0.64
	arm.radial_segments = 6
	arm.rings = 1
	_append_part_to_st(st, arm, Vector3(-0.145, 1.09, 0.0), 1.0, 1.37)
	_append_part_to_st(st, arm, Vector3(0.145, 1.09, 0.0), 2.0, 1.37)

	var leg := CapsuleMesh.new()
	leg.radius = 0.065
	leg.height = 0.72
	leg.radial_segments = 6
	leg.rings = 1
	_append_part_to_st(st, leg, Vector3(-0.085, 0.36, 0.0), 3.0, 0.71)
	_append_part_to_st(st, leg, Vector3(0.085, 0.36, 0.0), 4.0, 0.71)

	crowd_mesh = st.commit()

	var outline_sh := Shader.new()
	outline_sh.code = """
shader_type spatial;
render_mode unshaded, cull_front;
void vertex() {
	float limb = UV.x;
	float piv = UV.y;
	float ph = INSTANCE_CUSTOM.x;
	float amp = INSTANCE_CUSTOM.y;
	float ang = 0.0;
	if (limb > 0.5 && limb < 1.5) ang = -sin(ph) * 0.48 * amp;
	else if (limb > 1.5 && limb < 2.5) ang = sin(ph) * 0.48 * amp;
	else if (limb > 2.5 && limb < 3.5) ang = sin(ph) * 0.62 * amp;
	else if (limb > 3.5) ang = -sin(ph) * 0.62 * amp;
	if (abs(ang) > 0.001) {
		float c = cos(ang);
		float s = sin(ang);
		float dy = VERTEX.y - piv;
		float dz = VERTEX.z;
		VERTEX.y = piv + dy * c - dz * s;
		VERTEX.z = dy * s + dz * c;
		float ny = NORMAL.y;
		float nz = NORMAL.z;
		NORMAL.y = ny * c - nz * s;
		NORMAL.z = ny * s + nz * c;
	}
	VERTEX += NORMAL * 0.022;
}
void fragment() {
	float fog = smoothstep(20.0, 38.0, length(VERTEX));
	ALBEDO = mix(vec3(0.02, 0.02, 0.03), vec3(0.025, 0.018, 0.045), fog);
}
"""
	var outline_mat := ShaderMaterial.new()
	outline_mat.shader = outline_sh

	var body_sh := Shader.new()
	body_sh.code = """
shader_type spatial;
render_mode unshaded;
varying vec4 v_col;
void vertex() {
	v_col = COLOR;
	float limb = UV.x;
	float piv = UV.y;
	float ph = INSTANCE_CUSTOM.x;
	float amp = INSTANCE_CUSTOM.y;
	float ang = 0.0;
	if (limb > 0.5 && limb < 1.5) ang = -sin(ph) * 0.48 * amp;
	else if (limb > 1.5 && limb < 2.5) ang = sin(ph) * 0.48 * amp;
	else if (limb > 2.5 && limb < 3.5) ang = sin(ph) * 0.62 * amp;
	else if (limb > 3.5) ang = -sin(ph) * 0.62 * amp;
	if (abs(ang) > 0.001) {
		float c = cos(ang);
		float s = sin(ang);
		float dy = VERTEX.y - piv;
		float dz = VERTEX.z;
		VERTEX.y = piv + dy * c - dz * s;
		VERTEX.z = dy * s + dz * c;
	}
}
void fragment() {
	float fog = smoothstep(20.0, 38.0, length(VERTEX));
	ALBEDO = mix(v_col.rgb, vec3(0.025, 0.018, 0.045), fog);
}
"""
	var body_mat := ShaderMaterial.new()
	body_mat.shader = body_sh
	body_mat.next_pass = outline_mat

	crowd_mm = MultiMesh.new()
	crowd_mm.transform_format = MultiMesh.TRANSFORM_3D
	crowd_mm.use_colors = true
	crowd_mm.use_custom_data = true
	crowd_mm.mesh = crowd_mesh
	crowd_vis_cap = 140 if (OS.has_feature("android") or OS.has_feature("ios")) else CROWD_MAX_VISIBLE
	crowd_mm.instance_count = crowd_vis_cap
	crowd_mm.visible_instance_count = 0

	crowd_mmi = MultiMeshInstance3D.new()
	crowd_mmi.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	crowd_mmi.multimesh = crowd_mm
	crowd_mmi.material_override = body_mat
	crowd_mmi.extra_cull_margin = 6.0
	crowd_root.add_child(crowd_mmi)

func _is_walkable_local(wcx: int, wcz: int, lx: float, lz: float) -> bool:
	var ctype := _get_chunk_type(wcx, wcz)
	match ctype:
		ChunkType.TRAM_BRIDGE:
			return absf(lz) < 5.7 or absf(lx) < 3.1
		ChunkType.WAIBAIDU_BRIDGE:
			var h := _hash2i(wcx, wcz)
			var along_z := false if (wcx == 0 and wcz == 3) else (h % 2 == 0)
			return (absf(lx) < 3.9 or absf(lz) < 3.0) if along_z else (absf(lz) < 3.9 or absf(lx) < 3.0)
		ChunkType.HARBOR_PIER:
			return (absf(lx) < 7.1 and absf(lz) < 7.1) or absf(lx) < 3.1 or absf(lz) < 3.1
		_:
			# Tránh 4 góc có toà nhà (khoảng |x|>9.5 && |z|>9.5)
			return not (absf(lx) > 9.0 and absf(lz) > 9.0)

func _is_walkable_world(p: Vector3) -> bool:
	var cx := roundi(p.x / CHUNK_SIZE)
	var cz := roundi(p.z / CHUNK_SIZE)
	var wcx := _wrap_chunk_x(cx)
	var wcz := _wrap_chunk_z(cz)
	var lx := p.x - float(cx) * CHUNK_SIZE
	var lz := p.z - float(cz) * CHUNK_SIZE
	return _is_walkable_local(wcx, wcz, lx, lz)

func _build_crowd_npcs() -> void:
	_ensure_crowd_resources()
	var rng := RandomNumberGenerator.new()
	rng.seed = map_seed + 9091

	var palette := [
		Color(0.84, 0.74, 0.60),
		Color(0.58, 0.70, 0.84),
		Color(0.86, 0.54, 0.40),
		Color(0.55, 0.78, 0.64),
		Color(0.82, 0.72, 0.42),
		Color(0.72, 0.58, 0.80),
		Color(0.68, 0.66, 0.64),
	]

	# Mật độ ~0.041 người/m2 (Thượng Hải giai đoạn ra đời phim Bến Thượng Hải 1980) trên ~35,000 m2 đất đi bộ = 1,440 người
	var attempts := 0
	while crowd_npcs.size() < CROWD_TOTAL_COUNT and attempts < CROWD_TOTAL_COUNT * 5:
		attempts += 1
		var wcx := rng.randi_range(WRAP_CX_MIN, WRAP_CX_MIN + WRAP_NX - 1)
		var wcz := rng.randi_range(WRAP_CZ_MIN, WRAP_CZ_MIN + WRAP_NZ - 1)
		var lx := rng.randf_range(-20.0, 20.0)
		var lz := rng.randf_range(-20.0, 20.0)
		if not _is_walkable_local(wcx, wcz, lx, lz):
			continue
		var pos := Vector3(float(wcx) * CHUNK_SIZE + lx, 0.25, float(wcz) * CHUNK_SIZE + lz)
		var ang := rng.randf_range(0.0, TAU)
		crowd_npcs.append({
			"pos": pos,
			"vel": Vector3.ZERO,
			"dir": Vector2(sin(ang), cos(ang)),
			"yaw": atan2(-sin(ang), -cos(ang)),
			"tilt": 0.0,
			"speed": rng.randf_range(1.5, 2.5),
			"turn_cd": rng.randf_range(1.5, 5.0),
			"phase": rng.randf_range(0.0, TAU),
			"knock_t": 0.0,
			"hit_cd": 0.0,
			"col": palette[crowd_npcs.size() % palette.size()],
		})

func force_update_at(world_pos: Vector3) -> void:
	if not active:
		return
	cur_center_cx = roundi(world_pos.x / CHUNK_SIZE)
	cur_center_cz = roundi(world_pos.z / CHUNK_SIZE)
	_sync_active_chunks(cur_center_cx, cur_center_cz, true)
	update_visuals(world_pos, 0.0)

func update_visuals(focus_pos: Vector3, _map_time: float) -> void:
	if not active:
		return

	water_plane.global_position = Vector3(focus_pos.x, -0.35, focus_pos.z)
	skyline_ring.global_position = Vector3(focus_pos.x, 0.0, focus_pos.z)

	var ccx := roundi(focus_pos.x / CHUNK_SIZE)
	var ccz := roundi(focus_pos.z / CHUNK_SIZE)
	if ccx != cur_center_cx or ccz != cur_center_cz or has_pending_chunks:
		cur_center_cx = ccx
		cur_center_cz = ccz
		_sync_active_chunks(ccx, ccz, false)

	# Ẩn các khúc ray ngoài màn sương (46m) để giữ vững 60 FPS Android
	for tr in loop_track_nodes:
		if is_instance_valid(tr):
			var d_sq := Vector2(tr.position.x - focus_pos.x, tr.position.z - focus_pos.z).length_squared()
			tr.visible = (d_sq < 46.0 * 46.0)

func step_physics(focus_pos: Vector3, delta: float, map_time: float, local_player: Node3D, all_players: Array = []) -> void:
	if not active:
		return

	for i in range(chunk_boats.size() - 1, -1, -1):
		var b := chunk_boats[i]
		var raw_node: Variant = b.get("node")
		if not is_instance_valid(raw_node) or (raw_node as Node).is_queued_for_deletion():
			chunk_boats.remove_at(i)
			continue
		var body := raw_node as AnimatableBody3D
		var base: Vector3 = b["base"]
		var along_x: bool = b["along_x"]
		var phase: float = b["phase"]
		var offset := sin(map_time * 0.70 + phase) * 5.2
		body.global_position = base + (Vector3(offset, 0.0, 0.0) if along_x else Vector3(0.0, 0.0, offset))

	tram_hit_cd = maxf(0.0, tram_hit_cd - delta)
	var s_head := fposmod(map_time * TRAIN_SPEED, LOOP_LEN)

	var visible_cars: Array[Vector2] = []
	var carried_on_train := false
	for tc in loop_train_cars:
		var car := tc["node"] as AnimatableBody3D
		if not is_instance_valid(car):
			continue
		var s_car := s_head + float(tc["s_offset"])
		var sample := _sample_loop(s_car)
		var pos: Vector3 = sample["pos"]
		var dir: Vector3 = sample["dir"]

		var new_pos := Vector3(pos.x, 0.34, pos.z)
		var new_yaw := atan2(dir.x, dir.z)
		var prev_pos: Vector3 = tc.get("prev_pos", new_pos)
		var prev_yaw: float = float(tc.get("prev_yaw", new_yaw))
		var car_delta := new_pos - prev_pos
		var delta_yaw := angle_difference(prev_yaw, new_yaw)
		if car_delta.length_squared() > 9.0:
			car_delta = Vector3.ZERO
			delta_yaw = 0.0
		tc["prev_pos"] = new_pos
		tc["prev_yaw"] = new_yaw

		var d_sq := Vector2(pos.x - focus_pos.x, pos.z - focus_pos.z).length_squared()
		var was_vis := car.visible
		var is_vis := (d_sq < 40.0 * 40.0)
		var col := tc.get("col") as CollisionShape3D
		car.visible = is_vis
		if not is_vis:
			if col and not col.disabled:
				col.disabled = true
			continue

		car.global_transform = Transform3D(Basis(Vector3.UP, new_yaw), new_pos)
		if col and col.disabled:
			col.disabled = false
		if not was_vis:
			car.reset_physics_interpolation()
		visible_cars.append(Vector2(pos.x, pos.z))

		if not carried_on_train and local_player and is_instance_valid(local_player) and d_sq < 36.0:
			var cb := local_player as CharacterBody3D
			if cb:
				var car_top_y := 0.34 + float(tc.get("height", 2.65))
				var feet_y := cb.global_position.y - 1.10
				var rel_p := cb.global_position - new_pos
				var f_proj := rel_p.x * dir.x + rel_p.z * dir.z
				var s_vec := Vector3(-dir.z, 0.0, dir.x)
				var s_proj := rel_p.x * s_vec.x + rel_p.z * s_vec.z
				var in_bounds := absf(f_proj) <= float(tc["half_len"]) + 0.35 and absf(s_proj) <= float(tc["half_w"]) + 0.35
				var standing_on_car := false
				if cb.is_on_floor():
					for k in range(cb.get_slide_collision_count()):
						var scol := cb.get_slide_collision(k)
						if scol and scol.get_collider() == car:
							standing_on_car = true
							break
					if not standing_on_car and in_bounds and absf(feet_y - car_top_y) <= 0.45:
						standing_on_car = true
				elif float(cb.get("train_carry_timer")) > 0.0 and cb.velocity.y <= 0.5 and in_bounds and absf(feet_y - car_top_y) <= 0.35:
					standing_on_car = true
				if standing_on_car:
					var rel_prev := cb.global_position - prev_pos
					rel_prev.y = 0.0
					var rot_delta := rel_prev.rotated(Vector3.UP, delta_yaw) - rel_prev
					var point_delta := Vector3(car_delta.x + rot_delta.x, 0.0, car_delta.z + rot_delta.z)
					var point_vel := point_delta / maxf(delta, 0.0001)
					cb.set("train_platform_vel", point_vel)
					cb.set("train_carry_timer", 0.12)
					carried_on_train = true

		if local_player and is_instance_valid(local_player) and tram_hit_cd <= 0.0 and d_sq < 30.0:
			var ppos := local_player.global_position
			if ppos.y > 0.1 and ppos.y < 1.25:
				var rel := ppos - car.global_position
				var fwd_proj := rel.x * dir.x + rel.z * dir.z
				var side_vec := Vector3(-dir.z, 0.0, dir.x)
				var side_proj := rel.x * side_vec.x + rel.z * side_vec.z
				if absf(fwd_proj) < float(tc["half_len"]) and absf(side_proj) < float(tc["half_w"]) + 0.25:
					tram_hit_cd = 0.70
					var side_sign := 1.0 if side_proj >= 0.0 else -1.0
					var push := dir * 6.5 + side_vec * (side_sign * 10.5) + Vector3.UP * 5.2
					if local_player.has_method("apply_vehicle_knockback"):
						local_player.apply_vehicle_knockback(push)

	_step_crowd_npcs(focus_pos, delta, all_players, visible_cars)

var _crowd_bg_cursor: int = 0

func _step_crowd_npcs(focus_pos: Vector3, delta: float, all_players: Array, visible_cars: Array[Vector2] = []) -> void:
	if not crowd_mm or crowd_npcs.is_empty():
		return

	# Cập nhật nền nhẹ cho 90 NPC ở xa mỗi frame, luôn kiểm tra đất đi bộ để không lơ lửng trên nước
	var total := crowd_npcs.size()
	var bg_steps := mini(90, total)
	var bg_dt := delta * float(total) / float(bg_steps)
	for _k in range(bg_steps):
		var idx := _crowd_bg_cursor % total
		_crowd_bg_cursor += 1
		var npc := crowd_npcs[idx]
		var p: Vector3 = npc["pos"]
		var dx_b := fposmod(p.x - focus_pos.x + WRAP_W * 0.5, WRAP_W) - WRAP_W * 0.5
		var dz_b := fposmod(p.z - focus_pos.z + WRAP_D * 0.5, WRAP_D) - WRAP_D * 0.5
		if dx_b * dx_b + dz_b * dz_b >= 42.0 * 42.0:
			var d: Vector2 = npc["dir"]
			var spd: float = float(npc["speed"])
			var next_p := wrap_world_pos(Vector3(p.x + d.x * spd * bg_dt, 0.25, p.z + d.y * spd * bg_dt))
			if _is_walkable_world(next_p):
				npc["pos"] = next_p
			else:
				npc["dir"] = (-d).rotated(randf_range(-0.7, 0.7)).normalized()
			npc["phase"] = float(npc["phase"]) + bg_dt * spd * 3.8

	var vis_idx := 0
	for npc in crowd_npcs:
		var pos: Vector3 = npc["pos"]
		var dx_f := fposmod(pos.x - focus_pos.x + WRAP_W * 0.5, WRAP_W) - WRAP_W * 0.5
		var dz_f := fposmod(pos.z - focus_pos.z + WRAP_D * 0.5, WRAP_D) - WRAP_D * 0.5
		if dx_f * dx_f + dz_f * dz_f >= 42.0 * 42.0:
			continue
		if vis_idx >= crowd_vis_cap:
			break

		var render_pos := Vector3(focus_pos.x + dx_f, pos.y, focus_pos.z + dz_f)
		var vel: Vector3 = npc["vel"]
		var dir: Vector2 = npc["dir"]
		var knock_t: float = float(npc["knock_t"])
		var hit_cd: float = maxf(0.0, float(npc["hit_cd"]) - delta)
		var tilt: float = float(npc["tilt"])

		if knock_t > 0.0:
			knock_t = maxf(0.0, knock_t - delta)
			vel.y -= 22.0 * delta
			var next_pos := pos + vel * delta
			var wrapped_next := wrap_world_pos(next_pos)
			if _is_walkable_world(wrapped_next):
				pos = wrapped_next
			else:
				pos.y = next_pos.y
				vel.x = -vel.x * 0.4
				vel.z = -vel.z * 0.4
			if pos.y <= 0.25:
				pos.y = 0.25
				vel.y = 0.0
				vel.x *= 0.72
				vel.z *= 0.72
			tilt = lerpf(tilt, 1.35 if knock_t > 0.15 else 0.0, minf(1.0, 12.0 * delta))
		else:
			tilt = lerpf(tilt, 0.0, minf(1.0, 14.0 * delta))
			var turn_cd: float = float(npc["turn_cd"]) - delta
			if turn_cd <= 0.0:
				turn_cd = randf_range(1.8, 4.8)
				dir = dir.rotated(randf_range(-1.4, 1.4)).normalized()
			npc["turn_cd"] = turn_cd

			for p_node in all_players:
				if is_instance_valid(p_node) and p_node is Node3D:
					var pp := (p_node as Node3D).global_position
					var dp := Vector2(render_pos.x - pp.x, render_pos.z - pp.z)
					var d2 := dp.length_squared()
					if d2 < 1.1 and hit_cd <= 0.0:
						var away := dp.normalized() if d2 > 0.001 else Vector2(1.0, 0.0)
						vel = Vector3(away.x * 7.5, 4.2, away.y * 7.5)
						knock_t = 0.65
						hit_cd = 0.85
						break
					elif d2 < 9.0:
						dir = dir.lerp(dp.normalized(), minf(1.0, 4.0 * delta)).normalized()

			if hit_cd <= 0.0 and not visible_cars.is_empty():
				for cpos in visible_cars:
					var dc := Vector2(render_pos.x - cpos.x, render_pos.z - cpos.y)
					if dc.length_squared() < 9.5:
						var away := dc.normalized() if dc.length_squared() > 0.001 else Vector2(0.0, 1.0)
						vel = Vector3(away.x * 11.0, 6.2, away.y * 11.0)
						knock_t = 0.95
						hit_cd = 1.1
						break

			var spd: float = float(npc["speed"])
			var step_p := wrap_world_pos(Vector3(pos.x + dir.x * spd * delta, 0.25, pos.z + dir.y * spd * delta))
			if _is_walkable_world(step_p):
				pos = step_p
			else:
				dir = (-dir).rotated(randf_range(-0.85, 0.85)).normalized()
				pos.y = 0.25

		var yaw := float(npc["yaw"])
		if knock_t <= 0.0:
			yaw = lerp_angle(yaw, atan2(-dir.x, -dir.y), minf(1.0, 10.0 * delta))
		var ph: float = float(npc["phase"]) + delta * float(npc["speed"]) * 3.8

		npc["pos"] = pos
		npc["vel"] = vel
		npc["dir"] = dir
		npc["yaw"] = yaw
		npc["tilt"] = tilt
		npc["phase"] = ph
		npc["knock_t"] = knock_t
		npc["hit_cd"] = hit_cd

		dx_f = fposmod(pos.x - focus_pos.x + WRAP_W * 0.5, WRAP_W) - WRAP_W * 0.5
		dz_f = fposmod(pos.z - focus_pos.z + WRAP_D * 0.5, WRAP_D) - WRAP_D * 0.5
		render_pos = Vector3(focus_pos.x + dx_f, pos.y, focus_pos.z + dz_f)

		var basis := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, tilt)
		crowd_mm.set_instance_transform(vis_idx, Transform3D(basis, render_pos))
		crowd_mm.set_instance_color(vis_idx, npc["col"] as Color)
		var amp := 0.2 if knock_t > 0.0 else 1.0
		crowd_mm.set_instance_custom_data(vis_idx, Color(ph, amp, 0.0, 0.0))
		vis_idx += 1

	crowd_mm.visible_instance_count = vis_idx

func _sync_active_chunks(ccx: int, ccz: int, immediate: bool = false) -> void:
	var wanted: Dictionary = {}
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var cx := ccx + dx
			var cz := ccz + dz
			wanted["%d_%d" % [cx, cz]] = Vector2i(cx, cz)

	# Tái sử dụng ngay các chunk cùng mẫu (wcx, wcz) khi đi qua ranh giới hình xuyến -> 0 khựng hình!
	var missing_keys: Array[String] = []
	for key in wanted.keys():
		if not loaded_chunks.has(key):
			missing_keys.append(str(key))

	var reusable_by_wrap: Dictionary = {}
	for old_key in loaded_chunks.keys():
		if not wanted.has(old_key):
			var parts := str(old_key).split("_")
			var ocx := int(parts[0])
			var ocz := int(parts[1])
			var wk := "%d_%d" % [_wrap_chunk_x(ocx), _wrap_chunk_z(ocz)]
			reusable_by_wrap[wk] = str(old_key)

	var still_missing: Array[String] = []
	for new_key in missing_keys:
		var nc: Vector2i = wanted[new_key]
		var wk := "%d_%d" % [_wrap_chunk_x(nc.x), _wrap_chunk_z(nc.y)]
		if reusable_by_wrap.has(wk):
			var old_key: String = str(reusable_by_wrap[wk])
			reusable_by_wrap.erase(wk)
			var chunk_node := loaded_chunks[old_key] as Node3D
			loaded_chunks.erase(old_key)
			if is_instance_valid(chunk_node):
				var new_origin := Vector3(float(nc.x) * CHUNK_SIZE, 0.0, float(nc.y) * CHUNK_SIZE)
				var delta_origin := new_origin - chunk_node.position
				chunk_node.position = new_origin
				loaded_chunks[new_key] = chunk_node
				for b in chunk_boats:
					if str(b.get("key", "")) == old_key:
						b["key"] = new_key
						b["base"] = (b["base"] as Vector3) + delta_origin
			else:
				still_missing.append(new_key)
		else:
			still_missing.append(new_key)

	for old_key in loaded_chunks.keys():
		if not wanted.has(old_key):
			var old: Variant = loaded_chunks[old_key]
			if is_instance_valid(old):
				(old as Node3D).queue_free()
			loaded_chunks.erase(old_key)
			for i in range(chunk_boats.size() - 1, -1, -1):
				if str(chunk_boats[i].get("key", "")) == str(old_key):
					chunk_boats.remove_at(i)

	# Xây tối đa 1 chunk mới mỗi frame khi đang đi để tránh khựng hình
	var built := 0
	has_pending_chunks = false
	for key in still_missing:
		if not immediate and built >= 1:
			has_pending_chunks = true
			break
		var c: Vector2i = wanted[key]
		var chunk_node := _build_chunk(c.x, c.y, key)
		chunks_root.add_child(chunk_node)
		loaded_chunks[key] = chunk_node
		built += 1

func get_safe_spawn_near(target_pos: Vector3) -> Vector3:
	var cx := roundi(target_pos.x / CHUNK_SIZE)
	var cz := roundi(target_pos.z / CHUNK_SIZE)
	var base := Vector3(float(cx) * CHUNK_SIZE, 2.2, float(cz) * CHUNK_SIZE)
	if absi(cx) == 1 and (cz == 1 or cz == 2):
		var side_x := 6.0 if randf() > 0.5 else -6.0
		return base + Vector3(side_x, 0.0, randf_range(-3.0, 3.0))
	if absi(cz) % 3 == 0:
		var side_z := 6.0 if randf() > 0.5 else -6.0
		return base + Vector3(randf_range(-3.0, 3.0), 0.0, side_z)
	return base + Vector3(randf_range(-2.8, 2.8), 0.0, randf_range(-2.8, 2.8))

# ==================== .GLB LOADER & TỐI ƯU ANDROID ====================


func _collect_meshes_recursive(node: Node, xform: Transform3D, by_mat: Dictionary) -> void:
	var cur := xform
	if node is Node3D:
		cur = xform * (node as Node3D).transform
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for s in range(mi.mesh.get_surface_count()):
				var mat := mi.get_active_material(s)
				var mkey := mat.get_instance_id() if mat != null else 0
				if not by_mat.has(mkey):
					by_mat[mkey] = {"mat": mat, "st": SurfaceTool.new()}
					(by_mat[mkey]["st"] as SurfaceTool).begin(Mesh.PRIMITIVE_TRIANGLES)
				var st: SurfaceTool = by_mat[mkey]["st"]
				var mdt := MeshDataTool.new()
				var am := ArrayMesh.new()
				am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mi.mesh.surface_get_arrays(s))
				if mdt.create_from_surface(am, 0) == OK:
					var nmat := cur.basis.inverse().transposed()
					for f in range(mdt.get_face_count()):
						for k in range(3):
							var vi := mdt.get_face_vertex(f, k)
							st.set_normal((nmat * mdt.get_vertex_normal(vi)).normalized())
							st.set_uv(mdt.get_vertex_uv(vi))
							st.add_vertex(cur * mdt.get_vertex(vi))
	for ch in node.get_children():
		_collect_meshes_recursive(ch, cur, by_mat)

func _bake_node_to_single_mesh(holder: Node3D) -> Node3D:
	var by_mat: Dictionary = {}
	_collect_meshes_recursive(holder, Transform3D.IDENTITY, by_mat)
	if by_mat.is_empty():
		return holder
	var merged := ArrayMesh.new()
	var mats: Array[Material] = []
	for mkey in by_mat.keys():
		var st: SurfaceTool = by_mat[mkey]["st"]
		st.commit(merged)
		mats.append(by_mat[mkey]["mat"])
	var out_mi := MeshInstance3D.new()
	out_mi.mesh = merged
	for s in range(mats.size()):
		if mats[s] != null:
			out_mi.set_surface_override_material(s, mats[s])
	holder.queue_free()
	return out_mi

func _load_glb_scene(filename: String) -> PackedScene:
	var path := ASSET_DIR + filename
	if glb_cache.has(path):
		return glb_cache[path] as PackedScene
	if ResourceLoader.exists(path):
		var res := ResourceLoader.load(path)
		if res is PackedScene:
			glb_cache[path] = res
			return res
	glb_cache[path] = null
	return null

func _accumulate_aabb(node: Node, xform: Transform3D, out: Dictionary) -> void:
	var cur := xform
	if node is Node3D:
		cur = xform * (node as Node3D).transform
	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			var aabb := mi.mesh.get_aabb()
			for ix in range(2):
				for iy in range(2):
					for iz in range(2):
						var corner := aabb.position + Vector3(
							aabb.size.x * float(ix),
							aabb.size.y * float(iy),
							aabb.size.z * float(iz)
						)
						var p := cur * corner
						if not out["has"]:
							out["has"] = true
							out["box"] = AABB(p, Vector3.ZERO)
						else:
							out["box"] = (out["box"] as AABB).expand(p)
	for child in node.get_children():
		_accumulate_aabb(child, cur, out)

func _prepare_glb_node(node: Node) -> void:
	for child in node.get_children():
		if child is CollisionObject3D or child is CollisionShape3D:
			child.queue_free()
			continue
		_prepare_glb_node(child)

	if node is MeshInstance3D:
		var mi := node as MeshInstance3D
		if mi.mesh != null:
			for s in range(mi.mesh.get_surface_count()):
				var src_mat := mi.get_active_material(s)
				if src_mat is StandardMaterial3D:
					var id_key := src_mat.get_instance_id()
					if not converted_mat_cache.has(id_key):
						var std := src_mat as StandardMaterial3D
						var col := std.albedo_color
						var tex := std.albedo_texture
						if std.emission_enabled:
							if tex == null and std.emission_texture != null:
								tex = std.emission_texture
							if (col.r + col.g + col.b) < 0.35 and (std.emission.r + std.emission.g + std.emission.b) > 0.15:
								col = std.emission * clampf(std.emission_energy_multiplier, 1.0, 2.0)
						col = col * Color(0.86, 0.78, 0.70)
						var sm := ShaderMaterial.new()
						sm.shader = glb_fog_shader
						sm.set_shader_parameter("albedo_col", col)
						if tex != null:
							sm.set_shader_parameter("albedo_tex", tex)
							sm.set_shader_parameter("has_tex", 1.0)
						else:
							sm.set_shader_parameter("has_tex", 0.0)
						converted_mat_cache[id_key] = sm
					mi.set_surface_override_material(s, converted_mat_cache[id_key] as Material)

func _instantiate_glb_fit(filenames: Array, target_size: Vector3, fit_mode: int = FitMode.UNIFORM, align_long_to_x: bool = false, align_long_to_z: bool = false) -> Dictionary:
	var scene: PackedScene = null
	for fname in filenames:
		scene = _load_glb_scene(str(fname))
		if scene != null:
			break
	if scene == null:
		return {"ok": false}

	var raw := scene.instantiate()
	if not (raw is Node3D):
		raw.queue_free()
		return {"ok": false}

	var model := raw as Node3D
	_prepare_glb_node(model)

	var out := {"has": false, "box": AABB()}
	for ch in model.get_children():
		_accumulate_aabb(ch, Transform3D.IDENTITY, out)
	if not out["has"]:
		model.queue_free()
		return {"ok": false}

	var box: AABB = out["box"]
	var bsize := box.size
	if bsize.x < 0.001 or bsize.y < 0.001 or bsize.z < 0.001:
		model.queue_free()
		return {"ok": false}

	var holder := Node3D.new()
	var center := box.position + bsize * 0.5
	model.position = Vector3(-center.x, -box.position.y, -center.z)
	holder.add_child(model)

	var eff := bsize
	if align_long_to_x and bsize.z > bsize.x * 1.15:
		model.rotation.y = PI * 0.5
		model.position = Vector3(-center.z, -box.position.y, center.x)
		eff = Vector3(bsize.z, bsize.y, bsize.x)
	elif align_long_to_z and bsize.x > bsize.z * 1.15:
		model.rotation.y = PI * 0.5
		model.position = Vector3(-center.z, -box.position.y, center.x)
		eff = Vector3(bsize.z, bsize.y, bsize.x)

	var sc := Vector3.ONE
	if fit_mode == FitMode.UNIFORM:
		var u := minf(target_size.x / eff.x, minf(target_size.y / eff.y, target_size.z / eff.z))
		sc = Vector3(u, u, u)
	else:
		sc = Vector3(target_size.x / eff.x, target_size.y / eff.y, target_size.z / eff.z)

	holder.scale = sc
	var final_size := Vector3(eff.x * sc.x, eff.y * sc.y, eff.z * sc.z)
	return {"ok": true, "node": holder, "size": final_size}

# ==================== CHUNK BUILDERS ====================

func _add_solid_box(parent: Node3D, pos: Vector3, size: Vector3, mat: Material) -> void:
	var sb := StaticBody3D.new()
	sb.position = pos
	var col := CollisionShape3D.new()
	var bshape := BoxShape3D.new()
	bshape.size = size
	col.shape = bshape
	sb.add_child(col)

	var mi := MeshInstance3D.new()
	var bmesh := BoxMesh.new()
	bmesh.size = size
	mi.mesh = bmesh
	mi.material_override = mat
	sb.add_child(mi)
	parent.add_child(sb)

func _add_invisible_box_col(parent: Node3D, pos: Vector3, size: Vector3) -> void:
	var sb := StaticBody3D.new()
	sb.position = pos
	var col := CollisionShape3D.new()
	var bshape := BoxShape3D.new()
	bshape.size = size
	col.shape = bshape
	sb.add_child(col)
	parent.add_child(sb)

func _add_visual_box(parent: Node3D, pos: Vector3, size: Vector3, mat: Material, rot_x: float = 0.0, rot_y: float = 0.0, rot_z: float = 0.0) -> void:
	var mi := MeshInstance3D.new()
	var bmesh := BoxMesh.new()
	bmesh.size = size
	mi.mesh = bmesh
	mi.position = pos
	mi.rotation = Vector3(rot_x, rot_y, rot_z)
	mi.material_override = mat
	parent.add_child(mi)

func _add_crate(parent: Node3D, pos: Vector3) -> void:
	var sb := StaticBody3D.new()
	sb.position = pos
	var col := CollisionShape3D.new()
	var bshape := BoxShape3D.new()

	var glb := _instantiate_glb_fit(["crate.glb", "watercraft/crate.glb", "train/crate.glb", "city/crate.glb"], Vector3(1.15, 1.0, 1.15), FitMode.UNIFORM)
	if glb["ok"]:
		var fsize: Vector3 = glb["size"]
		bshape.size = fsize
		col.shape = bshape
		sb.add_child(col)
		var model := glb["node"] as Node3D
		model.position.y = -fsize.y * 0.5
		sb.add_child(model)
	else:
		bshape.size = Vector3(1.1, 1.0, 1.1)
		col.shape = bshape
		sb.add_child(col)
		var mi := MeshInstance3D.new()
		mi.mesh = shared_crate_box
		mi.material_override = mat_crate
		sb.add_child(mi)

	parent.add_child(sb)

func _add_hanging_lantern(parent: Node3D, pos: Vector3, cable_y: float) -> void:
	var stem_h := maxf(0.18, cable_y - pos.y)
	_add_visual_box(parent, Vector3(pos.x, pos.y + stem_h * 0.5, pos.z), Vector3(0.05, stem_h, 0.05), mat_wire)

	var glb := _instantiate_glb_fit(["lantern.glb"], Vector3(0.62, 0.85, 0.62), FitMode.UNIFORM)
	if glb["ok"]:
		var fsize: Vector3 = glb["size"]
		var model := glb["node"] as Node3D
		model.position = pos - Vector3(0.0, fsize.y, 0.0)
		parent.add_child(model)
		pos.y -= fsize.y * 0.5
	else:
		var l := MeshInstance3D.new()
		l.mesh = shared_lantern_mesh
		l.position = pos - Vector3(0.0, 0.22, 0.0)
		l.material_override = mat_lantern_red
		parent.add_child(l)
		pos.y -= 0.22

	if not OS.has_feature("android"):
		var halo := MeshInstance3D.new()
		halo.mesh = shared_halo_quad
		halo.position = pos
		halo.material_override = mat_lantern_halo
		parent.add_child(halo)

func _add_lantern_string(parent: Node3D, p_start: Vector3, p_end: Vector3, count: int) -> void:
	var cable_y := p_start.y
	for ep in [p_start, p_end]:
		var pole_h = ep.y - 0.25
		_add_visual_box(parent, Vector3(ep.x, 0.25 + pole_h * 0.5, ep.z), Vector3(0.14, pole_h, 0.14), mat_steel)

	var diff := p_end - p_start
	var dist := diff.length()
	var mid := (p_start + p_end) * 0.5
	var yaw := atan2(diff.x, diff.z)
	_add_visual_box(parent, mid, Vector3(0.05, 0.05, dist), mat_wire, 0.0, yaw, 0.0)

	for i in range(1, count + 1):
		var t := float(i) / float(count + 1)
		var lpos := p_start.lerp(p_end, t)
		_add_hanging_lantern(parent, Vector3(lpos.x, cable_y - 0.20, lpos.z), cable_y)

func _add_lantern_pole(parent: Node3D, base_pos: Vector3) -> void:
	var glb := _instantiate_glb_fit(["lamp_post.glb"], Vector3(1.1, 3.6, 1.1), FitMode.UNIFORM)
	if glb["ok"]:
		var fsize: Vector3 = glb["size"]
		var model := glb["node"] as Node3D
		model.position = base_pos
		parent.add_child(model)
		var bulb := MeshInstance3D.new()
		var bm := SphereMesh.new()
		bm.radius = 0.16
		bm.height = 0.30
		bm.radial_segments = 6
		bm.rings = 3
		bulb.mesh = bm
		bulb.position = base_pos + Vector3(0.0, fsize.y * 0.88, 0.0)
		bulb.material_override = mat_gold_lit
		parent.add_child(bulb)
	else:
		_add_visual_box(parent, base_pos + Vector3(0.0, 1.8, 0.0), Vector3(0.14, 3.6, 0.14), mat_steel)
		_add_visual_box(parent, base_pos + Vector3(0.42, 3.5, 0.0), Vector3(0.95, 0.10, 0.10), mat_steel)
		_add_hanging_lantern(parent, base_pos + Vector3(0.78, 3.28, 0.0), base_pos.y + 3.5)

func _add_corner_building(parent: Node3D, corner_pos: Vector3, size: Vector3, wall_mat: Material, add_clock: bool = false, variant: int = 0) -> void:
	var candidates: Array = (
		["building_clock.glb", "city/building_clock.glb", "building_a.glb", "city/building_a.glb"] if add_clock
		else (["building_b.glb", "city/building_b.glb", "building_a.glb", "city/building_a.glb"] if (variant % 2 == 1)
		else ["building_a.glb", "city/building_a.glb", "building_b.glb", "city/building_b.glb"])
	)
	var target_h := size.y + (4.5 if add_clock else 0.0)
	var glb := _instantiate_glb_fit(candidates, Vector3(size.x, target_h, size.z), FitMode.UNIFORM)

	if glb["ok"]:
		var fsize: Vector3 = glb["size"]
		var sb := StaticBody3D.new()
		sb.position = corner_pos + Vector3(0.0, 0.25, 0.0)
		var col := CollisionShape3D.new()
		var bshape := BoxShape3D.new()
		bshape.size = fsize
		col.shape = bshape
		col.position.y = fsize.y * 0.5
		sb.add_child(col)
		sb.add_child(glb["node"] as Node3D)
		parent.add_child(sb)
		return

	_add_solid_box(parent, corner_pos + Vector3(0.0, size.y * 0.5 + 0.25, 0.0), size, wall_mat)
	_add_visual_box(parent, corner_pos + Vector3(0.0, 1.6, 0.0), Vector3(size.x + 0.18, 0.35, size.z + 0.18), mat_gold_lit)
	_add_visual_box(parent, corner_pos + Vector3(0.0, size.y - 0.6, 0.0), Vector3(size.x + 0.25, 0.45, size.z + 0.25), mat_gold_lit)

func _add_neon_boat(parent: Node3D, base_local: Vector3, along_x: bool, phase: float, world_chunk_origin: Vector3, chunk_key: String) -> void:
	var boat := AnimatableBody3D.new()
	boat.sync_to_physics = true

	var glb := _instantiate_glb_fit(["boat.glb", "watercraft/boat.glb"], Vector3(6.4, 2.35, 3.2), FitMode.UNIFORM, true)
	if glb["ok"]:
		var fsize: Vector3 = glb["size"]
		var model := glb["node"] as Node3D
		model.position.y = -0.32
		if not along_x:
			model.rotation.y += PI * 0.5
		boat.add_child(model)

		var hull_sz := Vector3(fsize.x * 0.94, fsize.y * 0.44, fsize.z * 0.92) if along_x else Vector3(fsize.z * 0.92, fsize.y * 0.44, fsize.x * 0.94)
		var col_hull := CollisionShape3D.new()
		var sh_hull := BoxShape3D.new()
		sh_hull.size = hull_sz
		col_hull.shape = sh_hull
		col_hull.position = Vector3(0.0, -0.32 + hull_sz.y * 0.5, 0.0)
		boat.add_child(col_hull)

		var cab_sz := Vector3(fsize.x * 0.54, fsize.y * 0.86, fsize.z * 0.72) if along_x else Vector3(fsize.z * 0.72, fsize.y * 0.86, fsize.x * 0.54)
		var col_cab := CollisionShape3D.new()
		var sh_cab := BoxShape3D.new()
		sh_cab.size = cab_sz
		col_cab.shape = sh_cab
		col_cab.position = Vector3(0.0, -0.32 + cab_sz.y * 0.5, 0.0)
		boat.add_child(col_cab)

		var lpos := Vector3(-fsize.x * 0.34, -0.32 + fsize.y + 0.1, 0.0) if along_x else Vector3(0.0, -0.32 + fsize.y + 0.1, -fsize.x * 0.34)
		_add_hanging_lantern(boat, lpos + Vector3(0.0, 0.35, 0.0), lpos.y + 0.55)
	else:
		var hull_sz := Vector3(5.6, 0.55, 2.8) if along_x else Vector3(2.8, 0.55, 5.6)
		var col := CollisionShape3D.new()
		var bshape := BoxShape3D.new()
		bshape.size = hull_sz
		col.shape = bshape
		col.position = Vector3(0.0, -0.03, 0.0)
		boat.add_child(col)

		var deck_sz := Vector3(5.0, 0.12, 2.3) if along_x else Vector3(2.3, 0.12, 5.0)
		var trim_sz := Vector3(5.75, 0.14, 2.95) if along_x else Vector3(2.95, 0.14, 5.75)
		_add_visual_box(boat, Vector3(0.0, -0.05, 0.0), hull_sz, mat_boat_hull)
		_add_visual_box(boat, Vector3(0.0, 0.24, 0.0), deck_sz, mat_boat_deck)
		_add_visual_box(boat, Vector3(0.0, 0.08, 0.0), trim_sz, mat_amber_trim)
		var cab_sz := Vector3(1.6, 0.85, 1.8) if along_x else Vector3(1.8, 0.85, 1.6)
		var cab_off := Vector3(-1.4, 0.70, 0.0) if along_x else Vector3(0.0, 0.70, -1.4)
		_add_solid_box(boat, cab_off, cab_sz, mat_gold_lit)

	var wpos := world_chunk_origin + base_local
	boat.position = base_local
	parent.add_child(boat)
	chunk_boats.append({
		"key": chunk_key,
		"node": boat,
		"base": wpos,
		"along_x": along_x,
		"phase": phase
	})

func _build_waibaidu_arch(parent: Node3D, span_center: Vector3, along_z: bool) -> void:
	var span := 14.5
	var half_w := 4.4
	var arch_h := 3.6
	var sub_len := span * 0.5

	for side_sign in [-1.0, 1.0]:
		var off = side_sign * half_w
		if along_z:
			_add_invisible_box_col(parent, span_center + Vector3(off, 1.25, 0.0), Vector3(0.35, 2.0, span))
			_add_visual_box(parent, span_center + Vector3(off, 0.38, 0.0), Vector3(0.28, 0.24, span), mat_steel)
			_add_visual_box(parent, span_center + Vector3(off, arch_h, 0.0), Vector3(0.26, 0.26, sub_len), mat_steel)
			for pz in [-span * 0.25, 0.0, span * 0.25]:
				_add_visual_box(parent, span_center + Vector3(off, 0.25 + arch_h * 0.5, pz), Vector3(0.22, arch_h, 0.22), mat_steel)
			_add_visual_box(parent, span_center + Vector3(off, 0.25 + arch_h * 0.5, -span * 0.375), Vector3(0.22, 0.22, 4.9), mat_steel, deg_to_rad(-44.0), 0.0, 0.0)
			_add_visual_box(parent, span_center + Vector3(off, 0.25 + arch_h * 0.5, span * 0.375), Vector3(0.22, 0.22, 4.9), mat_steel, deg_to_rad(44.0), 0.0, 0.0)
			_add_visual_box(parent, span_center + Vector3(off, 0.25 + arch_h * 0.5, -span * 0.125), Vector3(0.16, 0.16, 4.8), mat_steel, deg_to_rad(44.0), 0.0, 0.0)
			_add_visual_box(parent, span_center + Vector3(off, 0.25 + arch_h * 0.5, span * 0.125), Vector3(0.16, 0.16, 4.8), mat_steel, deg_to_rad(-44.0), 0.0, 0.0)
		else:
			_add_invisible_box_col(parent, span_center + Vector3(0.0, 1.25, off), Vector3(span, 2.0, 0.35))
			_add_visual_box(parent, span_center + Vector3(0.0, 0.38, off), Vector3(span, 0.24, 0.28), mat_steel)
			_add_visual_box(parent, span_center + Vector3(0.0, arch_h, off), Vector3(sub_len, 0.26, 0.26), mat_steel)
			for px in [-span * 0.25, 0.0, span * 0.25]:
				_add_visual_box(parent, span_center + Vector3(px, 0.25 + arch_h * 0.5, off), Vector3(0.22, arch_h, 0.22), mat_steel)
			_add_visual_box(parent, span_center + Vector3(-span * 0.375, 0.25 + arch_h * 0.5, off), Vector3(4.9, 0.22, 0.22), mat_steel, 0.0, 0.0, deg_to_rad(44.0))
			_add_visual_box(parent, span_center + Vector3(span * 0.375, 0.25 + arch_h * 0.5, off), Vector3(4.9, 0.22, 0.22), mat_steel, 0.0, 0.0, deg_to_rad(-44.0))
			_add_visual_box(parent, span_center + Vector3(-span * 0.125, 0.25 + arch_h * 0.5, off), Vector3(4.8, 0.16, 0.16), mat_steel, 0.0, 0.0, deg_to_rad(-44.0))
			_add_visual_box(parent, span_center + Vector3(span * 0.125, 0.25 + arch_h * 0.5, off), Vector3(4.8, 0.16, 0.16), mat_steel, 0.0, 0.0, deg_to_rad(44.0))

	if along_z:
		for bz in [-span * 0.25, 0.0, span * 0.25]:
			_add_visual_box(parent, span_center + Vector3(0.0, arch_h + 0.1, bz), Vector3(half_w * 2.0, 0.20, 0.20), mat_steel)
		_add_hanging_lantern(parent, span_center + Vector3(0.0, arch_h - 0.15, 0.0), span_center.y + arch_h + 0.1)
	else:
		for bx in [-span * 0.25, 0.0, span * 0.25]:
			_add_visual_box(parent, span_center + Vector3(bx, arch_h + 0.1, 0.0), Vector3(0.20, 0.20, half_w * 2.0), mat_steel)
		_add_hanging_lantern(parent, span_center + Vector3(0.0, arch_h - 0.15, 0.0), span_center.y + arch_h + 0.1)

func _build_chunk(cx: int, cz: int, chunk_key: String) -> Node3D:
	var root := Node3D.new()
	var origin := Vector3(float(cx) * CHUNK_SIZE, 0.0, float(cz) * CHUNK_SIZE)
	root.position = origin
	var wcx := _wrap_chunk_x(cx)
	var wcz := _wrap_chunk_z(cz)
	var ctype := _get_chunk_type(wcx, wcz)
	var h := _hash2i(wcx, wcz)

	match ctype:
		ChunkType.PLAZA:
			_add_solid_box(root, Vector3(0.0, -0.05, 0.0), Vector3(CHUNK_SIZE, 0.6, CHUNK_SIZE), mat_stone)
			_add_visual_box(root, Vector3(0.0, 0.255, 0.0), Vector3(CHUNK_SIZE, 0.015, 11.5), mat_asphalt)
			_add_corner_building(root, Vector3(-15.0, 0.0, -15.0), Vector3(10.5, 9.0, 10.5), mat_building_tan, true, 0)
			_add_corner_building(root, Vector3(15.0, 0.0, 15.0), Vector3(10.0, 7.5, 10.0), mat_building_dark, false, 1)
			_add_crate(root, Vector3(-6.0, 0.75, -6.5))
			_add_crate(root, Vector3(6.0, 0.75, 6.5))
			for lx in [-11.0, 11.0]:
				_add_lantern_pole(root, Vector3(lx, 0.25, -7.2))
				_add_lantern_pole(root, Vector3(lx, 0.25, 7.2))
			_add_lantern_string(root, Vector3(-7.0, 4.4, -7.2), Vector3(7.0, 4.4, 7.2), 3)

		ChunkType.LOOP_CORNER:
			_add_solid_box(root, Vector3(0.0, -0.05, 0.0), Vector3(CHUNK_SIZE, 0.6, CHUNK_SIZE), mat_stone)
			var out_x := 15.0 if wcx > 0 else -15.0
			var out_z := -15.0 if wcz == 0 else 15.0
			_add_corner_building(root, Vector3(out_x, 0.0, out_z), Vector3(10.5, 8.5, 10.5), mat_building_tan if wcx < 0 else mat_building_dark, (wcz == 3), wcx + wcz)
			_add_crate(root, Vector3(out_x * 0.55, 0.75, out_z * 0.55))
			_add_lantern_pole(root, Vector3(out_x * 0.65, 0.25, -out_z * 0.5))
			_add_lantern_pole(root, Vector3(-out_x * 0.5, 0.25, out_z * 0.65))

		ChunkType.LOOP_STRAIGHT_NS:
			_add_solid_box(root, Vector3(0.0, -0.05, 0.0), Vector3(CHUNK_SIZE, 0.6, CHUNK_SIZE), mat_stone)
			_add_visual_box(root, Vector3(0.0, 0.255, 0.0), Vector3(11.5, 0.015, CHUNK_SIZE), mat_asphalt)
			_add_corner_building(root, Vector3(-15.0, 0.0, -15.0), Vector3(10.0, 7.8, 10.0), mat_building_tan, false, h)
			_add_corner_building(root, Vector3(15.0, 0.0, 15.0), Vector3(10.0, 7.8, 10.0), mat_building_dark, false, h + 1)
			_add_crate(root, Vector3(-7.2, 0.75, 6.5))
			_add_crate(root, Vector3(7.2, 0.75, -6.5))
			_add_lantern_pole(root, Vector3(-7.2, 0.25, -7.5))
			_add_lantern_pole(root, Vector3(7.2, 0.25, 7.5))
			_add_lantern_string(root, Vector3(-7.2, 4.5, -7.5), Vector3(7.2, 4.5, 7.5), 3)

		ChunkType.TRAM_STREET:
			_add_solid_box(root, Vector3(0.0, -0.05, 0.0), Vector3(CHUNK_SIZE, 0.6, CHUNK_SIZE), mat_stone)
			_add_visual_box(root, Vector3(0.0, 0.255, 0.0), Vector3(CHUNK_SIZE, 0.015, 11.5), mat_asphalt)
			for sx in [-15.0, 15.0]:
				for sz in [-15.0, 15.0]:
					if ((int(sx + sz) + h) % 2) == 0:
						_add_corner_building(root, Vector3(sx, 0.0, sz), Vector3(10.5, 7.2 + float(h % 4), 10.5), mat_building_tan if int(sx) < 0 else mat_building_dark, false, int(absf(sx + sz)) + h)
					else:
						_add_crate(root, Vector3(sx - 2.0, 0.75, sz))
						_add_crate(root, Vector3(sx - 2.0, 1.75, sz))
			_add_lantern_pole(root, Vector3(-7.5, 0.25, -7.5))
			_add_lantern_pole(root, Vector3(7.5, 0.25, 7.5))
			_add_lantern_string(root, Vector3(-7.5, 4.4, 7.5), Vector3(7.5, 4.4, -7.5), 3)

		ChunkType.TRAM_BRIDGE:
			_add_solid_box(root, Vector3(0.0, -0.05, 0.0), Vector3(CHUNK_SIZE, 0.6, 13.0), mat_stone)
			_add_solid_box(root, Vector3(0.0, -0.05, -14.25), Vector3(7.6, 0.6, 15.5), mat_wood_pier)
			_add_solid_box(root, Vector3(0.0, -0.05, 14.25), Vector3(7.6, 0.6, 15.5), mat_wood_pier)
			_add_visual_box(root, Vector3(0.0, 0.28, -6.5), Vector3(CHUNK_SIZE, 0.14, 0.22), mat_amber_trim)
			_add_visual_box(root, Vector3(0.0, 0.28, 6.5), Vector3(CHUNK_SIZE, 0.14, 0.22), mat_amber_trim)
			_add_lantern_pole(root, Vector3(-11.0, 0.25, -5.8))
			_add_lantern_pole(root, Vector3(11.0, 0.25, 5.8))
			_add_neon_boat(root, Vector3(13.5, 0.0, -14.5), false, float(h % 7), origin, chunk_key)

		ChunkType.HARBOR_PIER:
			_add_solid_box(root, Vector3(0.0, -0.05, 0.0), Vector3(16.0, 0.6, 16.0), mat_wood_pier)
			_add_solid_box(root, Vector3(-15.0, -0.05, 0.0), Vector3(14.0, 0.6, 7.6), mat_wood_pier)
			_add_solid_box(root, Vector3(15.0, -0.05, 0.0), Vector3(14.0, 0.6, 7.6), mat_wood_pier)
			_add_solid_box(root, Vector3(0.0, -0.05, -15.0), Vector3(7.6, 0.6, 14.0), mat_wood_pier)
			_add_solid_box(root, Vector3(0.0, -0.05, 15.0), Vector3(7.6, 0.6, 14.0), mat_wood_pier)
			_add_visual_box(root, Vector3(0.0, 0.26, 8.0), Vector3(16.0, 0.12, 0.18), mat_amber_trim)
			_add_visual_box(root, Vector3(0.0, 0.26, -8.0), Vector3(16.0, 0.12, 0.18), mat_lantern_red)
			_add_crate(root, Vector3(-5.0, 0.75, -5.0))
			_add_crate(root, Vector3(5.0, 0.75, 5.0))
			_add_lantern_pole(root, Vector3(-7.0, 0.25, 7.0))
			_add_lantern_pole(root, Vector3(7.0, 0.25, -7.0))
			_add_neon_boat(root, Vector3(-14.5, 0.0, 14.5), (h % 2 == 0), float(h % 9), origin, chunk_key)

		ChunkType.WAIBAIDU_BRIDGE:
			var along_z := false if (wcx == 0 and wcz == 3) else (h % 2 == 0)
			if along_z:
				_add_solid_box(root, Vector3(0.0, -0.05, 0.0), Vector3(9.4, 0.6, CHUNK_SIZE), mat_stone)
				_add_solid_box(root, Vector3(-13.35, -0.05, 0.0), Vector3(17.3, 0.6, 7.6), mat_wood_pier)
				_add_solid_box(root, Vector3(13.35, -0.05, 0.0), Vector3(17.3, 0.6, 7.6), mat_wood_pier)
				_build_waibaidu_arch(root, Vector3(0.0, 0.0, -13.2), true)
				_build_waibaidu_arch(root, Vector3(0.0, 0.0, 13.2), true)
			else:
				_add_solid_box(root, Vector3(0.0, -0.05, 0.0), Vector3(CHUNK_SIZE, 0.6, 9.4), mat_stone)
				_add_solid_box(root, Vector3(0.0, -0.05, -13.35), Vector3(7.6, 0.6, 17.3), mat_wood_pier)
				_add_solid_box(root, Vector3(0.0, -0.05, 13.35), Vector3(7.6, 0.6, 17.3), mat_wood_pier)
				_build_waibaidu_arch(root, Vector3(-13.2, 0.0, 0.0), false)
				_build_waibaidu_arch(root, Vector3(13.2, 0.0, 0.0), false)

			_add_crate(root, Vector3(-2.8, 0.75, -3.2))
			_add_lantern_pole(root, Vector3(-3.8, 0.25, 3.8))
			_add_lantern_pole(root, Vector3(3.8, 0.25, -3.8))
			_add_neon_boat(root, Vector3(14.0, 0.0, 14.0), not along_z, float(h % 5), origin, chunk_key)

		ChunkType.HISTORIC_BUND:
			_add_solid_box(root, Vector3(0.0, -0.05, 0.0), Vector3(CHUNK_SIZE, 0.6, CHUNK_SIZE), mat_stone)
			_add_corner_building(root, Vector3(-14.5, 0.0, -14.5), Vector3(11.0, 9.5, 11.0), mat_building_tan, (h % 2 == 0), h)
			_add_corner_building(root, Vector3(14.5, 0.0, -14.5), Vector3(10.0, 8.0, 10.0), mat_building_dark, false, h + 1)
			_add_crate(root, Vector3(-7.0, 0.75, -7.0))
			_add_crate(root, Vector3(5.5, 0.75, -5.5))
			_add_lantern_pole(root, Vector3(-7.5, 0.25, 7.0))
			_add_lantern_pole(root, Vector3(7.0, 0.25, -7.5))
			_add_lantern_string(root, Vector3(-8.0, 4.3, 6.5), Vector3(8.0, 4.3, 6.5), 3)

		ChunkType.LANTERN_ALLEY:
			_add_solid_box(root, Vector3(0.0, -0.05, 0.0), Vector3(CHUNK_SIZE, 0.6, CHUNK_SIZE), mat_stone)
			_add_corner_building(root, Vector3(-15.0, 0.0, -15.0), Vector3(10.0, 7.5, 10.0), mat_building_dark, false, 0)
			_add_corner_building(root, Vector3(15.0, 0.0, 15.0), Vector3(10.0, 7.5, 10.0), mat_building_tan, false, 1)
			_add_crate(root, Vector3(11.0, 0.75, -10.0))
			_add_crate(root, Vector3(-11.0, 0.75, 10.0))
			_add_lantern_string(root, Vector3(-9.0, 4.4, -7.5), Vector3(9.0, 4.4, 7.5), 3)
			_add_lantern_string(root, Vector3(-9.0, 4.4, 7.5), Vector3(9.0, 4.4, -7.5), 3)
			_add_lantern_pole(root, Vector3(-7.2, 0.25, 7.2))
			_add_lantern_pole(root, Vector3(7.2, 0.25, -7.2))

	return root
