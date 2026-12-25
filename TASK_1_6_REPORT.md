# TASK 1.6 REPORT – Android Manifest Cleanup

- **Ngày:** 2026-12-25. **Nhánh / commit gốc:** `feature/minimalist` / `8de4158`. Chưa commit.
- **File đã sửa:** `android/app/src/main/AndroidManifest.xml`; `ios/Runner/Info.plist` (chỉ để tắt sự kiện tự động, mục Rủi ro 1).

## Kết quả

| Mục | Kết quả |
|---|---|
| N1 – Vị trí cấu hình Facebook | **PASS** |
| N2 – Tên app | **PASS** |
| N3 – Signing | Không sửa, chờ keystore |
| Build production debug | **PASS** (*) |
| Mở app trên máy ảo Android | **PASS** |
| Đăng nhập Facebook thật | **NOT RUN** |
| Production release sau thay đổi này | **NOT RUN**, không nằm trong yêu cầu |

(*) Build trên bản sao của repo, ép dùng NDK 27 vì NDK 28.2 trên máy tải chưa xong. Phần ép này không có trong repo.

## N1 – Facebook

- **Nguyên nhân:** hai thẻ `meta-data` nằm trong `MainActivity`, còn SDK chỉ đọc ở mức `application`.
- **Giải pháp:** chuyển hai thẻ ra ngay trong `application`. Vẫn dùng `@string/facebook_app_id` và `@string/facebook_client_token`; `strings.xml` không đổi.
- **Kiểm tra:**
  - Manifest đúng cú pháp. Mỗi thẻ Facebook có đúng một lần, cả trong source và trong APK.
  - App id là số, `fb_login_protocol_scheme` khớp dạng `fb` + app id, client token đúng định dạng.
  - Lỗi `A valid Facebook app id must be set` không còn trong log.
  - SDK đã tạo dữ liệu cài đặt của nó trong máy, tức là khởi tạo được.

## N2 – Tên app

- **Giải pháp:** `android:label="app"` đổi thành `@string/app_name`.
- **Kiểm tra:** `app_name` là "Finza", chỉ khai báo một nơi. APK, hộp xin quyền thông báo và trang thông tin app trong Cài đặt đều hiện "Finza".
- **Flavor:** `build.gradle` không đổi trong bước này. Staging sẽ dùng cùng tên "Finza", trước đây cũng cùng tên "app" với production.

## Rủi ro và điều cần biết

1. **Đã tắt gửi sự kiện tự động trên Android** theo quyết định của developer (2026-12-25), bằng thẻ `com.facebook.sdk.AutoLogAppEventsEnabled` = `false` trong `application`.
   - Build lại production debug: PASS, thẻ có trong APK. App mở được, không có lỗi app id.
   - Trước khi tắt, SDK tạo file `AppEventsLogger.persistedevents` chờ gửi. Sau khi tắt, file này không còn được tạo, kể cả khi đưa app xuống nền.
   - Thử khi máy ảo tắt mạng, chưa soi lưu lượng mạng thật.
   - **iOS cũng đã tắt** theo quyết định của developer: thêm `FacebookAutoLogAppEventsEnabled` = `false` vào `Info.plist`, đúng khóa mà FBSDKCoreKit 18.0.2 quy định. Build simulator debug: PASS, khóa có trong app. App mở được tới onboarding trên máy ảo tạm. Chưa soi lưu lượng mạng.
2. **Đăng nhập Facebook chưa được xác nhận.** Cần thử bằng tài khoản thật, và mã băm khóa ký của app phải có trong trang Facebook Developer.
3. **Log còn một cảnh báo của Facebook** về khai báo gói cho Android 11 trở lên. Manifest đã có thẻ `queries` cho Facebook và máy ảo không cài app Facebook, nên chưa rõ cảnh báo này có ảnh hưởng không. Cần thử trên máy có cài app Facebook.

## Chờ developer
- Xác nhận để sang TASK 2.
