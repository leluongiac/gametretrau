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
