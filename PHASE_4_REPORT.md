# PHASE 4 REPORT – Finza mobile

- **Ngày:** 2026-12-25. **Nhánh / commit gốc:** `feature/minimalist` / `8de4158`. Chưa commit.
- Làm từng nhóm, xong nhóm nào dừng chờ xác nhận nhóm đó.

| Nhóm | Trạng thái |
|---|---|
| TASK 1 – Android build | **Xong 4/5 vấn đề**; staging chờ file Firebase |
| TASK 1.6 – Manifest, Facebook | **Xong**, xem `TASK_1_6_REPORT.md` |
| TASK 2 – GetX (D1) | **Xong**; chưa thử nâng cấp tài khoản thật |
| TASK 3 – Business flow | **Đã kiểm bằng test**; 5 lỗi chờ quyết định sửa |
| TASK 4 – Push notification | Chưa bắt đầu |
| TASK 5 – Release verification | Chưa bắt đầu |

---

# TASK 1 – ANDROID BUILD

## Kết quả

| Kiểm tra | Kết quả |
|---|---|
| Production debug (`--debug --flavor production`) | **PASS** (*) |
| Production release (`--release --flavor production`) | **PASS** (*), 69,5 MB |
| Staging debug | **FAIL**: thiếu cấu hình Firebase |
| Staging release | **NOT RUN**: debug chưa đạt |
| Mở app debug và release trên máy ảo Android | **PASS**: tới màn onboarding, không sập, Firebase khởi tạo được |
| Đăng nhập Facebook, Google trên Android | **NOT RUN** |
| `flutter analyze` | **PASS**: 0 error, 0 warning, 12 info cũ |
| `flutter test` | **PASS**: 33/33 |

(*) Build chạy trên bản sao của repo và **ép dùng NDK 27.0.12077973**, vì NDK 28.2.13676358 trên máy tải chưa xong. Phần ép này không có trong repo. Build thẳng từ repo trên máy này sẽ còn dừng ở lỗi NDK, tới khi cài lại NDK 28.2.

## Kiểm tra tương thích trước khi sửa

| Thành phần | Trước | Sau | Căn cứ |
|---|---|---|---|
| `desugar_jdk_libs` | 1.1.5 | 2.1.4 | README và `build.gradle` của `flutter_local_notifications` 21.0.0 dùng đúng bản này |
| Facebook Android SDK | `[4,5)`, ra 4.42.0 | 18.1.3 | `flutter_facebook_auth` 7.1.6 dùng `facebook-login:18.1.3` |
| Kotlin | 2.1.0 | 2.2.20 | Bản mẫu của Flutter 3.41.4 (`templateKotlinGradlePluginVersion`) |
| Android Gradle Plugin / Gradle | 8.6.1 / 8.7 | Giữ nguyên | Flutter 3.41.4 không báo dưới ngưỡng; build thật đạt |

`pubspec.yaml`, `pubspec.lock` và package Dart không đổi.

## Từng vấn đề

### 1.1 `desugar_jdk_libs` – PASS
- **Nguyên nhân:** plugin thông báo yêu cầu bản từ 2.1.4, dự án khai 1.1.5.
- **File đã sửa:** `android/app/build.gradle`.
- **Giải pháp:** đổi thành 2.1.4.
- **Kiểm tra:** build lại, lỗi `checkProductionDebugAarMetadata` mất, build đi tiếp tới lỗi 1.2.
- **Rủi ro còn lại:** chưa thử trên Android đời cũ, nơi thư viện này có tác dụng nhiều nhất.

### 1.2 `xmlns:tools` trong manifest – PASS
- **Nguyên nhân:** commit `3074418` thêm `tools:node="remove"` mà không khai báo `xmlns:tools`.
- **File đã sửa:** `android/app/src/main/AndroidManifest.xml`.
- **Giải pháp:** thêm khai báo vào thẻ `manifest`.
- **Kiểm tra:** manifest đọc được, build đi tiếp tới lỗi 1.3. APK release không còn quyền `com.google.android.gms.permission.AD_ID`, đúng ý dòng gốc.
- **Rủi ro còn lại:** Facebook SDK vẫn thêm các quyền `ACCESS_ADSERVICES_*`. Cần tính tới khi khai báo quyền riêng tư trên Google Play.

