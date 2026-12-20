import 'dart:math';
import '../core/constants.dart';

import '../models/models.dart';
import '../services/local_storage.dart';

/// يحدد عمليات الحساب التي تستخدمها الواجهة دون ربطها بطريقة تخزين معينة.
abstract class AuthRepository {
  Future<AppUser?> currentUser();
  Future<AppUser> register(String name, String email, String password);
  Future<AppUser> login(String email, String password);
  Future<AppUser> updateName(AppUser user, String name);
  Future<void> logout();
}

/// ينفّذ تسجيل الدخول والحسابات محليًا لهذا النموذج من التطبيق.
class MockAuthRepository implements AuthRepository {
  final LocalStorage storage;
  MockAuthRepository(this.storage);
  Future<List<AppUser>> _users() async =>
      (await storage.readList('users')).map(AppUser.fromJson).toList();
  Future<void> _save(List<AppUser> users) =>
      storage.writeList('users', users.map((u) => u.toJson()).toList());
  @override
  /// يسترجع الحساب الذي سجّل دخوله آخر مرة.
  Future<AppUser?> currentUser() async {
    final id = await storage.readString('current_user_id');
    if (id == null) return null;
    for (final user in await _users()) {
      if (user.id == id) return user;
    }
    await storage.remove('current_user_id');
    return null;
  }

  @override
  /// ينشئ حسابًا محليًا ويمنع تكرار الإيميل.
  Future<AppUser> register(String name, String email, String password) async {
    final users = await _users();
    final normalized = email.trim().toLowerCase();
    if (users.any((u) => u.email == normalized)) {
      throw StateError('الإيميل ده مستخدم قبل كده. جرّب تسجيل الدخول.');
    }
    final user = AppUser(
      DateTime.now().microsecondsSinceEpoch.toString(),
      name.trim(),
      normalized,
      password,
    );
    users.add(user);
    await _save(users);
    await storage.writeString('current_user_id', user.id);
    return user;
  }

  @override
  /// يطابق بيانات الدخول مع الحسابات المحلية.
  Future<AppUser> login(String email, String password) async {
    for (final user in await _users()) {
      if (user.email == email.trim().toLowerCase() &&
          user.password == password) {
        await storage.writeString('current_user_id', user.id);
        return user;
      }
    }
    throw StateError('الإيميل أو كلمة المرور غير صحيحة.');
  }

  @override
  /// يحدّث اسم الحساب مع الاحتفاظ بباقي بياناته.
  Future<AppUser> updateName(AppUser user, String name) async {
    final users = await _users();
    final updated = user.copyWith(name: name.trim());
    await _save(users.map((u) => u.id == user.id ? updated : u).toList());
    return updated;
  }

  @override
  /// ينهي الجلسة الحالية دون حذف الحساب.
  Future<void> logout() => storage.remove('current_user_id');
}

/// يحدد عمليات السينما والمواعيد والمقاعد والتذاكر.
abstract class BookingRepository {
  List<Cinema> getCinemas();
  List<Showtime> getShowtimes(int movieId, String cinemaId, DateTime date);
  Future<Set<String>> getBookedSeats(String showtimeId);
  Future<Ticket> createBooking(Ticket ticket);
  Future<List<Ticket>> getMyTickets(String userId);
  Future<Ticket> cancelBooking(String ticketId, String userId);
}

/// ينفّذ حجوزات تجريبية محفوظة على الجهاز.
class MockBookingRepository implements BookingRepository {
  final LocalStorage storage;
  MockBookingRepository(this.storage);
  static const cinemas = [
    Cinema('vox', 'VOX Cinemas', 'مول مصر، 6 أكتوبر', 'قاعة 1'),
    Cinema('amc', 'AMC Cinemas', 'كايرو فيستيفال سيتي', 'قاعة 2'),
    Cinema('galaxy', 'Galaxy Cinema', 'المنيل، القاهرة', 'قاعة 3'),
  ];
  @override
  List<Cinema> getCinemas() => cinemas;
  @override
  /// ينشئ مواعيد ثابتة لليوم ويستبعد المواعيد التي انتهت.
  List<Showtime> getShowtimes(int movieId, String cinemaId, DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    return [14, 17, 20, 23]
        .map((hour) {
          final at = day.add(Duration(hours: hour));
          return Showtime(
            '$movieId-$cinemaId-${day.toIso8601String()}-$hour',
            cinemaId,
            movieId,
            at,
          );
        })
        .where((s) => s.dateTime.isAfter(DateTime.now()))
        .toList();
  }

  Future<List<String>> _ticketUserIds() async =>
      (await storage.readList('ticket_user_ids'))
          .map((entry) => entry['id'] as String)
          .toList();
  /// يجمع تذاكر كل المستخدمين لمعرفة المقاعد المشغولة.
  Future<List<Ticket>> _allTickets() async {
    final result = <Ticket>[];
    for (final userId in await _ticketUserIds()) {
      result.addAll(await getMyTickets(userId));
    }
    return result;
  }

