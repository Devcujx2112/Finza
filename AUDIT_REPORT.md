# AUDIT REPORT – Finza mobile (PHASE 1, chỉ đọc)

- **Ngày:** 2026-12-25. **Nhánh / commit:** `feature/minimalist` / `8de4158`.
- **Phạm vi:** app Flutter `Finza mobile`. Backend Java không thuộc phạm vi, chỉ tra vài endpoint để đối chiếu.
- **Thay đổi trong repo:** chỉ thêm file này. Mọi phép thử chạy trên bản sao ở thư mục tạm.
- **Giả định tải:** app cá nhân, một người dùng trên một máy. Rủi ro chính là sai phiên đăng nhập, lộ dữ liệu và mất dữ liệu, không phải tải đồng thời.

## Cách đọc

| Nhãn | Nghĩa |
|---|---|
| **SAFE** | Sửa hoặc xóa ít rủi ro, vẫn phải chạy lại analyze và test |
| **REVIEW** | Cần người hiểu nghiệp vụ xem trước khi sửa |
| **HIGH RISK** | Đụng tới phiên đăng nhập, dữ liệu người dùng hoặc nhiều nơi phụ thuộc |

Nhóm: **A** Dead code, **B** Duplicate, **C** Performance, **D** Architecture (gồm cả lỗi logic và bảo mật).

Bằng chứng: **[Thử]** = đã tái hiện bằng test hoặc kiểm bằng lệnh. **[Đọc]** = kết luận từ đọc code, chưa chạy app để xem.
Đường dẫn viết gọn: `feature/`, `data/`, `core/` nằm trong `lib/src/`.

## Số liệu

| Hạng mục | Kết quả |
|---|---|
| File Dart trong `lib` | 195 (đều nằm trong đồ thị import và `dart analyze`) |
| File Dart trong `test` | 6 |
| Tổng số dòng Dart (gồm code sinh và test) | 33.474 |
| File không thể đi tới từ `main.dart` | 22 file, 1.236 dòng |
| `dart analyze` (bật thêm 4 lint) | 86 mục mức info, 0 error, 0 warning: 47 `discarded_futures`, 20 `deprecated_member_use`, 12 `unawaited_futures`, 6 `unreachable_from_main` (báo nhầm), 1 `cancel_subscriptions` |
| Test có sẵn | 33/33 đạt (Flutter 3.41.4) |
| Key l10n không dùng | 78/459 |

## Nên xử lý trước

| # | Vấn đề | Mức | Mã |
|---|---|---|---|
| 0 | Khóa riêng của Apple (`.p8`) đã được đẩy lên git remote | HIGH RISK | D0 |
| 1 | Tab Cá nhân lỗi sau khi nâng cấp tài khoản dùng thử | HIGH RISK | D1 |
| 2 | Đăng xuất không xóa kế hoạch tiền trên máy, tài khoản sau có thể thấy | HIGH RISK | D2 |
| 3 | Log in token và mật khẩu, không chặn ở bản release | HIGH RISK | D3 |
| 4 | Request có thể treo khi refresh token bị từ chối | HIGH RISK | D4 |
| 5 | Đăng xuất không thu hồi phiên ở server | HIGH RISK | D5 |
| 6 | Trang chủ, Ngân sách, Lịch, Hồ sơ hiển thị dữ liệu giả | HIGH RISK | D7 |
| 7 | Màn đăng nhập chính trống trên tablet | REVIEW | D8 |

---

# 1. Tổng quan kiến trúc

- App chia lớp kiểu Clean Architecture, dùng GetX cho điều hướng, DI và state.
- `domain/` chứa entity, interface repository, usecase. `models/` chứa DTO request/response. `src/data` chứa mạng, lưu trữ, push. `src/feature` chứa màn hình.
- Mạng: `dio` + `retrofit`, đi qua `ApiInterceptor` (gắn token, refresh, xử lý mã phiên).
- Token lưu ở `flutter_secure_storage`. Cấu hình setup và kế hoạch chi tiêu lưu ở `shared_preferences`.
- Khởi động: `main.dart` nạp `.env` → Firebase → Dio → `Get.put` service → `MainController.loadSettings()` → `PushService.init()` → `runApp`.

**Hai kiểu controller cùng tồn tại:**

| Kiểu | Nơi dùng | Vòng đời |
|---|---|---|
| `GetxController` + Binding | Home, Profile, setup, spending pattern, main auth | GetX giữ và xóa theo route |
| `GetxController` tạo bằng `Get.put` trong `initState` | Budget, Schedule | Gắn vào route đang mở, không gắn vào widget |
| Lớp thường + `dispose()` thủ công | Login, Signup, Forgot, New password, Verify code | View tạo và hủy |

Auth, onboarding setup và spending pattern có đủ lớp usecase/repository. Budget và Schedule để dữ liệu ngay trong controller, chưa có repository.

# 2. Cấu trúc thư mục

