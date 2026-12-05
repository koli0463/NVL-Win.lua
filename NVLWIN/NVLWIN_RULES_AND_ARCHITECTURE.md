# NVLWIN — Toàn Bộ Quy Tắc, Kiến Trúc & Cẩm Nang Kỹ Thuật Dự Án

> **Nguồn tổng hợp đầy đủ 100%** từ hệ thống tài liệu & rules của `Project-vibecod`:
> - `.agents/rules/constitution.md` & `constitution2.md`
> - `.agents/rules/mandatory.md` & `nvl_overview.md`
> - `.agents/skills/luau-expert`, `luau-runtime-api`, `regression-investigation`, `roblox-api-types`
> - `CLAUDE.md` & `POTASSIUM_API_AND_MCP_GUIDE.md`
> - Cấu trúc thực tế của `NVLWIN/NVL-Win.lua` & `NVLWIN/NVL.lua`

---

## Mục lục
1. [Tư duy Cốt lõi & Kỷ luật Hành động](#1-tư-duy-cốt-lõi--kỷ-luật-hành-động)
2. [Quy tắc Bảo vệ File, Backup & Anti-Waste](#2-quy-tắc-bảo-vệ-file-backup--anti-waste)
3. [Quy tắc Giao tiếp, Intent & Quản lý Task](#3-quy-tắc-giao-tiếp-intent--quản-lý-task)
4. [Quy tắc UI & Định danh Dự án (Neverlose / Memory UI)](#4-quy-tắc-ui--định-danh-dự-án-neverlose--memory-ui)
5. [Quy tắc Reverse-Engineering, Integration & Panel Isolation](#5-quy-tắc-reverse-engineering-integration--panel-isolation)
6. [Chuẩn Luau, Memory Management & Zero FPS Impact](#6-chuẩn-luau-memory-management--zero-fps-impact)
7. [Kiến thức Sống còn về Character Rig, Tool Grip & Animation Priority](#7-kiến-thức-sống-còn-về-character-rig-tool-grip--animation-priority)
8. [Da Hood & Macro Mechanics](#8-da-hood--macro-mechanics)
9. [Kiến trúc Chi tiết `NVLWIN` (`NVL-Win.lua` & `NVL.lua`)](#9-kiến-trúc-chi-tiết-nvlwin-nvl-winlua--nvllua)
10. [Hệ thống API Potassium Executor & Giao thức Kiểm chứng MCP](#10-hệ-thống-api-potassium-executor--giao-thức-kiểm-chứng-mcp)
11. [Quy trình Điều tra Lỗi & Regression Investigation](#11-quy-trình-điều-tra-lỗi--regression-investigation)
12. [Checklist Bắt buộc Trước & Sau Khi Code](#12-checklist-bắt-buộc-trước--sau-khi-code)

---

## 1. Tư duy Cốt lõi & Kỷ luật Hành động

- **TL;DR**: **DỪNG LẠI → ĐỌC → HIỂU → KIỂM CHỨNG WORKSPACE → RỒI MỚI LÀM.**
- **Compaction summary không phải ground truth**: Luôn kiểm tra file thực tế trên ổ đĩa trước khi tin vào tóm tắt cũ hoặc trí nhớ. Nếu một file đã bị user xóa, tuyệt đối không tạo lại.
- **Tư duy tối ưu (Ít code nhất nhưng hiệu quả nhất)**:
  - **Config > File mới**: Nếu khác biệt chỉ nằm ở flag/setting → dùng file `.cfg` (như `Silentmode.cfg`), cấm nhân bản cả file `.lua` hàng chục nghìn dòng.
  - **Sửa file gốc > Copy file**: Cần đổi logic thì sửa trực tiếp vào file đích, không duplicate.
  - **Đề xuất trước khi làm**: Nếu thấy hướng khác gọn hơn/an toàn hơn đáng kể, đề xuất ngắn gọn cho user quyết định.
- **Tiết kiệm Token & Ngân sách Điều tra (Anti-Loop)**:
  - Không đọc lặp lại cùng một file/console/screenshot khi không có dữ liệu mới.
  - Không tạo scratch script nếu thao tác inline đơn giản làm được.
  - Sau 2 lần thử cùng một hướng không thành công → đổi hướng hoặc báo blocker rõ ràng.
  - Không refactor lan man sang các phần không liên quan sau khi đã đạt mục tiêu.

---

## 2. Quy tắc Bảo vệ File, Backup & Anti-Waste

1. **Không tự ý tạo file `.lua` mới**: Chỉ tạo file mới khi user nói rõ ràng ("tạo file mới" / "create new file").
2. **Bảo vệ tuyệt đối các file Backup / Reference**:
   - Trong workspace `Project-vibecod` gốc: file đích duy nhất được phép sửa theo `mandatory.md` là `uisimbl/NVL.lua`; các file như `NVL.lua` (root), `NVLbackup.lua`, `scripts/` là bản backup gốc chứa method chuẩn của user → **cấm tự ý sync/ghi đè**.
   - Trong workspace `NVLWIN`: file đích đang phát triển là `NVLWIN/NVL-Win.lua`; `NVLWIN/NVL.lua` là nguồn reference/gốc để đối chiếu và port logic → **không tự ý ghi đè/phá `NVLWIN/NVL.lua`** trừ khi user yêu cầu trực tiếp.
3. **Không đụng vào code đang chạy ổn định**:
   - Tính năng nào đã fix xong / đang chạy ngon (súng, kẹt đạn, delay, intro...) → **cấm tự ý mở ra "tiện tay sửa lại"** làm phát sinh regression.
4. **Cấm tự ý bịa dữ liệu / Hardcode ID**:
   - Với các tính năng cho phép người dùng tự nạp dữ liệu (Macro, Custom Emote, Custom ID, Wardrobe Custom): bảng lưu mặc định ban đầu phải **để trống `{}`** (hoặc load từ file JSON của user), cấm tự bịa Animation ID / Emote ID rồi hardcode vào source khi user không yêu cầu.
5. **Cấm can thiệp Metamethod / Anti-Cheat ngoài yêu cầu**:
   - Tuyệt đối không tự ý chèn hook `__namecall`, `__index`, `__newindex` nếu user không yêu cầu cụ thể, vì dễ xung đột anti-cheat (như Da Hood) gây kick/ban.
6. **Không phá Splash Intro**:
   - Với `NVL.lua`, luôn bảo toàn `play_splash_intro` (112 frames, `frame_assets` pre-cache, debounce `0.6s` chống click nhầm lúc mới execute).

---

## 3. Quy tắc Giao tiếp, Intent & Quản lý Task

1. **Lắng nghe trước, không chạy tool máy móc**:
   - Khi user đang trò chuyện, giải thích, thắc mắc, phản hồi cảm xúc hoặc hỏi ý kiến → **tuyệt đối không tự tiện chạy tool ngầm** (grep, edit, execute). Dừng lại, đọc hiểu và trả lời trực diện bằng lời nói.
   - Chỉ chạy tool chỉnh sửa/thực thi khi có yêu cầu kỹ thuật rõ ràng.
2. **Hiểu bản chất yêu cầu (Intent over literal text)**:
   - Xem hội thoại là dòng chảy liên tục; nhận diện khi user tự sửa lời (lấy ý định làm rõ cuối cùng).
   - Một chi tiết kỹ thuật user nhắc tới làm bối cảnh **không đồng nghĩa** với việc bắt agent sửa nó.
3. **Mã số hóa & Thứ tự Task**:
   - Khi làm chuỗi nhiều task, gắn mã rõ ràng (vd `[T-41]`, `[T-42]`), làm tuần tự từng task xong rồi mới sang task kế tiếp, không nhảy cóc, không gộp ẩu.
4. **Giữ sự trung thực & Phân biệt mức độ chắc chắn**:
   - Phân biệt rõ: **Verified** (đã chạy/đọc chứng minh), **Likely**, **Hypothesis**, **Unknown**, **Not Tested**.
   - Chỉ hỏi tối đa 1 câu ngắn gọn khi thực sự thiếu thông tin trọng yếu mà không thể tự đọc từ file/workspace.

---

## 4. Quy tắc UI & Định danh Dự án (Neverlose / Memory UI)

1. **Bản sắc dự án là bất khả xâm phạm**:
   - Tên dự án: **Memory** (Neverlose / Memory UI).
   - Logo chính: **Crown Logo** màu tím phát sáng (`sidebar_crown_logo.png`).
   - Watermark: `NEVERLOSE | SERVER | FPS | PING | TIME`.
   - Màu Accent chuẩn: Lavender Purple `#ba91fc` (`Color3.fromRGB(186, 145, 252)`).
   - Ảnh tham khảo / mockup chỉ dùng để học layout và ergonomics — **cấm** đổi tên dự án, logo hay watermark theo tên trong ảnh mockup (Leywin, Pandora, v.v.).
2. **Tabs & TopBar Sub-Tabs đầy đủ**:
   - Tái hiện đầy đủ hệ thống Tab và TopBar Sub-Tabs (`Thread`, `Enemy`, `Other`, `Team`, `Self`, ...) với pill buttons lọc card tức thì.
   - **Zero Tab Overlap**: Khi chuyển tab/sub-tab, canvas cũ **bắt buộc** phải ẩn (`Visible = false`) trước hoặc đồng bộ với hiệu ứng trượt vào của canvas mới, không bao giờ để 2 tab hiển thị đè chữ lên nhau.
3. **Tên Game / Place động dưới Logo**:
   - Lấy động qua `MarketplaceService:GetProductInfo(game.PlaceId).Name` (fallback `game.Name`), không hiển thị chữ `"Roblox"` tĩnh.
4. **Spectators List chuyên nghiệp**:
   - Theo dõi người chơi thật qua `Players`, hiển thị ảnh đại diện tròn (`rbxthumb://type=AvatarHeadShot&id=...`), `DisplayName`, `@Username`, tag chế độ (`[1st Person]`, `[3rd Person]`, `[Watching]`), và hiển thị `"No spectators"` khi trống.
5. **Nút bánh răng (⚙) Sub-Settings**:
   - Bấm chính icon ⚙ để toggle mở/đóng popup cài đặt con (hoặc click ra ngoài). **CẤM** đặt nút `X` đóng ở header của sub-settings modal.

---

## 5. Quy tắc Reverse-Engineering, Integration & Panel Isolation

### A. Tuyệt đối không tự chế lại Resource gốc
- Khi reverse-engineer hoặc port UI/module từ game hoặc cộng đồng (Viperdune ColorPicker `121183485123754`, Catalog Avatar Creator, v.v.):
  - **BẮT BUỘC giữ 100% nguyên bản**: cấu trúc GUI, icon asset, math handler (Circle, Square, Triangle), HSV/RGB sliders, palette.
  - **CẤM** tự vẽ lại icon, đổi font tùy tiện hoặc sửa layout làm vỡ thiết kế gốc.
  - **Cô lập sự kiện kéo (Drag Isolation)**: Event kéo chọn màu/slider/3D orbit phải bắt trên canvas/viewport con, tuyệt đối không làm trôi cửa sổ chính.

### B. Chuẩn Catalog Avatar Creator 2-Tier Inspector
1. **Tier 1 — Player Profile Menu (`NVL_CatalogPlayerMenuPanel`, 360×300)**:
   - Kích hoạt khi click trúng player trong game (lúc bật toggle `Click player to inspect outfit` / `Click to view player`).
   - Theme olive/xanh đặc trưng, Avatar Headshot, `DisplayName (@Username)`, 3D Viewport xoay yaw, tim `♡`, và 6 nút chức năng (`Wear Outfit`, `View Outfit`, `Send Robux`, `Add Friend`, `Hide User`, `Block User`).
2. **Tier 2 — View Outfit Window (`NVL_ViewOutfitPanel`, 560×375)**:
   - Mở khi bấm `View Outfit` từ Tier 1.
   - Xoay 360° XYZ orbit tự do, nút `3D` reset góc nhìn.
   - Render 100% item trích xuất từ `avatarData.assets`, `assets`, `GetAccessories(true)` và Character model; icon Robux chuẩn engine (`rbxasset://textures/ui/common/robux_small.png`), giá Marketplace, huy hiệu `✓`.
   - **Hover Asset Preview (Try-On)**:
     - Bình thường hiển thị model nhân vật bị soi (`vo_target_model`).
     - `MouseEnter` vào item → chuyển sang dummy **nhân vật chính (`LocalPlayer` / `vo_local_template`)** mặc thử món đó + camera zoom cận cảnh đúng bộ phận (Head, Torso, Neck, Waist, Back, Arm, Leg, Shoes) theo `get_cam_cframe_for_asset`.
     - `MouseLeave` → hủy dummy thử đồ, trả lại nhân vật bị soi và góc camera toàn thân.

### C. Quy tắc cách biệt Panel nổi (Panel Isolation Rule)
- **TUYỆT ĐỐI KHÔNG** dùng tấm chắn mờ phủ kín toàn màn hình (Modal Backdrop) làm che game.
- **TUYỆT ĐỐI KHÔNG** dùng `ContextActionService` sink khóa chuột trái/phải toàn cục làm đơ thao tác game.
- **Chỉ cách biệt tại chính Frame của Panel**: Dùng `Active = true` trên panel, drop shadow / `UIStroke` riêng, và kiểm tra tọa độ chuột (`AbsolutePosition`, `AbsoluteSize`) trong `UserInputService.InputBegan` để không click xuyên qua panel vào game.

---

## 6. Chuẩn Luau, Memory Management & Zero FPS Impact

1. **Zero FPS Impact (Bắt buộc)**:
   - Bên trong `RenderStepped`, `Heartbeat`, `Stepped` và vòng lặp frame:
     - ❌ **CẤM**: `readfile()`, `writefile()`, `getasset()`, `GetObjects()` chưa cache, deep-clone bảng lớn, quét `GetDescendants()` lồng nhau mỗi frame.
     - ✅ **ĐƯỢC PHÉP**: tính toán toán học cục bộ, cập nhật `CFrame`/lerp, đọc bảng đã cache sẵn.
   - Mọi thao tác đọc/ghi file JSON hoặc tải asset chỉ chạy **event-driven** (lúc click nút hoặc init 1 lần).
2. **Chống Memory Leak**:
   - Lưu mọi `RBXScriptConnection` vào bảng quản lý và `:Disconnect()` khi tắt/hủy.
   - Gọi `:Destroy()` cho instance thừa và gán `nil`; dùng `table.clear(...)` cho bảng kết nối/cache.
   - Mọi vòng `task.spawn` / `Heartbeat` phải có điều kiện thoát hoặc token hủy (`apply_token`).
3. **Luau Clean Code & Compatibility**:
   - Không dùng `_G` hoặc `shared`.
   - Dùng `task.wait()`, `task.spawn()`, `task.delay()` thay cho `wait()`, `spawn()`, `delay()`.
   - Dùng Guard Clauses (early return) thay vì `if/else` lồng sâu.
   - Dùng `--!strict` và `export type` cho module mới; **không** ép `--!strict` lên các file monolithic 13.000–30.000 dòng legacy (`NVL.lua`, `NVL-Win.lua`).
   - Quy ước đặt tên: `PascalCase` (Services, Classes, Public API), `camelCase` (biến local, tham số), `SCREAMING_SNAKE_CASE` (hằng số).
   - Mọi UI exploit/overlay phải parent vào `gethui()` (fallback `CoreGui`).
   - Giữ tính thực tế Client vs Server: exploit chạy ở Client; hiệu ứng hình ảnh (ESP, FOV, Custom Character, Animation) là client-side trừ khi đi qua Remote hợp lệ hoặc `raknet`.

---

## 7. Kiến thức Sống còn về Character Rig, Tool Grip & Animation Priority

1. **R15 vs R6 & Tool Grip (`RightGrip`)**:
   - **R15**: `RightHand`, `RightLowerArm`, `RightUpperArm`, `UpperTorso`, `LowerTorso`, `LeftUpperLeg`, `LeftLowerLeg`, `LeftFoot`, `RightUpperLeg`, `RightLowerLeg`, `RightFoot`.
   - **R6**: `Right Arm`, `Left Arm`, `Torso`, `Left Leg`, `Right Leg`.
   - **Tool Grip**: Vũ khí/Tool gắn vào `RightHand` (R15) hoặc `Right Arm` (R6) thông qua `Weld` tên `RightGrip` (`Part0` = Hand, `Part1` = `Tool.Handle`).
   - **Quy tắc vàng**: Khi swap avatar, đổi tay/chân hoặc dọn phụ kiện, **KHÔNG BAO GIỜ** xóa `RightGrip` hoặc các instance bên trong `Tool` đang cầm.
2. **Thứ tự Animation Priority**:
   1. `Enum.AnimationPriority.Core` (Thấp nhất)
   2. `Enum.AnimationPriority.Idle`
   3. `Enum.AnimationPriority.Movement`
   4. `Enum.AnimationPriority.Action` (Chiến đấu, cầm súng, đấm)
   5. `Enum.AnimationPriority.Action4` (Cao nhất — Emotes)
   - **Cảnh báo xung đột**: Không được để vòng lặp idle/walk đè lên animation cầm súng (`ToolNoneAnim`) làm súng bị chĩa xuống đất. Khi Emote (`Action4`) đang phát, chủ động dừng track `idle` để tránh rung/giật xương (bone oscillation).
3. **Quy tắc Mesh & Layered Clothing (`WrapTarget` / `WrapLayer`)**:
   - Giữ tỷ lệ `1:1` với `baseSize` của `MeshPart` gốc để `WrapTarget` Cage khớp 100%, không bị phình tay áo 3D.
   - Không xóa `WrapTarget` trên `Head` hoặc các chi khi reset/swap; sau khi đổi mesh tay/chân phải rebuild `WrapLayer` của quần áo 3D và chạy `recalculate_and_fix_hipheight` (đo chuỗi `RigAttachment` ưu tiên chân trái để không bị sai lệch do Korblox chân phải).

---

## 8. Da Hood & Macro Mechanics

- **Bản chất Macro trong Da Hood**: Là **Animation Speed Glitch** — kết hợp Animation ID Catalog riêng với thao tác súng/phím để tăng tốc di chuyển trên map.
- **Lưu trữ**: Danh sách macro mặc định phải để trống `{}`, cho phép user tự add ID vào dropdown và lưu ra JSON cục bộ.

---

## 9. Kiến trúc Chi tiết `NVLWIN` (`NVL-Win.lua` & `NVL.lua`)

### A. `NVL.lua` (Bản Neverlose UI gốc — ~29.016 dòng)
- **Tab 1 (`aimbot`)**: Rage (`rage_general`, `rage_vis`, `rage_anti`, `rage_utility`) & Legit (`legit_settings`, `legit_assist`, `legit_redirection`, `legit_trigger`).
- **Tab 2 (`antiaim`)**: `main_aa`, `char_section`, `aa_other`.
- **Tab 3 (`esp`)**: `player_esp`, `models_esp`, `on_hit`.
- **Tab 4 (`visuals`)**: Atmosphere & Lighting, Post-Processing, Skybox & Space, Weather, World.
- **Tab 5 (`mics`)**:
  - `5.1 Movement`: WalkSpeed Modifier, CFrame speed.
  - `5.2 Emotes`: `PopularEmotes`, `play_character_animation` (`Action4`), `stop_character_animation`, liên kết với `nvl_fav_ctx`.
  - `5.3 Custom Character` (`custom_char_sec`): Shared Engine, Locomotion Engine (`start_action_locomotion`/`stop_action_locomotion`), `apply_custom_character`, 7 Model Types (`Available`, `Custom id`, `File`, `File ++`, `ID ++`, `Ingame Copier`, `None`), Korblox, Enable Animation, Target Player Inspector 2-Tier, `CharacterAdded` auto-reapply, Config hooks.
  - `5.4 Accessories & Extra + ID++`: Catalog 547 món (`1. Accessories`, `2. Clothing`, `3. Head & Body`), Limb Adapters, `neverlose_id_plus_plus.json`.
- **Tab 6 (`config_tab`)**: Config system, Server Hop, Menu.

### B. `NVL-Win.lua` (Bản Memory UI — ~13.712 dòng)
- **Vị trí Custom Character trong `PlayersTab` (`SubTab = "Self"`)**:
  - Top-Left: `CardSelfEffects` (Trail, Footstep Rings, Self Aura).
  - Top-Right: `CardEmote` (khóa chiều cao khớp `CardSelfEffects`, có `EmoteScroll` riêng).
  - Bottom Full-Width (`Card_CustomCharacter_Horizontal` — 2 cột):
    - **Cột trái (`CardCCLeft`)**: Toggle `Custom character`, `Model type` (7 chế độ), `Korblox`, `Headless`, `Enable Animation`, `Click player to inspect outfit`, `Body Scales & Material Options`.
    - **Cột phải (`CardCCRight`)**: `Wardrobe & Accessory adder` (547 món từ `NVL.lua` Sub-section 5.4, mode `Freedom`/`By id`, 3 nhóm Category, Quick Slots, Add/Delete Custom Item).
  - **Engine đã import từ `NVL.lua` vào `NVL-Win.lua`**:
    - `apply_custom_character`, `snapshot_default_avatar`, `restore_default_avatar`, `align_joints`, `recalculate_and_fix_hipheight`, `start_action_locomotion`, `stop_action_locomotion`, `do_korblox`, `extract_character_outfit`, `apply_wardrobe_limb`, `restore_wardrobe_limb`, `SyncWardrobeItems`, và `lp.CharacterAdded` auto-reapply.
    - **Target Player Inspector 2-Tier**: `NVL_CatalogPlayerMenuPanel` (Panel 1) + `NVL_ViewOutfitPanel` (Panel 2) nối qua `OpenPlayerInspector` & `flags["target_inspector_click_enabled"]`.
    - Cầu nối `library` shim (`OverlayGui`, `MemoryUI:Notify`, `library:create`) và adapter `ApplyHumanoidDescriptionToLocal`, `CopyOutfitFromPlayer`, `ApplyCustomCharacter`, `ResetOriginalSkin`, `SetKorbloxLeg`, `SetHeadless`, `ApplyCatalogItem`, `ApplyBodyPreset`, `SetBodyMaterial`, `SetSkinColor`.

---

## 10. Hệ thống API Potassium Executor & Giao thức Kiểm chứng MCP

### A. API Potassium trọng tâm
| Nhóm | API tiêu biểu | Ghi chú sử dụng |
| :--- | :--- | :--- |
| **Environment** | `getgenv()`, `getrenv()`, `getsenv()`, `getgc()`, `getloadedmodules()`, `decompile()`, `loadstring()` | Luôn bọc guard `typeof(...) == "function"` nếu có thể khác executor. |
| **Hooking** | `hookfunction()`, `hookmetamethod()`, `oth.hook()`, `oth.get_root_callback()`, `newcclosure()`, `setstackhidden()` | Ưu tiên `oth.hook` cho C-closure; không tự ý hook `__namecall` khi không được yêu cầu. |
| **Network** | `firesignal()`, `replicatesignal()`, `getconnections()`, `raknet.add_send_hook()`, `raknet.add_receive_hook()` | Kiểm tra API trước khi phụ thuộc (`print(typeof(raknet), typeof(oth))`). |
| **UI & Instances** | `gethui()`, `getinstances()`, `getnilinstances()`, `fireclickdetector()`, `fireproximityprompt()`, `firetouchinterest()` | UI luôn parent vào `gethui()`. |
| **Drawing & Input** | `Drawing.new()`, `DrawingImmediate`, `mouse1click()`, `mousemoverel()`, `keypress()`, `isrbxactive()` | Không tạo/xóa Drawing liên tục trong render loop. |

### B. Quy trình Kiểm chứng qua MCP (Bắt buộc Full Execution)
1. Gọi `list_clients` để xác định PID Roblox đang kết nối.
2. Dùng `execute_script` chạy toàn bộ file đích qua:
   ```luau
   local ok, err = pcall(function()
       loadstring(readfile("<đường_dẫn_file>"))()
   end)
   print("EXEC_RESULT:", ok, err)
   ```
3. Gọi `read_console` với `after_cursor` để xác nhận `true nil` và không có error traceback.
4. Báo cáo đúng kết quả thực tế từ console; nếu chưa có client hoặc không chạy được thì ghi rõ **Not Tested**.

---

## 11. Quy trình Điều tra Lỗi & Regression Investigation

1. **Dựng lại chuỗi thay đổi**: Kiểm tra `git log` / `git diff` hoặc lịch sử chỉnh sửa để biết trước đó chạy thế nào và vừa đổi gì.
2. **Truy vết luồng tối thiểu**: Đi thẳng từ điểm phát sinh triệu chứng (`RenderStepped`, `Heartbeat`, `CharacterAdded`, `Equipped`, debounce flags).
3. **Liệt kê các giả thuyết cạnh tranh**: Không kết luận vội 1 nguyên nhân (vd: phân biệt Animation Priority override vs mất `RightGrip` vs `Animate` CoreScript can thiệp).
4. **Chạy Falsification Test nhỏ nhất qua MCP**:
   - Kiểm tra track đang phát (`animator:GetPlayingAnimationTracks()` → `AnimationId`, `Priority`, `Weight`, `IsPlaying`).
   - Kiểm tra `RightGrip` (`Part0`, `Part1`) và `RigAttachment`.
5. **Sửa phẫu thuật (Surgical Fix)**: Sửa đúng chỗ nhỏ nhất gây ra lỗi gốc, không viết lại cả hệ thống.
6. **Kiểm tra hồi quy (Neighboring Features)**: Test các tính năng lân cận (chạy, nhảy, rơi, cầm/cất tool, đổi avatar, bắn súng, scroll UI).

---

## 12. Checklist Bắt buộc Trước & Sau Khi Code

### Trước khi sửa:
- [ ] Đã kiểm tra workspace thực tế (không dựa trí nhớ/summary cũ)?
- [ ] User có yêu cầu chính xác hành động này không?
- [ ] Đã đọc đúng vùng code liên quan trong file đích chưa?
- [ ] Có đụng nhầm sang code đã ổn định hoặc file backup không?
- [ ] Có giải pháp đơn giản hơn (config/tái sử dụng hàm sẵn có) không?

### Sau khi sửa:
- [ ] Không có file I/O hay `GetObjects` chưa cache nằm trong `RenderStepped`/`Heartbeat`/`Stepped`?
- [ ] Mọi connection/instance/tween tạm đều có cleanup?
- [ ] Không có UI bị trùng/đè tab, không có modal backdrop khóa chuột game?
- [ ] Đã test thực tế (qua Potassium MCP nếu có client) hoặc ghi rõ **Not Tested** nếu chưa chạy?
- [ ] Với thay đổi UI/Layout: đã chụp ảnh + phân tích 4 tiêu chí thị giác (`visual-verification`) hoặc báo blocker nếu thiếu công cụ chụp ảnh?

---

## 13. Agentic Visual Verification & Self-Healing Protocol

1. **Zero Blind Coding**: Không báo hoàn thành bất kỳ thay đổi UI/Layout/Styling nào nếu chưa có ảnh chụp thực tế xác nhận bằng thị giác; không tin mù quáng vào code/Instance tree.
2. **Vòng lặp 3 bước (tối đa 4 vòng)**:
   - **Bước 1 (Capture)**: Chụp ảnh trạng thái mặc định + các trạng thái tương tác (click, hover, dropdown, modal) và đọc console log (`read_console`).
   - **Bước 2 (Visual Chain-of-Thought)**: Đánh giá 4 tiêu chí trước khi kết luận: *Layout & Alignment*, *Contrast & Readability*, *Interactive States* (`ZIndex`, anchor), *Consistency*.
   - **Bước 3 (Critique & Self-Heal)**: Bất kỳ lỗi nào ở Bước 2 → đánh dấu `FAIL`, sửa code và lặp lại từ Bước 1. Chỉ báo `PASS` khi cả 4 tiêu chí đạt.
3. **Cleanup & Blocker Rule**: Luôn xóa các ảnh chụp kiểm chứng sau khi sử dụng xong; nếu thiếu Screen Capture MCP hoặc môi trường chưa bật, dừng và yêu cầu user hỗ trợ thay vì bỏ qua kiểm tra thị giác.

---

## 14. Web UI Visual Verification Protocol (Chrome DevTools MCP)

### 1. Kích hoạt tự động (Auto-Trigger)
- Bất cứ khi nào hoàn tất việc viết hoặc chỉnh sửa code giao diện Web (HTML, CSS, JS/TS, React, Tailwind...), **BẮT BUỘC** sử dụng ngay công cụ từ **Chrome DevTools MCP** (`chrome-devtools` skill) để tự kiểm chứng trực quan trước khi kết thúc lượt trả lời.
- **Tuyệt đối cấm** báo cáo "Đã xong" khi chỉ mới kiểm tra code tĩnh hoặc terminal build thành công.

### 2. Quy trình kiểm chứng 4 bước
1. **Mở & Đồng bộ trang:** Điều hướng tới URL dev server (ví dụ `localhost:...`) hoặc reload lại tab hiện tại bằng Chrome DevTools MCP.
2. **Quét lỗi ngầm trước khi nhìn:** Kiểm tra `Console` (bắt lỗi JS runtime, hydration, missing assets) và `Network` (bắt API/ảnh lỗi 4xx/5xx). Nếu có lỗi nghiêm trọng, sửa ngay lập tức.
3. **Chụp & Tương tác đa trạng thái:**
   - Chụp ảnh màn hình (Screenshot) trạng thái mặc định ở kích thước Desktop (`1280x800`) và Mobile (`390x844`).
   - Thực hiện tương tác thực tế lên vùng vừa sửa (click nút, mở dropdown, hover, điền form) và chụp lại ảnh trạng thái sau tương tác.
4. **Phân tích thị giác (Visual CoT) & Tự sửa:**
   - Mô tả trung thực bố cục nhìn thấy trong ảnh: kiểm tra tràn khung (overflow), đè chữ, lệch căn lề, độ tương phản (`a11y-debugging`).
   - Nếu phát hiện lỗi hiển thị, đánh dấu `FAIL`, tự quay lại sửa CSS/Layout và chụp kiểm chứng lại (tối đa 4 vòng lặp) cho tới khi đạt `PASS`.