  /// يحفظ تذاكر المستخدم ويسجّل معرفه في قائمة المستخدمين أصحاب التذاكر.
  Future<void> _saveUserTickets(String userId, List<Ticket> tickets) async {
    final ids = await _ticketUserIds();
    if (!ids.contains(userId)) {
      ids.add(userId);
      await storage.writeList(
          'ticket_user_ids', ids.map((id) => {'id': id}).toList());
    }
    await storage.writeList(
        'tickets_$userId', tickets.map((ticket) => ticket.toJson()).toList());
  }

  @override
  /// يجمع المقاعد التجريبية المشغولة مع المقاعد المحجوزة فعلًا لهذا العرض.
  Future<Set<String>> getBookedSeats(String showtimeId) async {
    final seed = showtimeId.codeUnits.fold<int>(0, (a, b) => a * 31 + b);
    final random = Random(seed);
    final booked = <String>{};
    while (booked.length < 12) {
      booked.add(
        '${String.fromCharCode(65 + random.nextInt(8))}${random.nextInt(10) + 1}',
      );
    }
    for (final ticket in await _allTickets()) {
      if (ticket.showtimeId == showtimeId &&
          ticket.status == TicketStatus.active) {
        booked.addAll(ticket.seats);
      }
    }
    return booked;
  }

  @override
  /// يتحقق من المقاعد والموعد قبل حفظ التذكرة.
  Future<Ticket> createBooking(Ticket ticket) async {
    if (ticket.seats.isEmpty ||
        ticket.seats.length > AppConstants.maxSeats ||
        ticket.seats.toSet().length != ticket.seats.length ||
        ticket.seats
            .any((seat) => !RegExp(r'^[A-H](10|[1-9])$').hasMatch(seat))) {
      throw StateError('اختار من 1 إلى 6 كراسي صالحة.');
    }
    if (!ticket.showtime.isAfter(DateTime.now())) {
      throw StateError('ميعاد العرض انتهى. اختار عرض تاني.');
    }
    final booked = await getBookedSeats(ticket.showtimeId);
    if (ticket.seats.any(booked.contains)) {
      throw StateError('بعض الكراسي اتـحجزت دلوقتي. اختار كراسي تانية.');
    }
    final tickets = await getMyTickets(ticket.userId);
    tickets.add(ticket);
    await _saveUserTickets(ticket.userId, tickets);
    return ticket;
  }

  @override
  /// يعرض تذاكر المستخدم من الأحدث إلى الأقدم.
  Future<List<Ticket>> getMyTickets(String userId) async =>
      (await storage.readList('tickets_$userId')).map(Ticket.fromJson).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  @override
  /// يلغي تذكرة المستخدم إذا كان الوقت المتبقي يسمح بذلك.
  Future<Ticket> cancelBooking(String ticketId, String userId) async {
    final tickets = await getMyTickets(userId);
    final index = tickets.indexWhere(
      (t) => t.id == ticketId && t.userId == userId,
    );
    if (index < 0) throw StateError('التذكرة غير موجودة.');
    final ticket = tickets[index];
    if (!ticket.canCancel) {
      throw StateError('الإلغاء متاح قبل العرض بساعتين على الأقل.');
    }
    tickets[index] = ticket.copyWith(status: TicketStatus.cancelled);
    await _saveUserTickets(userId, tickets);
    return tickets[index];
  }
}

/// يحدد عمليات قراءة الإشعارات وحفظها.
abstract class NotificationsRepository {
  Future<List<AppNotice>> getAll(String userId);
  Future<void> add(AppNotice notice);
  Future<void> replace(String userId, List<AppNotice> notices);
}

/// يحفظ إشعارات كل مستخدم في التخزين المحلي.
class LocalNotificationsRepository implements NotificationsRepository {
  final LocalStorage storage;
  LocalNotificationsRepository(this.storage);
  String _key(String userId) => 'notifications_$userId';
  @override
  /// يعيد إشعارات المستخدم مرتبة من الأحدث.
  Future<List<AppNotice>> getAll(String userId) async =>
      (await storage.readList(_key(userId))).map(AppNotice.fromJson).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
  @override
  /// يضيف إشعارًا جديدًا في بداية القائمة.
  Future<void> add(AppNotice notice) async {
    final notices = await getAll(notice.userId);
    notices.insert(0, notice);
    await replace(notice.userId, notices);
  }

  @override
  /// يحفظ القائمة بعد تعديل حالة قراءة الإشعارات.
  Future<void> replace(String userId, List<AppNotice> notices) =>
      storage.writeList(_key(userId), notices.map((n) => n.toJson()).toList());
}
