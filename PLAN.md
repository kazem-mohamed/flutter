# خطة المشروع: Movie Booking App (Flutter)

> مشروع فريق (شخصين) | التركيز: **UI + Navigation + State Management**
> مصدر بيانات الأفلام: **TMDB API** | الحجز والمستخدمين: **Mock Repositories** (قابلة للاستبدال بباك اند حقيقي)

---

## 1. نظرة عامة

تطبيق موبايل لحجز تذاكر السينما. المستخدم يسجل دخول، يتصفح الأفلام من TMDB، يبحث ويفلتر، يشوف التفاصيل، يختار سينما وميعاد وكراسي، يدفع (محاكاة)، ويستلم تذكرة يقدر يلغيها لاحقًا. فيه مفضلة وإشعارات وبروفايل وإعدادات.

### الأهداف
- تطبيق يعمل بالكامل بدون أي باك اند (Mock + تخزين محلي).
- فصل واضح بين الـ UI والـ State والبيانات، بحيث كل جزء يقدر أي عضو في الفريق يشرحه.
- قابلية ربط باك اند حقيقي لاحقًا بتغيير الـ Repository فقط.

### داخل النطاق (In Scope)
Auth، Home، Search + Filters، Movie Details، Booking Flow، Checkout (محاكاة)، My Tickets + Cancel، Favorites، Notifications، Profile، Settings (Theme).

### خارج النطاق (Out of Scope)
- باك اند حقيقي، دفع حقيقي، Push Notifications حقيقية (FCM).
- مزامنة الحجوزات بين أجهزة مختلفة.
- تعدد اللغات (اختياري لو الوقت سمح).

---

## 2. التقنيات والمكتبات

| الغرض | الأداة |
|---|---|
| Framework | Flutter (Dart) |
| State Management | `provider` + `ChangeNotifier` |
| Navigation | `Navigator` + Named Routes (`onGenerateRoute`) + `AuthGate` |
| HTTP | `dio` (أو `http`) |
| التخزين المحلي | `shared_preferences` |
| الصور | `cached_network_image` |
| التواريخ والعملة | `intl` |
| إخفاء المفاتيح | `flutter_dotenv` |
| فتح التريلر (اختياري) | `url_launcher` |
| صورة البروفايل (اختياري) | `image_picker` |

> القرار: نستخدم **Provider** لأنه الأبسط في الشرح (Model → Provider → Consumer). أي state management تانية ممكن تحل محلها لو الدكتور طلب.

---

## 3. المعمارية (Architecture)

```
┌──────────────────────────────────────────────┐
│  UI Layer        screens/  +  widgets/        │
│  (Stateless/Stateful widgets, Consumer)       │
└───────────────▲──────────────────────────────┘
                │ context.watch / context.read
┌───────────────┴──────────────────────────────┐
│  State Layer     providers/ (ChangeNotifier)  │
│  Auth, Movies, Favorites, Booking, Tickets,   │
│  Notifications, Theme                          │
└───────────────▲──────────────────────────────┘
                │ يستدعي Interfaces فقط
┌───────────────┴──────────────────────────────┐
│  Data Layer      repositories/  +  services/  │
│  Mock*Repository  |  TmdbService  |  Storage   │
└──────────────────────────────────────────────┘
```

### قواعد المعمارية
1. الـ **Widget** مبيكلمش الـ API أو التخزين مباشرة، بيكلم Provider فقط.
2. الـ **Provider** مبيعرفش مصدر البيانات: بيكلم `abstract class Repository`.
3. الـ **Repository** هو الوحيد اللي يتغير لو انتقلنا من Mock لباك اند.
4. الـ **Models** كلاسات بسيطة فيها `fromJson/toJson` (immutable حيث أمكن).
5. أي ثابت (ألوان، مسارات، مفاتيح تخزين) في `core/constants`.

---

## 4. هيكل الفولدرات

