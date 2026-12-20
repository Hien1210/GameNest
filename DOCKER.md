# Chạy GameNest trong Docker trên Ubuntu VM

GameNest được build thành WAR bằng Maven/Java 17 và chạy trên Tomcat 10.1.
SQL Server vẫn chạy trên Windows; container dùng địa chỉ Tailscale của Windows.

## Chuẩn bị

1. Đảm bảo Tailscale trên Windows và Ubuntu VM đều đang kết nối.
2. Đảm bảo SQL Server ở IP Tailscale của Windows, cổng `1433`, database `GameNestDB` đã có
   schema, và tài khoản SQL của ứng dụng có quyền cần thiết.
3. Trên Ubuntu VM, lấy mã nguồn từ nhánh đã có `Dockerfile` và `compose.yaml`
   trong thư mục gốc của dự án (cùng cấp với `pom.xml`).
4. Sao chép `.env.example` thành `.env`, rồi điền IP Tailscale của Windows,
   login và mật khẩu SQL thực.
   `.env` chỉ ở trên VM và không được đưa lên Git.

## Chạy

Trong thư mục dự án trên Ubuntu VM:

```bash
sudo docker compose up -d --build
sudo docker compose ps
```

Mở `http://localhost:8080/GameNest/` trên Ubuntu VM. Xem lỗi khởi động bằng:

```bash
sudo docker compose logs --tail=100 gamenest
```

Container sẽ xuất hiện trong Portainer ở mục **Containers**. Để cập nhật sau
khi kéo mã nguồn mới, chạy lại `sudo docker compose up -d --build`.

## Chia sẻ cho nhóm qua Tailscale

Chỉ sau khi ứng dụng chạy đúng trên VM, chạy:

```bash
sudo tailscale serve --bg 8080
```

Tailscale in ra URL HTTPS cho thiết bị trong tailnet. Đường dẫn của GameNest
là `/GameNest/` dưới URL đó. Cổng Docker được giới hạn ở `127.0.0.1`, vì vậy
ứng dụng không được mở trực tiếp ra LAN.

## Ghi chú

- Tài khoản SQL cho ứng dụng là **SQL Server Authentication**, không phải
  Windows Authentication. Không dùng `localhost` làm địa chỉ SQL trong container.
- Cấu hình JDBC hiện dùng `trustServerCertificate=true` vì SQL Server trên
  Windows chưa có chứng chỉ được container tin cậy. Kết nối đi qua Tailscale;
  khi có chứng chỉ SQL Server hợp lệ, hãy tắt tùy chọn này.
- Nếu chưa cấu hình Gmail SMTP, đăng ký/OTP có thể không hoạt động. Nếu chưa
  cấu hình Cloudinary, tải ảnh đại diện có thể không hoạt động.
- Không dùng tài khoản SQL có quyền `sysadmin` hoặc `db_owner` cho ứng dụng.
- `db_datawriter` bao gồm quyền `DELETE` trên tất cả bảng người dùng. Theo
  chính sách dữ liệu của GameNest, tài khoản ứng dụng nên dùng quyền chi tiết
  `SELECT`, `INSERT`, `UPDATE` và chỉ cấp `DELETE` cho bảng quan hệ nào thật sự
  cần. Hãy hoàn thiện quyền này trước khi chia sẻ ứng dụng rộng hơn.