### 1.3 Xung đột Facebook SDK – PASS (build)
- **Nguyên nhân:** `[4,5)` kéo các module 4.42.0, trộn với bản 18.1.3 của plugin nên thiếu tài nguyên màu.
- **File đã sửa:** `android/app/build.gradle`.
- **Giải pháp:** ghim 18.1.3 cho trùng plugin. Không bỏ dòng, theo quy tắc không xóa code.
- **Kiểm tra:** lỗi `processProductionDebugResources` mất, build đi tiếp tới lỗi 1.4.
- **Rủi ro còn lại:** khi nâng `flutter_facebook_auth` phải đổi số này theo. Code native của app không dùng trực tiếp SDK, nên sau này có thể cân nhắc bỏ dòng.

### 1.4 Kotlin và Firebase Auth – PASS (build)
- **Nguyên nhân:** `firebase-auth` 24.1.0 biên dịch bằng Kotlin 2.3.0; Kotlin 2.1.0 không đọc được.
- **File đã sửa:** `android/settings.gradle`.
- **Giải pháp:** đổi plugin Kotlin thành 2.2.20.
- **Kiểm tra:** production debug và release build đạt.
- **Rủi ro còn lại:** log release vẫn có một dòng báo lệch phiên bản Kotlin của `firebase-auth`, nhưng build kết thúc với mã 0. Đăng nhập Google trên Android chưa thử.

### 1.5 Firebase staging – FAIL, chưa sửa
- **Nguyên nhân:** flavor staging có mã gói `com.duongvu.finza.staging`. `google-services.json` chỉ có `com.duongvu.finza` và `com.devcujx.finza.app`.
- **File đã sửa:** không có. Không tự tạo hay đoán cấu hình Firebase.
- **Hệ quả:** `flutter build apk` không kèm `--flavor` cũng lỗi, vì nó build cả staging.
- **Cần từ developer:** thêm app Android `com.duongvu.finza.staging` trong Firebase (kèm SHA-1 nếu staging cần đăng nhập Google), tải `google-services.json` mới và đặt vào `android/app/src/staging/`.

## Phát hiện mới khi mở app (N1, N2 đã sửa ở TASK 1.6)

| # | Vị trí | Vấn đề | Đề xuất |
|---|---|---|---|
| N1 | `android/app/src/main/AndroidManifest.xml:32-33` | Facebook app id và client token nằm trong `MainActivity`, SDK chỉ đọc ở mức `application`. Log cả debug và release: `A valid Facebook app id must be set`. Đăng nhập Facebook trên Android nhiều khả năng không chạy | Chuyển hai dòng `meta-data` ra ngay trong thẻ `application` |
| N2 | `AndroidManifest.xml:12` | `android:label="app"`, nên người dùng thấy tên "app", kể cả ở hộp xin quyền | Dùng `@string/app_name` ("Finza") |
| N3 | `android/app/build.gradle` | Release ký bằng khóa debug (D16), chưa phát hành được | Developer cung cấp keystore phát hành |

Cả ba đều có từ trước. N1 và N2 không nằm trong 5 vấn đề được giao nên tôi không tự sửa.

## Việc cần developer
1. Cài lại NDK 28.2.13676358 trong Android Studio, SDK Manager.
2. Cung cấp `google-services.json` cho staging.

---

# TASK 2 – GETX DEPENDENCY (D1)

## Kết quả

| Kiểm tra | Kết quả |
|---|---|
| Tái hiện lỗi với code cũ, màn thật | Có: `"ProfileController" not found` khi mở tab Cá nhân |
| Cùng kịch bản với code mới, màn thật | **PASS** |
| 5 test mới | **PASS** 5/5 (code cũ: 3 trong 5 không đạt) |
| Toàn bộ test | **PASS** 38/38 |
| `flutter analyze` | **PASS**: 0 error, 0 warning, 12 info cũ |
| Nâng cấp tài khoản dùng thử thật trên app | **NOT RUN**: cần backend và tài khoản test |

"Màn thật" là dựng `NavigationView`, `ProfileView` cùng route thật bằng widget test, chưa phải app chạy trên máy.

## Nguyên nhân

| Mục | Nội dung |
|---|---|
| Nơi đăng ký | `NavigationBinding` (route `/home`, `/navigationMenu`) và `ProfileBinding` (route `/profile`) |
| Vòng đời | GetX gắn controller vào route đang mở lúc nó được tạo, và xóa khi route đó hủy |