```
lib/
├─ main.dart                    # تحميل .env + تسجيل الـ Providers + runApp
├─ app.dart                     # MaterialApp + Theme + Routes
├─ core/
│  ├─ constants/
│  │  ├─ api_constants.dart     # baseUrl, imageBaseUrl, endpoints
│  │  ├─ app_constants.dart     # maxSeats, seatPrice, cancelWindowHours
│  │  └─ storage_keys.dart
│  ├─ theme/
│  │  ├─ app_colors.dart
│  │  └─ app_theme.dart         # light + dark
│  ├─ routes/
│  │  ├─ app_routes.dart        # أسماء المسارات
│  │  └─ route_generator.dart   # onGenerateRoute
│  ├─ errors/
│  │  └─ app_exception.dart
│  └─ utils/
│     ├─ validators.dart
│     └─ formatters.dart
├─ models/
│  ├─ user.dart
│  ├─ movie.dart
│  ├─ movie_details.dart
│  ├─ cast_member.dart
│  ├─ genre.dart
│  ├─ cinema.dart
│  ├─ showtime.dart
│  ├─ seat.dart
│  ├─ ticket.dart
│  └─ app_notification.dart
├─ services/
│  ├─ tmdb_service.dart
│  └─ local_storage_service.dart
├─ repositories/
│  ├─ auth_repository.dart               # abstract
│  ├─ mock_auth_repository.dart
│  ├─ booking_repository.dart            # abstract
│  ├─ mock_booking_repository.dart
│  ├─ notifications_repository.dart      # abstract
│  └─ local_notifications_repository.dart
├─ providers/
│  ├─ auth_provider.dart
│  ├─ movies_provider.dart
│  ├─ favorites_provider.dart
│  ├─ booking_provider.dart
│  ├─ tickets_provider.dart
│  ├─ notifications_provider.dart
│  └─ theme_provider.dart
├─ screens/
│  ├─ splash/
│  ├─ auth/            (login, register)
│  ├─ main_shell/      (BottomNavigationBar)
│  ├─ home/
│  ├─ search/
│  ├─ details/
│  ├─ booking/         (showtimes, seats, checkout, success)
│  ├─ tickets/         (my_tickets, ticket_details)
│  ├─ favorites/
│  ├─ notifications/
│  └─ profile/         (profile, settings)
└─ widgets/
   ├─ movie_card.dart
   ├─ movie_horizontal_list.dart
   ├─ genre_chip.dart
   ├─ rating_badge.dart
   ├─ seat_item.dart
   ├─ seat_legend.dart
   ├─ ticket_card.dart
   ├─ notification_tile.dart
   ├─ loading_view.dart
   ├─ error_view.dart          # رسالة + زرار Retry
   ├─ empty_state.dart
   └─ primary_button.dart
```

---

## 5. الـ Data Models

| Model | الحقول الأساسية |
|---|---|
| `User` | id, name, email, password (Mock), avatarPath?, createdAt |
| `Movie` | id, title, posterPath, backdropPath, overview, voteAverage, releaseDate, genreIds |
| `MovieDetails` | Movie + runtime, genres (names), tagline, cast, trailerKey? |
| `CastMember` | id, name, character, profilePath |
| `Genre` | id, name |
| `Cinema` | id, name, location, hallName |
| `Showtime` | id, movieId, cinemaId, dateTime, price (عادي/VIP) |
| `Seat` | row, number, type (regular/vip), status (available/booked/selected) |
| `Ticket` | id, bookingCode, movieId, movieTitle, posterPath, cinemaName, showtime, seats, totalPrice, status (active/cancelled), createdAt |
| `AppNotification` | id, title, body, type, createdAt, isRead, ticketId? |

### Enums
`SeatType { regular, vip }` — `SeatStatus { available, booked, selected }` — `TicketStatus { active, cancelled }` — `NotificationType { welcome, bookingConfirmed, bookingCancelled, info }`

---

## 6. الـ Services والـ Repositories

