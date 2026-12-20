import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';

import 'core/app_theme.dart';
import 'core/constants.dart';
import 'providers/app_providers.dart';
import 'repositories/repositories.dart';
import 'screens/auth_screens.dart';
import 'screens/discovery_screens.dart';
import 'screens/booking_screens.dart';
import 'screens/account_screens.dart';
import 'services/local_storage.dart';
import 'services/tmdb_service.dart';

/// يجهّز إعدادات التطبيق والخدمات قبل عرض أول شاشة.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar_EG');
  await dotenv.load(fileName: '.env');
  final storage = LocalStorage();
  final auth = MockAuthRepository(storage);
  final booking = MockBookingRepository(storage);
  final notices = LocalNotificationsRepository(storage);
  // يوفّر حالة كل جزء من التطبيق للشاشات التي تحتاجها.
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider(auth)..checkAuth()),
        ChangeNotifierProvider(create: (_) => ThemeProvider(storage)..load()),
        ChangeNotifierProvider(create: (_) => MoviesProvider(TmdbService())),
        ChangeNotifierProvider(create: (_) => FavoritesProvider(storage)),
        ChangeNotifierProvider(create: (_) => BookingProvider(booking)),
        ChangeNotifierProvider(create: (_) => TicketsProvider(booking)),
        ChangeNotifierProvider(create: (_) => NotificationsProvider(notices)),
      ],
      child: const CueApp(),
    ),
  );
}

/// يضبط اللغة والثيم والتنقل بين شاشات التطبيق.
class CueApp extends StatelessWidget {
  const CueApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Cue',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: context.watch<ThemeProvider>().mode,
        locale: const Locale('ar', 'EG'),
        supportedLocales: const [Locale('ar', 'EG')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox(),
        ),
        home: const AuthGate(),
        // يحوّل اسم المسار إلى الشاشة المناسبة ويمرّر بياناتها عند الحاجة.
        onGenerateRoute: (settings) {
          final Widget page = switch (settings.name) {
            AppRoutes.login => const AuthScreen(),
            AppRoutes.register => const AuthScreen(register: true),
            AppRoutes.main => const MainShell(),
            AppRoutes.tickets => const TicketsPage(),
            AppRoutes.movieDetails => settings.arguments is int
                ? MovieDetailsScreen(settings.arguments as int)
                : const AuthGate(),
            AppRoutes.showtimes => const ShowtimesScreen(),
            AppRoutes.seats => const SeatsScreen(),
            AppRoutes.checkout => const CheckoutScreen(),
            AppRoutes.bookingSuccess => settings.arguments is String
                ? BookingSuccessScreen(settings.arguments as String)
                : const AuthGate(),
            AppRoutes.ticketDetails => settings.arguments is String
                ? TicketDetailsScreen(settings.arguments as String)
                : const AuthGate(),
            AppRoutes.favorites => const FavoritesScreen(),
            AppRoutes.notifications => const NotificationsScreen(),
            AppRoutes.settings => const SettingsScreen(),
            AppRoutes.editProfile => const EditProfileScreen(),
            _ => const AuthGate(),
          };
          return PageRouteBuilder<void>(
            settings: settings,
            transitionDuration: const Duration(milliseconds: 300),
            pageBuilder: (context, animation, secondaryAnimation) => page,
            transitionsBuilder:
                (context, animation, secondaryAnimation, child) =>
                    MediaQuery.of(context).disableAnimations
                        ? FadeTransition(opacity: animation, child: child)
                        : FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, .02),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          ),
          );
        },
      );
}
