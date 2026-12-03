# OpenCode + Nova AI

Bản chạy local cho Windows x64: OpenCode chính thức kết nối với Nova AI qua API tương thích OpenAI. CLI không hỏi tài khoản; API key được tạo riêng trên máy của bạn và đọc tự động.

## Cài đặt

Yêu cầu Git, PowerShell và Internet để tải Node.js, thư viện và OpenCode. Trình cài đặt tải Node.js 24 vào thư mục dự án, không thay Node.js mặc định hoặc thông tin đăng nhập GitHub/OpenCode toàn máy.

```powershell
git clone https://github.com/hoangtrancs92/opencode-freetoken.git
cd opencode-freetoken
.\setup.ps1
.\start.ps1
```

Nếu PowerShell chặn script, cho phép trong phiên terminal hiện tại:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
```

Chạy một yêu cầu trực tiếp:

```powershell
.\start.ps1 --standalone run "Viết một hàm Lua tính điểm trong game Roblox"
```

Trong OpenCode, dùng `/models` và chọn **Nova Auto** hoặc **Nova Smart**. Auto chọn theo định tuyến; Smart ưu tiên chất lượng theo điểm trong danh mục. Đây là các chế độ định tuyến, không phải model riêng.

## Dashboard và dữ liệu

- Dashboard/API: `http://127.0.0.1:3002`.
- Lần đầu mở dashboard, bạn tự tạo tài khoản quản trị. CLI hoạt động mà không cần đăng nhập dashboard.
- Dữ liệu, API key và khóa mã hóa được tạo trong `.tools/data/` và được Git bỏ qua.
- Nhà cung cấp không cần key được bật theo danh mục. Có thể thêm key cá nhân trong dashboard để mở rộng lựa chọn. Khả dụng, chất lượng và quota tùy nhà cung cấp; không có cam kết token vô hạn.
- API local chạy trên máy bạn; model AI thường chạy ở nhà cung cấp bên ngoài.
- Gói không chứa API key, mật khẩu demo, token GitHub, cấu hình GitHub cá nhân hoặc link tunnel của người đóng gói.
- Dừng API: `.\stop-api.ps1`. Nếu cổng 3002 đang thuộc bản cài khác, dừng bản đó trước.

Để chạy bản cài này trên cổng khác trong cùng phiên terminal:

```powershell
$env:NOVA_LOCAL_PORT = '3003'
.\start.ps1
```

Trình khởi động dùng cấu hình `opencode.jsonc` trong repo. Nó không ghi đè cấu hình OpenCode toàn máy, Git credential helper hoặc tài khoản GitHub khác.

## Mã nguồn và giấy phép

Giao diện Nova AI được tùy chỉnh trên nền FreeLLMAPI, giấy phép MIT. Thông tin bản quyền tác giả và giấy phép được giữ nguyên trong [LICENSE](LICENSE), [engine/LICENSE](engine/LICENSE) và [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md). Thư mục `engine/` chứa mã nguồn engine đã tùy chỉnh.

OpenCode được tải từ kênh chính thức khi cài đặt; không đính kèm binary vào Git. Xem [tài liệu OpenCode](https://opencode.ai/docs/) và các điều khoản tương ứng.