```text
lib/
├── main.dart
├── domain/        entities (12), repositories (4), usecases (4)
├── models/        DTO + file .g.dart (34)
├── router/        pages, router_name, app_navigation
├── gen/           code sinh của flutter_gen (2)
├── l10n/          code sinh của gen-l10n (3)
└── src/
    ├── core/      color, constant, error, util, widget (18)
    ├── data/      base_response, local, network, push, repositories (21)
    └── feature/   auth, bottom_bar, budget, home, navigation, notification,
                   onboarding, onboarding_setup, profile, schedule,
                   spending_pattern, splash, main_controller, widget, calender
test/              core, data, onboarding_setup, support
```

File viết tay lớn nhất:

| File | Dòng | Số việc đang gộp |
|---|---|---|
| `feature/schedule/schedule_view.dart` | 1.663 | Màn, danh sách, form thêm/sửa, xác nhận xóa |
| `feature/budget/budget_view.dart` | 1.206 | Màn, biểu đồ, form, xác nhận xóa |
| `feature/home/homepage_view.dart` | 1.102 | Màn, sheet tổng kết, dữ liệu giả |
| `feature/schedule/widgets/day_event_sheets.dart` | 922 | 3 sheet của sự kiện ngày |
| `feature/spending_pattern/widgets/plan_sheets.dart` | 674 | 4 sheet |
| `feature/spending_pattern/spending_pattern_edit_view.dart` | 664 | Màn + thanh lưu |
| `feature/onboarding_setup/widgets/category_icons.dart` | 610 | Danh mục emoji + bộ chọn |
| `feature/onboarding_setup/steps/allocation_step.dart` | 610 | Bước chia ngân sách |
| `feature/onboarding_setup/onboarding_setup_controller.dart` | 604 | State, validate, chia tiền, lưu nháp, gửi API |

# 3. Sơ đồ dependency

```mermaid
flowchart TD
  main[main.dart] --> router
  main --> data[src/data]
  main --> feature[src/feature]
  router --> feature
  feature --> domain
  feature --> data
  feature --> core[src/core]
  data --> domain
  data --> models
  models --> domain
  domain -. sai chiều x5 .-> models
  domain -. sai chiều x1 .-> core
  data -. sai chiều x4 .-> feature
  data -. sai chiều x2 .-> router
  core -. sai chiều x1 .-> data
```

**Vòng phụ thuộc:** một vòng 8 file (không tính l10n sinh tự động):

`session_manager` ↔ `push_service` ↔ `login_repository_impl` ↔ `signup_repository_impl` ↔ `auth_flow` ↔ `session_dispute_sheet` ↔ `social_auth_controller` ↔ `trial_guard`

**File nhiều nơi dùng nhất** (sửa phải cẩn thận):

| File | Số file import |
|---|---|
| `l10n/app_localizations.dart` | 58 |
| `core/color/app_colors.dart` | 31 |
| `core/util/design_unit.dart` | 30 |
| `router/router_name.dart` | 25 |
| `core/color/app_palette.dart` | 20 |
| `data/local/token_storage.dart`, `core/error/app_exception.dart` | 16 |

# 4. Controller: khởi tạo, sử dụng, giải phóng

## 4.1 Controller GetX

| Controller | Khởi tạo | Sử dụng | Giải phóng |
|---|---|---|---|
| `MainController` | `Get.put` permanent, `main.dart:47` | `main.dart:64`, `bottom_bar.dart:23`, `profile_controller.dart:6`, `budget_view.dart:31`, `schedule_view.dart:42`, `draggable_ai_chat_button.dart:21`, `spending_pattern_tokens.dart:22`, `auth_flow.dart:16`, `main_auth_controller.dart:40`, `session_manager.dart:96`, `trial_guard.dart:137` | Sống suốt app, đúng ý |
| `BottomBarController` | `lazyPut`, `navigation_binding.dart:9` | `navigation_view.dart:13`, `bottom_bar.dart:22`, `homepage_view.dart:170,178` | Theo route, **có lỗi D1** |
| `ProfileController` | `lazyPut`, `navigation_binding.dart:12`, `profile_binding.dart:8` | `profile_view.dart:22` | Theo route, **có lỗi D1** |
| `OnboardingSetupController` | `lazyPut`, `onboarding_setup_binding.dart:11` | `onboarding_setup_view.dart:35` | Theo route |
| `SpendingPatternEditController` | `lazyPut`, `spending_pattern_binding.dart:17` | `spending_pattern_edit_view.dart:34` | Theo route |
| `MainAuthController` | `lazyPut`, `main_auth_binding.dart:11` | `main_auth_view.dart:22` | Theo route |
| `BudgetController` | `Get.put` trong `initState`, `budget_view.dart:29` | `budget_view.dart` | Theo route đang mở, không theo widget |
| `ScheduleController` | `Get.put` trong `initState`, `schedule_view.dart:40` | `schedule_view.dart` | Như trên |
| `OnboardingController` | **Tạo trực tiếp**, `onboarding_view.dart:21`, không qua GetX | `onboarding_view.dart` | GetX không quản lý; hiện chỉ giữ Rx nên rủi ro thấp |

