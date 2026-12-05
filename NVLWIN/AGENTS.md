# AGENTS.md — Quy tắc Tối thượng cho Dự án Lua / Roblox Luau (`NVLWIN`)

> Đọc kèm [NVLWIN_RULES_AND_ARCHITECTURE.md](NVLWIN_RULES_AND_ARCHITECTURE.md) và toàn bộ kỹ năng tại `.agents/skills/` trước khi thực thi bất kỳ thay đổi nào.

---

## 1. Tech Stack & Cấu trúc Dự án

- **Ngôn ngữ & Runtime:** **Roblox Luau** chạy trên **Potassium Executor** (hỗ trợ chuẩn UNC, `getgenv()`, `gethui()`, `oth.hook()`, `raknet`, `Drawing`).
- **Công cụ Lint/Test cục bộ:** Hiện chưa cài đặt trên máy (`lua`, `luau`, `luacheck`, `stylua`, `selene`, `busted`, `luarocks` đều `NOT_FOUND`). Kiểm thử runtime thực hiện qua **Potassium MCP** (`list_clients` → `execute_script` → `read_console`).
- **Sơ đồ thư mục gốc (`NVLWIN/`):**
  ```text
  NVLWIN/
  ├── AGENTS.md                          # Luật tối thượng (file này)
  ├── CLAUDE.md                          # Trỏ về AGENTS.md & .agents/skills/
  ├── .cursorrules                       # Trỏ về AGENTS.md & .agents/skills/
  ├── NVLWIN_RULES_AND_ARCHITECTURE.md   # Cẩm nang quy tắc & kiến trúc đầy đủ
  ├── NVL-Win.lua                        # Script chính Memory UI (~13,712 dòng)
  ├── NVL.lua                            # Script Neverlose gốc / nguồn tham khảo (~29,016 dòng)
  ├── lib.lua                            # UI Library
  ├── ueresolver.txt                     # Tài liệu/resolver phụ trợ
  ├── .agents/skills/                    # Bộ kỹ năng chuẩn (nguồn chính)
  │   ├── lua-code-review/SKILL.md
  │   ├── luau-expert/SKILL.md
  │   ├── luau-runtime-api/SKILL.md
  │   ├── regression-investigation/SKILL.md
  │   ├── roblox-api-types/SKILL.md
  │   ├── spec-driven-planning/SKILL.md
  │   ├── tdd-and-verification/SKILL.md
  │   └── visual-verification/SKILL.md
  ├── .claude/skills/                    # Bản đồng bộ cho Claude Code
  ├── .cursor/skills/                    # Bản đồng bộ cho Cursor
  ├── specs/                             # Đặc tả tính năng trước khi code (Spec-Driven)
  │   └── _template.md
  └── docs/adr/                          # Architecture Decision Records
      ├── 0000-template.md
      └── 0001-nvlwin-architecture.md
  ```

---

## 2. Quy tắc Code Lua/Luau Chuẩn (Strict Lua Best Practices)

1. **Tuyệt đối tránh biến toàn cục (Global variables):**
   - Mọi biến và hàm bắt buộc khai báo `local`, trừ khi nằm trong bảng module được `return` ở cuối file (hoặc chia sẻ có chủ đích qua `getgenv()` cho executor).
   - **Cấm** dùng `_G` hoặc `shared`.
2. **Tối ưu hiệu năng & Bộ nhớ (Zero FPS Impact & GC):**
   - Cache các hàm thư viện chuẩn hay dùng trong vòng lặp nóng (`local floor = math.floor`, `local insert = table.insert`, `local clear = table.clear`).
   - Tái sử dụng table (`table.clear(tbl)`) thay vì cấp phát table mới liên tục trong `RenderStepped`/`Heartbeat`/`Stepped`.
   - **Cấm tuyệt đối** disk I/O đồng bộ (`readfile`, `writefile`, `getasset`) hoặc gọi `GetObjects` chưa cache bên trong `RenderStepped`, `Heartbeat`, `Stepped` hoặc vòng lặp animation.
   - Mọi `RBXScriptConnection` phải được lưu và `:Disconnect()` khi tắt/hủy; instance tạm phải `:Destroy()`.
3. **Xử lý lỗi an toàn (Safe Error Handling):**
   - Bắt buộc bọc `pcall` / `xpcall` cho mọi thao tác I/O (`readfile`, `writefile`), network/Roblox API (`GetProductInfo`, `GetUserIdFromNameAsync`, `GetHumanoidDescriptionFromUserIdAsync`, `GetObjects`), hoặc dữ liệu không tin cậy (`JSONDecode`).
   - Các hàm helper có thể thất bại nên trả về cặp `nil, err_msg` theo chuẩn Lua idiomatic.
