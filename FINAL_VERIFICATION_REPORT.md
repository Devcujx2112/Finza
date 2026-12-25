# FINAL VERIFICATION REPORT – Finza mobile (PHASE 3)

- **Ngày:** 2026-12-25. **Nhánh / commit gốc:** `feature/minimalist` / `8de4158`. Thay đổi của PHASE 2 chưa commit.
- **Kết luận: NEEDS REVIEW.** Không thấy lỗi mới do PHASE 2. Tuy nhiên Android **không build được với cấu hình hiện tại của dự án** (lỗi có từ trước PHASE 2), và nhiều luồng chưa chạy trên app thật.
- **Không sửa source** trong phase này. Mã băm của mọi file git thấy được trong workspace giống nhau trước và sau khi kiểm tra; chỉ thêm file báo cáo này.

**Cách làm:** so hai bản, *trước* (commit `8de4158`) và *sau* (workspace hiện tại). Build và test bổ sung chạy trên bản sao ở thư mục tạm.
**SDK:** Flutter 3.41.4 trong thư mục FVM. Dự án không có `.fvmrc`, nên gọi thẳng SDK mà `android/local.properties` đang trỏ tới, thay cho lệnh `fvm flutter`.

## A. Tổng quan

| Mục | Số lượng |
|---|---|
| File Dart được analyze | 191 (185 trong `lib`, 6 trong `test`) |
| File thay đổi trong PHASE 2 | 30 (20 sửa, 10 xóa), +139 / −1.128 dòng |
| Nhóm refactor | 3: xóa file, xóa thành phần thừa, gộp trùng và tối ưu nhỏ |
| File thay đổi ngoài `lib/` | 0 |

## B. Static Analysis

**Flutter Analyze: PASS** (không có error, warning)

| Mức | Trước | Sau |
|---|---|---|
| Error | 0 | 0 |
| Warning | 0 | 0 |
| Info | 20 | 12 |

- **Mới phát sinh: 0**, đã so từng mục giữa hai bản.
- 12 mục info đều có từ trước: 11 `withOpacity`, 1 `encryptedSharedPreferences`.
- 8 mục mất đi thuộc 3 file đã xóa.

## C. Build Verification

| Platform | Configuration | Result |
|---|---|---|
| Android | Debug | **FAIL**: lỗi cấu hình Android có từ trước PHASE 2 |
| Android | Release | **NOT RUN** với cấu hình gốc, vì debug chưa đạt |
| iOS | Simulator (Debug) | **PASS** |

**Android: chạy lại bằng NDK 27.0.12077973 theo yêu cầu của developer**

- NDK 28.2.13676358 trên máy tải chưa xong (thư mục chỉ có 4 KB). Lần chạy đầu dừng ở đây, bản trước PHASE 2 cũng vậy.
- Ép app và mọi plugin dùng NDK 27 thì qua được bước này. Sau đó build dừng vì lỗi cấu hình của chính dự án.
- Để tìm hết lỗi, tôi sửa lần lượt **chỉ trên bản sao tạm**. `android/` trong repo không đổi.

| # | Vị trí | Lỗi | Thay đổi thử trên bản sao |
|---|---|---|---|
| 1 | `android/app/build.gradle:66` | `flutter_local_notifications` cần `desugar_jdk_libs` từ 2.1.4, đang khai 1.1.5 | Đổi thành 2.1.4 |
| 2 | `android/app/src/main/AndroidManifest.xml:1,4` | Dùng `tools:node` nhưng thiếu khai báo `xmlns:tools`, có từ commit `3074418` | Thêm `xmlns:tools` vào thẻ `manifest` |
| 3 | `android/app/build.gradle:65` | `facebook-android-sdk:[4,5)` kéo bản 4.42 cũ, xung đột với bản 18.1.3 của `flutter_facebook_auth` | Bỏ dòng này |
| 4 | `android/settings.gradle:25` | Kotlin 2.1.0 không đọc được `firebase-auth` 24.1.0 (biên dịch bằng 2.3.0) | Đổi thành 2.2.20 |
| 5 | `android/app/google-services.json` | Không có gói `com.duongvu.finza.staging` | Chưa xử lý được, cần tải file mới từ Firebase |

