# MossHome — Nhà cửa & Đời sống (Home & Living)

Ứng dụng di động mua sắm **Nhà cửa & Đời sống** (Nội thất, Trang trí và Gia dụng nhà bếp) được phát triển bằng **Flutter & Dart**, kết nối REST API công cộng từ **DummyJSON** và lưu trữ dữ liệu bằng `SharedPreferences`.

---

## Tải ứng dụng Android (`.apk`)

> **[Bấm vào đây để tải MossHome bản mới nhất (.apk)](https://github.com/Nhat-Huy-05/MossHome/releases/latest)**

### Hướng dẫn cài đặt trên điện thoại Android / Xiaomi (3 bước)

1. **Bước 1 — Tải file cài đặt:**
   - Mở trang [Releases mới nhất](https://github.com/Nhat-Huy-05/MossHome/releases/latest) bằng điện thoại Android.
   - Cuộn xuống mục **Assets** và chạm vào file **`MossHome-vX.X.X.apk`** để tải về máy.
2. **Bước 2 — Cài đặt ứng dụng:**
   - Mở file `.apk` vừa tải -> bật **"Cho phép cài đặt ứng dụng từ nguồn này"** nếu hệ thống yêu cầu.
   - Nếu **Google Play Protect** hiện cảnh báo (do file cài ngoài CH Play), chọn **"Chi tiết thêm"** → **"Vẫn cài đặt"**.
3. **Bước 3 — Đăng nhập dùng thử:**
   - Mở biểu tượng **MossHome** trên màn hình chính và đăng nhập bằng tài khoản mẫu:
     - **Tên đăng nhập:** `emilys`
     - **Mật khẩu:** `emilyspass`

> **Lưu ý khi cập nhật phiên bản mới (vd: từ `v1.0.0` lên `v1.0.1`):**
> Do file APK được đóng gói tự động bằng khóa ký debug trên GitHub Actions, vui lòng **gỡ bản MossHome cũ trước khi cài bản mới** để tránh lỗi xung đột chữ ký Android (*"Ứng dụng chưa được cài đặt"*).

---

## Tính năng chính

- **Xác thực người dùng & Phiên đăng nhập:**
  - Đăng nhập qua `POST /auth/login`, nhận `accessToken` và gắn vào header `Authorization: Bearer <token>`.
  - Tự động giữ phiên đăng nhập khi tắt/mở lại ứng dụng.
  - Hỗ trợ nút **"Tải lại hồ sơ từ GET /auth/me"** và tự động bắt lỗi `401 Unauthorized` (xóa phiên và điều hướng về màn hình Đăng nhập an toàn).
- **Khám phá sản phẩm Nhà cửa & Đời sống (40 sản phẩm):**
  - Banner **Gợi ý nổi bật** lấy dữ liệu trực tiếp từ API.
  - Lọc theo 3 danh mục chuyên biệt: **Nội thất** (`furniture`), **Trang trí** (`home-decoration`), **Gia dụng bếp** (`kitchen-accessories`).
  - Tìm kiếm theo từ khóa và sắp xếp (*Mặc định, Giá thấp → cao, Giá cao → thấp, Đánh giá cao nhất*).
- **Chi tiết sản phẩm đầy đủ:**
  - Slide nhiều hình ảnh, thương hiệu (`brand`), tình trạng tồn kho (`stock`), vận chuyển (`shippingInformation`), bảo hành (`warrantyInformation`), đổi trả (`returnPolicy`) và **Đánh giá khách hàng** (`reviews`).
- **Yêu thích, Giỏ hàng & Theo dõi Đơn hàng:**
  - Thả tim đồng bộ toàn ứng dụng sang tab **Yêu thích**.
  - Hiển thị giá quy đổi sang **VNĐ (`₫`)**, miễn phí vận chuyển cho mọi đơn hàng, vuốt để xóa, form đặt hàng COD / Chuyển khoản.
  - Theo dõi **Đơn hàng của tôi** lọc theo trạng thái (*Đang xử lý / Đang giao / Hoàn thành*).
- **Tùy chỉnh giao diện & Lưu cục bộ (`SharedPreferences`):**
  - Hỗ trợ **Chế độ tối (Dark Mode)** và điều chỉnh **Cỡ chữ**.
  - Lưu bền vững trên thiết bị: *Phiên đăng nhập (`accessToken`), Giỏ hàng, Yêu thích, Đơn hàng, Dark Mode và Cỡ chữ*.

---

## Nguồn API sử dụng

Ứng dụng sử dụng REST API công cộng từ **[DummyJSON](https://dummyjson.com)** thông qua thư viện `Dio` ([lib/api/api_service.dart](lib/api/api_service.dart)):

| Method | Endpoint | Mục đích |
| --- | --- | --- |
| `POST` | `/auth/login` | Đăng nhập và nhận `accessToken` (Bearer Token) |
| `GET` | `/auth/me` | Đồng bộ thông tin hồ sơ người dùng hiện tại |
| `GET` | `/products/category/furniture` | Lấy danh sách sản phẩm **Nội thất** |
| `GET` | `/products/category/home-decoration` | Lấy danh sách sản phẩm **Trang trí** |
| `GET` | `/products/category/kitchen-accessories` | Lấy danh sách sản phẩm **Gia dụng bếp** |
| `GET` | `/products/search?q=...` | Tìm kiếm sản phẩm và lọc trong 3 danh mục trên |
| `GET` | `/products/{id}` | Lấy thông tin chi tiết 1 sản phẩm |

---

## Ảnh chụp màn hình (Screenshots)

*(Đang cập nhật ảnh chụp thực tế từ điện thoại Redmi Note 12 sau khi phát hành bản `v1.0.0`)*

| Đăng nhập | Khám phá (Sáng) | Chi tiết & Đánh giá |
| :---: | :---: | :---: |
| *(Chèn ảnh)* | *(Chèn ảnh)* | *(Chèn ảnh)* |

| Giỏ hàng & Đặt hàng | Đơn hàng của tôi | Tài khoản (Tối) |
| :---: | :---: | :---: |
| *(Chèn ảnh)* | *(Chèn ảnh)* | *(Chèn ảnh)* |

---

## Cấu trúc thư mục

```text
lib/
├── main.dart                     # Khởi tạo SharedPreferences & điểm vào ứng dụng
├── api/
│   └── api_service.dart          # Giao tiếp REST API DummyJSON bằng Dio
├── models/
│   ├── product.dart              # Model Product & ProductReview (JSON <-> Object)
│   └── order.dart                # Model Order & OrderStatus
├── state/
│   ├── app_settings.dart         # Lưu Dark Mode & Cỡ chữ (SharedPreferences)
│   ├── cart_state.dart           # Lưu Giỏ hàng (SharedPreferences)
│   ├── favorite_state.dart       # Lưu Yêu thích (SharedPreferences)
│   └── order_state.dart          # Lưu Đơn hàng (SharedPreferences)
├── theme/
│   └── app_theme.dart            # Theme Xanh rêu (#2D5A43) Sáng & Tối
├── widgets/
│   ├── product_card.dart         # Thẻ sản phẩm
│   └── profile_view.dart         # Hồ sơ cá nhân & tải lại GET /auth/me
└── screens/
    ├── login_screen.dart         # Màn hình Đăng nhập
    ├── main_shell.dart           # Thanh điều hướng 4 tab responsive
    ├── product_list_screen.dart  # Màn hình Khám phá
    ├── product_detail_screen.dart# Màn hình Chi tiết sản phẩm & Reviews
    ├── favorite_screen.dart      # Màn hình Yêu thích
    ├── cart_screen.dart          # Màn hình Giỏ hàng & Đặt hàng
    ├── account_screen.dart       # Màn hình Tài khoản & Cài đặt
    └── orders_screen.dart        # Màn hình Đơn hàng của tôi
```

---

## Quy tắc cập nhật phiên bản mới

| Mức độ thay đổi | Tag Git | `version` trong `pubspec.yaml` |
| --- | --- | --- |
| Sửa lỗi nhỏ, chỉnh UI (màu, chữ, khoảng cách) | `v1.0.1`, `v1.0.2` | `1.0.1+2` *(số sau `+` tăng thêm 1 mỗi lần build APK)* |
| Thêm tính năng mới, nâng cấp màn hình | `v1.1.0`, `v1.2.0` | `1.1.0+2` |
| Đổi giao diện hoặc kiến trúc lớn | `v2.0.0` | `2.0.0+3` |

**Quy trình 3 bước khi phát hành bản mới:**
1. Sửa code, test ổn định rồi tăng `version:` trong `pubspec.yaml` cho khớp.
2. Đẩy code lên nhánh `main` (`git add .` → `git commit` → `git push`). *(Chưa đẩy tag thì GitHub chỉ lưu code, không chạy build).*
3. Chốt phát hành thì đẩy tag mới (`git tag v1.1.0` → `git push origin v1.1.0`) để GitHub Actions tự build APK và cập nhật link `releases/latest`.

---

## Chạy ở môi trường phát triển (Local)

```bash
flutter pub get
flutter run -d chrome
```
