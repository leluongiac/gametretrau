# AI Context Bundle

- **Generated**: 2026-12-13 22:00:47
- **Total Files**: 44
- **Total Lines**: 10581
- **Estimated Tokens**: ~90918 (~363669 chars)

## Project Structure

```text
├── .editorconfig
├── .gitattributes
├── .gitignore
├── CONTEXT.md
├── assets/
│   ├── shanghai/
│   │   ├── Textures/
│   │   │   ├── colormap.png.import
│   │   ├── bridge.glb.import
│   │   ├── city/
│   │   │   ├── Textures/
│   │   │   │   ├── colormap.png.import
│   │   │   ├── building_a.glb.import
│   │   │   ├── building_b.glb.import
│   │   │   ├── building_clock.glb.import
│   │   ├── lamp_post.glb.import
│   │   ├── lamp_post_0.png.import
│   │   ├── lantern.glb.import
│   │   ├── train/
│   │   │   ├── Textures/
│   │   │   │   ├── colormap.png.import
│   │   │   ├── carriage_box.glb.import
│   │   │   ├── carriage_flatbed.glb.import
│   │   │   ├── container_blue.glb.import
│   │   │   ├── container_green.glb.import
│   │   │   ├── container_red.glb.import
│   │   │   ├── track.glb.import
│   │   │   ├── tram.glb.import
│   │   ├── watercraft/
│   │   │   ├── Textures/
│   │   │   │   ├── colormap.png.import
│   │   │   ├── boat.glb.import
│   │   │   ├── crate.glb.import
│   │   │   ├── crate_wooden-crate_body_basecolor.jpg.import
│   │   │   ├── crate_wooden-crate_body_metallic-wooden-crate_body_roughness.jpg.import
│   │   │   ├── crate_wooden-crate_body_normal.jpg.import
├── export_presets.cfg
├── icon.svg
├── icon.svg.import
├── project.godot
├── scenes/
│   ├── main.tscn
│   ├── stickman.tscn
├── scripts/
│   ├── file.md
│   ├── main.gd
│   ├── main.gd.txt
│   ├── main.gd.uid
│   ├── map_shanghai.gd
│   ├── map_shanghai.gd.uid
│   ├── player.gd
│   ├── player.gd.uid
│   ├── player.txt
│   ├── touch_hud.gd
│   ├── touch_hud.gd.uid
```

## File: `.editorconfig`

```
root = true

[*]
charset = utf-8
```

## File: `.gitattributes`

```
# Normalize EOL for all files that Git considers text files.
* text=auto eol=lf
```

## File: `.gitignore`

```
# Godot 4+ specific ignores
.godot/
/android/
```

## File: `CONTEXT.md`

````markdown
# DỰ ÁN: STICKMAN 3D LAN BRAWL (SUPREME DUELIST 3D)

Tài liệu này tóm tắt toàn bộ kiến trúc kỹ thuật, cơ chế gameplay, và các bài học kinh nghiệm xử lý lỗi quan trọng từ giai đoạn khởi tạo đến hiện tại để tiếp tục phát triển mà không làm mất ngữ cảnh.

---

## 1. THÔNG SỐ & MÔI TRƯỜNG KỸ THUẬT

- **Engine:** Godot 4 (`v4.7.2.stable.official`), GDScript thuần.
- **Hệ điều hành phát triển:** Arch Linux (kiểm thử 2–4 instances đồng thời trên PC).
- **Nền tảng đích:** Android (.apk) & Linux (chơi chéo LAN qua Wi-Fi Hotspot, không cần Internet).
- **Renderer bắt buộc:** `gl_compatibility` (OpenGL ES). **Không dùng `Forward Mobile` (Vulkan)** vì Vulkan trên chip di động tầm trung bị nghẽn shader và ép tụt FPS về 30.
- **Cấu hình hiệu năng tối ưu di động:**
  - `Rendering > Scaling 3D > Scale = 1.0` (giữ nguyên độ phân giải gốc 100% để hình ảnh và viền đen sắc nét tối đa, điện thoại vẫn giữ vững 60 FPS nhờ đã tối ưu sạch các shader và mạng LAN).
  - `DisplayServer.window_set_vsync_mode(VSYNC_DISABLED)` & `Engine.max_fps = 144`.
  - Tắt toàn bộ bóng đổ đèn (`DirectionalLight3D shadow = disabled`).
  - Bầu trời dùng **Sky Shader 6 dòng siêu nhẹ**.
  - Mặt sàn 600m dùng **Grid Shader unshaded mờ dần vào chân trời**.

---

## 2. CẤU TRÚC SCENE & MÔ HÌNH 3D (KHÔNG CẦN CHỤP ẢNH)

### A. Scene Nhân vật: `res://scenes/stickman.tscn` (Gốc: `CharacterBody3D`)
```text
Stickman (CharacterBody3D) [CollisionLayer/Mask = 1]
├── CollisionShape3D (CapsuleShape3D, Radius=0.35, Height=1.8)
├── Visuals (Node3D) [Chịu trách nhiệm nghiêng/lắc lò xo toàn thân]
│   ├── Body (MeshInstance3D -> CapsuleMesh, R=0.11, H=0.85, Pos=(0, 0.25, 0))
│   ├── HeadPivot (Node3D, Pos=(0, 0.65, 0))
│   │   └── Head (MeshInstance3D -> SphereMesh, R=0.22, H=0.44, Pos=(0, 0.20, 0))
│   ├── ArmLeftPivot (Node3D, Pos=(-0.16, 0.52, 0))
│   │   ├── MeshInstance3D (CapsuleMesh bắp tay, R=0.055, H=0.36, Pos=(0, -0.16, 0))
│   │   └── ElbowLeftPivot (Node3D, Pos=(0, -0.32, 0))
│   │       └── MeshInstance3D (CapsuleMesh cẳng tay, R=0.05, H=0.36, Pos=(0, -0.16, 0))
│   ├── ArmRightPivot (Node3D, Pos=(0.16, 0.52, 0))
│   │   ├── MeshInstance3D (CapsuleMesh bắp tay, R=0.055, H=0.36, Pos=(0, -0.16, 0))
│   │   └── ElbowRightPivot (Node3D, Pos=(0, -0.32, 0))
│   │       ├── MeshInstance3D (CapsuleMesh cẳng tay, R=0.05, H=0.36, Pos=(0, -0.16, 0))
│   │       └── [weapon_holder tạo tự động bằng code gắn vào đây, Pos=(0, -0.32, 0), Rot.x=-40°]
│   ├── LegLeftPivot (Node3D, Pos=(-0.09, -0.12, 0))
│   │   ├── MeshInstance3D (CapsuleMesh đùi, R=0.065, H=0.40, Pos=(0, -0.18, 0))
│   │   └── KneeLeftPivot (Node3D, Pos=(0, -0.36, 0))
│   │       └── MeshInstance3D (CapsuleMesh cẳng chân, R=0.06, H=0.40, Pos=(0, -0.18, 0))
│   └── LegRightPivot (Node3D, Pos=(0.09, -0.12, 0))
│       ├── MeshInstance3D (CapsuleMesh đùi, R=0.065, H=0.40, Pos=(0, -0.18, 0))
│       └── KneeRightPivot (Node3D, Pos=(0, -0.36, 0))
│           └── MeshInstance3D (CapsuleMesh cẳng chân, R=0.06, H=0.40, Pos=(0, -0.18, 0))
├── Hitbox (Area3D)
│   └── CollisionShape3D (BoxShape3D, Size=(1.5, 1.8, 2.0), Pos=(0.0, 0.1, -1.05))
├── CameraPivot (Node3D)
│   └── SpringArm3D (Length=4.0, collision_mask=0, add_excluded_object(Stickman))
│       └── Camera3D (Chỉ active trên máy sở hữu multiplayer authority)
└── HPLabel (Label3D, Billboard=Enabled, Pos.y=1.54)
```

*(Lưu ý: Vũ khí Kiếm, Búa, Khiên, Lá bài, bóng chân `blob_shadow`, thanh máu `hp_bar_mat`, dây trói `tether_vis`, và âm thanh tổng hợp được tạo tự động 100% trong code `player.gd` khi khởi động).*

### B. Scene Chính: `res://scenes/main.tscn` (Gốc: `Node3D`)
```text
Main (Node3D)
├── WorldEnvironment (Bầu trời Procedural/Shader)
├── DirectionalLight3D
├── Floor (StaticBody3D, BoxShape=(600, 0.5, 600))
│   ├── MeshInstance3D
│   └── CollisionShape3D
├── Players (Node3D) [Nơi chứa các node Stickman sinh ra qua mạng]
├── MultiplayerSpawner (spawn_path = Players, auto_spawn_list = [stickman.tscn])
└── MenuUI (CanvasLayer)
    └── VBoxContainer (Giao diện Host, LineEdit IP, Join, Nickname, Palette chọn màu)
```

---

## 3. KIẾN TRÚC MẠNG & BÀI HỌC KỸ THUẬT XƯƠNG MÁU

### A. Bỏ `MultiplayerSynchronizer` -> Dùng Server-Authoritative Relay
- **Vấn đề đã gặp:** Khi có từ 3 người chơi trở lên (1 Host + 2+ Client), `MultiplayerSynchronizer` của Godot 4 bị lỗi quyền hạn (authority), khiến các Client không đồng bộ được vị trí với nhau hoặc người vào sau nhìn thấy người trước đứng hình.
- **Giải pháp áp dụng:** 
  - Xóa bỏ hoàn toàn `MultiplayerSynchronizer`.
  - Client gửi gói trạng thái (`pos, vel, rot_y, hp, weapon_id, is_blocking, in_air, ...`) lên Host qua RPC `_relay_state_to_host.rpc_id(1, ...)`.
  - Host nhận và phát lại cho tất cả các Client khác qua `_apply_net_state.rpc_id(pid, ...)`.
  - Trên các máy khách (Puppet), vị trí và góc xoay được làm mượt bằng `lerp` và `lerp_angle` trong `_process(delta)`.
- **Tần số gửi gói tin:** Cố định ở **`30Hz` (`sync_timer >= 0.033`)**. Tuyệt đối **không tăng lên 60Hz** vì làm nghẽn Wi-Fi Hotspot của điện thoại và gây tụt FPS.

### B. Phòng tránh lỗi chia Modulo ID mạng (Nguyên nhân trùng màu người que)
- Trong Godot 4 ENet, `peer_id` của Client là số nguyên ngẫu nhiên 32-bit (ví dụ `138491823`).
- **Bài học:** Tuyệt đối không dùng công thức `peer_id % colors.size()` để gán màu hay gán tên mặc định, vì xác suất trùng màu khi có 4 người chơi là > 50%. Hiện tại hệ thống dùng **Bảng chọn màu (Color Picker)** trước khi vào trận và lưu trạng thái vào `player_colors: Dictionary`.

### C. Ngăn chặn đè Material lên vũ khí
- Trong `player.gd`, khi thay đổi màu người que bằng cách duyệt qua `visuals.find_children("*", "MeshInstance3D")`, bắt buộc phải kiểm tra:
  ```gdscript
  if weapon_holder and weapon_holder.is_ancestor_of(node):
      continue
  ```
  Nếu thiếu dòng này, toàn bộ lưỡi kiếm, búa, khiên sẽ bị nhuộm màu da người que.

### D. Tối ưu Touch UI trên điện thoại
- Không bao giờ gọi `queue_redraw()` liên tục trong `_process()` của Control UI.
- Lưu trữ vị trí nút vào bộ nhớ đệm (`cached_buttons`) và chỉ gọi vẽ lại khi có sự kiện chạm (`_input`), khi đổi vũ khí, hoặc khi số giây hồi chiêu làm tròn thay đổi.

