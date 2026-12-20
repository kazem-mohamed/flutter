import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cue/models/models.dart';
import 'package:cue/repositories/repositories.dart';
import 'package:cue/services/local_storage.dart';
import 'package:cue/providers/app_providers.dart';

/// يتحقق من حساب الأسعار وصحة الحجز وقواعد الإلغاء.
void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  // يتأكد أن الأسعار والرسوم والخصم توافق القيم المعروضة في الدفع.
  test('brand sheet seat prices, fee and CUE10 match checkout', () async {
    final booking = BookingProvider(MockBookingRepository(LocalStorage()));
    booking.start(const Movie(
      id: 42,
      title: 'Movie',
      overview: '',
      posterPath: '',
      backdropPath: '',
      releaseDate: '',
      rating: 0,
      genreIds: [],
    ));
    final date = DateTime.now().add(const Duration(days: 1));
    booking.selectDate(date);
    booking.selectCinema(booking.cinemas.first);
    await booking.selectShowtime(booking.showtimes.first);
    final seats = ['G1', 'G2'];
    for (final seat in seats) {
      if (!booking.booked.contains(seat)) booking.toggleSeat(seat);
    }
    // المقاعد المشغولة تختلف حسب العرض، لذا نختار أول مقعدين VIP متاحين.
    if (booking.selected.length < 2) {
      for (final seat in ['G3', 'G4', 'G5', 'H1', 'H2', 'H3']) {
        if (!booking.booked.contains(seat) && booking.selected.length < 2) {
          booking.toggleSeat(seat);
        }
      }
    }
    expect(booking.subtotal, 280);
    expect(booking.bookingFee, 10);
    expect(booking.total, 290);
    expect(booking.applyPromo('CUE10'), isTrue);
    expect(booking.discount, 29);
    expect(booking.total, 261);
  });

  // يمنع حجز المقعد مرتين ويعيد إتاحته بعد إلغاء التذكرة.
  test('booking blocks duplicate seat and cancellation releases it', () async {
    final repo = MockBookingRepository(LocalStorage());
    final at = DateTime.now().add(const Duration(days: 1));
    final showtimeId =
        '42-vox-${DateTime(at.year, at.month, at.day).toIso8601String()}-20';
    final occupied = await repo.getBookedSeats(showtimeId);
    final seat = [
      for (var row = 65; row <= 72; row++)
        for (var number = 1; number <= 10; number++)
          '${String.fromCharCode(row)}$number',
    ].firstWhere((s) => !occupied.contains(s));
    Ticket ticket(String id) => Ticket(
          id: id,
          userId: 'user1',
          code: 'CUE$id',
          movieId: 42,
          movieTitle: 'Movie',
          posterPath: '',
          cinemaName: 'VOX',
          showtimeId: showtimeId,
          showtime: at,
          createdAt: DateTime.now(),
          seats: [seat],
          total: 100,
        );

    await repo.createBooking(ticket('1'));
    expect(await repo.getBookedSeats(showtimeId), contains(seat));
    await expectLater(repo.createBooking(ticket('2')), throwsStateError);
    await repo.cancelBooking('1', 'user1');
    expect(await repo.getBookedSeats(showtimeId), isNot(contains(seat)));
    await repo.createBooking(ticket('2'));
    expect((await repo.getMyTickets('user2')), isEmpty);
  });

  // يمنع الإلغاء خلال آخر ساعتين قبل العرض.
  test('ticket inside two-hour window cannot be cancelled', () async {
    final ticket = Ticket(
      id: '1',
      userId: 'u',
      code: 'CUE1',
      movieId: 1,
      movieTitle: 'Movie',
      posterPath: '',
      cinemaName: 'Cinema',
      showtimeId: 'showtime',
      showtime: DateTime.now().add(const Duration(minutes: 90)),
      createdAt: DateTime.now(),
      seats: const ['A1'],
      total: 100,
    );
    expect(ticket.canCancel, isFalse);
  });
}