## 4.2 Controller là lớp thường

| Controller | Khởi tạo | Giải phóng |
|---|---|---|
| `LoginController` | `login_view.dart:27` | `login_view.dart:40` |
| `SignupController` | `signup_view.dart:35` | `signup_view.dart:42` |
| `ForgotPasswordController` | `forgot_password_view.dart:31` | `forgot_password_view.dart:38` |
| `NewPasswordController` | `new_password_view.dart:33` | `new_password_view.dart:41` |
| `VerifyCodeController` | `verify_code_view.dart:34` | `verify_code_view.dart:43`; hủy cả Timer |
| `SocialAuthController` | `login_controller.dart:23`, `signup_controller.dart:26`, `session_dispute_sheet.dart:235` | Không có tài nguyên cần hủy được ghi nhận |
| `SplashPageController` | `splash_page.dart:42`, `onboarding_view.dart:23` | Không cần |

## 4.3 Service và singleton

- `AuthService`, `OnboardingService`, `DeviceService`: `Get.put` ở `main.dart:44-46`, không `permanent`. Lúc đó chưa có route nên GetX không gắn chúng vào route nào.
- Singleton tĩnh: `SessionManager`, `TrialGuard`, `PushService`, `SecureTokenStorage`.

## 4.4 Kết quả rà GetX

| Mục | Kết quả |
|---|---|
| Tag cho controller | Không có |
| `Get.delete` gọi tay | Không có |
| `onClose`, `onReady` | Không có |
| `onInit` | `schedule_controller.dart:35`, `spending_pattern_edit_controller.dart:34`, `budget_controller.dart:37` |
| Worker | 1 cái: `ever(selectedMonth)`, `budget_controller.dart:40`, không giữ tham chiếu. Rx và controller cùng vòng đời nên rủi ro thấp |
| Binding không ai dùng | `MainBinding` |

# 5. Code trùng lặp (nhóm B)

### B1. Bộ màu và kiểu chữ khai báo lại nhiều lần – REVIEW
- **Vị trí:** `budget_view.dart:35-56`, `schedule_view.dart:46-61`, `homepage_view.dart:1058-1074`, `schedule_tokens.dart:15-30`, `spending_pattern_tokens.dart:28-47`.
- **Bằng chứng:** cùng ánh xạ `homeDarkSurface/homeSurface`, `homeDarkSoftSurface/homeSoftSurface`, `homeDarkMutedText/homeMutedText`. Ngoài ra còn `AppPalette` và `SetupPalette`.
- **Lưu ý:** không giống hệt. Màu chữ chính ở `ScheduleTokens` là `colorMenuBar`, ở `SpendingPatternTokens` là `lightTextColor`. Màu viền cũng khác.
- **Đề xuất:** budget và home dùng lại `ScheduleTokens` trước (cùng giá trị). Chưa gộp vào `AppPalette` khi chưa chốt thiết kế.

### B2. Hai bộ sheet thêm/sửa khoản cố định và danh mục – REVIEW
- **Vị trí:** `onboarding_setup/widgets/fixed_expense_sheet.dart` (164 dòng), `custom_category_sheet.dart` (196 dòng), so với `showPlanEntrySheet`, `plan_sheets.dart:473-673`.
- **Bằng chứng:** cùng trường tên + tiền + icon, cùng điều kiện lưu `tên không rỗng && tiền > 0`, cùng giới hạn 40 ký tự.
- **Đề xuất:** gộp hai sheet của setup trước vì gần như giống hệt nhau.

### B3. Quy tắc chia tiền tự động viết hai nơi – REVIEW
- **Vị trí:** `SpendingPattern.withAutomaticSplit`, `spending_pattern.dart:99-119` và `onboarding_setup_controller.dart:385-402`.
- **Bằng chứng:** cùng công thức `((budget * share) / 1000).round() * 1000`.
- **Đề xuất:** một hàm trong `domain`, hai nơi cùng gọi. Sửa cùng D9.

### B4. Thêm/sửa/xóa khoản và kiểm tra hợp lệ viết hai nơi – REVIEW
- **Vị trí:** `onboarding_setup_controller.dart` và `spending_pattern_edit_controller.dart` + `spending_pattern_usecase.dart`.
- **Rủi ro:** đổi quy tắc một nơi thì nơi kia sai lệch.

### B5. Lưu token sau khi refresh viết hai nơi – HIGH RISK
- **Vị trí:** `ApiInterceptor._refreshToken`, `api_interceptor.dart:197-226` và `PushService._checkSessionReplaced`, `push_service.dart:207-226`.
- **Đề xuất:** gộp cùng lúc với D6.

### B6. Các đoạn nhỏ – SAFE