### E. Lỗi RPC on Yourself
- Client xin dữ liệu Host qua `_request_state_from_host.rpc_id(1)`. Phải kiểm tra `if not is_multiplayer_authority() and not multiplayer.is_server():` để tránh việc Host tự gọi RPC lên chính mình gây lỗi đỏ debugger.

---

## 4. BỘ CƠ CHẾ CHIẾN ĐẤU (GAMEPLAY & COMBAT RULES)

1. **Vật lý Ragdoll Lỏng lẻo (Supreme Duelist style):**
  - Không dùng `RigidBody3D` (tránh desync mạng). Dùng `CharacterBody3D` kết hợp hệ phương trình lò xo nảy overshoot (`_spring()`) điều khiển khớp xoay vai, cẳng tay, đùi, đầu gối và đầu.
  - Vận tốc lấy qua `smooth_vel` nội suy giúp chuyển động không bị đơ cứng ở mức FPS cao (144–2000 FPS).
2. **Bộ 4 Vũ Khí:**
  - **Phím 1 - KIẾM:** Tốc độ cao. Chém thường `20 dmg` | Nhảy Crit `30 dmg`. Skill (`2.2s CD`): **Dash Slash** lướt thẳng `22 m/s` trong `0.26s`.
  - **Phím 2 - BÚA:** Chậm, nặng. Đập thường `38 dmg` | Nhảy Crit `57 dmg`. Skill (`3.0s CD`): **Ground Slam** tạo sóng xung kích bán kính `4.6m`, gây `50 dmg`, hất văng cực xa và **phá thủ Khiên**.
  - **Phím 3 - KHIÊN:** Tầm xa Boomerang + Thủ phản đòn.
    - *Ném Khiên:* Chạm vào màn hình để ném bay tới tối đa `9.5m` rồi quay về. Gây `14 dmg` (xuyên qua mọi kẻ địch trên đường về). **Không có Crit**.
    - *Thủ Khiên (Skill CD 0.25s - Bật/Tắt vô thời hạn):* Chặn 100% đòn đánh mặt trước (`±56°`).
    - *Phản đòn (Parry):* Chặn đòn cận chiến thành công sẽ phản lại kẻ tấn công `Sát thương gốc + 6 máu`.
    - *Điểm yếu của Khiên:* Bị đánh sau lưng/ngang eo, dính đòn Nhảy Crit, hoặc dính Skill Búa -> **Bị vỡ thủ (`BREAK!`)**.
    - *Khiên gặp Khiên:* Khi ném Khiên/Bài vào đối thủ đang thủ khiên mặt trước -> **Đòn đánh bị chặn (`BLOCKED!`)**, Khiên bật về ngay, **không ai bị mất máu** và người ném không bị phản đòn.
  - **Phím 4 - LÁ BÀI:** Vũ khí tầm xa ma thuật (không có nút Skill).
    - Chạm màn hình để ném thẳng (tối đa `32m`). Ném trúng mục tiêu -> **có ngay lá mới trên tay**. Ném trượt -> đợi `1.6s` hồi lá mới.
    - *Lá Đỏ:* `17 dmg` + đẩy lùi.
    - *Lá Xanh Lá:* Dính phần dưới (nhỏ hơn `0.05m`) -> **TRÓI CHÂN** (dây xanh neo xuống đất trong vòng 1m suốt 2s); dính phần trên -> **TRÓI TAY** (neo tay xuống đất, **khóa hoàn toàn nút Đánh & Skill** trong 2s, tay rủ ragdoll).
    - *Lá Tím:* **SWAP!** Hoán đổi vị trí lập tức giữa người ném và nạn nhân.
3. **Cơ chế Minecraft Crit:**
  - Tấn công lúc đang rơi từ trên không (`velocity.y < -1.5`) sẽ kích hoạt **CRIT** (`x1.5` sát thương và tăng lực đẩy). Riêng Khiên không có Crit.
4. **Hệ thống Liên Minh (Alliance System):**
  - Nút `+ LM` cạnh mỗi tên trên bảng điểm. Bên được mời hiện bảng xác nhận ở giữa trên.
  - Khi thành đồng minh: Tên đổi màu xanh lá `[ĐM]`, **miễn nhiễm sát thương lẫn nhau**.
  - Nút đổi thành `Hủy LM` để tách đội bất cứ lúc nào.
  - **Thắng chung cuộc:** Khi tổng điểm của một phe (đơn lẻ hoặc liên minh) đạt **10 điểm**.
````

## File: `assets/shanghai/Textures/colormap.png.import`

```
[remap]

importer="texture"
type="CompressedTexture2D"
uid="uid://bdggrtd15amd7"
path="res://.godot/imported/colormap.png-a4d6595b9f0c368905081bac45ff12aa.ctex"
metadata={
"vram_texture": false
}

[deps]

source_file="res://assets/shanghai/Textures/colormap.png"
dest_files=["res://.godot/imported/colormap.png-a4d6595b9f0c368905081bac45ff12aa.ctex"]

[params]

compress/mode=0
compress/high_quality=false
compress/high_quality_mode=0
compress/lossy_quality=0.7
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=false
mipmaps/limit=-1
mipmaps/preserve_alpha_test_coverage=false
mipmaps/alpha_test_threshold=0.5
roughness/mode=0
roughness/src_normal=""
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=1
```

## File: `assets/shanghai/bridge.glb.import`

```
[remap]

importer="scene"
importer_version=1
type="PackedScene"
uid="uid://baxd4h3w6j5ef"
path="res://.godot/imported/bridge.glb-2719656f7fb81a0585e4c684a2959239.scn"

[deps]

source_file="res://assets/shanghai/bridge.glb"
dest_files=["res://.godot/imported/bridge.glb-2719656f7fb81a0585e4c684a2959239.scn"]

[params]

nodes/root_type=""
nodes/root_name=""
nodes/root_script=null
mesh_library/use_node_names_as_mesh_names=false
mesh_library/create_categories_from_hierarchy=false
array_mesh/deduplicate_surfaces=true
nodes/apply_root_scale=true
nodes/root_scale=1.0
nodes/import_as_skeleton_bones=false
nodes/use_name_suffixes=true
nodes/use_node_type_suffixes=true
meshes/ensure_tangents=true
meshes/generate_lods=true
meshes/create_shadow_meshes=true
meshes/light_baking=1
meshes/lightmap_texel_size=0.2
meshes/force_disable_compression=false
skins/use_named_skins=true
animation/import=true
animation/fps=30
animation/trimming=false
animation/remove_immutable_tracks=true
animation/import_rest_as_RESET=false
import_script/path=""
materials/extract=0
materials/extract_format=0
materials/extract_path=""
_subresources={}
gltf/naming_version=2
gltf/embedded_image_handling=1
gltf/texture_map_mode=1
```

## File: `assets/shanghai/city/Textures/colormap.png.import`

```
[remap]

importer="texture"
type="CompressedTexture2D"
uid="uid://djrhqgyo4lysy"
path.s3tc="res://.godot/imported/colormap.png-a215831c321caf877faff0e6754a4d9e.s3tc.ctex"
path.etc2="res://.godot/imported/colormap.png-a215831c321caf877faff0e6754a4d9e.etc2.ctex"
metadata={
"imported_formats": ["s3tc_bptc", "etc2_astc"],
"vram_texture": true
}

[deps]

source_file="res://assets/shanghai/city/Textures/colormap.png"
dest_files=["res://.godot/imported/colormap.png-a215831c321caf877faff0e6754a4d9e.s3tc.ctex", "res://.godot/imported/colormap.png-a215831c321caf877faff0e6754a4d9e.etc2.ctex"]

[params]

compress/mode=2
compress/high_quality=false
compress/high_quality_mode=0
compress/lossy_quality=0.7
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
mipmaps/preserve_alpha_test_coverage=false
mipmaps/alpha_test_threshold=0.5
roughness/mode=0
roughness/src_normal=""
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
```

## File: `assets/shanghai/city/building_a.glb.import`

```
[remap]

importer="scene"
importer_version=1
type="PackedScene"
uid="uid://b0cbcm0d2hp6a"
path="res://.godot/imported/building_a.glb-3dfe8db452f7bae838ad06393df0f9a2.scn"

[deps]

source_file="res://assets/shanghai/city/building_a.glb"
dest_files=["res://.godot/imported/building_a.glb-3dfe8db452f7bae838ad06393df0f9a2.scn"]

[params]

nodes/root_type=""
nodes/root_name=""
nodes/root_script=null
mesh_library/use_node_names_as_mesh_names=false
mesh_library/create_categories_from_hierarchy=false
array_mesh/deduplicate_surfaces=true
nodes/apply_root_scale=true
nodes/root_scale=1.0
nodes/import_as_skeleton_bones=false
nodes/use_name_suffixes=true
nodes/use_node_type_suffixes=true
meshes/ensure_tangents=true
meshes/generate_lods=true
meshes/create_shadow_meshes=true
meshes/light_baking=1
meshes/lightmap_texel_size=0.2
meshes/force_disable_compression=false
skins/use_named_skins=true
animation/import=true
animation/fps=30
animation/trimming=false
animation/remove_immutable_tracks=true
animation/import_rest_as_RESET=false
import_script/path=""
materials/extract=0
materials/extract_format=0
materials/extract_path=""
_subresources={}
gltf/naming_version=2
gltf/embedded_image_handling=1
gltf/texture_map_mode=1
```

## File: `assets/shanghai/city/building_b.glb.import`

```
[remap]

importer="scene"
importer_version=1
type="PackedScene"
uid="uid://by6cgls782fck"
path="res://.godot/imported/building_b.glb-1c96ce068e8cde42c41479d7c6a5768c.scn"

[deps]

source_file="res://assets/shanghai/city/building_b.glb"
dest_files=["res://.godot/imported/building_b.glb-1c96ce068e8cde42c41479d7c6a5768c.scn"]

[params]

nodes/root_type=""
nodes/root_name=""
nodes/root_script=null
mesh_library/use_node_names_as_mesh_names=false
mesh_library/create_categories_from_hierarchy=false
array_mesh/deduplicate_surfaces=true
nodes/apply_root_scale=true
nodes/root_scale=1.0
nodes/import_as_skeleton_bones=false
nodes/use_name_suffixes=true
nodes/use_node_type_suffixes=true
meshes/ensure_tangents=true
meshes/generate_lods=true
meshes/create_shadow_meshes=true
meshes/light_baking=1
meshes/lightmap_texel_size=0.2
meshes/force_disable_compression=false
skins/use_named_skins=true
animation/import=true
animation/fps=30
animation/trimming=false
animation/remove_immutable_tracks=true
animation/import_rest_as_RESET=false
import_script/path=""
materials/extract=0
materials/extract_format=0
materials/extract_path=""
_subresources={}
gltf/naming_version=2
gltf/embedded_image_handling=1
gltf/texture_map_mode=1
```

## File: `assets/shanghai/city/building_clock.glb.import`

```
[remap]

importer="scene"
importer_version=1
type="PackedScene"
uid="uid://c6ml71aciljjn"
path="res://.godot/imported/building_clock.glb-85a817d3988cd01fe5c362541ddaf19f.scn"

[deps]

source_file="res://assets/shanghai/city/building_clock.glb"
dest_files=["res://.godot/imported/building_clock.glb-85a817d3988cd01fe5c362541ddaf19f.scn"]

[params]

nodes/root_type=""
nodes/root_name=""
nodes/root_script=null
mesh_library/use_node_names_as_mesh_names=false
mesh_library/create_categories_from_hierarchy=false
array_mesh/deduplicate_surfaces=true
nodes/apply_root_scale=true
nodes/root_scale=1.0
nodes/import_as_skeleton_bones=false
nodes/use_name_suffixes=true
nodes/use_node_type_suffixes=true
meshes/ensure_tangents=true
meshes/generate_lods=true
meshes/create_shadow_meshes=true
meshes/light_baking=1
meshes/lightmap_texel_size=0.2
meshes/force_disable_compression=false
skins/use_named_skins=true
animation/import=true
animation/fps=30
animation/trimming=false
animation/remove_immutable_tracks=true
animation/import_rest_as_RESET=false
import_script/path=""
materials/extract=0
materials/extract_format=0
materials/extract_path=""
_subresources={}
gltf/naming_version=2
gltf/embedded_image_handling=1
gltf/texture_map_mode=1
```