### `TmdbService`
| الدالة | Endpoint |
|---|---|
| `getNowPlaying(page)` | `/movie/now_playing` |
| `getPopular(page)` | `/movie/popular` |
| `getUpcoming(page)` | `/movie/upcoming` |
| `getMovieDetails(id)` | `/movie/{id}` |
| `getCredits(id)` | `/movie/{id}/credits` |
| `getVideos(id)` | `/movie/{id}/videos` |
| `searchMovies(query, page)` | `/search/movie` |
| `discover(genreId?, minRating?, page)` | `/discover/movie` (`with_genres`, `vote_average.gte`) |
| `getGenres()` | `/genre/movie/list` |

- الصور: `https://image.tmdb.org/t/p/w500` + `posterPath`.
- مفتاح الـ API في `.env` والملف في `.gitignore`.

### `AuthRepository` (abstract)
`register(name, email, password)` · `login(email, password)` · `logout()` · `getCurrentUser()` · `updateProfile(user)`

### `BookingRepository` (abstract)
`getCinemas()` · `getShowtimes(movieId, date)` · `getBookedSeats(showtimeId)` · `createBooking(...)` · `getMyTickets(userId)` · `cancelBooking(ticketId)`

### `NotificationsRepository` (abstract)
`getAll(userId)` · `add(notification)` · `markAsRead(id)` · `markAllAsRead(userId)` · `clear(userId)`

> كل الـ Mock بيخزن في `shared_preferences` (JSON) ويستخدم `Future.delayed(~800ms)` لمحاكاة الشبكة.

---

## 7. إدارة الحالة (State Management)

| Provider | الحالة (State) | الدوال الرئيسية | مين بيسمعه |
|---|---|---|---|
| `AuthProvider` | currentUser, status (unknown/authenticated/unauthenticated), isLoading, error | `checkAuth`, `login`, `register`, `logout`, `updateProfile` | `AuthGate`, Login, Register, Profile |
| `MoviesProvider` | nowPlaying, popular, upcoming, genres, searchResults, query, selectedGenre, minRating, loading/error لكل قسم | `loadHome`, `search`, `setGenre`, `setMinRating`, `clearFilters`, `loadMore` | Home, Search |
| `FavoritesProvider` | قايمة أفلام مفضلة | `toggle`, `isFavorite`, `load` | Details (قلب)، Favorites، MovieCard |
| `BookingProvider` | selectedMovie, cinema, date, showtime, selectedSeats, bookedSeats, promoCode | `start(movie)`, `selectCinema`, `selectDate`, `selectShowtime`, `toggleSeat`, `applyPromo`, `total`, `confirm`, `reset` | شاشات الحجز كلها |
| `TicketsProvider` | tickets, isLoading | `load`, `cancel(id)` | My Tickets, Ticket Details |
| `NotificationsProvider` | notifications, unreadCount | `load`, `add`, `markAsRead`, `markAllRead`, `clear` | Notifications, Badge الجرس |
| `ThemeProvider` | themeMode | `toggle`, `load` | `MaterialApp`, Settings |

### قواعد استخدام Provider (للشرح في المناقشة)
- `context.watch<T>()` / `Consumer<T>` داخل `build` عندما الـ UI لازم يتحدث مع التغيير.
- `context.read<T>()` داخل `onPressed` وأي event handler (من غير rebuild).
- `context.select` لتقليل الـ rebuilds (مثال: عدد الإشعارات غير المقروءة فقط).
- `setState` نستخدمه **فقط** للحالات المحلية البحتة (مثال: إظهار/إخفاء الباسورد، tab مؤقت) ونشرح ليه.
- تسجيل كل الـ Providers في `main.dart` عبر `MultiProvider`.

### تفاعلات بين الـ Providers
- بعد `BookingProvider.confirm()` ينجح: `TicketsProvider.load()` + `NotificationsProvider.add(bookingConfirmed)`.
- بعد `TicketsProvider.cancel()`: تحرير الكراسي + `NotificationsProvider.add(bookingCancelled)`.
- بعد `AuthProvider.logout()`: مسح بيانات المستخدم من باقي الـ Providers والرجوع لـ Login.

---