| Vị trí | Trùng gì |
|---|---|
| `allocation_step.dart:537` và `fixed_expenses_step.dart:250` | Lớp `_RowAction` giống nhau |
| `allocation_step.dart:569` và `fixed_expenses_step.dart:315` | Ô "Thêm" (`_AddCustomTile` / `_AddTile`) |
| `setup_fields.dart:12` và `plan_amount_field.dart:12` | Ô nhập tiền có phân cách nghìn |
| `onboarding_view.dart:95-120` và `:151-176` | Danh sách trang onboarding, bản dọc và ngang |
| `forgot_password_controller.dart:37-43` và `verify_code_controller.dart:104-113` | Xử lý `retryAfterSeconds` |
| `push_service.dart:61-64` và `:82-85` | Lấy l10n theo ngôn ngữ |
| `budget_controller.dart:316-318` và `setup_currency.dart:13` | Định dạng tiền |
| 6 view dùng `AdaptivePage` | 4 hàm cùng trả một màn |

# 6. Code có khả năng dư thừa (nhóm A)

**Chưa xóa gì.** "Không thể đi tới" nghĩa là không có chuỗi import nào từ `main.dart`; test cũng không dùng.

### A1. File không thể đi tới từ `main.dart` – 22 file, 1.236 dòng

| Nhóm | File | Mức |
|---|---|---|
| Widget cũ | `feature/widget/custom_calender.dart` (407), `country_code_picker.dart` (173), `form_notification_message.dart` (145), `home_drawer.dart` (15), `code_phone_number.dart` (15) | SAFE |
| File rỗng/khung | `feature/calender/calender_view.dart` (0), `feature/home/homepage_controller.dart` (1), `feature/notification/notification_controller.dart` (5), `core/constant/utils.dart` (14) | SAFE |
| Binding cũ | `feature/main_controller/main_binding.dart` (15); `main.dart:47` đã làm thay | SAFE |
| Entity | `domain/entities/categories/categories.dart`, `country_code/country_code.dart`, `monthly_expenses/monthly_expenses.dart`, `onboarding_setup/budget.dart` | REVIEW |
| Model (mỗi cái kèm `.g.dart`) | `models/categories/categories_model`, `models/monthly_expenses/monthly_expenses_model`, `models/onboarding/budget_model`, `models/response/base_response_model` | REVIEW |

Entity và model để REVIEW vì có thể đang chờ API ngân sách. Cần hỏi người phụ trách.

### A2. Thành phần chỉ xuất hiện đúng một lần (chính chỗ khai báo)

| File | Thành phần | Mức |
|---|---|---|
| `data/network/api_path.dart:12,20-22` | `resetPassword`, `integration`, `getProfile`, `getListCountryCode` | REVIEW |
| `data/network/api_path.dart:13,19` | `logout`, `deleteAccount`: không được gọi, nhưng là chức năng còn thiếu (D5, D7) | REVIEW, đừng xóa |
| `router/router_name.dart:8,17` | `setting`, `admin`: không có route thật; còn dòng comment ở `pages.dart:56-57` | SAFE |
| `bottom_bar_controller.dart:13` | `menuAdmin` | SAFE |
| `budget_controller.dart:63,175` | `isViewingCurrentMonth`, `maxDailyTotalInMonth` | SAFE |
| `schedule_controller.dart` | `selectedDateItems`, `hasEventsOnDate`, `selectedDateEvents` | SAFE |
| `main_controller.dart:32` | getter `isLoggedIn` (biến bên trong vẫn dùng) | SAFE |
| `profile_controller.dart:17-18,96` | `is24hFormat`, `set24hFormat`, `setSelectedTimezone` | REVIEW |
| `onboarding_setup_usecase.dart:57` | `readSetup` | SAFE |
| `setup_palette.dart:21,28` | `controlOutline`, `actionDisabledFill` | SAFE |
| `spending_pattern_tokens.dart:82,92,96` | `dangerSoft`, `noticeSurface`, `noticeBorder` | SAFE |
| `core/constant` | `ConstantsScreenSize`, `ConstantsFontSize` | SAFE |
| `core/color/app_colors.dart:13,15,25,26,28-31,33,36,46,50,51,91-94` | Màu không dùng (đếm theo tên) | SAFE |
| `data/local/token_storage.dart:25-26,147-151` | Lưu/đọc cờ sinh trắc học: có hàm nhưng không ai gọi | REVIEW, xem D7 |
| `day_event_model.dart:185,197` | `toJson`, `fromJson` | REVIEW |

### A3. Tham số không ai đọc – SAFE
- **Vị trí:** `'purpose'` ở `forgot_password_controller.dart:34`, `signup_controller.dart:105`.
- **Bằng chứng:** `VerifyCodeView._fromArguments` (`verify_code_view.dart:32-39`) chỉ đọc `email`, `request`, `upgrade`.

### A4. Widget chỉ dùng hàm tĩnh – SAFE
- **Vị trí:** `BottomNavigation`, `feature/widget/bottom_navigation.dart:7-220`.
- **Bằng chứng:** `build` trả `Placeholder()` (dòng 218). App chỉ cần `BottomNavigation.showPicker`.
- **Đề xuất:** bỏ phần widget, giữ hàm.