## File: `assets/shanghai/lamp_post.glb.import`

```
[remap]

importer="scene"
importer_version=1
type="PackedScene"
uid="uid://dfk62iml8p7uh"
path="res://.godot/imported/lamp_post.glb-c1853a3a1914cdb2aa3ca9648ba44de5.scn"

[deps]

source_file="res://assets/shanghai/lamp_post.glb"
dest_files=["res://.godot/imported/lamp_post.glb-c1853a3a1914cdb2aa3ca9648ba44de5.scn"]

[params]

nodes/root_type=""
nodes/root_name=""
nodes/root_script=null
mesh_library/use_node_names_as_mesh_names=false
mesh_library/create_categories_from_hierarchy=false
array_mesh/deduplicate_surfaces=true
nodes/apply_root_scale=true
nodes/root_scale=1.0
nodes/import_as_skeleton_bones=false
nodes/use_name_suffixes=true
nodes/use_node_type_suffixes=true
meshes/ensure_tangents=true
meshes/generate_lods=true
meshes/create_shadow_meshes=true
meshes/light_baking=1
meshes/lightmap_texel_size=0.2
meshes/force_disable_compression=false
skins/use_named_skins=true
animation/import=true
animation/fps=30
animation/trimming=false
animation/remove_immutable_tracks=true
animation/import_rest_as_RESET=false
import_script/path=""
materials/extract=0
materials/extract_format=0
materials/extract_path=""
_subresources={}
gltf/naming_version=2
gltf/embedded_image_handling=1
gltf/texture_map_mode=1
```

## File: `assets/shanghai/lamp_post_0.png.import`

```
[remap]

importer="texture"
type="CompressedTexture2D"
uid="uid://duyqg1783h16o"
path.s3tc="res://.godot/imported/lamp_post_0.png-bd5cb7d4bc6107fd7fd99a741bae01b4.s3tc.ctex"
path.etc2="res://.godot/imported/lamp_post_0.png-bd5cb7d4bc6107fd7fd99a741bae01b4.etc2.ctex"
metadata={
"imported_formats": ["s3tc_bptc", "etc2_astc"],
"vram_texture": true
}
generator_parameters={
"md5": "be83916198c70e2a30ca520a3f15c8f0"
}

[deps]

source_file="res://assets/shanghai/lamp_post_0.png"
dest_files=["res://.godot/imported/lamp_post_0.png-bd5cb7d4bc6107fd7fd99a741bae01b4.s3tc.ctex", "res://.godot/imported/lamp_post_0.png-bd5cb7d4bc6107fd7fd99a741bae01b4.etc2.ctex"]

[params]

compress/mode=2
compress/high_quality=false
compress/high_quality_mode=0
compress/lossy_quality=0.7
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
mipmaps/preserve_alpha_test_coverage=false
mipmaps/alpha_test_threshold=0.5
roughness/mode=0
roughness/src_normal=""
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
```

## File: `assets/shanghai/lantern.glb.import`

```
[remap]

importer="scene"
importer_version=1
type="PackedScene"
uid="uid://bln20kodf0xsh"
path="res://.godot/imported/lantern.glb-448180210b4d63b7504cb9c8f211218c.scn"

[deps]

source_file="res://assets/shanghai/lantern.glb"
dest_files=["res://.godot/imported/lantern.glb-448180210b4d63b7504cb9c8f211218c.scn"]

[params]

nodes/root_type=""
nodes/root_name=""
nodes/root_script=null
mesh_library/use_node_names_as_mesh_names=false
mesh_library/create_categories_from_hierarchy=false
array_mesh/deduplicate_surfaces=true
nodes/apply_root_scale=true
nodes/root_scale=1.0
nodes/import_as_skeleton_bones=false
nodes/use_name_suffixes=true
nodes/use_node_type_suffixes=true
meshes/ensure_tangents=true
meshes/generate_lods=true
meshes/create_shadow_meshes=true
meshes/light_baking=1
meshes/lightmap_texel_size=0.2
meshes/force_disable_compression=false
skins/use_named_skins=true
animation/import=true
animation/fps=30
animation/trimming=false
animation/remove_immutable_tracks=true
animation/import_rest_as_RESET=false
import_script/path=""
materials/extract=0
materials/extract_format=0
materials/extract_path=""
_subresources={}
gltf/naming_version=2
gltf/embedded_image_handling=1
gltf/texture_map_mode=1
```

## File: `assets/shanghai/train/Textures/colormap.png.import`

```
[remap]

importer="texture"
type="CompressedTexture2D"
uid="uid://b87tk3f2yk1rl"
path.s3tc="res://.godot/imported/colormap.png-364e56871b715092684d307bae88cfdc.s3tc.ctex"
path.etc2="res://.godot/imported/colormap.png-364e56871b715092684d307bae88cfdc.etc2.ctex"
metadata={
"imported_formats": ["s3tc_bptc", "etc2_astc"],
"vram_texture": true
}

[deps]

source_file="res://assets/shanghai/train/Textures/colormap.png"
dest_files=["res://.godot/imported/colormap.png-364e56871b715092684d307bae88cfdc.s3tc.ctex", "res://.godot/imported/colormap.png-364e56871b715092684d307bae88cfdc.etc2.ctex"]

[params]

compress/mode=2
compress/high_quality=false
compress/high_quality_mode=0
compress/lossy_quality=0.7
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
mipmaps/preserve_alpha_test_coverage=false
mipmaps/alpha_test_threshold=0.5
roughness/mode=0
roughness/src_normal=""
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
```

## File: `assets/shanghai/train/carriage_box.glb.import`

```
[remap]

importer="scene"
importer_version=1
type="PackedScene"
uid="uid://baedpwobefr7x"
path="res://.godot/imported/carriage_box.glb-68263e6a28d0d23f8d3a57d2599059af.scn"

[deps]

source_file="res://assets/shanghai/train/carriage_box.glb"
dest_files=["res://.godot/imported/carriage_box.glb-68263e6a28d0d23f8d3a57d2599059af.scn"]

[params]

nodes/root_type=""
nodes/root_name=""
nodes/root_script=null
mesh_library/use_node_names_as_mesh_names=false
mesh_library/create_categories_from_hierarchy=false
array_mesh/deduplicate_surfaces=true
nodes/apply_root_scale=true
nodes/root_scale=1.0
nodes/import_as_skeleton_bones=false
nodes/use_name_suffixes=true
nodes/use_node_type_suffixes=true
meshes/ensure_tangents=true
meshes/generate_lods=true
meshes/create_shadow_meshes=true
meshes/light_baking=1
meshes/lightmap_texel_size=0.2
meshes/force_disable_compression=false
skins/use_named_skins=true
animation/import=true
animation/fps=30
animation/trimming=false
animation/remove_immutable_tracks=true
animation/import_rest_as_RESET=false
import_script/path=""
materials/extract=0
materials/extract_format=0
materials/extract_path=""
_subresources={}
gltf/naming_version=2
gltf/embedded_image_handling=1
gltf/texture_map_mode=1
```

## File: `assets/shanghai/train/carriage_flatbed.glb.import`

```
[remap]

importer="scene"
importer_version=1
type="PackedScene"
uid="uid://dkrl7hqldu1is"
path="res://.godot/imported/carriage_flatbed.glb-2a8b261f156c6ff47647b13824d887ae.scn"

[deps]

source_file="res://assets/shanghai/train/carriage_flatbed.glb"
dest_files=["res://.godot/imported/carriage_flatbed.glb-2a8b261f156c6ff47647b13824d887ae.scn"]

[params]

nodes/root_type=""
nodes/root_name=""
nodes/root_script=null
mesh_library/use_node_names_as_mesh_names=false
mesh_library/create_categories_from_hierarchy=false
array_mesh/deduplicate_surfaces=true
nodes/apply_root_scale=true
nodes/root_scale=1.0
nodes/import_as_skeleton_bones=false
nodes/use_name_suffixes=true
nodes/use_node_type_suffixes=true
meshes/ensure_tangents=true
meshes/generate_lods=true
meshes/create_shadow_meshes=true
meshes/light_baking=1
meshes/lightmap_texel_size=0.2
meshes/force_disable_compression=false
skins/use_named_skins=true
animation/import=true
animation/fps=30
animation/trimming=false
animation/remove_immutable_tracks=true
animation/import_rest_as_RESET=false
import_script/path=""
materials/extract=0
materials/extract_format=0
materials/extract_path=""
_subresources={}
gltf/naming_version=2
gltf/embedded_image_handling=1
gltf/texture_map_mode=1
```

## File: `assets/shanghai/train/container_blue.glb.import`

```
[remap]

importer="scene"
importer_version=1
type="PackedScene"
uid="uid://mhe2nomv2hui"
path="res://.godot/imported/container_blue.glb-0cb53f6c43bf7a9b86f05b567317cd17.scn"

[deps]

source_file="res://assets/shanghai/train/container_blue.glb"
dest_files=["res://.godot/imported/container_blue.glb-0cb53f6c43bf7a9b86f05b567317cd17.scn"]

[params]

nodes/root_type=""
nodes/root_name=""
nodes/root_script=null
mesh_library/use_node_names_as_mesh_names=false
mesh_library/create_categories_from_hierarchy=false
array_mesh/deduplicate_surfaces=true
nodes/apply_root_scale=true
nodes/root_scale=1.0
nodes/import_as_skeleton_bones=false
nodes/use_name_suffixes=true
nodes/use_node_type_suffixes=true
meshes/ensure_tangents=true
meshes/generate_lods=true
meshes/create_shadow_meshes=true
meshes/light_baking=1
meshes/lightmap_texel_size=0.2
meshes/force_disable_compression=false
skins/use_named_skins=true
animation/import=true
animation/fps=30
animation/trimming=false
animation/remove_immutable_tracks=true
animation/import_rest_as_RESET=false
import_script/path=""
materials/extract=0
materials/extract_format=0
materials/extract_path=""
_subresources={}
gltf/naming_version=2
gltf/embedded_image_handling=1
gltf/texture_map_mode=1
```

## File: `assets/shanghai/train/container_green.glb.import`

```
[remap]

importer="scene"
importer_version=1
type="PackedScene"
uid="uid://c01dmq5he0bye"
path="res://.godot/imported/container_green.glb-ba5d4f35179f49215cf6cb1d61632ffd.scn"

[deps]

source_file="res://assets/shanghai/train/container_green.glb"
dest_files=["res://.godot/imported/container_green.glb-ba5d4f35179f49215cf6cb1d61632ffd.scn"]

[params]

nodes/root_type=""
nodes/root_name=""
nodes/root_script=null
mesh_library/use_node_names_as_mesh_names=false
mesh_library/create_categories_from_hierarchy=false
array_mesh/deduplicate_surfaces=true
nodes/apply_root_scale=true
nodes/root_scale=1.0
nodes/import_as_skeleton_bones=false
nodes/use_name_suffixes=true
nodes/use_node_type_suffixes=true
meshes/ensure_tangents=true
meshes/generate_lods=true
meshes/create_shadow_meshes=true
meshes/light_baking=1
meshes/lightmap_texel_size=0.2
meshes/force_disable_compression=false
skins/use_named_skins=true
animation/import=true
animation/fps=30
animation/trimming=false
animation/remove_immutable_tracks=true
animation/import_rest_as_RESET=false
import_script/path=""
materials/extract=0
materials/extract_format=0
materials/extract_path=""
_subresources={}
gltf/naming_version=2
gltf/embedded_image_handling=1
gltf/texture_map_mode=1
```