## 8. الـ Navigation

### Flow الكامل
```
Splash ──(AuthProvider.checkAuth)──┐
                                   ├─ غير مسجل ─► Login ⇄ Register
                                   └─ مسجل ─────► MainShell (BottomNavigationBar)
                                                    │
        ┌──────────────┬────────────────┬───────────┴────────────┐
      Home           Search        My Tickets                 Profile
        │               │               │                        │
        └──► Movie Details ◄────────────┘                        ├─► Favorites
                  │                       Ticket Details         ├─► Settings
                  ▼                       (+ Cancel)             ├─► Notifications
            Showtimes ─► Seats ─► Checkout ─► Success            └─► Logout ─► Login
```
> أيقونة الجرس في Home تفتح Notifications أيضًا (مع Badge لغير المقروء).

### جدول المسارات
| Route | الشاشة | Arguments |
|---|---|---|
| `/splash` | Splash | — |
| `/login` | Login | — |
| `/register` | Register | — |
| `/main` | MainShell | — |
| `/movie-details` | Movie Details | `movieId` |
| `/showtimes` | اختيار سينما/تاريخ/ميعاد | — (من BookingProvider) |
| `/seats` | اختيار الكراسي | — |
| `/checkout` | الملخص + الدفع | — |
| `/booking-success` | تأكيد الحجز | `ticketId` |
| `/ticket-details` | تفاصيل تذكرة | `ticketId` |
| `/favorites` | المفضلة | — |
| `/notifications` | الإشعارات | — |
| `/settings` | الإعدادات | — |
| `/edit-profile` | تعديل البروفايل | — |

### قواعد التنقل
- **AuthGate**: `Consumer<AuthProvider>` يقرر Login أو MainShell حسب الحالة.
- بعد Login/Register ناجح: `pushReplacementNamed('/main')`.
- بعد Logout: `pushNamedAndRemoveUntil('/login', (_) => false)`.
- بعد نجاح الحجز: `pushNamedAndRemoveUntil('/booking-success', ModalRoute.withName('/main'))` بحيث زرار الرجوع ميرجعش للدفع.
- `MainShell` بيستخدم `IndexedStack` للحفاظ على حالة كل تبويب.
- تمرير البيانات: `Navigator.pushNamed(context, route, arguments: ...)` والاستلام في `onGenerateRoute`.

---

## 9. مواصفات الشاشات

### 9.1 Splash
- لوجو + Loading، يستدعي `AuthProvider.checkAuth()` ثم ينتقل (حد أدنى ~1.2 ثانية).

### 9.2 Login
- حقول: Email, Password (إظهار/إخفاء). Validation داخل `Form` + `GlobalKey<FormState>`.
- زرار Login مع Loading، رسالة خطأ عند فشل البيانات، رابط للتسجيل.

### 9.3 Register
- حقول: Name, Email, Password, Confirm Password. منع تكرار الإيميل. عند النجاح: Login تلقائي + إشعار ترحيب.

### 9.4 Home
- `AppBar` (تحية + جرس إشعارات مع Badge).
- Carousel للأفلام Now Playing، وقوائم أفقية: Popular / Upcoming.
- `RefreshIndicator`، حالات Loading (Shimmer أو Progress) / Error (Retry).

### 9.5 Search
- `TextField` مع debounce (~500ms).
- Chips للـ Genres + Slider أو Chips للحد الأدنى للتقييم + زرار Clear.
- النتائج في `GridView.builder`.
- **المنطق:** النص الفارغ → `discover` بالفلاتر (`with_genres`, `vote_average.gte`). نص موجود → `search/movie` ثم تطبيق الفلاتر **محليًا** على النتائج (لأن search لا يدعم الفلاتر).
- Empty state عند عدم وجود نتائج.

### 9.6 Movie Details
- `SliverAppBar` بالـ backdrop، البوستر، العنوان، التقييم، المدة، الـ genres، القصة.
- قائمة أفقية للـ Cast، زرار التريلر (اختياري)، قلب المفضلة.
- زرار **Book Now** ثابت بالأسفل.

