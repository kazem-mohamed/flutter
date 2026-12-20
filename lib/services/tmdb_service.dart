import 'package:dio/dio.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../models/models.dart';

/// يجلب الأفلام وتفاصيلها من TMDB ويحوّل الرد إلى موديلات التطبيق.
class TmdbService {
  static const imageBase = 'https://image.tmdb.org/t/p/';
  final Dio _dio;
  TmdbService()
      : _dio = Dio(
          BaseOptions(
            baseUrl: 'https://api.themoviedb.org/3',
            connectTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 15),
            headers: {
              'Authorization': 'Bearer ${dotenv.env['TMDB_READ_TOKEN'] ?? ''}',
              'accept': 'application/json',
            },
            queryParameters: {'language': 'ar-EG'},
          ),
        );

  /// يبني رابط صورة TMDB بالحجم المطلوب.
  static String? image(String path, {String size = 'w342'}) =>
      path.isEmpty ? null : '$imageBase$size$path';

  /// ينفّذ طلب GET ويحوّل أخطاء الشبكة إلى رسالة واضحة للمستخدم.
  Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, dynamic>? params,
  ]) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: params,
      );
      return response.data ?? {};
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        throw const TmdbException('مفتاح TMDB غير صالح. راجع ملف .env.');
      }
      throw const TmdbException(
        'مقدرناش نحمّل الأفلام. تحقق من الاتصال وحاول تاني.',
      );
    }
  }

  /// يحوّل نتائج TMDB إلى قائمة أفلام صالحة للعرض.
  List<Movie> _results(Map<String, dynamic> j) => (j['results'] as List? ?? [])
      .map((e) => Movie.fromJson(Map<String, dynamic>.from(e as Map)))
      .where((m) => m.id != 0)
      .toList();

  /// يجلب الأفلام المعروضة الآن.
  Future<List<Movie>> nowPlaying([int page = 1]) async =>
      _results(await _get('/movie/now_playing', {'page': page}));
  /// يجلب الأفلام الأكثر شعبية.
  Future<List<Movie>> popular([int page = 1]) async =>
      _results(await _get('/movie/popular', {'page': page}));
  /// يجلب الأفلام القادمة.
  Future<List<Movie>> upcoming([int page = 1]) async =>
      _results(await _get('/movie/upcoming', {'page': page}));
  /// يبحث عن فيلم بالاسم ويستبعد المحتوى المخصص للبالغين.
  Future<List<Movie>> search(String query, [int page = 1]) async => _results(
        await _get('/search/movie', {
          'query': query,
          'page': page,
          'include_adult': false,
        }),
      );
  /// يعرض أفلامًا حسب النوع والحد الأدنى للتقييم.
  Future<List<Movie>> discover({
    int? genreId,
    double? minRating,
    int page = 1,
  }) async =>
      _results(
        await _get('/discover/movie', {
          'page': page,
          'include_adult': false,
          'sort_by': 'popularity.desc',
          if (genreId != null) 'with_genres': genreId,
          if (minRating != null && minRating > 0) 'vote_average.gte': minRating,
        }),
      );
  /// يجلب أنواع الأفلام المتاحة للفلاتر.
  Future<List<Genre>> genres() async {
    final j = await _get('/genre/movie/list');
    return (j['genres'] as List? ?? [])
        .map((e) => Genre.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  /// يجمع بيانات الفيلم والممثلين والإعلان في طلب واحد.
  Future<MovieDetails> details(int movieId) async {
    final j = await _get('/movie/$movieId', {
      'append_to_response': 'credits,videos',
    });
    final movie = Movie.fromJson({
      ...j,
      'genre_ids':
          (j['genres'] as List? ?? []).map((e) => (e as Map)['id']).toList(),
    });
    final genres = (j['genres'] as List? ?? [])
        .map((e) => Genre.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final cast = ((j['credits'] as Map?)?['cast'] as List? ?? [])
        .take(12)
        .map((e) => CastMember.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    final videos = ((j['videos'] as Map?)?['results'] as List? ?? []);
    // يختار أول إعلان رسمي متاح على YouTube.
    String? trailer;
    for (final video in videos) {
      if (video is Map &&
          video['site'] == 'YouTube' &&
          video['type'] == 'Trailer') {
        trailer = video['key'] as String?;
        break;
      }
    }
    return MovieDetails(
      movie,
      (j['runtime'] as num?)?.toInt() ?? 0,
      genres,
      cast,
      trailer,
    );
  }
}

/// خطأ مخصص لعرض رسالة مفهومة عند فشل طلب TMDB.
class TmdbException implements Exception {
  final String message;
  const TmdbException(this.message);
  @override
  String toString() => message;
}