## File: `assets/shanghai/train/container_red.glb.import`

```
[remap]

importer="scene"
importer_version=1
type="PackedScene"
uid="uid://dqhiropc3krty"
path="res://.godot/imported/container_red.glb-7527ce28eeb2bffb1e29f7852a32cec0.scn"

[deps]

source_file="res://assets/shanghai/train/container_red.glb"
dest_files=["res://.godot/imported/container_red.glb-7527ce28eeb2bffb1e29f7852a32cec0.scn"]

[params]

nodes/root_type=""
nodes/root_name=""
nodes/root_script=null
mesh_library/use_node_names_as_mesh_names=false
mesh_library/create_categories_from_hierarchy=false
array_mesh/deduplicate_surfaces=true
nodes/apply_root_scale=true
nodes/root_scale=1.0
nodes/import_as_skeleton_bones=false
nodes/use_name_suffixes=true
nodes/use_node_type_suffixes=true
meshes/ensure_tangents=true
meshes/generate_lods=true
meshes/create_shadow_meshes=true
meshes/light_baking=1
meshes/lightmap_texel_size=0.2
meshes/force_disable_compression=false
skins/use_named_skins=true
animation/import=true
animation/fps=30
animation/trimming=false
animation/remove_immutable_tracks=true
animation/import_rest_as_RESET=false
import_script/path=""
materials/extract=0
materials/extract_format=0
materials/extract_path=""
_subresources={}
gltf/naming_version=2
gltf/embedded_image_handling=1
gltf/texture_map_mode=1
```

## File: `assets/shanghai/train/track.glb.import`

```
[remap]

importer="scene"
importer_version=1
type="PackedScene"
uid="uid://bqndmmv3t3270"
path="res://.godot/imported/track.glb-6d0558d20d613eb33e7b0a474608eb1c.scn"

[deps]

source_file="res://assets/shanghai/train/track.glb"
dest_files=["res://.godot/imported/track.glb-6d0558d20d613eb33e7b0a474608eb1c.scn"]

[params]

nodes/root_type=""
nodes/root_name=""
nodes/root_script=null
mesh_library/use_node_names_as_mesh_names=false
mesh_library/create_categories_from_hierarchy=false
array_mesh/deduplicate_surfaces=true
nodes/apply_root_scale=true
nodes/root_scale=1.0
nodes/import_as_skeleton_bones=false
nodes/use_name_suffixes=true
nodes/use_node_type_suffixes=true
meshes/ensure_tangents=true
meshes/generate_lods=true
meshes/create_shadow_meshes=true
meshes/light_baking=1
meshes/lightmap_texel_size=0.2
meshes/force_disable_compression=false
skins/use_named_skins=true
animation/import=true
animation/fps=30
animation/trimming=false
animation/remove_immutable_tracks=true
animation/import_rest_as_RESET=false
import_script/path=""
materials/extract=0
materials/extract_format=0
materials/extract_path=""
_subresources={}
gltf/naming_version=2
gltf/embedded_image_handling=1
gltf/texture_map_mode=1
```

## File: `assets/shanghai/train/tram.glb.import`

```
[remap]

importer="scene"
importer_version=1
type="PackedScene"
uid="uid://bxnxagxjvdslx"
path="res://.godot/imported/tram.glb-a4b85a993446287dff9da8c48301b343.scn"

[deps]

source_file="res://assets/shanghai/train/tram.glb"
dest_files=["res://.godot/imported/tram.glb-a4b85a993446287dff9da8c48301b343.scn"]

[params]

nodes/root_type=""
nodes/root_name=""
nodes/root_script=null
mesh_library/use_node_names_as_mesh_names=false
mesh_library/create_categories_from_hierarchy=false
array_mesh/deduplicate_surfaces=true
nodes/apply_root_scale=true
nodes/root_scale=1.0
nodes/import_as_skeleton_bones=false
nodes/use_name_suffixes=true
nodes/use_node_type_suffixes=true
meshes/ensure_tangents=true
meshes/generate_lods=true
meshes/create_shadow_meshes=true
meshes/light_baking=1
meshes/lightmap_texel_size=0.2
meshes/force_disable_compression=false
skins/use_named_skins=true
animation/import=true
animation/fps=30
animation/trimming=false
animation/remove_immutable_tracks=true
animation/import_rest_as_RESET=false
import_script/path=""
materials/extract=0
materials/extract_format=0
materials/extract_path=""
_subresources={}
gltf/naming_version=2
gltf/embedded_image_handling=1
gltf/texture_map_mode=1
```

## File: `assets/shanghai/watercraft/Textures/colormap.png.import`

```
[remap]

importer="texture"
type="CompressedTexture2D"
uid="uid://10wngfwgc3tq"
path.s3tc="res://.godot/imported/colormap.png-98aed9cfb6f3b7fc9f631da4d6632cb2.s3tc.ctex"
path.etc2="res://.godot/imported/colormap.png-98aed9cfb6f3b7fc9f631da4d6632cb2.etc2.ctex"
metadata={
"imported_formats": ["s3tc_bptc", "etc2_astc"],
"vram_texture": true
}

[deps]

source_file="res://assets/shanghai/watercraft/Textures/colormap.png"
dest_files=["res://.godot/imported/colormap.png-98aed9cfb6f3b7fc9f631da4d6632cb2.s3tc.ctex", "res://.godot/imported/colormap.png-98aed9cfb6f3b7fc9f631da4d6632cb2.etc2.ctex"]

[params]

compress/mode=2
compress/high_quality=false
compress/high_quality_mode=0
compress/lossy_quality=0.7
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
mipmaps/preserve_alpha_test_coverage=false
mipmaps/alpha_test_threshold=0.5
roughness/mode=0
roughness/src_normal=""
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
```

## File: `assets/shanghai/watercraft/boat.glb.import`

```
[remap]

importer="scene"
importer_version=1
type="PackedScene"
uid="uid://ccnd6ycnbbf27"
path="res://.godot/imported/boat.glb-ff4d002352dc5422529ae957f65eb426.scn"

[deps]

source_file="res://assets/shanghai/watercraft/boat.glb"
dest_files=["res://.godot/imported/boat.glb-ff4d002352dc5422529ae957f65eb426.scn"]

[params]

nodes/root_type=""
nodes/root_name=""
nodes/root_script=null
mesh_library/use_node_names_as_mesh_names=false
mesh_library/create_categories_from_hierarchy=false
array_mesh/deduplicate_surfaces=true
nodes/apply_root_scale=true
nodes/root_scale=1.0
nodes/import_as_skeleton_bones=false
nodes/use_name_suffixes=true
nodes/use_node_type_suffixes=true
meshes/ensure_tangents=true
meshes/generate_lods=true
meshes/create_shadow_meshes=true
meshes/light_baking=1
meshes/lightmap_texel_size=0.2
meshes/force_disable_compression=false
skins/use_named_skins=true
animation/import=true
animation/fps=30
animation/trimming=false
animation/remove_immutable_tracks=true
animation/import_rest_as_RESET=false
import_script/path=""
materials/extract=0
materials/extract_format=0
materials/extract_path=""
_subresources={}
gltf/naming_version=2
gltf/embedded_image_handling=1
gltf/texture_map_mode=1
```

## File: `assets/shanghai/watercraft/crate.glb.import`

```
[remap]

importer="scene"
importer_version=1
type="PackedScene"
uid="uid://3o1o44l2j8ph"
path="res://.godot/imported/crate.glb-7afa347994c056b37e78c4e88d21431a.scn"

[deps]

source_file="res://assets/shanghai/watercraft/crate.glb"
dest_files=["res://.godot/imported/crate.glb-7afa347994c056b37e78c4e88d21431a.scn"]

[params]

nodes/root_type=""
nodes/root_name=""
nodes/root_script=null
mesh_library/use_node_names_as_mesh_names=false
mesh_library/create_categories_from_hierarchy=false
array_mesh/deduplicate_surfaces=true
nodes/apply_root_scale=true
nodes/root_scale=1.0
nodes/import_as_skeleton_bones=false
nodes/use_name_suffixes=true
nodes/use_node_type_suffixes=true
meshes/ensure_tangents=true
meshes/generate_lods=true
meshes/create_shadow_meshes=true
meshes/light_baking=1
meshes/lightmap_texel_size=0.2
meshes/force_disable_compression=false
skins/use_named_skins=true
animation/import=true
animation/fps=30
animation/trimming=false
animation/remove_immutable_tracks=true
animation/import_rest_as_RESET=false
import_script/path=""
materials/extract=0
materials/extract_format=0
materials/extract_path=""
_subresources={}
gltf/naming_version=2
gltf/embedded_image_handling=1
gltf/texture_map_mode=1
```

## File: `assets/shanghai/watercraft/crate_wooden-crate_body_basecolor.jpg.import`

```
[remap]

importer="texture"
type="CompressedTexture2D"
uid="uid://db2hglns0678w"
path.s3tc="res://.godot/imported/crate_wooden-crate_body_basecolor.jpg-6d48412fed6e6a5385e520b8e45cf842.s3tc.ctex"
path.etc2="res://.godot/imported/crate_wooden-crate_body_basecolor.jpg-6d48412fed6e6a5385e520b8e45cf842.etc2.ctex"
metadata={
"imported_formats": ["s3tc_bptc", "etc2_astc"],
"vram_texture": true
}
generator_parameters={
"md5": "d53cb5896b977953a786512b91be92bd"
}

[deps]

source_file="res://assets/shanghai/watercraft/crate_wooden-crate_body_basecolor.jpg"
dest_files=["res://.godot/imported/crate_wooden-crate_body_basecolor.jpg-6d48412fed6e6a5385e520b8e45cf842.s3tc.ctex", "res://.godot/imported/crate_wooden-crate_body_basecolor.jpg-6d48412fed6e6a5385e520b8e45cf842.etc2.ctex"]

[params]

compress/mode=2
compress/high_quality=false
compress/high_quality_mode=0
compress/lossy_quality=0.7
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
mipmaps/preserve_alpha_test_coverage=false
mipmaps/alpha_test_threshold=0.5
roughness/mode=0
roughness/src_normal=""
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
```

## File: `assets/shanghai/watercraft/crate_wooden-crate_body_metallic-wooden-crate_body_roughness.jpg.import`

```
[remap]

importer="texture"
type="CompressedTexture2D"
uid="uid://cfmt16i60p2u7"
path.s3tc="res://.godot/imported/crate_wooden-crate_body_metallic-wooden-crate_body_roughness.jpg-b4879c4307ca4aaa21d0c2d1928898be.s3tc.ctex"
path.etc2="res://.godot/imported/crate_wooden-crate_body_metallic-wooden-crate_body_roughness.jpg-b4879c4307ca4aaa21d0c2d1928898be.etc2.ctex"
metadata={
"imported_formats": ["s3tc_bptc", "etc2_astc"],
"vram_texture": true
}
generator_parameters={
"md5": "f13346718c12164083ab131a776b4030"
}

[deps]

source_file="res://assets/shanghai/watercraft/crate_wooden-crate_body_metallic-wooden-crate_body_roughness.jpg"
dest_files=["res://.godot/imported/crate_wooden-crate_body_metallic-wooden-crate_body_roughness.jpg-b4879c4307ca4aaa21d0c2d1928898be.s3tc.ctex", "res://.godot/imported/crate_wooden-crate_body_metallic-wooden-crate_body_roughness.jpg-b4879c4307ca4aaa21d0c2d1928898be.etc2.ctex"]

[params]

compress/mode=2
compress/high_quality=false
compress/high_quality_mode=0
compress/lossy_quality=0.7
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
mipmaps/preserve_alpha_test_coverage=false
mipmaps/alpha_test_threshold=0.5
roughness/mode=0
roughness/src_normal=""
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
```