### 9.7 Showtimes
- اختيار التاريخ (7 أيام قادمة، قايمة أفقية) → السينما → الميعاد (Chips).
- زرار Continue معطل حتى اكتمال الاختيار.

### 9.8 Seat Selection
- شبكة 8 صفوف (A–H) × 10 أعمدة، صفوف G–H = VIP.
- مفتاح ألوان (Legend): متاح / محجوز / مختار / VIP.
- الحد الأقصى `maxSeats = 6` مع رسالة عند التجاوز.
- شريط سفلي: الكراسي المختارة + الإجمالي الحي.
- بناء الشبكة بـ `GridView.builder` و`SeatItem` يتلون حسب الحالة.

### 9.9 Checkout
- ملخص (فيلم، سينما، ميعاد، كراسي، السعر).
- كود خصم (مثال: `CINEMA10` = 10%).
- فورم الدفع (Mock): رقم الكارت، الاسم، الانتهاء MM/YY، CVV مع Validation.
- عند التأكيد: إعادة التحقق من توفر الكراسي → إنشاء التذكرة.

### 9.10 Booking Success
- تأكيد + كود الحجز + أزرار: "عرض التذكرة" / "الرجوع للرئيسية".

### 9.11 My Tickets
- تبويبين: **Active** و**Cancelled/Past**. `TicketCard` لكل تذكرة.
- Empty state عند عدم وجود حجوزات.

### 9.12 Ticket Details + Cancel
- بيانات كاملة + كود الحجز (نص/QR اختياري).
- زرار **Cancel Booking** يظهر فقط إذا: الحالة Active **و** باقي على الميعاد ≥ ساعتين.
- `showDialog` للتأكيد، ثم تحرير الكراسي وتحديث الحالة وإضافة إشعار.

### 9.13 Favorites
- شبكة الأفلام المفضلة + حذف بالقلب + Empty state.

### 9.14 Notifications
- قائمة مرتبة بالأحدث، غير المقروء مميّز، الضغط يعلّمه مقروء ويفتح التذكرة المرتبطة (لو موجودة).
- أزرار: "تعليم الكل كمقروء" و"مسح الكل". Swipe-to-delete (`Dismissible`) اختياري.

### 9.15 Profile
- Avatar + الاسم + الإيميل.
- روابط: تعديل البروفايل، My Tickets، المفضلة، الإشعارات، الإعدادات.
- زرار **Logout** مع تأكيد.

### 9.16 Settings
- تبديل Dark/Light (`ThemeProvider`) مع حفظ الاختيار. (اختياري: اللغة، عن التطبيق)

---

## 10. الـ Mock Data

- **السينمات:** 3 سينمات ثابتة (اسم + مكان + قاعة).
- **المواعيد:** لكل يوم من الـ 7 القادمة 4 مواعيد (مثال 14:00, 17:00, 20:00, 23:00) تتولد برمجيًا.
- **الكراسي المحجوزة:** تتولد بشكل ثابت (deterministic) من `showtimeId` كـ seed بحيث تثبت بين الفتحات، وتُدمج مع حجوزات المستخدم الفعلية.
- **الأسعار:** عادي وVIP ثوابت في `app_constants.dart`، والعملة ثابت واحد يسهل تغييره.
- **الإشعارات:** تتولد عند أحداث: تسجيل جديد، حجز، إلغاء.

---

## 11. التخزين المحلي (Persistence)

| المفتاح | المحتوى |
|---|---|
| `users` | قايمة المستخدمين المسجلين (JSON) |
| `current_user_id` | المستخدم الداخل حاليًا (يحدد AuthGate) |
| `favorites_<userId>` | أفلام المفضلة (بيانات مصغّرة) |
| `tickets_<userId>` | التذاكر |
| `booked_seats` | map: showtimeId → الكراسي المحجوزة فعليًا |
| `notifications_<userId>` | الإشعارات |
| `theme_mode` | light / dark |