4. **Quản lý Module & Cú pháp hiện đại:**
   - **Không** dùng hàm `module()` cũ kỹ; dùng pattern chuẩn: `local M = {}` ... `return M`.
   - Dùng `task.wait()`, `task.spawn()`, `task.delay()` thay cho `wait()`, `spawn()`, `delay()`.
   - Không gượng ép `--!strict` lên file monolithic legacy hàng chục nghìn dòng (`NVL-Win.lua`, `NVL.lua`), chỉ dùng cho module mới nếu phù hợp.
5. **Bảo toàn Character Rig, UI & Backup:**
   - Không xóa `RightGrip` hoặc instance trong `Tool` đang cầm khi swap avatar/limb.
   - Giữ đúng tầng `AnimationPriority` (`Core < Idle < Movement < Action < Action4`).
   - Không tự ý sửa hoặc ghi đè `NVL.lua` (bản gốc/backup) khi đang làm việc trên `NVL-Win.lua`, trừ khi user yêu cầu rõ.
   - Giữ nguyên bản sắc UI **Memory / Neverlose** (`#ba91fc`, Crown logo, Panel Isolation không modal backdrop, không global mouse sink).
   - **Always Backup & Upload Dependencies to GitHub:** Mọi file mà `NVLWIN` sử dụng trực tiếp từ máy tính (`NVL-Win.lua`, `lib.lua`, `memory_assets.lua`, và các asset/preset cần thiết trong `uisimbl/`) phải luôn được đồng bộ vào `NVLWIN/` (kèm fallback `HttpGet` GitHub) và commit/push lên `origin` (`koli0463/NVL-Win.lua`) để không mất dữ liệu khi mất thư mục `uisimbl/`.

---

## 3. Quy trình Làm việc Bắt buộc (Spec-Driven & TDD)

1. **Spec-Driven trước khi code lớn:**
   - Trước khi sửa kiến trúc hoặc thêm tính năng lớn, bắt buộc viết file đặc tả vào `specs/<ten-tinh-nang>.md` (dựa trên `specs/_template.md`) và **chờ user duyệt** trước khi sửa code.
   - Ghi lại các quyết định kiến trúc quan trọng vào `docs/adr/`.
2. **Áp dụng Skills tại `.agents/skills/`:**
   - Lập kế hoạch: `spec-driven-planning`.
   - Viết & review code Luau: `luau-expert`, `luau-runtime-api`, `lua-code-review`, `roblox-api-types`.
   - Điều tra bug/regression: `regression-investigation`.
   - Kiểm thử: `tdd-and-verification`.
   - Kiểm chứng thị giác UI: `visual-verification` (Agentic Visual Verification & Self-Healing Protocol).

---

## 4. Vòng lặp Tự kiểm thử (Verification Loop)

Sau khi sửa bất kỳ file `.lua` nào:
1. **Kiểm tra tĩnh cục bộ (nếu đã cài):** chạy `selene .`, `luacheck .`, `stylua --check .`, hoặc `busted` / `luau`.
2. **Kiểm tra runtime qua Potassium MCP (khi có Roblox client):**
   - Gọi `list_clients` xác định PID đang mở.
   - Gọi `execute_script` chạy toàn bộ file đích trong `pcall(function() loadstring(readfile("..."))() end)`.
   - Gọi `read_console` xác nhận không có lỗi cú pháp hay runtime traceback.
3. Nếu phát hiện lỗi → tự sửa và chạy lại vòng kiểm thử cho đến khi pass hoàn toàn mới báo cáo. Nếu chưa có linter cục bộ hoặc chưa có Roblox client đính kèm, bắt buộc ghi rõ trạng thái `Not Tested`.
4. **Kiểm chứng thị giác cho mọi thay đổi UI/Layout (`visual-verification`):**
   - Áp dụng vòng lặp **Capture → Visual Chain-of-Thought (Layout, Contrast, Interactive States, Consistency) → Critique & Self-Heal** (tối đa 4 vòng).
   - **Dọn ảnh tạm:** Xóa ngay các ảnh chụp kiểm chứng sau khi sử dụng xong để không gây rác workspace/ổ đĩa.
   - Không đánh dấu `PASS` thị giác khi chưa có ảnh chụp thực tế; nếu thiếu công cụ chụp màn hình (Screen Capture MCP), dừng và yêu cầu user hỗ trợ kích hoạt hoặc cung cấp ảnh.