1. `Get.offAllNamed(home)` gỡ trang chủ cũ. GetX đánh dấu controller của nó là sắp bị xóa, nhưng vẫn còn đăng ký.
2. Binding của trang chủ mới chạy. `Get.isRegistered` trả `true` nên binding không đăng ký gì.
3. Trang chủ cũ hủy, GetX xóa controller. Trang chủ mới không còn controller nào.

GetX đã có sẵn cơ chế: `lazyPut` thay controller sắp bị xóa bằng cái mới, còn controller đang sống thì giữ nguyên. Điều kiện `isRegistered` đã chặn cơ chế này.

## Giải pháp

- **File đã sửa:** `lib/src/feature/navigation/navigation_binding.dart`, `lib/src/feature/profile/profile_binding.dart`.
- **File thêm:** `test/navigation/navigation_binding_test.dart`.
- **Cách sửa:** bỏ điều kiện `isRegistered`, luôn gọi `lazyPut`.

| Cách khác | Vì sao không chọn |
|---|---|
| `fenix: true` | Đã thử, trượt 4/5 test: màn giữ controller cũ còn `Get.find` tạo cái mới, và controller không được giải phóng khi rời trang chủ |
| `permanent: true` | Không thử. Controller sống qua cả đăng xuất, giữ lại tab và lựa chọn của tài khoản trước |

**Không tạo thêm instance, có test:** màn và `Get.find` dùng chung một instance; mở màn khác đè lên trang chủ vẫn giữ controller cũ; rời trang chủ thì controller được giải phóng.

## Thay đổi hành vi

Sau khi nâng cấp tài khoản dùng thử, app mở ở **tab Trang chủ**. Trước đây app giữ tab cũ (thường là Cá nhân) vì còn dùng controller sắp bị xóa. Loại tiền chọn ở Hồ sơ vốn chỉ nằm trong bộ nhớ nên trở về mặc định.

## Rủi ro còn lại

- **GetX 4.7.3 gọi nhầm `onClose`:** sau khi thay, hàm này chạy trên controller mới, không chạy trên cái cũ (đã kiểm bằng test tạm). Dự án chưa có `onClose` nào nên chưa ảnh hưởng. Đã ghi chú trong `navigation_binding.dart`.
- Chưa thử trên máy với tài khoản dùng thử thật.
- **Quan sát thêm, chưa xử lý:** khi dựng tab Cá nhân ở bề rộng 390, test báo hai chỗ tràn ngang (24 và 115 điểm ảnh), có cả ở code cũ. **Đã xem ở TASK 3: không tái hiện** khi font thay thế được nạp xong.

---

# TASK 3 – BUSINESS FLOW

## Kết quả

Toàn bộ dùng repository giả hoặc bộ nhớ giả trong test. Không gọi API, không ghi dữ liệu thật. PASS nghĩa là logic đạt trong test, **không phải** đã chạy với backend.

| Luồng | Logic trong test | Test mới | Với backend, trên máy |
|---|---|---|---|
| Login | **PASS** | 9 | NOT RUN |
| Resend code | **FAIL** một trường hợp (F3) | 7, đều đạt | NOT RUN |
| Account setup | **FAIL** khi đổi tài khoản trên cùng máy (F1) | 4, đều đạt | NOT RUN |
| Budget, kế hoạch chi tiêu | **PASS** phần tính toán; dữ liệu là mẫu (F6) | 8 | Không có API để thử |
| Schedule | **FAIL** khi sửa hoạt động (F2, F4) | 7, đều đạt | Không có API để thử |
| Profile, đăng xuất | **PASS** phần đã có chức năng; nhiều mục chưa làm (F6) | 2 | NOT RUN |

- Toàn bộ test: **PASS** 75/75 (trước đó 38). `flutter analyze`: 0 error, 0 warning, 12 info cũ.
- Thử ngược: làm hỏng 8 chỗ trong bản sao, test tương ứng đều báo lỗi cả 8.
- Test mới chỉ giữ hành vi đúng. Các lỗi dưới đây được tái hiện bằng test tạm ngoài repo, chưa có test trong repo.

## Lỗi đã tái hiện (chưa sửa, chờ xác nhận)