## File: `assets/shanghai/watercraft/crate_wooden-crate_body_normal.jpg.import`

```
[remap]

importer="texture"
type="CompressedTexture2D"
uid="uid://bm3855q01niok"
path.s3tc="res://.godot/imported/crate_wooden-crate_body_normal.jpg-43cc7d1c248ed3e77b2eaa2de32a209c.s3tc.ctex"
path.etc2="res://.godot/imported/crate_wooden-crate_body_normal.jpg-43cc7d1c248ed3e77b2eaa2de32a209c.etc2.ctex"
metadata={
"imported_formats": ["s3tc_bptc", "etc2_astc"],
"vram_texture": true
}
generator_parameters={
"md5": "6edafc029df256a7ca09f2de2b45154b"
}

[deps]

source_file="res://assets/shanghai/watercraft/crate_wooden-crate_body_normal.jpg"
dest_files=["res://.godot/imported/crate_wooden-crate_body_normal.jpg-43cc7d1c248ed3e77b2eaa2de32a209c.s3tc.ctex", "res://.godot/imported/crate_wooden-crate_body_normal.jpg-43cc7d1c248ed3e77b2eaa2de32a209c.etc2.ctex"]

[params]

compress/mode=2
compress/high_quality=false
compress/high_quality_mode=0
compress/lossy_quality=0.7
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=1
compress/channel_pack=0
mipmaps/generate=true
mipmaps/limit=-1
mipmaps/preserve_alpha_test_coverage=false
mipmaps/alpha_test_threshold=0.5
roughness/mode=1
roughness/src_normal="res://assets/shanghai/watercraft/crate_wooden-crate_body_normal.jpg"
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=0
```

## File: `export_presets.cfg`

```ini
[runnable_presets]

Android="Android"
Linux="Linux"

[preset.0]

name="Android"
platform="Android"
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path="../nguoique/stickman-brawl.apk"
patches=PackedStringArray()
patch_delta_encoding=false
patch_delta_compression_level_zstd=19
patch_delta_min_reduction=0.1
patch_delta_include_filters="*"
patch_delta_exclude_filters=""
encryption_include_filters=""
encryption_exclude_filters=""
seed=0
encrypt_pck=false
encrypt_directory=false
script_export_mode=2

[preset.0.options]

custom_template/debug=""
custom_template/release=""
gradle_build/use_gradle_build=false
gradle_build/gradle_build_directory=""
gradle_build/android_source_template=""
gradle_build/compress_native_libraries=false
gradle_build/minification=false
gradle_build/export_format=0
gradle_build/min_sdk=""
gradle_build/target_sdk=""
gradle_build/custom_theme_attributes={}
architectures/armeabi-v7a=false
architectures/arm64-v8a=true
architectures/x86=false
architectures/x86_64=false
version/code=1
version/name=""
package/unique_name="com.stickman.lanbrawl"
package/name=""
package/signed=true
package/app_category=2
package/retain_data_on_uninstall=false
package/exclude_from_recents=false
package/show_in_android_tv=false
package/show_in_app_library=true
package/show_as_launcher_app=false
launcher_icons/main_192x192=""
launcher_icons/adaptive_foreground_432x432=""
launcher_icons/adaptive_background_432x432=""
launcher_icons/adaptive_monochrome_432x432=""
graphics/opengl_debug=false
shader_baker/enabled=false
xr_features/xr_mode=0
gesture/swipe_to_dismiss=false
screen/immersive_mode=true
screen/edge_to_edge=false
screen/support_small=true
screen/support_normal=true
screen/support_large=true
screen/support_xlarge=true
screen/background_color=Color(0, 0, 0, 1)
splash_screen/disable_godot_boot_splash=false
splash_screen/icon=""
splash_screen/branding_image=""
splash_screen/background_color=Color(0, 0, 0, 1)
user_data_backup/allow=false
command_line/extra_args=""
permissions/custom_permissions=PackedStringArray()
permissions/access_checkin_properties=false
permissions/access_coarse_location=false
permissions/access_fine_location=false
permissions/access_location_extra_commands=false
permissions/access_media_location=false
permissions/access_mock_location=false
permissions/access_network_state=true
permissions/access_surface_flinger=false
permissions/access_wifi_state=true
permissions/account_manager=false
permissions/add_voicemail=false
permissions/authenticate_accounts=false
permissions/battery_stats=false
permissions/bind_accessibility_service=false
permissions/bind_appwidget=false
permissions/bind_device_admin=false
permissions/bind_input_method=false
permissions/bind_nfc_service=false
permissions/bind_notification_listener_service=false
permissions/bind_print_service=false
permissions/bind_remoteviews=false
permissions/bind_text_service=false
permissions/bind_vpn_service=false
permissions/bind_wallpaper=false
permissions/bluetooth=false
permissions/bluetooth_admin=false
permissions/bluetooth_privileged=false
permissions/brick=false
permissions/broadcast_package_removed=false
permissions/broadcast_sms=false
permissions/broadcast_sticky=false
permissions/broadcast_wap_push=false
permissions/call_phone=false
permissions/call_privileged=false
permissions/camera=false
permissions/capture_audio_output=false
permissions/capture_secure_video_output=false
permissions/capture_video_output=false
permissions/change_component_enabled_state=false
permissions/change_configuration=false
permissions/change_network_state=false
permissions/change_wifi_multicast_state=true
permissions/change_wifi_state=false
permissions/clear_app_cache=false
permissions/clear_app_user_data=false
permissions/control_location_updates=false
permissions/delete_cache_files=false
permissions/delete_packages=false
permissions/device_power=false
permissions/diagnostic=false
permissions/disable_keyguard=false
permissions/dump=false
permissions/expand_status_bar=false
permissions/factory_test=false
permissions/flashlight=false
permissions/force_back=false
permissions/get_accounts=false
permissions/get_package_size=false
permissions/get_tasks=false
permissions/get_top_activity_info=false
permissions/global_search=false
permissions/hardware_test=false
permissions/inject_events=false
permissions/install_location_provider=false
permissions/install_packages=false
permissions/install_shortcut=false
permissions/internal_system_window=false
permissions/internet=true
permissions/kill_background_processes=false
permissions/location_hardware=false
permissions/manage_accounts=false
permissions/manage_app_tokens=false
permissions/manage_documents=false
permissions/manage_external_storage=false
permissions/manage_media=false
permissions/master_clear=false
permissions/media_content_control=false
permissions/modify_audio_settings=false
permissions/modify_phone_state=false
permissions/mount_format_filesystems=false
permissions/mount_unmount_filesystems=false
permissions/nfc=false
permissions/persistent_activity=false
permissions/post_notifications=false
permissions/process_outgoing_calls=false
permissions/read_calendar=false
permissions/read_call_log=false
permissions/read_contacts=false
permissions/read_external_storage=false
permissions/read_frame_buffer=false
permissions/read_history_bookmarks=false
permissions/read_input_state=false
permissions/read_logs=false
permissions/read_media_audio=false
permissions/read_media_images=false
permissions/read_media_video=false
permissions/read_media_visual_user_selected=false
permissions/read_phone_state=false
permissions/read_profile=false
permissions/read_sms=false
permissions/read_social_stream=false
permissions/read_sync_settings=false
permissions/read_sync_stats=false
permissions/read_user_dictionary=false
permissions/reboot=false
permissions/receive_boot_completed=false
permissions/receive_mms=false
permissions/receive_sms=false
permissions/receive_wap_push=false
permissions/record_audio=true
permissions/reorder_tasks=false
permissions/restart_packages=false
permissions/send_respond_via_message=false
permissions/send_sms=false
permissions/set_activity_watcher=false
permissions/set_alarm=false
permissions/set_always_finish=false
permissions/set_animation_scale=false
permissions/set_debug_app=false
permissions/set_orientation=false
permissions/set_pointer_speed=false
permissions/set_preferred_applications=false
permissions/set_process_limit=false
permissions/set_time=false
permissions/set_time_zone=false
permissions/set_wallpaper=false
permissions/set_wallpaper_hints=false
permissions/signal_persistent_processes=false
permissions/status_bar=false
permissions/subscribed_feeds_read=false
permissions/subscribed_feeds_write=false
permissions/system_alert_window=false
permissions/transmit_ir=false
permissions/uninstall_shortcut=false
permissions/update_device_stats=false
permissions/use_credentials=false
permissions/use_sip=false
permissions/vibrate=false
permissions/wake_lock=false
permissions/write_apn_settings=false
permissions/write_calendar=false
permissions/write_call_log=false
permissions/write_contacts=false
permissions/write_external_storage=false
permissions/write_gservices=false
permissions/write_history_bookmarks=false
permissions/write_profile=false
permissions/write_secure_settings=false
permissions/write_settings=false
permissions/write_sms=false
permissions/write_social_stream=false
permissions/write_sync_settings=false
permissions/write_user_dictionary=false

[preset.1]

name="Linux"
platform="Linux"
dedicated_server=false
custom_features=""
export_filter="all_resources"
include_filter=""
exclude_filter=""
export_path="../nguoique/stickman-brawl.x86_64"
patches=PackedStringArray()
patch_delta_encoding=false
patch_delta_compression_level_zstd=19
patch_delta_min_reduction=0.1
patch_delta_include_filters="*"
patch_delta_exclude_filters=""
encryption_include_filters=""
encryption_exclude_filters=""
seed=0
encrypt_pck=false
encrypt_directory=false
script_export_mode=2

[preset.1.options]

custom_template/debug=""
custom_template/release=""
debug/export_console_wrapper=1
debug/export_debug_symbols=0
binary_format/embed_pck=false
texture_format/s3tc_bptc=true
texture_format/etc2_astc=false
shader_baker/enabled=false
binary_format/architecture="x86_64"
ssh_remote_deploy/enabled=false
ssh_remote_deploy/host="user@host_ip"
ssh_remote_deploy/port="22"
ssh_remote_deploy/extra_args_ssh=""
ssh_remote_deploy/extra_args_scp=""
ssh_remote_deploy/run_script="#!/usr/bin/env bash
export DISPLAY=:0
unzip -o -q \"{temp_dir}/{archive_name}\" -d \"{temp_dir}\"
\"{temp_dir}/{exe_name}\" {cmd_args}"
ssh_remote_deploy/cleanup_script="#!/usr/bin/env bash
pkill -x -f \"{temp_dir}/{exe_name} {cmd_args}\"
rm -rf \"{temp_dir}\""
```

## File: `icon.svg`

```xml
<svg xmlns="http://www.w3.org/2000/svg" width="128" height="128"><rect width="124" height="124" x="2" y="2" fill="#363d52" stroke="#212532" stroke-width="4" rx="14"/><g fill="#fff" transform="translate(12.322 12.322)scale(.101)"><path d="M105 673v33q407 354 814 0v-33z"/><path fill="#478cbf" d="m105 673 152 14q12 1 15 14l4 67 132 10 8-61q2-11 15-15h162q13 4 15 15l8 61 132-10 4-67q3-13 15-14l152-14V427q30-39 56-81-35-59-83-108-43 20-82 47-40-37-88-64 7-51 8-102-59-28-123-42-26 43-46 89-49-7-98 0-20-46-46-89-64 14-123 42 1 51 8 102-48 27-88 64-39-27-82-47-48 49-83 108 26 42 56 81zm0 33v39c0 276 813 276 814 0v-39l-134 12-5 69q-2 10-14 13l-162 11q-12 0-16-11l-10-65H446l-10 65q-4 11-16 11l-162-11q-12-3-14-13l-5-69z"/><path d="M483 600c0 34 58 34 58 0v-86c0-34-58-34-58 0z"/><circle cx="725" cy="526" r="90"/><circle cx="299" cy="526" r="90"/></g><g fill="#414042" transform="translate(12.322 12.322)scale(.101)"><circle cx="307" cy="532" r="60"/><circle cx="717" cy="532" r="60"/></g></svg>
```