**Kết quả build thử, sau thay đổi 1–4 và NDK 27** (không phải kết quả của cấu hình gốc):

| Lệnh | Kết quả |
|---|---|
| `build apk --debug --flavor production` | Thành công |
| `build apk --release --flavor production` | Thành công, 69,4 MB, ký bằng khóa debug (D16) |
| `build apk --debug` (gồm cả staging) | Thất bại vì lỗi 5 |

- `lib/` của bản build thử giống hệt workspace, nên code Dart sau PHASE 2 biên dịch được cho Android cả debug và release.
- **Không phải do PHASE 2:** PHASE 2 không đổi file nào trong `android/` hay `pubspec`.
- Log bản release vẫn có dòng cảnh báo lệch phiên bản Kotlin của `firebase-auth`, dù build kết thúc với mã 0.
- **Chưa cài APK** lên máy Android, nên chưa biết app chạy đúng hay không.

**iOS**
- Build xong trong 257,6 giây từ đúng source hiện tại.
- App mở được trên một máy ảo iPhone 17 tạm (đã xóa sau khi thử), hiện đúng màn onboarding đầu tiên, Firebase khởi tạo thành công, không thấy exception trong log.

## D. Dependency Verification

| Câu hỏi | Kết quả |
|---|---|
| Controller khởi tạo đúng nơi | Đạt. Mọi `Get.put`, `Get.lazyPut` còn lại giống bản trước |
| `Get.find` có nơi đăng ký | Đạt, trừ tình huống D1 có từ trước |
| Tag bị đổi | Không. Dự án không dùng tag |
| Controller mất dependency | Không |
| Tạo thừa instance | Không có nguy cơ mới. Budget và Schedule vẫn `Get.put` trong `initState` như cũ (C5) |
| Tài nguyên không hủy | Không có chỗ mới. C1 và Worker trong `BudgetController` có từ trước |

- **Khác biệt duy nhất:** mất `MainBinding`, lớp không route nào dùng, cùng hai `dispose` nằm trong widget đã xóa.
- **Đã chạy thật:** mở và đóng 6 route có binding, dùng binding thật và trang giả. Controller được tạo khi mở, hủy khi đóng, kết quả trước và sau giống hệt.
- **Lifecycle:** `onInit`, `ever` không đổi; dự án không có `onReady`, `onClose`.
- **Lỗi D1 vẫn còn:** sau `offAllNamed(home)`, `BottomBarController` và `ProfileController` biến mất ở cả hai bản. PHASE 2 không gây ra và không sửa lỗi này.

## E. API & Business Logic

| Mục | Kết quả | Cơ sở |
|---|---|---|
| Endpoint, HTTP method, tham số, body | Không đổi | `data/network` không có thay đổi |
| Response model, JSON | Không đổi | `lib/models` không có thay đổi |
| Repository, lưu token | Không đổi | `data/repositories`, `data/local` không có thay đổi |
| Xử lý lỗi `retryAfterSeconds` | Tương đương | Test 11 dạng dữ liệu (rỗng, sai kiểu, 0, âm...), kết quả khớp cách viết cũ |
| Async: ngôn ngữ của thông báo đẩy | Tương đương theo code | Cùng lệnh, cùng thứ tự `await`; chưa nhận push thật |
| Định dạng tiền ở Ngân sách | Giống hệt | 10 giá trị, so tới từng ký tự |
| Tổng chi, còn lại, phần trăm, nhóm theo ngày, dấu trên lịch | Giống hệt | Chạy controller thật ở cả hai bản |

Không gọi API nào và không ghi dữ liệu thật.

## F. Test Results

| Loại | Kết quả |
|---|---|
| Unit Test | **PASS** 33/33. Bản trước cũng 33/33, cùng tên test |
| Widget Test | **NOT RUN**: repo không có widget test |
| Integration Test | **NOT RUN**: repo không có thư mục `integration_test` |