### A5. Package không được import – REVIEW
- **Vị trí:** `pubspec.yaml:22-24,35,36`: `flutter_localization`, `http`, `googleapis_auth`, `firebase_auth`, `cloud_firestore`.
- **Bằng chứng:** không có `import` nào trong `lib` và `test`.
- **Rủi ro:** package Firebase có phần native; bỏ xong phải build lại cả iOS và Android.
- **Không phải dư:** `cupertino_icons` không có import nhưng cung cấp font cho `CupertinoIcons`.

### A6. Font và bản dịch
- **Font `Roboto_Condensed` (2,6 MB) – REVIEW:** khai báo ở `pubspec.yaml:94`, không thấy nơi dùng trong code viết tay.
- **78 key l10n – SAFE:** chủ yếu là chuỗi auth cũ (`wellCome`, `securityPin`, `didNotReceivePin`...), nhắc lịch cũ (`addReminder`, `tenMinutesBefore`...) và 13 key `spendingPattern*`. Các key nhắc lịch nên giữ để sửa D12.

# 7. Vấn đề hiệu năng (nhóm C)

Tất cả là **[Đọc]**. Chưa đo bằng DevTools, nên chưa biết người dùng có cảm nhận được không.

### C1. `TextEditingController` trong sheet không được hủy – REVIEW
- **Vị trí:** `budget_view.dart:821-826`, `schedule_view.dart:986-989`.
- **Bằng chứng:** tạo trong hàm mở sheet, không có `dispose()`. Mỗi lần mở form để lại 2 controller.
- **Đề xuất:** tách form thành `StatefulWidget`, như `_DayEventFormSheet` đang làm đúng.

### C2. Font Poppins tải từ mạng lúc chạy – REVIEW
- **Vị trí:** 113 chỗ gọi `GoogleFonts.` trong `lib`.
- **Bằng chứng:** không có file Poppins trong `assets`, không đặt `allowRuntimeFetching`.
- **Tác động:** lần đầu mở app không có mạng thì hiện font dự phòng, sau đó chữ có thể nhảy.
- **Đề xuất:** đóng gói Poppins vào `assets`, hoặc chuyển hẳn sang Roboto đã có sẵn.

### C3. Lọc và sắp xếp chi tiêu lặp lại – REVIEW
- **Vị trí:** `BudgetController.filteredExpenses`, `budget_controller.dart:149`.
- **Bằng chứng:** là getter, tính lại mỗi lần gọi; được gọi từ `:158`, `:190`, `budget_view.dart:87`, `:429`. `NumberFormat` cũng tạo mới mỗi lần (`:318`).
- **Đề xuất:** tính một lần khi `expenses` hoặc `selectedMonth` đổi; để `NumberFormat` là `static final`.

### C4. `Obx` bao phạm vi quá lớn – REVIEW
- **Vị trí:** `budget_view.dart:86` (lồng thêm `:191`, `:226`), `schedule_view.dart:93`, `profile_view.dart:46`, `onboarding_setup_view.dart:118-140`.
- **Tác động:** chọn một ngày trong lịch làm tính lại dấu của cả tháng; đổi một công tắc ở Hồ sơ dựng lại cả màn.
- **Đề xuất:** thu nhỏ `Obx` vào đúng phần đổi.

### C5. Chuyển tab mất vị trí cuộn – REVIEW
- **Vị trí:** `navigation_view.dart:27`, `AnimatedSwitcher`.
- **Tác động:** mỗi lần đổi tab dựng lại màn. Budget và Schedule tạo thừa một controller rồi GetX bỏ đi.
- **Đề xuất:** cân nhắc `IndexedStack`. Lưu ý: khi đó các tab cùng sống, phải kiểm lại vòng đời controller.

### C6. Khác – SAFE

| Vị trí | Vấn đề |
|---|---|
| `bottom_bar.dart:57` | `BackdropFilter` luôn hiển thị, tốn GPU trên máy yếu |
| `token_storage.dart:78-87` | Xóa 8 khóa lần lượt, có thể chạy song song |
| Budget, Schedule | `ListView(children:)` dựng hết phần tử; chỉ thành vấn đề khi dữ liệu thật nhiều |
| `app_logger.dart` | Tạo JSON đẹp cho mọi request, kể cả bản release (xem D3) |

# 8. Rủi ro kiến trúc và lỗi logic (nhóm D)

### D0. Khóa riêng của Apple nằm trong lịch sử git – HIGH RISK **[Thử]**
- **Vị trí:** `key/AuthKey_ZX4HN5U946.p8`.
- **Bằng chứng:** `git log --all -- key` cho thấy file được thêm ở commit `647215e` (2026-06-23) và xóa ở `8de4158` (2026-12-25). Commit thêm có trên `origin/develop` và nhiều nhánh remote khác.
- **Hậu quả:** xóa file ở commit mới không xóa khỏi lịch sử. Ai đọc được repo đều lấy được khóa, dù `.gitignore` đã có `key/`.
- **Đề xuất:** thu hồi khóa này trên Apple Developer và tạo khóa mới, rồi cập nhật nơi đang dùng (push, đăng nhập Apple). Việc này phải do chủ tài khoản Apple làm. Dọn lịch sử git là việc phụ, làm sau.

