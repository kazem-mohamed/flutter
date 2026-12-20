import 'dart:async';

import 'package:flutter/material.dart';

import '../core/constants.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import '../services/local_storage.dart';
import '../services/tmdb_service.dart';

/// يحوّل أخطاء الخدمات إلى رسالة قصيرة للواجهة.
String readableError(Object e) => e is StateError
    ? e.message.toString()
    : e is TmdbException
        ? e.message
        : 'حصلت مشكلة. حاول تاني.';

/// يحتفظ بالمستخدم الحالي وحالة تسجيل الدخول التي تراقبها الشاشات.
class AuthProvider extends ChangeNotifier {
  final AuthRepository repository;
  AuthProvider(this.repository);
  AppUser? user;
  bool ready = false, loading = false;
  String? error;
  /// يفحص الجلسة المحفوظة أثناء شاشة البداية.
  Future<void> checkAuth() async {
    final started = DateTime.now();
    try {
      user = await repository.currentUser();
    } catch (_) {
      user = null;
    }
    final remaining =
        const Duration(milliseconds: 1200) - DateTime.now().difference(started);
    if (remaining > Duration.zero) await Future.delayed(remaining);
    ready = true;
    notifyListeners();
  }

  /// يسجّل الدخول ويحدّث حالة التحميل والخطأ.
  Future<bool> login(String email, String password) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      user = await repository.login(email, password);
      return true;
    } catch (e) {
      error = readableError(e);
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// ينشئ الحساب ويجعل المستخدم الجديد هو المستخدم الحالي.
  Future<bool> register(String name, String email, String password) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      user = await repository.register(name, email, password);
      return true;
    } catch (e) {
      error = readableError(e);
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// يحدّث الاسم المعروض في الملف الشخصي.
  Future<bool> updateName(String name) async {
    if (user == null) return false;
    loading = true;
    error = null;
    notifyListeners();
    try {
      user = await repository.updateName(user!, name);
      return true;
    } catch (e) {
      error = readableError(e);
      return false;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// ينهي الجلسة ويمسح المستخدم من حالة الواجهة.
  Future<void> logout() async {
    await repository.logout();
    user = null;
    error = null;
    notifyListeners();
  }
}

/// يدير قوائم الأفلام والبحث والفلاتر وتحميل الصفحات التالية.
class MoviesProvider extends ChangeNotifier {
  final TmdbService service;
  MoviesProvider(this.service);
  Future<MovieDetails> details(int id) => service.details(id);
  List<Movie> nowPlaying = [], popular = [], upcoming = [], results = [];
  List<Genre> genres = [];
  String? nowError, popularError, upcomingError, searchError;
  bool nowLoading = false, popularLoading = false, upcomingLoading = false;
  bool searchLoading = false, searchMoreLoading = false;
  String query = '';
  int? genreId;
  double minRating = 0;
  int _page = 1, _searchRevision = 0;
  bool hasMore = true;
  /// يحمّل أقسام الرئيسية والأنواع بالتوازي.
  Future<void> loadHome() async {
    nowLoading = popularLoading = upcomingLoading = true;
    nowError = popularError = upcomingError = null;
    notifyListeners();
    await Future.wait([
      _loadNow(),
      _loadPopular(),
      _loadUpcoming(),
      loadGenres(),
    ]);
  }

  Future<void> _loadNow() async {
    try {
      nowPlaying = await service.nowPlaying();
    } catch (e) {
      nowError = readableError(e);
    } finally {
      nowLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadPopular() async {
    try {
      popular = await service.popular();
    } catch (e) {
      popularError = readableError(e);
    } finally {
      popularLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadUpcoming() async {
    try {
      upcoming = await service.upcoming();
    } catch (e) {
      upcomingError = readableError(e);
    } finally {
      upcomingLoading = false;
      notifyListeners();
    }
  }

  /// يحمّل أسماء الأنواع مرة واحدة لاستخدامها في الفلاتر.
  Future<void> loadGenres() async {
    if (genres.isNotEmpty) return;
    try {
      genres = await service.genres();
      notifyListeners();
    } catch (_) {
      /* Search still works without genre labels. */
    }
  }

  /// يعيد البحث بعد تغيير النص.
  Future<void> setQuery(String value) async {
    query = value.trim();
    await search();
  }

  /// يعيد البحث بعد اختيار نوع الفيلم.
  Future<void> setGenre(int? value) async {
    genreId = value;
    await search();
  }

  /// يعيد البحث بعد تغيير الحد الأدنى للتقييم.
  Future<void> setMinRating(double value) async {
    minRating = value;
    await search();
  }

  /// يعيد كل فلاتر البحث لقيمها الافتراضية.
  Future<void> clearFilters() async {
    query = '';
    genreId = null;
    minRating = 0;
    await search();
  }

  bool _matches(Movie m) =>
      (genreId == null || m.genreIds.contains(genreId)) &&
      m.rating >= minRating;
  /// يجلب النتائج ويهمل رد أي طلب قديم بعد بدء بحث أحدث.
  Future<void> search() async {
    final revision = ++_searchRevision;
    _page = 1;
    hasMore = true;
    searchLoading = true;
    searchError = null;
    notifyListeners();
    try {
      final fetched = query.isEmpty
          ? await service.discover(genreId: genreId, minRating: minRating)
          : await service.search(query);
      if (revision != _searchRevision) return;
      results = fetched.where(_matches).toList();
      hasMore = fetched.length >= 20;
    } catch (e) {
      if (revision == _searchRevision) searchError = readableError(e);
    } finally {
      if (revision == _searchRevision) {
        searchLoading = false;
        notifyListeners();
      }
    }
  }

  /// يجلب الصفحة التالية عند الاقتراب من نهاية النتائج ويمنع التكرار.
  Future<void> loadMore() async {
    if (!hasMore || searchLoading || searchMoreLoading) return;
    searchMoreLoading = true;
    notifyListeners();
    final revision = _searchRevision;
    try {
      final next = _page + 1;
      final fetched = query.isEmpty
          ? await service.discover(
              genreId: genreId,
              minRating: minRating,
              page: next,
            )
          : await service.search(query, next);
      if (revision != _searchRevision) return;
      _page = next;
      hasMore = fetched.length >= 20;
      final ids = results.map((m) => m.id).toSet();
      results.addAll(fetched.where((m) => _matches(m) && !ids.contains(m.id)));
    } catch (e) {
      if (revision == _searchRevision) searchError = readableError(e);
    } finally {
      searchMoreLoading = false;
      notifyListeners();
    }
  }
}

/// يدير قائمة الأفلام المفضلة الخاصة بالمستخدم الحالي.
class FavoritesProvider extends ChangeNotifier {
  final LocalStorage storage;
  FavoritesProvider(this.storage);
  String? _userId;
  List<Movie> movies = [];
  bool contains(int id) => movies.any((m) => m.id == id);
  /// يسترجع المفضلة المحفوظة لهذا المستخدم.
  Future<void> load(String userId) async {
    _userId = userId;
    movies = (await storage.readList('favorites_$userId'))
        .map(Movie.fromJson)
        .toList();
    notifyListeners();
  }

  /// يضيف الفيلم للمفضلة أو يحذفه منها ثم يحفظ التغيير.
  Future<void> toggle(Movie movie) async {
    if (_userId == null) return;
    if (contains(movie.id)) {
      movies.removeWhere((m) => m.id == movie.id);
    } else {
      movies.add(movie);
    }
    notifyListeners();
    await storage.writeList(
      'favorites_$_userId',
      movies.map((m) => m.toJson()).toList(),
    );
  }

  void clear() {
    _userId = null;
    movies = [];
    notifyListeners();
  }
}

/// يحتفظ بخيارات الحجز المؤقتة من اختيار الفيلم حتى التأكيد.
class BookingProvider extends ChangeNotifier {
  final BookingRepository repository;
  BookingProvider(this.repository);
  Movie? movie;
  DateTime? date;
  Cinema? cinema;
  Showtime? showtime;
  Set<String> booked = {}, selected = {};
  bool loadingSeats = false, saving = false, promoApplied = false;
  String? error;
  List<Cinema> get cinemas => repository.getCinemas();
  List<Showtime> get showtimes =>
      movie == null || cinema == null || date == null
          ? []
          : repository.getShowtimes(movie!.id, cinema!.id, date!);
  double get subtotal =>
      selected.fold(0, (sum, s) => sum + AppConstants.priceForSeat(s));
  double get bookingFee => selected.isEmpty ? 0 : AppConstants.bookingFee;
  double get discount => promoApplied ? (subtotal + bookingFee) * .1 : 0;
  double get total => subtotal + bookingFee - discount;
  /// يبدأ حجزًا جديدًا ويمسح اختيارات الحجز السابق.
  void start(Movie value) {
    movie = value;
    date = null;
    cinema = null;
    showtime = null;
    booked = {};
    selected = {};
    promoApplied = false;
    error = null;
    notifyListeners();
  }

  /// يغير اليوم ويلغي الموعد والمقاعد المختارة سابقًا.
  void selectDate(DateTime value) {
    date = value;
    showtime = null;
    selected = {};
    booked = {};
    notifyListeners();
  }

  /// يغير السينما ويعيد اختيار العرض والمقاعد.
  void selectCinema(Cinema value) {
    cinema = value;
    showtime = null;
    selected = {};
    booked = {};
    notifyListeners();
  }

  /// يحمّل المقاعد المشغولة بعد اختيار موعد العرض.
  Future<void> selectShowtime(Showtime value) async {
    showtime = value;
    selected = {};
    booked = {};
    loadingSeats = true;
    error = null;
    notifyListeners();
    try {
      booked = await repository.getBookedSeats(value.id);
    } catch (e) {
      error = readableError(e);
    } finally {
      loadingSeats = false;
      notifyListeners();
    }
  }

  /// يختار أو يلغي مقعدًا مع احترام الحد الأقصى والمقاعد المشغولة.
  bool toggleSeat(String seat) {
    if (showtime == null ||
        loadingSeats ||
        error != null ||
        !RegExp(r'^[A-H](10|[1-9])$').hasMatch(seat)) {
      return false;
    }
    if (booked.contains(seat)) return false;
    if (selected.contains(seat)) {
      selected.remove(seat);
      notifyListeners();
      return true;
    }
    if (selected.length >= AppConstants.maxSeats) return false;
    selected.add(seat);
    notifyListeners();
    return true;
  }

  /// يتحقق من كود الخصم ويحدّث الإجمالي.
  bool applyPromo(String code) {
    promoApplied = code.trim().toUpperCase() == AppConstants.promoCode;
    notifyListeners();
    return promoApplied;
  }

  /// ينشئ التذكرة ويحفظها، ثم يعيد تحميل المقاعد إذا فشل الحجز.
  Future<Ticket?> confirm(String userId) async {
    if (movie == null ||
        cinema == null ||
        showtime == null ||
        selected.isEmpty ||
        saving) {
      return null;
    }
    saving = true;
    error = null;
    notifyListeners();
    try {
      final now = DateTime.now();
      final id = now.microsecondsSinceEpoch.toString();
      final ticket = Ticket(
        id: id,
        userId: userId,
        code: 'CUE${id.substring(id.length - 8)}',
        movieId: movie!.id,
        movieTitle: movie!.title,
        posterPath: movie!.posterPath,
        cinemaName: cinema!.name,
        showtimeId: showtime!.id,
        showtime: showtime!.dateTime,
        createdAt: now,
        seats: selected.toList()..sort(),
        total: total,
      );
      final created = await repository.createBooking(ticket);
      booked.addAll(selected);
      selected = {};
      notifyListeners();
      return created;
    } catch (e) {
      error = readableError(e);
      if (showtime != null) {
        try {
          booked = await repository.getBookedSeats(showtime!.id);
        } catch (_) {
          /* Keep the original booking error. */
        }
      }
      selected.removeWhere(booked.contains);
      return null;
    } finally {
      saving = false;
      notifyListeners();
    }
  }

  void clear() {
    movie = null;
    date = null;
    cinema = null;
    showtime = null;
    selected = {};
    booked = {};
    promoApplied = false;
    notifyListeners();
  }
}

/// يحمّل تذاكر المستخدم ويتيح إلغاء المؤهل منها.
class TicketsProvider extends ChangeNotifier {
  final BookingRepository repository;
  TicketsProvider(this.repository);
  List<Ticket> tickets = [];
  bool loading = false;
  String? error;
  Ticket? find(String id) {
    for (final t in tickets) {
      if (t.id == id) return t;
    }
    return null;
  }

  /// يسترجع التذاكر المحفوظة للمستخدم.
  Future<void> load(String userId) async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      tickets = await repository.getMyTickets(userId);
    } catch (e) {
      error = readableError(e);
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  /// يلغي التذكرة ثم يحدّث القائمة المعروضة.
  Future<bool> cancel(String ticketId, String userId) async {
    try {
      await repository.cancelBooking(ticketId, userId);
      await load(userId);
      return true;
    } catch (e) {
      error = readableError(e);
      notifyListeners();
      return false;
    }
  }

  void clear() {
    tickets = [];
    error = null;
    notifyListeners();
  }
}

/// يدير إشعارات المستخدم وعدد غير المقروء منها.
class NotificationsProvider extends ChangeNotifier {
  final NotificationsRepository repository;
  NotificationsProvider(this.repository);
  List<AppNotice> notices = [];
  String? _userId;
  int get unreadCount => notices.where((n) => !n.isRead).length;
  Future<void> load(String userId) async {
    _userId = userId;
    try {
      notices = await repository.getAll(userId);
    } catch (_) {
      notices = [];
    }
    notifyListeners();
  }

  Future<void> add(
    String userId,
    String title,
    String body, {
    String? ticketId,
  }) async {
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    await repository.add(
      AppNotice(id, userId, title, body, DateTime.now(), false, ticketId),
    );
    await load(userId);
  }

  /// يعلّم إشعارًا واحدًا كمقروء ويحفظ الحالة.
  Future<void> markRead(String id) async {
    if (_userId == null) return;
    notices =
        notices.map((n) => n.id == id ? n.copyWith(isRead: true) : n).toList();
    await repository.replace(_userId!, notices);
    notifyListeners();
  }

  /// يعلّم كل الإشعارات كمقروءة.
  Future<void> markAllRead() async {
    if (_userId == null) return;
    notices = notices.map((n) => n.copyWith(isRead: true)).toList();
    await repository.replace(_userId!, notices);
    notifyListeners();
  }

  /// يمسح إشعارات المستخدم من القائمة المحلية.
  Future<void> clearAll() async {
    if (_userId == null) return;
    notices = [];
    await repository.replace(_userId!, notices);
    notifyListeners();
  }

  void clear() {
    _userId = null;
    notices = [];
    notifyListeners();
  }
}

/// يحفظ اختيار الوضع الفاتح أو الداكن ويطبقه على التطبيق.
class ThemeProvider extends ChangeNotifier {
  final LocalStorage storage;
  ThemeProvider(this.storage);
  ThemeMode mode = ThemeMode.dark;
  Future<void> load() async {
    mode = await storage.readString('theme_mode') == 'light'
        ? ThemeMode.light
        : ThemeMode.dark;
    notifyListeners();
  }

  Future<void> toggle(bool light) async {
    mode = light ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    await storage.writeString('theme_mode', light ? 'light' : 'dark');
  }
}