> التخزين مفصول بـ `userId` حتى لا يرى مستخدم بيانات غيره على نفس الجهاز.

---

## 12. معالجة الحالات (Loading / Error / Empty)

| الحالة | المعالجة |
|---|---|
| Loading | `LoadingView` أو Skeleton |
| خطأ شبكة / API | `ErrorView` برسالة واضحة + زرار Retry |
| لا بيانات | `EmptyState` (أيقونة + نص + إجراء) |
| فشل Validation | رسالة تحت الحقل نفسه |
| فشل عملية (حجز/Login) | `SnackBar` أو رسالة داخل الشاشة، بدون crash |

- أي استدعاء Async يتغلف بـ `try/catch` داخل الـ Provider، والـ UI يقرأ `error` فقط.

---

## 13. توزيع العمل بين الفريق

> الهدف: كل عضو يملك مجالًا، **وكل واحد يشرح جزء التاني** قبل المناقشة.

| العضو A | العضو B |
|---|---|
| Core (theme, routes, constants) | Auth (Login/Register/Splash/AuthGate) |
| `TmdbService` + `MoviesProvider` | `MockAuthRepository` + `AuthProvider` |
| Home + Search + Filters | Booking Flow (Showtimes, Seats, Checkout, Success) |
| Movie Details + Favorites | `BookingProvider` + `MockBookingRepository` |
| Notifications (Provider + Screen) | My Tickets + Ticket Details + Cancel |
| Settings + ThemeProvider | Profile + Edit Profile |

### مشترك بينكم
- `main.dart` والـ Navigation، الـ widgets المشتركة، الـ README، الاختبار النهائي، التحضير للمناقشة.

---

## 14. المراحل (Phases)

| المرحلة | المهام | المخرجات |
|---|---|---|
| **1. التأسيس** | إنشاء المشروع، المكتبات، هيكل الفولدرات، Theme، Routes، Git | مشروع يشتغل بشاشة Splash |
| **2. Auth** | Models، `MockAuthRepository`، `AuthProvider`، Login/Register، AuthGate، Profile مبدئي | تسجيل ودخول وLogout شغالين |
| **3. الأفلام** | `TmdbService`، `MoviesProvider`، Home، Details، Favorites | تصفح الأفلام وتفاصيلها |
| **4. البحث** | Search + Genre/Rating Filters + debounce | بحث وفلاتر شغالة |
| **5. الحجز** | Showtimes، Seats، Checkout، Success، `BookingProvider` | حجز كامل ينتهي بتذكرة |
| **6. التذاكر** | My Tickets، Ticket Details، Cancel + تحرير الكراسي | عرض وإلغاء الحجوزات |
| **7. الإشعارات والإعدادات** | Notifications، Badge، Settings (Theme)، Edit Profile | باقي الميزات |
| **8. الصقل** | Loading/Error/Empty في كل مكان، Validation، تنظيف الكود، `flutter analyze` | تطبيق مستقر |
| **9. التحضير** | مراجعة متبادلة، تجربة أسئلة المناقشة، تجهيز نسخة احتياطية (APK) | جاهزية للتسليم |

> ملحوظة: وزّعوا المراحل على الأيام المتاحة قبل موعد التسليم، واتركوا **10–15% من الوقت** للمرحلتين 8 و9.

---

## 15. معايير الجودة

- `flutter analyze` بدون Warnings.
- تسمية واضحة: الملفات `snake_case`، الكلاسات `PascalCase`، المتغيرات `camelCase`.
- ممنوع Business Logic داخل الـ Widgets.
- الـ Widgets الكبيرة تتقسم لـ widgets صغيرة قابلة للشرح.
- `const` constructors حيثما أمكن، و`ListView.builder`/`GridView.builder` لأي قائمة.
- لا مفاتيح أو أسرار في الريبو (`.env` في `.gitignore` + `.env.example`).
- Commits صغيرة برسائل واضحة (`feat: add seat selection`, `fix: cancel window check`) وفرع لكل ميزة.

---

## 16. خطة الاختبار