### D1. Controller của trang chủ bị xóa khi quay về trang chủ lần hai – HIGH RISK **[Thử]**
- **Vị trí:** `NavigationBinding.dependencies`, `navigation_binding.dart:8-13`; gọi từ `OnboardingSetupGate.enterApp`, `onboarding_setup_gate.dart:33-46`.
- **Tình huống:** tài khoản dùng thử đang ở trang chủ, đã mở tab Cá nhân → Đăng ký để giữ dữ liệu → `offAllNamed(home)`.
- **Bằng chứng:** `Get.isRegistered` vẫn trả `true` vì route cũ chưa hủy, nên binding bỏ qua. Sau đó route cũ hủy và xóa luôn controller. Test với `NavigationBinding` thật và trang giả cho kết quả: `BottomBarController` không còn, `Get.find<ProfileController>()` báo *not found*.
- **Hậu quả:** mở tab Cá nhân sẽ báo lỗi. Thẻ ở trang chủ mở `/budget` thành màn riêng thay vì đổi tab (`homepage_view.dart:168-182`). Nếu chưa từng mở tab Cá nhân thì chỉ mất `BottomBarController`.
- **Đề xuất:** bỏ điều kiện `isRegistered`, luôn `lazyPut`, rồi thêm test này vào repo. Cần kiểm lại cả `ProfileBinding`.

### D2. Kế hoạch tiền còn trên máy sau khi đăng xuất – HIGH RISK **[Đọc]**
- **Vị trí:** `SessionManager.end`, `session_manager.dart:86-102`; `LocalData.clear`, `local_data.dart`; `SpendingPatternUsecase._readVersions`, `spending_pattern_usecase.dart:160-170`.
- **Bằng chứng:** `end` chỉ gọi `clearTokens()`. `LocalData.clear()` chỉ được gọi ở `trial_guard.dart:135`. Khóa lưu không gắn mã tài khoản.
- **Tình huống:** A đăng xuất, B (đã setup) đăng nhập cùng máy → B có thể thấy kế hoạch thu nhập và chi tiêu của A.
- **Đề xuất:** gắn mã tài khoản vào khóa lưu. Không nên chỉ xóa khi đăng xuất: kế hoạch này chỉ thấy lưu trên máy, xóa là mất.

### D3. Log chứa token và mật khẩu – HIGH RISK **[Đọc]**
- **Vị trí:** `AppLogger`, `data/network/app_logger.dart:5-59`.
- **Bằng chứng:** in mọi header (gồm `Authorization`) và toàn bộ body, không có `kDebugMode`.
- **Lưu ý:** dùng `dart:developer log`, thường chỉ thấy khi gắn công cụ debug, nên mức lộ thực tế ở release cần kiểm lại.
- **Đề xuất:** thoát sớm khi không phải `kDebugMode`; che `Authorization`, `password`, `token`, `otp`.

### D4. Request có thể treo khi refresh bị từ chối – HIGH RISK **[Đọc]**
- **Vị trí:** `ApiInterceptor._startRefresh`, `api_interceptor.dart:153-175`.
- **Bằng chứng:** `_rejectQueue()` chạy trước, rồi mới `await end()/endReplaced()`. Trong lúc chờ, `_isRefreshing` vẫn `true`.
- **Tình huống:** request khác nhận 401 đúng lúc này sẽ vào hàng đợi mà không ai trả lời, màn hình quay mãi.
- **Đề xuất:** gọi `_rejectQueue()` trong `finally`, ngay sau khi đặt `_isRefreshing = false`. Kèm test.

### D5. Đăng xuất không báo server – HIGH RISK **[Đọc]**
- **Vị trí:** `SessionManager.logout`, `session_manager.dart:109`; `ApiPath.logout`, `api_path.dart:13`.
- **Bằng chứng:** `logout()` chỉ dọn phía máy. Tìm trong mã Java của backend không thấy endpoint `logout`.
- **Hậu quả:** token cũ còn dùng được tới khi hết hạn. Máy vẫn có thể nhận push của tài khoản đã đăng xuất.
- **Đề xuất:** cần BE làm endpoint thu hồi phiên và token push, sau đó app gọi. App không tự sửa một mình được.

### D6. Refresh token ở hai nơi, không chung khóa – HIGH RISK **[Đọc]**
- **Vị trí:** `push_service.dart:207-226` và `api_interceptor.dart:153-226`.
- **Tình huống:** push tới đúng lúc một API đang refresh → hai lần refresh song song. Nếu server xoay vòng refresh token, một bên có thể bị từ chối và đăng xuất nhầm.
- **Đề xuất:** một hàm refresh duy nhất, cả hai cùng chờ.

### D7. Dữ liệu giả và nút không hoạt động – HIGH RISK **[Đọc]**