## File: `icon.svg.import`

```
[remap]

importer="texture"
type="CompressedTexture2D"
uid="uid://ceincsb2q4g81"
path="res://.godot/imported/icon.svg-218a8f2b3041327d8a5756f3a245f83b.ctex"
metadata={
"vram_texture": false
}

[deps]

source_file="res://icon.svg"
dest_files=["res://.godot/imported/icon.svg-218a8f2b3041327d8a5756f3a245f83b.ctex"]

[params]

compress/mode=0
compress/high_quality=false
compress/high_quality_mode=0
compress/lossy_quality=0.7
compress/uastc_level=0
compress/rdo_quality_loss=0.0
compress/hdr_compression=1
compress/normal_map=0
compress/channel_pack=0
mipmaps/generate=false
mipmaps/limit=-1
mipmaps/preserve_alpha_test_coverage=false
mipmaps/alpha_test_threshold=0.5
roughness/mode=0
roughness/src_normal=""
process/channel_remap/red=0
process/channel_remap/green=1
process/channel_remap/blue=2
process/channel_remap/alpha=3
process/fix_alpha_border=true
process/premult_alpha=false
process/normal_map_invert_y=false
process/hdr_as_srgb=false
process/hdr_clamp_exposure=false
process/size_limit=0
detect_3d/compress_to=1
svg/scale=1.0
editor/scale_with_editor_scale=false
editor/convert_colors_with_editor_theme=false
```

## File: `project.godot`

```
; Engine configuration file.
; It's best edited using the editor UI and not directly,
; since the parameters that go here are not all obvious.
;
; Format:
;   [section] ; section goes between []
;   param=value ; assign values to parameters

config_version=5

[application]

config/name="stickman-3d-lan"
run/main_scene="uid://syx5sg6la8x4"
config/features=PackedStringArray("4.8", "Mobile")
config/icon="res://icon.svg"

[audio]

driver/enable_input=true

[display]

window/stretch/mode="canvas_items"
window/stretch/aspect="expand"

[physics]

3d/physics_engine="Jolt Physics"

[rendering]

rendering_device/driver.windows="d3d12"
renderer/rendering_method="gl_compatibility"
textures/vram_compression/import_etc2_astc=true
```

## File: `scenes/main.tscn`

```
[gd_scene format=3 uid="uid://syx5sg6la8x4"]

[ext_resource type="Script" uid="uid://bi52y7el73xq8" path="res://scripts/main.gd" id="1_o5qli"]

[sub_resource type="Environment" id="Environment_qnwvq"]

[sub_resource type="BoxMesh" id="BoxMesh_v0yyi"]

[sub_resource type="BoxShape3D" id="BoxShape3D_66twp"]
size = Vector3(20, 0.5, 20)

[node name="Main" type="Node3D" unique_id=826879594]
script = ExtResource("1_o5qli")

[node name="DirectionalLight3D" type="DirectionalLight3D" parent="." unique_id=682697880]
transform = Transform3D(1, 0, 0, 0, 0.70710677, 0.70710677, 0, -0.70710677, 0.70710677, 0, 0, 0)

[node name="WorldEnvironment" type="WorldEnvironment" parent="." unique_id=717493522]
environment = SubResource("Environment_qnwvq")

[node name="Floor" type="StaticBody3D" parent="." unique_id=1641147993]

[node name="MeshInstance3D" type="MeshInstance3D" parent="Floor" unique_id=1181081563]
transform = Transform3D(20, 0, 0, 0, 0.5, 0, 0, 0, 20, 0, 0, 0)
mesh = SubResource("BoxMesh_v0yyi")

[node name="CollisionShape3D" type="CollisionShape3D" parent="Floor" unique_id=681787092]
shape = SubResource("BoxShape3D_66twp")

[node name="Players" type="Node3D" parent="." unique_id=1264021121]

[node name="MultiplayerSpawner" type="MultiplayerSpawner" parent="." unique_id=283252725]
_spawnable_scenes = PackedStringArray("uid://tnxjf4i84stl")
spawn_path = NodePath("../Players")

[node name="MenuUI" type="CanvasLayer" parent="." unique_id=86215334]

[node name="VBoxContainer" type="VBoxContainer" parent="MenuUI" unique_id=158416691]
offset_right = 40.0
offset_bottom = 40.0

[node name="HostButton" type="Button" parent="MenuUI/VBoxContainer" unique_id=1851249344]
layout_mode = 2
text = "Host Game"

[node name="IPInput" type="LineEdit" parent="MenuUI/VBoxContainer" unique_id=917283694]
layout_mode = 2
text = "127.0.0.1"

[node name="JoinButton" type="Button" parent="MenuUI/VBoxContainer" unique_id=1134971210]
layout_mode = 2
text = "Join Game"
```

## File: `scenes/stickman.tscn`

```
[gd_scene format=3 uid="uid://tnxjf4i84stl"]

[ext_resource type="Script" uid="uid://cm47c5st4u51m" path="res://scripts/player.gd" id="1_u3e5g"]

[sub_resource type="CapsuleShape3D" id="CapsuleShape3D_66twp"]
radius = 0.35
height = 2.1

[sub_resource type="CapsuleMesh" id="CapsuleMesh_v0yyi"]
radius = 0.11
height = 0.85

[sub_resource type="SphereMesh" id="SphereMesh_v0yyi"]
radius = 0.22
height = 0.44

[sub_resource type="CapsuleMesh" id="CapsuleMesh_2vqfq"]
radius = 0.055
height = 0.36

[sub_resource type="CapsuleMesh" id="CapsuleMesh_5itpn"]
radius = 0.05
height = 0.36

[sub_resource type="CapsuleMesh" id="CapsuleMesh_ko0fd"]
radius = 0.065
height = 0.4

[sub_resource type="CapsuleMesh" id="CapsuleMesh_o01v7"]
radius = 0.06
height = 0.4

[sub_resource type="BoxShape3D" id="BoxShape3D_66twp"]
size = Vector3(1.5, 1.8, 2)

[node name="Stickman" type="CharacterBody3D" unique_id=1825716443]
script = ExtResource("1_u3e5g")

[node name="CollisionShape3D" type="CollisionShape3D" parent="." unique_id=1317571026]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.05000007, 0)
shape = SubResource("CapsuleShape3D_66twp")

[node name="Visuals" type="Node3D" parent="." unique_id=112717064]

[node name="Body" type="MeshInstance3D" parent="Visuals" unique_id=1124073697]
mesh = SubResource("CapsuleMesh_v0yyi")

[node name="HeadPivot" type="Node3D" parent="Visuals" unique_id=382161697]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.64, 0)

[node name="MeshInstance3D" type="MeshInstance3D" parent="Visuals/HeadPivot" unique_id=609483257]
mesh = SubResource("SphereMesh_v0yyi")

[node name="ArmRightPivot" type="Node3D" parent="Visuals" unique_id=86340832]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0.18, 0.325, 0)

[node name="MeshInstance3D" type="MeshInstance3D" parent="Visuals/ArmRightPivot" unique_id=1234418436]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.16, 0)
mesh = SubResource("CapsuleMesh_2vqfq")

[node name="ElbowRightPivot" type="Node3D" parent="Visuals/ArmRightPivot" unique_id=863556858]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.32, 0)

[node name="MeshInstance3D" type="MeshInstance3D" parent="Visuals/ArmRightPivot/ElbowRightPivot" unique_id=699962110]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.16, 0)
mesh = SubResource("CapsuleMesh_5itpn")

[node name="ArmLeftPivot" type="Node3D" parent="Visuals" unique_id=138543403]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, -0.18, 0.325, 0)

[node name="MeshInstance3D" type="MeshInstance3D" parent="Visuals/ArmLeftPivot" unique_id=606535816]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.16, 0)
mesh = SubResource("CapsuleMesh_2vqfq")

[node name="ElbowLeftPivot" type="Node3D" parent="Visuals/ArmLeftPivot" unique_id=1038372381]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.32, 0)

[node name="MeshInstance3D" type="MeshInstance3D" parent="Visuals/ArmLeftPivot/ElbowLeftPivot" unique_id=361420560]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.16, 0)
mesh = SubResource("CapsuleMesh_5itpn")

[node name="LegRightPivot" type="Node3D" parent="Visuals" unique_id=2111913590]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0.09, -0.35, 0)

[node name="MeshInstance3D" type="MeshInstance3D" parent="Visuals/LegRightPivot" unique_id=2062622920]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.22, 0)
mesh = SubResource("CapsuleMesh_ko0fd")

[node name="KneeRightPivot" type="Node3D" parent="Visuals/LegRightPivot" unique_id=649817732]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.41, 0)

[node name="MeshInstance3D" type="MeshInstance3D" parent="Visuals/LegRightPivot/KneeRightPivot" unique_id=101663969]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.18, 0)
mesh = SubResource("CapsuleMesh_o01v7")

[node name="LegLeftPivot" type="Node3D" parent="Visuals" unique_id=1808237502]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, -0.09, -0.35, 0)

[node name="MeshInstance3D" type="MeshInstance3D" parent="Visuals/LegLeftPivot" unique_id=999961679]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.22, 0)
mesh = SubResource("CapsuleMesh_ko0fd")

[node name="KneeLeftPivot" type="Node3D" parent="Visuals/LegLeftPivot" unique_id=1334316488]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.41, 0)

[node name="MeshInstance3D" type="MeshInstance3D" parent="Visuals/LegLeftPivot/KneeLeftPivot" unique_id=550502352]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, -0.18, 0)
mesh = SubResource("CapsuleMesh_o01v7")

[node name="Hitbox" type="Area3D" parent="." unique_id=1128479029]

[node name="CollisionShape3D" type="CollisionShape3D" parent="Hitbox" unique_id=285587129]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.1, -1.05)
shape = SubResource("BoxShape3D_66twp")

[node name="CameraPivot" type="Node3D" parent="." unique_id=531219834]

[node name="SpringArm3D" type="SpringArm3D" parent="CameraPivot" unique_id=2088903790]
spring_length = 4.0

[node name="Camera3D" type="Camera3D" parent="CameraPivot/SpringArm3D" unique_id=1171240794]

[node name="HPLabel" type="Label3D" parent="." unique_id=1937961163]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1.45, 0)
billboard = 1
```

## File: `scripts/file.md`

````markdown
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

````

## File: `scripts/main.gd`