### سيناريوهات رئيسية (Manual)
1. تسجيل مستخدم جديد → دخول تلقائي → إشعار ترحيب.
2. Login ببيانات خاطئة → رسالة خطأ.
3. إغلاق التطبيق وفتحه → يفضل مسجل دخول.
4. بحث بنص + تطبيق فلتر Genre + Rating → النتائج صحيحة.
5. إضافة/إزالة فيلم من المفضلة → الحالة تتحدث في كل الشاشات.
6. حجز كامل: فيلم → ميعاد → 3 كراسي → دفع → تذكرة.
7. محاولة اختيار أكثر من 6 كراسي → رسالة.
8. إلغاء حجز → الكراسي تتحرر + الحالة Cancelled + إشعار.
9. إلغاء حجز باقي على ميعاده أقل من ساعتين → الزرار مخفي/معطل.
10. Dark Mode → كل الشاشات مقروءة، ويفضل بعد إعادة التشغيل.
11. فصل الإنترنت → ErrorView + Retry يشتغل.
12. Logout → Login، ودخول مستخدم تاني لا يرى بيانات الأول.

### اختبار آلي (اختياري)
- Unit tests لـ `Validators` وحساب الإجمالي في `BookingProvider` وقاعدة الإلغاء.

---

## 17. التحضير للمناقشة

### كل عضو لازم يقدر يشرح
- مسار البيانات: `Widget → Provider → Repository → Storage/API` ورجوعًا.
- كل Provider: إيه الـ state وإيه الدوال ومين بيسمعه.
- الفرق بين `watch` و`read` و`select` ومتى نستخدم كل واحد.
- إزاي AuthGate بيقرر الشاشة، وإزاي بنمرر arguments بين الشاشات.
- إزاي شبكة الكراسي مبنية (`GridView.builder`) وإزاي الكرسي بيتلوّن.
- ليه فصلنا Repository عن Provider (لتبديل Mock بباك اند من غير لمس الـ UI).
- قاعدة الإلغاء وتحرير الكراسي.
- منطق الفلاتر ولماذا بعضها محلي وبعضها عبر الـ API.

### تعديلات متوقعة أثناء المناقشة (تدرّبوا عليها)
- تغيير لون كرسي أو إضافة نوع جديد (مثال: Couple seat).
- إضافة فلتر جديد (سنة الإصدار).
- تغيير الحد الأقصى للكراسي أو سعر VIP.
- تعديل شكل `MovieCard` أو ترتيب عناصر شاشة.
- إضافة حقل جديد للبروفايل أو للتذكرة.
- تغيير مسار التنقل بعد حدث معين (مثال: بعد الإلغاء).

---

## 18. المخاطر والحلول

| الخطر | الحل |
|---|---|
| تعذر الوصول لـ TMDB أثناء العرض | Cache آخر نتائج محليًا + `ErrorView` + نسخة بيانات احتياطية |
| تعقيد زيادة بسبب الباك اند | البقاء على Mock خلف الـ Repository |
| عدم فهم الكود المكتوب | مراجعة متبادلة + شرح كل ملف قبل دمجه |
| تعارض Git بين العضوين | فرع لكل ميزة + Pull قبل Push + تقسيم الملفات بوضوح |
| ضيق الوقت | تثبيت الأساسيات أولًا، وتأجيل الاختياري (QR, Avatar, Localization) |
| فقدان المفتاح أو تسريبه | `.env` + `.env.example` + عدم الرفع |

---

## 19. تعريف الإنجاز (Definition of Done)

- جميع المتطلبات ذات الأولوية **Must** في `REQUIREMENTS.md` منفّذة وتم اختبارها.
- التطبيق يعمل من أول تشغيل لآخر خطوة بدون Crash.
- `flutter analyze` نظيف، ولا توجد مفاتيح في الريبو.
- كل عضو يقدر يشرح أي شاشة وأي Provider.
- README فيه خطوات التشغيل ولقطات شاشة.
- ملف APK احتياطي جاهز.