| Vị trí | Nội dung |
|---|---|
| `homepage_view.dart:20-62,116,241-262,351-364,420,472,548` | Tên "Hi Duong", số dư `$7,783.00`, ngân sách `$20,000.00`, 30%, lịch học mẫu. Đơn vị là `$` trong khi nơi khác dùng `đ` |
| `budget_controller.dart:19-22,57,69-145` | Chi tiêu mẫu; ngân sách 15.000.000 hiện như thật khi chưa có kế hoạch |
| `schedule_controller.dart:23-24,41-165` | Lịch mẫu, mở mặc định tháng 9/2026 |
| `profile_view.dart:265,308,320` | Ảnh, tên, email cố định |
| `profile_view.dart:181,186,191,211` | Liên hệ, quyền riêng tư, điều khoản, **xóa tài khoản** có `onTap` rỗng |
| `profile_controller.dart:11-24,76-106` | Sinh trắc học, tiền tệ, múi giờ không được lưu; công tắc sinh trắc học không bảo vệ gì |
| `notification_view.dart:45,75` | Màn thông báo chỉ là khung, nút rỗng |

- **Hậu quả:** khoản chi và lịch người dùng nhập chỉ nằm trong bộ nhớ, tắt app là mất.
- **Đề xuất:** đây là phần chưa làm xong, không phải việc refactor. Cần chốt phạm vi sản phẩm. Thiếu chức năng xóa tài khoản cũng cần kiểm với quy định App Store.

### D8. Màn đăng nhập chính trống trên tablet – REVIEW **[Đọc]**
- **Vị trí:** `main_auth_view.dart:269`, `tabletScreen()` trả `Container()`.
- **Bằng chứng:** `AdaptivePage` gọi hàm này cho mọi máy không phải mobile (`adaptive_page.dart:23-27`).
- **Hậu quả:** người dùng iPad không thấy nút đăng nhập, đăng ký.
- **Đề xuất:** dùng lại `mobileScreen` có giới hạn bề rộng.

### D9. Chia tiền tự động chỉ chia 55% – REVIEW **[Đọc]**
- **Vị trí:** `onboarding_setup_config.dart:31-35`; `spending_pattern.dart:99-119`.
- **Bằng chứng:** tỉ lệ là 0,15 + 0,20 + 0,20 = 0,55. Chú thích lại ghi "The shares add up to one" và "largest bucket absorbs the rounding remainder" nhưng code không làm.
- **Đề xuất:** hỏi BA. App có dòng "chưa phân bổ" nên 55% có thể là chủ ý; khi đó chỉ sửa chú thích.

### D10. Sửa một lịch mẫu sẽ lỗi – REVIEW **[Đọc]**
- **Vị trí:** `schedule_controller.dart:152`, `schedule_view.dart:1239-1254`.
- **Bằng chứng:** lịch id 6 có nhắc `'1 ngày trước'`, danh sách của `DropdownButton` không có giá trị này. Flutter báo assertion ở bản debug.
- **Đề xuất:** thêm lựa chọn này, dùng chung một danh sách.

### D11. Dùng tài nguyên sau khi đã hủy – REVIEW **[Đọc]**
- **Vị trí:** `VerifyCodeController.resend` và `_handle`, `verify_code_controller.dart:91-101,150-162`.
- **Tình huống:** bấm gửi lại mã rồi thoát màn trước khi API trả về → `code.clear()` và `focus.requestFocus()` chạy trên đối tượng đã `dispose`.
- **Đề xuất:** thêm cờ `_disposed`, kiểm sau mỗi `await`.

### D12. Chuỗi viết cứng, không theo ngôn ngữ – REVIEW **[Đọc]**
- **Vị trí:** `schedule_view.dart:1247-1254,1295-1301`; `budget_controller.dart:222-228,328`; `homepage_view.dart:221,261,282,336-365`; tên danh mục trong `expense_model.dart`.
- **Đề xuất:** nhắc lịch nên lưu bằng enum hoặc số phút, chỉ dịch khi hiển thị.

### D13. Khởi động app phụ thuộc secure storage – REVIEW **[Đọc]**
- **Vị trí:** `main.dart:51`, `await mainController.loadSettings()` không có `try/catch`.
- **Tình huống:** đọc secure storage ném lỗi thì `runApp` không chạy, app đứng ở màn chờ.
- **Đề xuất:** bắt lỗi và dùng cài đặt mặc định.

### D14. Phụ thuộc sai chiều và vòng 8 file – HIGH RISK
- **Vị trí:**
  - `domain → models`: `signup_repository`, `signup_usecase`, `onboarding_setup_repository`, `onboarding_setup_usecase` (2)
  - `src/data → src/feature`: `session_manager` (3), `push_service → trial_guard`
  - `src/data → router`: `session_manager` (2)
  - `src/core → src/data`: `constant → api_path`
  - Setup → Budget: `onboarding_setup_controller.dart:559` và `setup_labels.dart:46` dùng `ExpenseCategory`
- **Hậu quả:** khó test riêng tầng phiên đăng nhập; sửa sheet có thể ảnh hưởng tầng mạng.
- **Đề xuất:** `SessionManager` chỉ phát sự kiện, tầng feature nghe và mở sheet. Làm sau khi D4–D6 đã có test.