```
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
var mic_btn: Button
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

func _ready() -> void:
	Engine.max_fps = 144
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)

	_setup_voice_buses()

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

func _setup_voice_buses() -> void:
	if AudioServer.get_bus_index("MutedSink") == -1:
		AudioServer.add_bus()
		var sink_idx := AudioServer.bus_count - 1
		AudioServer.set_bus_name(sink_idx, "MutedSink")
		AudioServer.set_bus_send(sink_idx, "Master")
		AudioServer.set_bus_mute(sink_idx, true)

	if AudioServer.get_bus_index("MicRecord") == -1:
		AudioServer.add_bus()
		var rec_idx := AudioServer.bus_count - 1
		AudioServer.set_bus_name(rec_idx, "MicRecord")
		AudioServer.set_bus_send(rec_idx, "MutedSink")
		AudioServer.set_bus_mute(rec_idx, false)
		AudioServer.add_bus_effect(rec_idx, AudioEffectCapture.new())

func _setup_menu_mobile() -> void:
	var vbox := $MenuUI/VBoxContainer as VBoxContainer
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.custom_minimum_size = Vector2(440, 0)
	vbox.offset_left = -220
	vbox.offset_top = -255
	vbox.offset_right = 220
	vbox.offset_bottom = 255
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

	var map_picker_box := VBoxContainer.new()
	map_picker_box.add_theme_constant_override("separation", 4)
	vbox.add_child(map_picker_box)
	vbox.move_child(map_picker_box, 2)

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
		if child is Control and child != color_picker_box and child != map_picker_box and child != name_input:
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
		fps_label.text = "FPS: %d" % Engine.get_frames_per_second()

	if selected_map_id == MapType.SHANGHAI and shanghai_map and shanghai_map.active:
		map_time += delta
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
		var my_p: Node3D = null
		if multiplayer.has_multiplayer_peer():
			my_p = players_node.get_node_or_null(str(multiplayer.get_unique_id())) as Node3D
		var focus := my_p.global_position if my_p else Vector3.ZERO
		shanghai_map.step_physics(focus, delta, map_time, my_p)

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

	touch_hud.blocked_controls.assign([score_panel, invite_panel, win_panel, mic_btn])

func _on_toggle_mic() -> void:
	if not ProjectSettings.get_setting("audio/driver/enable_input", false):
		print("LỖI MIC: Chưa bật audio/driver/enable_input trong Project Settings!")
	if OS.has_feature("android") and not mic_enabled:
		if not OS.get_granted_permissions().has("android.permission.RECORD_AUDIO"):
			OS.request_permission("android.permission.RECORD_AUDIO")
	mic_enabled = not mic_enabled
	_refresh_mic_button()
	if multiplayer.has_multiplayer_peer():
		var my_p := players_node.get_node_or_null(str(multiplayer.get_unique_id()))
		if my_p and my_p.has_method("set_mic_enabled"):
			my_p.set_mic_enabled(mic_enabled)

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

func _return_to_menu(msg: String = "") -> void:
	mic_enabled = false
	_refresh_mic_button()
	mic_btn.visible = false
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
	nicknames[1] = my_nick if my_nick != "" else _get_color_name_by_idx(selected_color_idx)

	if menu_status_label:
		menu_status_label.visible = false
	menu_ui.hide()
	score_panel.visible = true
	mic_btn.visible = true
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
	register_player_info.rpc_id(1, name_input.text.strip_edges(), selected_color_idx)
	if menu_status_label:
		menu_status_label.visible = false
	menu_ui.hide()
	score_panel.visible = true
	mic_btn.visible = true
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
func register_player_info(nick: String, col_idx: int) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender == 0:
		sender = 1
	var clean := nick.strip_edges()
	player_colors[sender] = col_idx
	nicknames[sender] = clean if clean != "" else _get_color_name_by_idx(col_idx)
	if sender != 1:
		_sync_map_config.rpc_id(sender, selected_map_id, map_seed, map_time)
	_sync_all_meta.rpc(nicknames, teams, scores, player_colors)

	var spawned_p := players_node.get_node_or_null(str(sender))
	if spawned_p and spawned_p.has_method("set_player_color_idx"):
		spawned_p.set_player_color_idx.rpc(col_idx)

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
		_sync_all_meta.rpc(nicknames, teams, scores, player_colors)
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

## File: `scripts/main.gd.txt`

```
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
var mic_btn: Button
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

func _ready() -> void:
	Engine.max_fps = 144
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)

	_setup_voice_buses()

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

func _setup_voice_buses() -> void:
	# Bus MutedSink bị tắt tiếng để không tự nghe tiếng vọng của chính mình,
	# nhưng Bus MicRecord không mute nên AudioEffectCapture vẫn thu được âm thanh đầy đủ!
	if AudioServer.get_bus_index("MutedSink") == -1:
		AudioServer.add_bus()
		var sink_idx := AudioServer.bus_count - 1
		AudioServer.set_bus_name(sink_idx, "MutedSink")
		AudioServer.set_bus_send(sink_idx, "Master")
		AudioServer.set_bus_mute(sink_idx, true)

	if AudioServer.get_bus_index("MicRecord") == -1:
		AudioServer.add_bus()
		var rec_idx := AudioServer.bus_count - 1
		AudioServer.set_bus_name(rec_idx, "MicRecord")
		AudioServer.set_bus_send(rec_idx, "MutedSink")
		AudioServer.set_bus_mute(rec_idx, false)
		AudioServer.add_bus_effect(rec_idx, AudioEffectCapture.new())

func _setup_menu_mobile() -> void:
	var vbox := $MenuUI/VBoxContainer as VBoxContainer
	vbox.set_anchors_preset(Control.PRESET_CENTER)
	vbox.custom_minimum_size = Vector2(440, 0)
	vbox.offset_left = -220
	vbox.offset_top = -255
	vbox.offset_right = 220
	vbox.offset_bottom = 255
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

	var map_picker_box := VBoxContainer.new()
	map_picker_box.add_theme_constant_override("separation", 4)
	vbox.add_child(map_picker_box)
	vbox.move_child(map_picker_box, 2)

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
		if child is Control and child != color_picker_box and child != map_picker_box and child != name_input:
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
		fps_label.text = "FPS: %d" % Engine.get_frames_per_second()

	if selected_map_id == MapType.SHANGHAI and shanghai_map and shanghai_map.active:
		map_time += delta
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
		var my_p: Node3D = null
		if multiplayer.has_multiplayer_peer():
			my_p = players_node.get_node_or_null(str(multiplayer.get_unique_id())) as Node3D
		var focus := my_p.global_position if my_p else Vector3.ZERO
		shanghai_map.step_physics(focus, delta, map_time, my_p)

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

	touch_hud.blocked_controls.assign([score_panel, invite_panel, win_panel, mic_btn])

func _on_toggle_mic() -> void:
	if not ProjectSettings.get_setting("audio/driver/enable_input", false):
		if menu_status_label:
			print("LỖI MIC: Chưa bật audio/driver/enable_input trong Project Settings!")
	if OS.has_feature("android") and not mic_enabled:
		if not OS.get_granted_permissions().has("android.permission.RECORD_AUDIO"):
			OS.request_permission("android.permission.RECORD_AUDIO")
	mic_enabled = not mic_enabled
	_refresh_mic_button()
	if multiplayer.has_multiplayer_peer():
		var my_p := players_node.get_node_or_null(str(multiplayer.get_unique_id()))
		if my_p and my_p.has_method("set_mic_enabled"):
			my_p.set_mic_enabled(mic_enabled)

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

func _return_to_menu(msg: String = "") -> void:
	mic_enabled = false
	_refresh_mic_button()
	mic_btn.visible = false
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
	nicknames[1] = my_nick if my_nick != "" else _get_color_name_by_idx(selected_color_idx)

	if menu_status_label:
		menu_status_label.visible = false
	menu_ui.hide()
	score_panel.visible = true
	mic_btn.visible = true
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
	register_player_info.rpc_id(1, name_input.text.strip_edges(), selected_color_idx)
	if menu_status_label:
		menu_status_label.visible = false
	menu_ui.hide()
	score_panel.visible = true
	mic_btn.visible = true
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
func register_player_info(nick: String, col_idx: int) -> void:
	if not multiplayer.is_server():
		return
	var sender := multiplayer.get_remote_sender_id()
	if sender == 0:
		sender = 1
	var clean := nick.strip_edges()
	player_colors[sender] = col_idx
	nicknames[sender] = clean if clean != "" else _get_color_name_by_idx(col_idx)
	if sender != 1:
		_sync_map_config.rpc_id(sender, selected_map_id, map_seed, map_time)
	_sync_all_meta.rpc(nicknames, teams, scores, player_colors)

	var spawned_p := players_node.get_node_or_null(str(sender))
	if spawned_p and spawned_p.has_method("set_player_color_idx"):
		spawned_p.set_player_color_idx.rpc(col_idx)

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
		_sync_all_meta.rpc(nicknames, teams, scores, player_colors)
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

## File: `scripts/main.gd.uid`

```
uid://bi52y7el73xq8
```

## File: `scripts/map_shanghai.gd`

```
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

var chunks_root: Node3D
var trams_root: Node3D
var loop_tracks_root: Node3D
var water_plane: MeshInstance3D
var skyline_ring: Node3D

var loaded_chunks: Dictionary = {}
var chunk_boats: Array[Dictionary] = []
var loop_train_cars: Array[Dictionary] = []
var loop_track_nodes: Array[Node3D] = []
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
	pm.size = Vector2(120.0, 120.0)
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

func _hash2i(cx: int, cz: int) -> int:
	var h := (cx * 374761393 + cz * 668265263 + map_seed * 1442695041)
	h = (h ^ (h >> 13)) * 1274126177
	return absi(h ^ (h >> 16))

func _get_chunk_type(cx: int, cz: int) -> int:
	if cx == 0 and cz == 0:
		return ChunkType.PLAZA
	if absi(cx) == 1 and (cz == 0 or cz == 3):
		return ChunkType.LOOP_CORNER
	if absi(cx) == 1 and (cz == 1 or cz == 2):
		return ChunkType.LOOP_STRAIGHT_NS
	if cx == 0 and cz == 3:
		return ChunkType.WAIBAIDU_BRIDGE

	var h := _hash2i(cx, cz)
	if absi(cz) % 3 == 0:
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
		car.sync_to_physics = true

		var glb := _instantiate_glb_fit(spec["files"], spec["target"], FitMode.STRETCH, false)
		var fsize: Vector3 = spec["fallback"]
		if glb["ok"]:
			fsize = glb["size"]
			car.add_child(glb["node"] as Node3D)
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
		loop_train_cars.append({
			"node": car,
			"s_offset": s_center,
			"half_len": fsize.z * 0.5,
			"half_w": fsize.x * 0.5
		})

func force_update_at(world_pos: Vector3) -> void:
	if not active:
		return
	cur_center_cx = 999999
	update_visuals(world_pos, 0.0)

func update_visuals(focus_pos: Vector3, _map_time: float) -> void:
	if not active:
		return

	water_plane.global_position = Vector3(focus_pos.x, -0.35, focus_pos.z)
	skyline_ring.global_position = Vector3(focus_pos.x, 0.0, focus_pos.z)

	var ccx := roundi(focus_pos.x / CHUNK_SIZE)
	var ccz := roundi(focus_pos.z / CHUNK_SIZE)
	if ccx != cur_center_cx or ccz != cur_center_cz:
		cur_center_cx = ccx
		cur_center_cz = ccz
		_sync_active_chunks(ccx, ccz)

	# Ẩn các khúc ray ngoài màn sương (46m) để giữ vững 60 FPS Android
	for tr in loop_track_nodes:
		if is_instance_valid(tr):
			var d_sq := Vector2(tr.position.x - focus_pos.x, tr.position.z - focus_pos.z).length_squared()
			tr.visible = (d_sq < 46.0 * 46.0)

func step_physics(focus_pos: Vector3, delta: float, map_time: float, local_player: Node3D) -> void:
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

	for tc in loop_train_cars:
		var car := tc["node"] as AnimatableBody3D
		if not is_instance_valid(car):
			continue
		var s_car := s_head + float(tc["s_offset"])
		var sample := _sample_loop(s_car)
		var pos: Vector3 = sample["pos"]
		var dir: Vector3 = sample["dir"]

		car.global_position = Vector3(pos.x, 0.34, pos.z)
		car.rotation.y = atan2(dir.x, dir.z)

		var d_sq := Vector2(pos.x - focus_pos.x, pos.z - focus_pos.z).length_squared()
		car.visible = (d_sq < 48.0 * 48.0)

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

func _sync_active_chunks(ccx: int, ccz: int) -> void:
	var wanted: Dictionary = {}
	for dx in range(-1, 2):
		for dz in range(-1, 2):
			var cx := ccx + dx
			var cz := ccz + dz
			wanted["%d_%d" % [cx, cz]] = Vector2i(cx, cz)

	for key in loaded_chunks.keys():
		if not wanted.has(key):
			var old: Variant = loaded_chunks[key]
			if is_instance_valid(old):
				(old as Node3D).queue_free()
			loaded_chunks.erase(key)
			for i in range(chunk_boats.size() - 1, -1, -1):
				if str(chunk_boats[i].get("key", "")) == str(key):
					chunk_boats.remove_at(i)

	for key in wanted.keys():
		if not loaded_chunks.has(key):
			var c: Vector2i = wanted[key]
			var chunk_node := _build_chunk(c.x, c.y, key)
			chunks_root.add_child(chunk_node)
			loaded_chunks[key] = chunk_node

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

func _instantiate_glb_fit(filenames: Array, target_size: Vector3, fit_mode: int = FitMode.UNIFORM, align_long_to_x: bool = false) -> Dictionary:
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
		holder.rotation.y = PI * 0.5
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
	var ctype := _get_chunk_type(cx, cz)
	var h := _hash2i(cx, cz)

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
			var out_x := 15.0 if cx > 0 else -15.0
			var out_z := -15.0 if cz == 0 else 15.0
			_add_corner_building(root, Vector3(out_x, 0.0, out_z), Vector3(10.5, 8.5, 10.5), mat_building_tan if cx < 0 else mat_building_dark, (cz == 3), cx + cz)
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
			var along_z := false if (cx == 0 and cz == 3) else (h % 2 == 0)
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
```

