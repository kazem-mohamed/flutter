import 'package:cue/models/models.dart';
import 'package:cue/providers/app_providers.dart';
import 'package:cue/repositories/repositories.dart';
import 'package:cue/services/local_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// يتحقق من عزل بيانات المستخدمين وحد المقاعد في الحجز.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // يثبت حفظ الحساب ومنع الإيميل المكرر وفصل المفضلة بين الحسابات.
  test(
      'registration persists, duplicate email is blocked, favorites are isolated',
      () async {
    final storage = LocalStorage();
    final auth = MockAuthRepository(storage);
    final first =
        await auth.register('First User', 'FIRST@example.com', 'secret1');
    expect((await auth.currentUser())?.id, first.id);
    await expectLater(
      auth.register('Duplicate', 'first@example.com', 'secret2'),
      throwsStateError,
    );
    final second =
        await auth.register('Second User', 'second@example.com', 'secret2');
    final favorites = FavoritesProvider(storage);
    const movie = Movie(
        id: 42,
        title: 'Test',
        overview: '',
        posterPath: '',
        backdropPath: '',
        releaseDate: '',
        rating: 8,
        genreIds: []);
    await favorites.load(first.id);
    await favorites.toggle(movie);
    expect(favorites.contains(42), isTrue);
    await favorites.load(second.id);
    expect(favorites.contains(42), isFalse);
    await favorites.load(first.id);
    expect(favorites.contains(42), isTrue);
  });

  // يرفض اختيار مقعد سابع بعد الوصول للحد المسموح.
  test('booking provider rejects a seventh seat', () async {
    final repository = MockBookingRepository(LocalStorage());
    final booking = BookingProvider(repository);
    const movie = Movie(
        id: 1,
        title: 'Test',
        overview: '',
        posterPath: '',
        backdropPath: '',
        releaseDate: '',
        rating: 8,
        genreIds: []);
    booking.start(movie);
    final day = DateTime.now().add(const Duration(days: 1));
    final cinema = repository.getCinemas().first;
    booking.selectDate(day);
    booking.selectCinema(cinema);
    await booking.selectShowtime(
        repository.getShowtimes(movie.id, cinema.id, day).first);
    final available = [
      for (var row = 65; row <= 72; row++)
        for (var number = 1; number <= 10; number++)
          '${String.fromCharCode(row)}$number'
    ].where((seat) => !booking.booked.contains(seat)).take(7).toList();
    for (final seat in available.take(6)) {
      expect(booking.toggleSeat(seat), isTrue);
    }
    expect(booking.toggleSeat(available[6]), isFalse);
    expect(booking.selected.length, 6);
  });
}