### D15. Gọi API ngay trong UI – REVIEW
- **Vị trí:** `session_dispute_sheet.dart:75-125`.
- **Đề xuất:** chuyển vào controller/usecase như các màn auth khác.

### D16. Cấu hình phát hành – REVIEW

| Vị trí | Vấn đề |
|---|---|
| `android/app/build.gradle:54` | Bản release đang ký bằng khóa debug (có TODO sẵn) |
| `.env` | Được commit vào git và đóng gói vào app. Hiện chỉ có `BASE_URL`, dùng `http`; không thấy mật khẩu hay khóa |

### D17. Kiểm tra API công khai bằng `contains` – REVIEW
- **Vị trí:** `api_interceptor.dart:144`, `path.contains`.
- **Rủi ro:** path mới chứa một đoạn trùng path công khai sẽ bị coi là công khai, 401 không refresh. Hiện chưa thấy path nào bị.
- **Đề xuất:** so khớp chính xác.

### D18. Thiếu test ở phần rủi ro nhất – REVIEW
- **Có test:** validators, session manager, ngày chu kỳ, chia tiền setup.
- **Chưa có:** refresh token (D4, D6), chuyển tài khoản (D2), binding (D1), Budget, Schedule, đăng nhập mạng xã hội.

# 9. File đề xuất tối ưu

Mỗi bước nên là một commit riêng. Chưa bước nào được thực hiện.

| Thứ tự | File | Việc | Mã | Mức |
|---|---|---|---|---|
| 0 | `key/AuthKey_ZX4HN5U946.p8` | Thu hồi và thay khóa (ngoài code) | D0 | HIGH RISK |
| 1 | `navigation_binding.dart`, `profile_binding.dart` | Sửa vòng đời, thêm test | D1 | HIGH RISK |
| 2 | `app_logger.dart` | Chặn ở release, che dữ liệu nhạy cảm | D3 | HIGH RISK |
| 3 | `api_interceptor.dart`, `push_service.dart` | Viết test trước, sửa hàng đợi, gộp refresh | D4, D6, B5 | HIGH RISK |
| 4 | `local_data.dart`, `spending_pattern_usecase.dart`, `session_manager.dart` | Tách dữ liệu theo tài khoản | D2 | HIGH RISK |
| 5 | `main_auth_view.dart` | Giao diện tablet | D8 | REVIEW |
| 6 | `verify_code_controller.dart`, `main.dart`, `schedule_controller.dart` | Sửa lỗi nhỏ | D10, D11, D13 | REVIEW |
| 7 | `budget_view.dart`, `schedule_view.dart` | Tách form, hủy controller, thu nhỏ `Obx` | C1, C4 | REVIEW |
| 8 | `budget_controller.dart` | Tính một lần, dùng lại `NumberFormat` | C3 | REVIEW |
| 9 | 10 file SAFE ở A1, các mục SAFE ở A2–A4 | Xóa | A1–A4 | SAFE |
| 10 | Sheet và token màu | Gộp phần trùng | B1–B4, B6 | REVIEW |
| 11 | `pubspec.yaml`, font, l10n | Bỏ package, font, key thừa | A5, A6 | REVIEW |
| 12 | Tầng session/push/trial | Gỡ vòng phụ thuộc | D14 | HIGH RISK |

**Tiết kiệm có thể có:** khoảng 1.236 dòng, 5 package, 2,6 MB font.

## Cần người phụ trách trả lời trước PHASE 2

1. Budget, Schedule, Home: giữ dữ liệu mẫu hay sẽ nối API trong đợt này? (D7)
2. Chia tự động 55% là chủ ý hay thiếu? (D9)
3. Entity và model ở A1 có đang chờ API không?
4. BE có làm endpoint đăng xuất không? (D5)

## Khu vực chưa phân tích đầy đủ

- **Đọc rút gọn, không đọc từng dòng:** phần dàn trang (padding, màu, kích thước) của view trong onboarding, onboarding setup, spending pattern, `day_event_sheets`, `schedule_calendar`, `core/widget`. Phần logic, sự kiện và vòng đời có đọc. Danh sách emoji trong `category_icons.dart` chỉ xem đầu và cuối.
- **Code sinh tự động:** `.g.dart`, `gen/`, `l10n/` chỉ quét bằng công cụ.
- **Native:** `android/`, `ios/`, `macos/`, `web/`, `windows/`, `linux/` chỉ xem vài file cấu hình.
- **Chưa chạy app** trên máy ảo hay máy thật, nên chưa đo tốc độ, bộ nhớ, và chưa xem lỗi giao diện.
- **Chưa kiểm** lỗ hổng bảo mật và phiên bản cũ của package.
- **Dead code** dựa trên import và đếm tên, có thể sót lời gọi động.
- **Backend** chỉ tìm endpoint `logout` và `/devices`.

---

**PHASE 1 kết thúc. Dừng lại, chờ xác nhận trước khi sang PHASE 2.**
