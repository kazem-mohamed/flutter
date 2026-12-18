class AppConstants {
  static const maxSeats = 6;
  static const regularSeatPrice = 80.0;
  static const vipSeatPrice = 140.0;
  static const bookingFee = 10.0;
  static const promoCode = 'CUE10';
  static const cancelWindow = Duration(hours: 2);
  static const currency = 'ج.م';
  static double priceForSeat(String seat) =>
      seat.startsWith('G') || seat.startsWith('H')
          ? vipSeatPrice
          : regularSeatPrice;
}

class AppRoutes {
  static const login = '/login';
  static const register = '/register';
  static const main = '/main';
  static const tickets = '/tickets';
  static const movieDetails = '/movie-details';
  static const showtimes = '/showtimes';
  static const seats = '/seats';
  static const checkout = '/checkout';
  static const bookingSuccess = '/booking-success';
  static const ticketDetails = '/ticket-details';
  static const favorites = '/favorites';
  static const notifications = '/notifications';
  static const settings = '/settings';
  static const editProfile = '/edit-profile';
}