## File: `scripts/map_shanghai.gd.uid`

```
uid://djh1pmw0vva5d
```

## File: `scripts/player.gd`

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

var shadow_ground_y: float = 0.25
var shadow_has_ground: bool = true
var shadow_ray_timer: float = 0.0
var last_platform_vel: Vector3 = Vector3.ZERO
var air_carry_vel: Vector3 = Vector3.ZERO

var mic_enabled: bool = false
var mic_player: AudioStreamPlayer
var mic_capture: AudioEffectCapture
var voice_3d: AudioStreamPlayer3D
var speaking_timer: float = 0.0
var mic_retry_timer: float = 0.0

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
	if main_node and main_node.player_colors.has(name.to_int()):
		set_player_color_idx(int(main_node.player_colors[name.to_int()]))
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
	q.collision_mask = 1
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
	if on_floor and not was_on_floor:
		if air_carry_vel.length_squared() > 0.01:
			velocity.x -= air_carry_vel.x
			velocity.z -= air_carry_vel.z
			air_carry_vel = Vector3.ZERO
		_play_land_squash.rpc()
	elif was_on_floor and not on_floor and velocity.y <= 0.0 and last_platform_vel.length_squared() > 0.25:
		air_carry_vel = last_platform_vel
		velocity.x += air_carry_vel.x
		velocity.z += air_carry_vel.z
	was_on_floor = on_floor

	if on_floor:
		var pv := get_platform_velocity()
		pv.y = 0.0
		last_platform_vel = pv if pv.length_squared() > 0.25 else Vector3.ZERO
		air_carry_vel = Vector3.ZERO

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
		var is_first_jump := on_floor
		jumps_left -= 1
		velocity.y = jump_velocity if is_first_jump else jump_velocity * 0.92
		if is_first_jump and last_platform_vel.length_squared() > 0.25:
			air_carry_vel = last_platform_vel
			velocity.x += air_carry_vel.x
			velocity.z += air_carry_vel.z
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
		var carry := Vector3.ZERO if on_floor else air_carry_vel
		var accel := (11.0 if direction else 7.5) if on_floor else (8.0 if carry.length_squared() > 0.25 else (6.0 if direction else 3.5))
		var target_vx := direction.x * cur_speed + carry.x
		var target_vz := direction.z * cur_speed + carry.z
		velocity.x = move_toward(velocity.x, target_vx, cur_speed * accel * delta)
		velocity.z = move_toward(velocity.z, target_vz, cur_speed * accel * delta)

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

func apply_vehicle_knockback(push_vel: Vector3) -> void:
	if not is_multiplayer_authority():
		return
	air_carry_vel = Vector3.ZERO
	last_platform_vel = Vector3.ZERO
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

func _build_voice_chat() -> void:
	if is_multiplayer_authority():
		var bus_idx := AudioServer.get_bus_index("MicRecord")
		if bus_idx != -1:
			mic_capture = AudioServer.get_bus_effect(bus_idx, 0) as AudioEffectCapture
			mic_player = AudioStreamPlayer.new()
			mic_player.stream = AudioStreamMicrophone.new()
			mic_player.bus = "MicRecord"
			add_child(mic_player)
	else:
		voice_3d = AudioStreamPlayer3D.new()
		var gen := AudioStreamGenerator.new()
		gen.mix_rate = float(AudioServer.get_mix_rate()) / 4.0
		gen.buffer_length = 0.25
		voice_3d.stream = gen
		voice_3d.unit_size = 8.0
		voice_3d.max_distance = 32.0
		voice_3d.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		voice_3d.volume_db = 4.0
		add_child(voice_3d)
		voice_3d.play()

func set_mic_enabled(enabled: bool) -> void:
	mic_enabled = enabled
	if not is_multiplayer_authority():
		return
	if mic_capture:
		mic_capture.clear_buffer()
	if mic_player:
		if mic_enabled and not mic_player.playing:
			mic_player.play()
		elif not mic_enabled and mic_player.playing:
			mic_player.stop()

func _step_voice_chat(delta: float) -> void:
	if not is_multiplayer_authority() or not mic_enabled or not mic_capture:
		return
	if mic_player and not mic_player.playing:
		mic_retry_timer -= delta
		if mic_retry_timer <= 0.0:
			mic_retry_timer = 0.4
			mic_player.play()
		return
	var avail := mic_capture.get_frames_available()
	if avail < 480:
		return
	var take := mini(avail, 4800)
	var raw: PackedVector2Array = mic_capture.get_buffer(take)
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
	if rms < 0.006:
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
```

## File: `scripts/player.gd.uid`

```
uid://cm47c5st4u51m
```

## File: `scripts/player.txt`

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

var shadow_ground_y: float = 0.25
var shadow_has_ground: bool = true
var last_platform_vel: Vector3 = Vector3.ZERO
var air_carry_vel: Vector3 = Vector3.ZERO

var mic_enabled: bool = false
var mic_player: AudioStreamPlayer
var mic_capture: AudioEffectCapture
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
	if main_node and main_node.player_colors.has(name.to_int()):
		set_player_color_idx(int(main_node.player_colors[name.to_int()]))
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
		if speaking_timer > 0.0:
			speaking_timer -= delta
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

func _physics_process(delta: float) -> void:
	var is_shanghai: bool = main_node != null and main_node.has_method("is_shanghai_map") and main_node.is_shanghai_map()
	if is_shanghai:
		var space := get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(global_position, global_position + Vector3(0.0, -8.0, 0.0))
		q.exclude = [get_rid()]
		q.collision_mask = 1
		var res := space.intersect_ray(q)
		if not res.is_empty() and float(res["position"].y) > -0.1:
			shadow_has_ground = true
			shadow_ground_y = float(res["position"].y)
		else:
			shadow_has_ground = false
	else:
		shadow_has_ground = global_position.y > 0.0
		shadow_ground_y = 0.25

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
	if on_floor and not was_on_floor:
		if air_carry_vel.length_squared() > 0.01:
			velocity.x -= air_carry_vel.x
			velocity.z -= air_carry_vel.z
			air_carry_vel = Vector3.ZERO
		_play_land_squash.rpc()
	elif was_on_floor and not on_floor and velocity.y <= 0.0 and last_platform_vel.length_squared() > 0.25:
		air_carry_vel = last_platform_vel
		velocity.x += air_carry_vel.x
		velocity.z += air_carry_vel.z
	was_on_floor = on_floor

	if on_floor:
		var pv := get_platform_velocity()
		pv.y = 0.0
		last_platform_vel = pv if pv.length_squared() > 0.25 else Vector3.ZERO
		air_carry_vel = Vector3.ZERO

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
		if last_platform_vel.length_squared() > 0.25:
			air_carry_vel = last_platform_vel
			velocity.x += air_carry_vel.x
			velocity.z += air_carry_vel.z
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
		var carry := Vector3.ZERO if on_floor else air_carry_vel
		var accel := (11.0 if direction else 7.5) if on_floor else (8.0 if carry.length_squared() > 0.25 else (6.0 if direction else 3.5))
		var target_vx := direction.x * cur_speed + carry.x
		var target_vz := direction.z * cur_speed + carry.z
		velocity.x = move_toward(velocity.x, target_vx, cur_speed * accel * delta)
		velocity.z = move_toward(velocity.z, target_vz, cur_speed * accel * delta)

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

func apply_vehicle_knockback(push_vel: Vector3) -> void:
	if not is_multiplayer_authority():
		return
	air_carry_vel = Vector3.ZERO
	last_platform_vel = Vector3.ZERO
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
			_die_and_respawn()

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
	air_carry_vel = Vector3.ZERO
	velocity += push_dir * 8.0 + Vector3.UP * lift
	_play_hit_wobble.rpc()

	if is_crit:
		_show_status.rpc("CRIT!")

	if hp <= 0:
		_die_and_respawn()

func take_damage_parry_bounce(bounce_dir: Vector3, recoil_dmg: int, blocker_id: int = 0) -> void:
	_on_parried.rpc_id(get_multiplayer_authority(), bounce_dir, recoil_dmg, blocker_id)

func _build_voice_chat() -> void:
	if is_multiplayer_authority():
		var bus_idx := AudioServer.get_bus_index("MicRecord")
		if bus_idx != -1:
			mic_capture = AudioServer.get_bus_effect(bus_idx, 0) as AudioEffectCapture
			mic_player = AudioStreamPlayer.new()
			mic_player.stream = AudioStreamMicrophone.new()
			mic_player.bus = "MicRecord"
			add_child(mic_player)
			voice_3d.play()
	else:
		voice_3d = AudioStreamPlayer3D.new()
		var gen := AudioStreamGenerator.new()
		gen.mix_rate = float(AudioServer.get_mix_rate()) / 4.0
		gen.buffer_length = 0.25
		voice_3d.stream = gen
		voice_3d.unit_size = 8.0
		voice_3d.max_distance = 32.0
		voice_3d.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE
		voice_3d.volume_db = 4.0
		add_child(voice_3d)

func set_mic_enabled(enabled: bool) -> void:
	mic_enabled = enabled
	if not is_multiplayer_authority():
		return
	if mic_capture:
		mic_capture.clear_buffer()
	if mic_player:
		if mic_enabled and not mic_player.playing:
			mic_player.play()
		elif not mic_enabled and mic_player.playing:
			mic_player.stop()

var mic_retry_timer: float = 0.0

func _step_voice_chat(delta: float) -> void:
	if not is_multiplayer_authority() or not mic_enabled or not mic_capture:
		return
	if mic_player and not mic_player.playing:
		mic_retry_timer -= delta
		if mic_retry_timer <= 0.0:
			mic_retry_timer = 0.4
			mic_player.play()
		return
	var avail := mic_capture.get_frames_available()
	if avail < 480:
		return
	var take := mini(avail, 4800)
	var raw: PackedVector2Array = mic_capture.get_buffer(take)
	var ds_count := raw.size() / 4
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
	if rms < 0.006:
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
	var n := pcm.size() / 2
	if n <= 0:
		return
	var frames := PackedVector2Array()
	frames.resize(n)
	for i in range(n):
		var v := float(pcm.decode_s16(i * 2)) / 32767.0
		frames[i] = Vector2(v, v)
	pb.push_buffer(frames)
	speaking_timer = 0.25
```

## File: `scripts/touch_hud.gd`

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

## File: `scripts/touch_hud.gd.uid`

```
uid://b5t35j5g5tckt
```