**Kiểm tra bổ sung** (viết ở thư mục tạm, không thêm vào repo): dựng màn bằng code trước và sau rồi so ảnh.

| Màn | Trường hợp | Kết quả |
|---|---|---|
| Onboarding | Dọc (2 trang), ngang; sáng và tối | 6/6 ảnh trùng |
| Khoản chi cố định | Trống, có dữ liệu; sáng và tối; mở form thêm; xóa một dòng | 6/6 ảnh trùng |
| Chia ngân sách | Tự động, tự nhập; có và không có danh mục riêng; sáng và tối | 8/8 ảnh trùng |
| Bảng chọn `BottomNavigation.showPicker` | Sáng và tối | 2/2 ảnh trùng |

- 22/22 ảnh giống nhau từng byte.
- **Giới hạn:** font Poppins không tải được khi test offline, nên 8 ca (onboarding, bảng chọn) bị framework báo lỗi font ở **cả hai bản**. Ảnh vẫn được chụp và so, nhưng chữ Poppins và icon hiện thành ô vuông. Bố cục và màu đã được so; hình dáng chữ ở các ca đó thì chưa.

**Navigation:** 18 route, không trùng tên; tham số điều hướng không đổi. Phần bị bỏ chỉ là tên route không dùng và `menuAdmin`.

**State:** số chỗ dùng `.obs`, `Obx`, `setState` trong 20 file đã sửa không đổi. Dự án không dùng `GetBuilder`.

## G. Git Diff Review

**Thay đổi hợp lệ**
- 30 file khớp với `REFACTOR_REPORT.md`.
- Tên các thành phần đã xóa không còn xuất hiện ở đâu trong repo.
- `pubspec`, code sinh, `android/`, `ios/` không đổi.

**Thay đổi ngoài phạm vi:** không có.

**Vấn đề còn tồn tại, đều có từ trước PHASE 2**
- HIGH RISK: D0 (khóa Apple trong lịch sử git), D1, D2, D3, D4, D5, D6/B5, D7, D14.
- Các mục REVIEW trong `AUDIT_REPORT.md`.
- Năm lỗi cấu hình Android ở mục C; NDK 28.2 trên máy tải chưa xong.

## H. Final Assessment

**Tổng thể: NEEDS REVIEW**

| Phần | Đánh giá |
|---|---|
| Static analysis, unit test | VERIFIED |
| Phạm vi git diff | VERIFIED |
| Đăng ký và vòng đời GetX (so trước/sau) | VERIFIED |
| Hợp đồng API, model, JSON | VERIFIED: các file này không đổi |
| Build iOS simulator | VERIFIED |
| Bố cục các màn đã gộp code | VERIFIED trong giới hạn font ở mục F |
| Code Dart biên dịch cho Android | VERIFIED bằng build thử |
| Build Android với cấu hình hiện tại | FAILED, có từ trước PHASE 2 |
| Thông báo đẩy | NEEDS REVIEW |
| Luồng thật có đăng nhập: gửi lại mã, setup, Ngân sách, Lịch, Hồ sơ | NEEDS REVIEW |
| Tablet, iPhone thật, bản iOS release | NEEDS REVIEW |

Phần FAILED duy nhất là cấu hình Android. Nó không do PHASE 2 gây ra, nên đánh giá PHASE 2 giữ ở NEEDS REVIEW.

**Cần làm để đóng các mục còn lại**
1. Sửa lỗi 1–4 ở mục C, bổ sung gói staging trong Firebase, cài lại NDK 28.2 (hoặc chốt dùng NDK 27), rồi build lại và thử đăng nhập Facebook, Google trên Android.
2. Đăng nhập tài khoản test với backend dev, đi qua các luồng ở bảng trên.
3. Gửi một push `TRIAL_EXPIRING` khi app chạy nền.

Báo cáo này không khẳng định dự án hết lỗi, chỉ kết luận trong phạm vi đã kiểm tra.