### F1. Tài khoản sau thấy kế hoạch tiền của tài khoản trước – nặng (là D2 trong audit)
- **Tái hiện:** A thiết lập thu nhập 50.000.000. B là tài khoản mới, thiết lập 10.000.000 trên cùng máy. App dùng kế hoạch **50.000.000** cho B.
- **Nguyên nhân:** `resetSetup()` chỉ xóa `onboarding_setup_config`, không xóa `spending_pattern_versions`. Đăng xuất cũng không xóa. Khóa lưu không gắn tài khoản.
- **Đề xuất:** gắn mã tài khoản vào khóa lưu. Không xóa khi đăng xuất, vì kế hoạch đã sửa chỉ thấy lưu trên máy. Cần quyết định dữ liệu cũ chưa gắn tài khoản thuộc về ai.

### F2. Sửa hoạt động làm mất giờ kết thúc – vừa
- **Tái hiện:** mở "Làm project" 14:00–17:00, bấm Lưu mà không đổi gì. Thành **14:00–15:00**.
- **Nguyên nhân:** `schedule_view.dart`, nút Lưu luôn đặt giờ kết thúc = giờ bắt đầu + 1. Form không có ô giờ kết thúc.
- **Đề xuất:** khi sửa, giữ nguyên thời lượng cũ.

### F3. Mã hết hạn thì thời gian chờ của server bị bỏ qua – nhẹ
- **Tái hiện:** mã đã hết hạn, bấm gửi lại, server báo chờ 300 giây. Nút vẫn bấm được ngay.
- **Nguyên nhân:** `canResend` trả `true` khi `isExpired`, dù `secondsToResend` là 300. Server vẫn chặn nên không gửi thừa mã, người dùng chỉ nhận lại cảnh báo.
- **Đề xuất:** tính `canResend` chỉ theo `secondsToResend`, và cho về 0 khi mã hết hạn.

### F4. Sửa hoạt động có nhắc "1 ngày trước" bị lỗi – nhẹ (là D10)
- **Tái hiện:** mở sửa "Thanh toán tiền nhà", `DropdownButton` báo assertion. Chỉ xác nhận ở bản debug.
- **Nguyên nhân:** danh sách nhắc không có giá trị này. Người dùng không tự chọn được nó, chỉ dữ liệu mẫu có.
- **Đề xuất:** thêm lựa chọn vào danh sách.

### F5. Nâng cấp dùng thử mà server trả rỗng thì app im lặng – nhẹ
- **Tái hiện:** `upgradeTrial` trả `null`: màn đứng yên, không có thông báo.
- **Đề xuất:** báo lỗi chung như màn đăng nhập.

## F6. Phần chưa làm, cần biết trước khi phát hành (theo code)

- **Ngân sách và Lịch dùng dữ liệu mẫu tháng 09/2026**, chỉ nằm trong bộ nhớ, mất khi khởi động lại. Màn Ngân sách mở ở 09/2026, nên kế hoạch vừa thiết lập tháng 12 chưa hiện; app hiện 15.000.000 mặc định.
- **Hồ sơ:** Xóa tài khoản, Liên hệ, Chính sách, Điều khoản bấm không có tác dụng. Loại tiền và múi giờ không được lưu. App Store yêu cầu app có tạo tài khoản phải cho xóa tài khoản trong app, nên đây là rủi ro bị từ chối.

## Đã xem và không phải lỗi

- Tự chia chỉ dùng 55% ngân sách: PYC-07 ghi rõ là tỉ lệ tạm, không tính là lỗi (D9).
- Tràn ngang ở tab Cá nhân: không tái hiện ở bề rộng 320, 390, 430, cả tiếng Việt và tiếng Anh. Test dùng Roboto thay Poppins, nên vẫn cần nhìn trên máy thật.

## File đã thay đổi

Chỉ trong `test/`, không đổi `lib/`: thêm `auth/` (2), `budget/`, `spending_pattern/`, `schedule/`, `profile/`, `onboarding_setup/setup_flow_test.dart`, `support/memory_spending_pattern_repository.dart`; thêm 1 test vào `data/session_manager_test.dart`.

## Rủi ro còn lại

- Chưa kiểm với backend thật: định dạng response, email mã xác nhận, đăng nhập mạng xã hội.
- Chưa thao tác các luồng này trên máy ảo hay máy thật trong TASK 3.
