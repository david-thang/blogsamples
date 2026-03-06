# Mobile Attendance App

Ứng dụng chấm công di động cho Android và iOS, xây dựng bằng **Flutter**.

## Tính năng

- **Check-in / Check-out** — Chấm công vào/ra bằng nút bấm với ghi nhận thời gian chính xác
- **GPS Location** — Xác minh vị trí khi chấm công, cảnh báo khi ra ngoài khu vực cho phép
- **Lịch sử chấm công** — Xem danh sách và lịch theo tháng với thống kê tổng kết
- **Quản lý nhân viên** — Admin thêm/xóa nhân viên, xem báo cáo chấm công theo ngày

## Công nghệ

| Thư viện | Mục đích |
|---|---|
| `provider` | State management |
| `sqflite` | Cơ sở dữ liệu SQLite cục bộ |
| `geolocator` | Lấy vị trí GPS |
| `permission_handler` | Quản lý quyền truy cập |
| `fl_chart` | Biểu đồ thống kê |
| `intl` | Định dạng ngày giờ (tiếng Việt) |
| `shared_preferences` | Lưu phiên đăng nhập |
| `crypto` | Mã hóa mật khẩu SHA-256 |
| `uuid` | Tạo ID duy nhất |

## Cấu trúc dự án

```
lib/
├── main.dart                          # Entry point
├── app.dart                           # App + Provider setup + Routes
├── core/
│   ├── constants/app_constants.dart   # Hằng số ứng dụng
│   └── theme/app_theme.dart           # Theme Material Design
├── data/
│   ├── models/
│   │   ├── user_model.dart            # Model người dùng
│   │   ├── attendance_record.dart     # Model bản ghi chấm công
│   │   └── work_location.dart        # Model địa điểm làm việc
│   ├── datasources/
│   │   └── database_helper.dart      # SQLite CRUD operations
│   └── repositories/
│       ├── auth_repository.dart      # Xác thực & quản lý user
│       └── attendance_repository.dart # Chấm công & GPS
└── presentation/
    ├── providers/
    │   ├── auth_provider.dart         # State xác thực
    │   └── attendance_provider.dart   # State chấm công
    ├── screens/
    │   ├── login_screen.dart          # Màn hình đăng nhập
    │   ├── home_screen.dart           # Màn hình chấm công chính
    │   ├── attendance_history_screen.dart # Lịch sử chấm công
    │   └── admin/
    │       ├── admin_dashboard_screen.dart     # Dashboard admin
    │       └── employee_management_screen.dart  # Quản lý nhân viên
    └── widgets/
        ├── check_in_button.dart       # Nút check-in/out tròn
        └── attendance_status_card.dart # Card hiển thị trạng thái
```

## Tài khoản demo

| Vai trò | Email | Mật khẩu |
|---|---|---|
| Admin | admin@company.com | admin123 |
| Nhân viên 1 | an.nguyen@company.com | password123 |
| Nhân viên 2 | binh.tran@company.com | password123 |
| Nhân viên 3 | cuong.le@company.com | password123 |

## Cài đặt & chạy

```bash
# Cài đặt dependencies
flutter pub get

# Chạy trên thiết bị/emulator
flutter run

# Build APK (Android)
flutter build apk --release

# Build IPA (iOS)
flutter build ios --release
```

## Quyền truy cập

### Android
- `ACCESS_FINE_LOCATION` — Vị trí chính xác
- `ACCESS_COARSE_LOCATION` — Vị trí xấp xỉ

### iOS
- `NSLocationWhenInUseUsageDescription` — Vị trí khi dùng app

## Quy tắc chấm công

- **Đúng giờ**: Check-in trước 08:30
- **Đi muộn**: Check-in sau 08:30
- **Về sớm**: Check-out trước 8 tiếng làm việc
- **Vị trí**: Cảnh báo nếu cách văn phòng > 300m (vẫn cho phép chấm công)
