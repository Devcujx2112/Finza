# REFACTOR REPORT – Finza mobile (PHASE 2)

- **Ngày:** 2026-12-25. **Nhánh / commit gốc:** `feature/minimalist` / `8de4158`.
- **Trạng thái:** các thay đổi nằm trong workspace, **chưa commit**. Trước khi sửa, workspace không có thay đổi nào của developer (chỉ có `AUDIT_REPORT.md`).
- **Kết quả:** sửa 20 file, xóa 10 file. Thêm 139 dòng, bỏ 1.128 dòng.
- **Công cụ:** Ponytail là bộ quy tắc làm việc, không có công cụ sửa file riêng. Việc đọc, sửa và kiểm tra file do công cụ của Claude Code làm trực tiếp trên workspace.

Đường dẫn viết gọn: `feature/`, `data/`, `core/` nằm trong `lib/src/`. Mã A1, B6, D1... lấy từ `AUDIT_REPORT.md`.

## 1. Kiểm tra

| Kiểm tra | Trước | Sau |
|---|---|---|
| `flutter analyze` (Flutter 3.41.4) | 20 mục, đều mức info | 12 mục, đều mức info; 0 error, 0 warning |
| `flutter test` | 33/33 đạt (đo ở PHASE 1, trên bản sao cùng commit) | 33/33 đạt |
| Biên dịch Dart toàn app (`flutter build bundle --debug`) | Không đo | Thành công |

- Analyze chạy lại sau mỗi nhóm thay đổi.
- 8 mục giảm đi đều nằm trong các file đã xóa.
- 12 mục còn lại: 11 `withOpacity`, 1 `encryptedSharedPreferences` (xem mục 4).

## 2. Nhóm 1: xóa 10 file không dùng (A1)

**Lý do:** không file nào import và không nơi nào nhắc tên lớp, đã tìm trong toàn bộ file git theo dõi. Tổng 790 dòng.

| File |
|---|
| `feature/widget/custom_calender.dart` |
| `feature/widget/country_code_picker.dart` |
| `feature/widget/form_notification_message.dart` |
| `feature/widget/home_drawer.dart` |
| `feature/widget/code_phone_number.dart` |
| `feature/calender/calender_view.dart` (file rỗng) |
| `feature/home/homepage_controller.dart` (lớp rỗng) |
| `feature/notification/notification_controller.dart` |
| `feature/main_controller/main_binding.dart` (không route nào dùng; `main.dart` đã tạo `MainController`) |
| `core/constant/utils.dart` |

## 3. Nhóm 2 và 3: file đã sửa

### Nhóm 2: xóa thành phần không ai gọi (A2, A4)

| File | Đã bỏ |
|---|---|
| `lib/router/router_name.dart` | `setting`, `admin` (chưa từng có route tương ứng) |
| `lib/router/pages.dart` | 2 dòng route đã comment |
| `feature/bottom_bar/bottom_bar_controller.dart` | `menuAdmin` |
| `feature/budget/budget_controller.dart` | `isViewingCurrentMonth`, `maxDailyTotalInMonth` |
| `feature/schedule/schedule_controller.dart` | `selectedDateItems`, `hasEventsOnDate`, `selectedDateEvents` |
| `feature/main_controller/main_controller.dart` | getter `isLoggedIn`; biến `_isLoggedIn` vẫn giữ |
| `lib/domain/usecases/onboarding_setup_usecase.dart` | `readSetup` |
| `feature/onboarding_setup/widgets/setup_palette.dart` | `controlOutline`, `actionDisabledFill` |
| `feature/spending_pattern/widgets/spending_pattern_tokens.dart` | `dangerSoft`, `noticeSurface`, `noticeBorder` |
| `core/constant/constant.dart` | `ConstantsScreenSize`, `ConstantsFontSize` |
| `core/color/app_colors.dart` | 23 màu không dùng, gồm vài màu chỉ file đã xóa dùng |
| `feature/widget/bottom_navigation.dart` | Phần widget chỉ trả `Placeholder()`; `showPicker` và nơi gọi giữ nguyên |

Các controller GetX chỉ mất getter hoặc danh sách không ai đọc. Cách khởi tạo, binding, tag và vòng đời không đổi.

### Nhóm 3: gộp trùng và tối ưu nhỏ (B6, C6)

