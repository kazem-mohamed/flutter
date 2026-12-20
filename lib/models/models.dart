import '../core/constants.dart';

/// بيانات الفيلم الأساسية القادمة من TMDB والمستخدمة في القوائم.
class Movie {
  final int id;
  final String title, overview, posterPath, backdropPath, releaseDate;
  final double rating;
  final List<int> genreIds;
  const Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.backdropPath,
    required this.releaseDate,
    required this.rating,
    required this.genreIds,
  });
  /// يحوّل رد TMDB إلى فيلم مع قيم افتراضية للحقول الناقصة.
  factory Movie.fromJson(Map<String, dynamic> j) => Movie(
        id: (j['id'] as num?)?.toInt() ?? 0,
        title: (j['title'] ?? '') as String,
        overview: (j['overview'] ?? '') as String,
        posterPath: (j['poster_path'] ?? '') as String,
        backdropPath: (j['backdrop_path'] ?? '') as String,
        releaseDate: (j['release_date'] ?? '') as String,
        rating: (j['vote_average'] as num?)?.toDouble() ?? 0,
        genreIds: (j['genre_ids'] as List? ?? [])
            .map((e) => (e as num).toInt())
            .toList(),
      );
  /// يحوّل الفيلم إلى بيانات قابلة للحفظ محليًا.
  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'overview': overview,
        'poster_path': posterPath,
        'backdrop_path': backdropPath,
        'release_date': releaseDate,
        'vote_average': rating,
        'genre_ids': genreIds,
      };
}

/// نوع الفيلم كما يظهر في الفلاتر والتفاصيل.
class Genre {
  final int id;
  final String name;
  const Genre(this.id, this.name);
  factory Genre.fromJson(Map<String, dynamic> j) =>
      Genre((j['id'] as num).toInt(), j['name'] as String);
}

/// اسم الممثل ودوره وصورته في صفحة تفاصيل الفيلم.
class CastMember {
  final String name, character, profilePath;
  const CastMember(this.name, this.character, this.profilePath);
  factory CastMember.fromJson(Map<String, dynamic> j) => CastMember(
        (j['name'] ?? '') as String,
        (j['character'] ?? '') as String,
        (j['profile_path'] ?? '') as String,
      );
}

/// يجمع الفيلم ومدته وأنواعه وممثليه ورابط الإعلان.
class MovieDetails {
  final Movie movie;
  final int runtime;
  final List<Genre> genres;
  final List<CastMember> cast;
  final String? trailerKey;
  const MovieDetails(
    this.movie,
    this.runtime,
    this.genres,
    this.cast,
    this.trailerKey,
  );
}

/// حساب المستخدم المحلي وبيانات تسجيل دخوله.
class AppUser {
  final String id, name, email, password;
  const AppUser(this.id, this.name, this.email, this.password);
  factory AppUser.fromJson(Map<String, dynamic> j) => AppUser(
        j['id'] as String,
        j['name'] as String,
        j['email'] as String,
        j['password'] as String,
      );
  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'password': password,
      };
  /// ينشئ نسخة باسم جديد عند تعديل الملف الشخصي.
  AppUser copyWith({String? name}) =>
      AppUser(id, name ?? this.name, email, password);
}

/// بيانات السينما والقاعة المتاحة للحجز.
class Cinema {
  final String id, name, location, hall;
  const Cinema(this.id, this.name, this.location, this.hall);
}

/// موعد عرض فيلم داخل سينما معينة.
class Showtime {
  final String id, cinemaId;
  final int movieId;
  final DateTime dateTime;
  const Showtime(this.id, this.cinemaId, this.movieId, this.dateTime);
}

/// الحالات الممكنة للتذكرة بعد الحجز.
enum TicketStatus { active, cancelled }

/// بيانات التذكرة المحفوظة بعد إتمام الحجز.
class Ticket {
  final String id, userId, code, movieTitle, posterPath, cinemaName, showtimeId;
  final int movieId;
  final DateTime showtime, createdAt;
  final List<String> seats;
  final double total;
  final TicketStatus status;
  const Ticket({
    required this.id,
    required this.userId,
    required this.code,
    required this.movieId,
    required this.movieTitle,
    required this.posterPath,
    required this.cinemaName,
    required this.showtimeId,
    required this.showtime,
    required this.createdAt,
    required this.seats,
    required this.total,
    this.status = TicketStatus.active,
  });
  /// يسمح بالإلغاء فقط قبل موعد العرض بفترة الإلغاء المحددة.
  bool get canCancel =>
      status == TicketStatus.active &&
      showtime.difference(DateTime.now()) >= AppConstants.cancelWindow;
  /// ينشئ نسخة من التذكرة بحالة جديدة عند الإلغاء.
  Ticket copyWith({TicketStatus? status}) => Ticket(
        id: id,
        userId: userId,
        code: code,
        movieId: movieId,
        movieTitle: movieTitle,
        posterPath: posterPath,
        cinemaName: cinemaName,
        showtimeId: showtimeId,
        showtime: showtime,
        createdAt: createdAt,
        seats: seats,
        total: total,
        status: status ?? this.status,
      );
  /// يعيد بناء التذكرة من التخزين المحلي.
  factory Ticket.fromJson(Map<String, dynamic> j) => Ticket(
        id: j['id'] as String,
        userId: j['userId'] as String,
        code: j['code'] as String,
        movieId: (j['movieId'] as num).toInt(),
        movieTitle: j['movieTitle'] as String,
        posterPath: j['posterPath'] as String,
        cinemaName: j['cinemaName'] as String,
        showtimeId: j['showtimeId'] as String,
        showtime: DateTime.parse(j['showtime'] as String),
        createdAt: DateTime.parse(j['createdAt'] as String),
        seats: (j['seats'] as List).cast<String>(),
        total: (j['total'] as num).toDouble(),
        status: TicketStatus.values.byName(j['status'] as String),
      );
  /// يجهّز التذكرة للحفظ المحلي بصيغة JSON.
  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'code': code,
        'movieId': movieId,
        'movieTitle': movieTitle,
        'posterPath': posterPath,
        'cinemaName': cinemaName,
        'showtimeId': showtimeId,
        'showtime': showtime.toIso8601String(),
        'createdAt': createdAt.toIso8601String(),
        'seats': seats,
        'total': total,
        'status': status.name,
      };
}

/// إشعار مرتبط بالمستخدم، وقد يشير إلى تذكرة معينة.
class AppNotice {
  final String id, userId, title, body;
  final String? ticketId;
  final DateTime createdAt;
  final bool isRead;
  const AppNotice(
    this.id,
    this.userId,
    this.title,
    this.body,
    this.createdAt,
    this.isRead,
    this.ticketId,
  );
  /// ينشئ نسخة بعد تحديث حالة قراءة الإشعار.
  AppNotice copyWith({bool? isRead}) => AppNotice(
        id,
        userId,
        title,
        body,
        createdAt,
        isRead ?? this.isRead,
        ticketId,
      );
  factory AppNotice.fromJson(Map<String, dynamic> j) => AppNotice(
        j['id'] as String,
        j['userId'] as String,
        j['title'] as String,
        j['body'] as String,
        DateTime.parse(j['createdAt'] as String),
        j['isRead'] as bool? ?? false,
        j['ticketId'] as String?,
      );
  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'title': title,
        'body': body,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
        'ticketId': ticketId,
      };
}