| File | Việc đã làm | Vì sao an toàn |
|---|---|---|
| `setup_controls.dart`, `allocation_step.dart`, `fixed_expenses_step.dart` | Gộp hai `_RowAction` thành `SetupRowAction`; gộp `_AddCustomTile` và `_AddTile` thành `SetupAddTile` | So từng dòng: `_RowAction` giống hệt, ô "Thêm" chỉ khác chữ, nay truyền qua `label` |
| `feature/onboarding/onboarding_view.dart` | Một hàm `_pages` cho bản dọc và ngang | Hai danh sách chỉ khác cỡ ảnh 240 và 180, nay là tham số |
| `core/error/app_exception.dart`, `forgot_password_controller.dart`, `verify_code_controller.dart` | Getter `retryAfterSeconds` thay cho đoạn đọc trùng | Giữ nguyên điều kiện: số nguyên và lớn hơn 0 |
| `data/push/push_service.dart` | Hàm `_savedL10n` thay cho hai đoạn lấy ngôn ngữ | Cùng lệnh, cùng thứ tự; không đụng phần refresh và phiên |
| `feature/budget/budget_controller.dart` | `NumberFormat` tạo một lần | Locale, ký hiệu, số lẻ đều cố định |

## 4. Mục SAFE trong audit nhưng giữ nguyên

Kiểm lại source cho thấy các mục này chưa đủ an toàn hoặc vướng ràng buộc của PHASE 2.

| Mục | Lý do giữ |
|---|---|
| A3: tham số `'purpose'` | Không ai đọc, nhưng là dữ liệu của lệnh điều hướng; yêu cầu là không đổi Navigation |
| A6: 78 key l10n | Xóa sẽ đổi code sinh trong `lib/l10n`; vài key còn cần cho D12 |
| B6: ô nhập tiền `SetupAmountField` và `PlanAmountField` | Audit nói trùng nhưng thực tế khác giao diện, cách giữ `TextEditingController` và cách bỏ focus |
| B6: định dạng tiền | Hai nơi ra ký hiệu khác nhau (`₫` và `đ`), gộp sẽ đổi chữ trên màn |
| B6: 4 hàm của `AdaptivePage` | Phải đổi mixin mà 9 màn dùng chung, lợi ích nhỏ |
| C6: `BackdropFilter` | Bỏ sẽ đổi giao diện |
| C6: xóa token song song | Đụng luồng đăng xuất và phiên |
| C6: `ListView(children:)` | Chưa có số đo cho thấy chậm |
| C6: log JSON | Gắn với D3 (HIGH RISK) |
| 11 cảnh báo `withOpacity` | `withValues` không làm tròn độ mờ như cũ, màu có thể lệch rất nhỏ |
| `encryptedSharedPreferences` | Liên quan nơi lưu token |

## 5. Mục REVIEW chưa xử lý

Không mục nào được sửa. Các mục này cần quyết định về nghiệp vụ, giao diện, dependency hoặc vòng đời.

| Nhóm | Mục |
|---|---|
| Dead code | Entity và model ở A1; `ApiPath` không dùng; thành viên múi giờ, 24h và sinh trắc học; `toJson`/`fromJson` của `day_event_model`; 5 package (A5); font `Roboto_Condensed` (A6) |
| Trùng lặp | B1, B2, B3, B4 |
| Hiệu năng | C1, C2, C4, C5; phần tính lại danh sách chi tiêu của C3 |
| Kiến trúc | D8, D9, D10, D11, D12, D13, D15, D16, D17, D18 |

Entity `CountryCode` trước đây chỉ được `country_code_picker.dart` dùng. File đó đã xóa, entity vẫn giữ.

## 6. HIGH RISK giữ nguyên

| Mã | Nội dung |
|---|---|
| D0 | Khóa Apple `.p8` còn trong lịch sử git, **cần thu hồi sớm** |
| D1 | Controller trang chủ bị xóa sau khi nâng cấp tài khoản dùng thử |
| D2 | Kế hoạch tiền còn trên máy sau đăng xuất |
| D3 | Log chứa token và mật khẩu |
| D4, D6, B5 | Hàng đợi refresh token và refresh ở hai nơi |
| D5 | Đăng xuất không báo server |
| D7 | Dữ liệu giả và nút không hoạt động |
| D14 | Vòng phụ thuộc 8 file |

## 7. Chưa kiểm chứng được

- **Chưa chạy app** trên máy ảo hay máy thật. Chưa nhìn bằng mắt các màn có sửa: onboarding, hai bước setup (khoản cố định, chia ngân sách), Ngân sách, chọn ngôn ngữ và tiền tệ ở Hồ sơ.
- **Không có test tự động** cho các widget vừa gộp, `retryAfterSeconds`, `_savedL10n` và `formatCurrency`. Kết luận "giống cũ" dựa trên so từng dòng code.
- **Chưa thử thông báo đẩy**, kể cả khi app chạy nền.
- **Chưa build** bản iOS và Android đầy đủ, chỉ biên dịch phần Dart.
- **Chưa đo hiệu năng**, nên không khẳng định app nhanh hơn.

---

**PHASE 2 kết thúc. Chờ developer xác nhận trước khi sang PHASE 3.**
