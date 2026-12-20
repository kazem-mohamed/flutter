import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/constants.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../widgets/common.dart';
import 'account_screens.dart';

/// يتيح اختيار اليوم والسينما وموعد عرض الفيلم.
class ShowtimesScreen extends StatelessWidget {
  const ShowtimesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<BookingProvider>();
    if (p.movie == null) {
      return const Scaffold(
        body: StatusView(
          icon: Icons.movie_outlined,
          title: 'اختار فيلم الأول',
          message: 'ارجع للرئيسية واختار فيلم.',
        ),
      );
    }
    final today = DateUtils.dateOnly(DateTime.now());
    return Scaffold(
      appBar: AppBar(title: const Text('اختيار العرض')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: PageFrame(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _bookingMovieHeader(context, p.movie!),
                const SizedBox(height: AppSpacing.xxl),
                Text(
                  'اختار اليوم',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 80,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: 7,
                    itemBuilder: (_, i) {
                      final day = today.add(Duration(days: i));
                      final selected = DateUtils.isSameDay(p.date, day);
                      return Padding(
                        padding: const EdgeInsetsDirectional.only(
                          end: AppSpacing.xs,
                        ),
                        child: ChoiceChip(
                          selected: selected,
                          label: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                i == 0
                                    ? 'اليوم'
                                    : DateFormat.E('ar_EG').format(day),
                              ),
                              Text(
                                '${day.day}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          onSelected: (_) => p.selectDate(day),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'اختار السينما',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                ...p.cinemas.map(
                  (cinema) => Padding(
                    padding: const EdgeInsetsDirectional.only(
                      bottom: AppSpacing.sm,
                    ),
                    child: _cinemaCard(context, cinema, p),
                  ),
                ),
                if (p.date != null && p.cinema != null) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Text(
                    'اختار الميعاد',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (p.showtimes.isEmpty)
                    Text(
                      'مفيش مواعيد متاحة لليوم ده.',
                      style: TextStyle(color: context.colors.secondaryText),
                    )
                  else
                    Wrap(
                      spacing: AppSpacing.xs,
                      runSpacing: AppSpacing.xs,
                      children: p.showtimes
                          .map(
                            (s) => ChoiceChip(
                              label: Text(
                                DateFormat.jm('ar_EG').format(s.dateTime),
                              ),
                              selected: p.showtime?.id == s.id,
                              onSelected: (_) => p.selectShowtime(s),
                            ),
                          )
                          .toList(),
                    ),
                ],
                if (p.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.md),
                    child: Text(
                      p.error!,
                      style: const TextStyle(color: AppColors.error),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: PageFrame(
          child: PrimaryButton(
            'اختيار الكراسي',
            onPressed: p.showtime == null || p.loadingSeats || p.error != null
                ? null
                : () => Navigator.pushNamed(context, AppRoutes.seats),
            loading: p.loadingSeats,
          ),
        ),
      ),
    );
  }

  /// يعرض بيانات السينما والمواعيد المتاحة بها.
  Widget _cinemaCard(BuildContext context, Cinema cinema, BookingProvider p) =>
      Card(
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => p.selectCinema(cinema),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Icon(
                  p.cinema?.id == cinema.id
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: p.cinema?.id == cinema.id
                      ? AppColors.redText
                      : context.colors.muted,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        cinema.name,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${cinema.location} · ${cinema.hall}',
                        style: TextStyle(color: context.colors.secondaryText),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

Widget _bookingMovieHeader(BuildContext context, Movie movie) => Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          child: SizedBox(
            width: 60,
            height: 90,
            child: MovieImage(movie.posterPath),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(movie.title,
              style: AppTheme.movieTitleStyle(
                  movie.title, Theme.of(context).textTheme.titleLarge)),
        ),
      ],
    );

/// يعرض خريطة المقاعد وحالة كل مقعد قبل الانتقال للدفع.
class SeatsScreen extends StatelessWidget {
  const SeatsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<BookingProvider>();
    if (p.showtime == null) {
      return const Scaffold(
        body: StatusView(
          icon: Icons.event_seat_outlined,
          title: 'اختار ميعاد الأول',
          message: 'ارجع واختار السينما والميعاد.',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('اختيار الكراسي')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: PageFrame(
            child: Column(
              children: [
                SizedBox(
                  height: 48,
                  width: double.infinity,
                  child: CustomPaint(painter: _ScreenArcPainter()),
                ),
                Text('الشاشة',
                    style: TextStyle(color: context.colors.secondaryText)),
                const SizedBox(height: AppSpacing.xxl),
                Directionality(
                  textDirection: ui.TextDirection.ltr,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Column(
                      children: [
                        for (var row = 0; row < 8; row++)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              children: [
                                _rowLabel(row),
                                for (var col = 0; col < 10; col++) ...[
                                  if (col == 5) const SizedBox(width: 14),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 3),
                                    child: _seat(context, p, row, col),
                                  ),
                                ],
                                _rowLabel(row),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Wrap(
                  spacing: AppSpacing.md,
                  runSpacing: AppSpacing.xs,
                  alignment: WrapAlignment.center,
                  children: [
                    _legend(
                      context,
                      'متاح',
                      context.colors.secondaryText,
                      Icons.event_seat_outlined,
                    ),
                    _legend(context, 'مختار', AppColors.red, Icons.check),
                    _legend(
                      context,
                      'محجوز',
                      context.colors.muted,
                      Icons.close,
                    ),
                    _legend(context, 'VIP', AppColors.brass, Icons.star),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: PageFrame(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      p.selected.isEmpty
                          ? 'اختار كرسي واحد على الأقل'
                          : (p.selected.toList()..sort()).join('، '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Text(
                    '${p.subtotal.toStringAsFixed(0)} ${AppConstants.currency}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              PrimaryButton(
                'المتابعة للدفع',
                onPressed: p.selected.isEmpty
                    ? null
                    : () => Navigator.pushNamed(context, AppRoutes.checkout),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// يحوّل رقم الصف إلى حرفه الظاهر بجانب المقاعد.
  Widget _rowLabel(int row) => SizedBox(
        width: 22,
        child: Text(String.fromCharCode(65 + row),
            textAlign: TextAlign.center,
            style: const TextStyle(color: AppColors.ash, fontSize: 12)),
      );

  /// يرسم المقعد حسب حالته: متاح أو مختار أو مشغول.
  Widget _seat(BuildContext context, BookingProvider p, int row, int col) {
    final seat = '${String.fromCharCode(65 + row)}${col + 1}';
    final vip = row >= 6;
    final occupied = p.booked.contains(seat);
    final selected = p.selected.contains(seat);
    final shape = const BorderRadius.only(
      topLeft: Radius.circular(8),
      topRight: Radius.circular(8),
      bottomLeft: Radius.circular(3),
      bottomRight: Radius.circular(3),
    );
    return Semantics(
      label: 'كرسي $seat، ${vip ? 'VIP' : 'عادي'}، '
          '${AppConstants.priceForSeat(seat).toStringAsFixed(0)} ج.م، '
          '${occupied ? 'محجوز' : selected ? 'مختار' : 'متاح'}',
      button: !occupied,
      child: InkWell(
        onTap: occupied
            ? null
            : () {
                if (!p.toggleSeat(seat)) {
                  showMessage(context, 'حتى 6 كراسي في الحجز.');
                }
              },
        child: AnimatedScale(
          scale: selected ? 1.06 : 1,
          duration: const Duration(milliseconds: 140),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: occupied
                  ? context.colors.card
                  : selected
                      ? AppColors.red
                      : context.colors.panel,
              border: Border.all(
                color: occupied
                    ? context.colors.outline
                    : selected
                        ? AppColors.red
                        : vip
                            ? AppColors.brass
                            : context.colors.secondaryText,
              ),
              borderRadius: shape,
            ),
            child: ClipRRect(
              borderRadius: shape,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (occupied)
                    CustomPaint(
                        painter: _SeatHatchPainter(context.colors.outline)),
                  Center(
                    child: Text(
                      occupied
                          ? '×'
                          : selected
                              ? '✓'
                              : seat,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: occupied
                            ? context.colors.muted
                            : selected
                                ? Colors.white
                                : vip
                                    ? AppColors.brass
                                    : context.colors.primaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// يشرح ألوان وأنماط المقاعد أسفل الخريطة.
  Widget _legend(
    BuildContext context,
    String label,
    Color color,
    IconData icon,
  ) =>
      Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: AppSpacing.xxs),
          Text(label),
        ],
      );
}

/// يرسم قوس الشاشة أمام صفوف المقاعد.
class _ScreenArcPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height)
      ..quadraticBezierTo(
          size.width / 2, -size.height * .55, size.width, size.height);
    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.bone
        ..strokeWidth = 3
        ..style = PaintingStyle.stroke,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// يرسم نمطًا للمقاعد غير المتاحة.
class _SeatHatchPainter extends CustomPainter {
  final Color color;
  _SeatHatchPainter(this.color);
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;
    for (double x = -size.height; x < size.width; x += 7) {
      canvas.drawLine(
          Offset(x, size.height), Offset(x + size.height, 0), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SeatHatchPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// شاشة مراجعة الحجز وإدخال كود الخصم قبل التأكيد.
class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});
  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

/// يدير كود الخصم وخطوة تأكيد الحجز.
class _CheckoutScreenState extends State<CheckoutScreen> {
  final _form = GlobalKey<FormState>();
  final _card = TextEditingController(), _name = TextEditingController();
  final _expiry = TextEditingController(), _cvv = TextEditingController();
  final _promo = TextEditingController();
  @override
  void dispose() {
    _card.dispose();
    _name.dispose();
    _expiry.dispose();
    _cvv.dispose();
    _promo.dispose();
    super.dispose();
  }

  /// يحفظ التذكرة وينتقل لشاشة النجاح عند اكتمال الحجز.
  Future<void> _confirm() async {
    if (!_form.currentState!.validate()) return;
    final userId = context.read<AuthProvider>().user!.id;
    final booking = context.read<BookingProvider>();
    final tickets = context.read<TicketsProvider>();
    final notices = context.read<NotificationsProvider>();
    final ticket = await booking.confirm(userId);
    if (!mounted) return;
    if (ticket == null) {
      showMessage(context, booking.error ?? 'تعذر تأكيد الحجز. حاول تاني.');
      if (booking.error?.contains('الكراسي') == true) {
        Navigator.pushReplacementNamed(context, AppRoutes.seats);
      }
      return;
    }
    await tickets.load(userId);
    try {
      await notices.add(
          userId, 'تم تأكيد الحجز', 'تذكرتك لفيلم ${ticket.movieTitle} جاهزة.',
          ticketId: ticket.id);
    } catch (_) {/* Ticket remains valid even if local notice storage fails. */}
    if (!mounted) return;
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.bookingSuccess,
      (route) => route.isFirst,
      arguments: ticket.id,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<BookingProvider>();
    if (p.movie == null ||
        p.showtime == null ||
        p.cinema == null ||
        p.selected.isEmpty) {
      return const Scaffold(
        body: StatusView(
          icon: Icons.event_seat_outlined,
          title: 'الحجز مش مكتمل',
          message: 'اختار العرض والكراسي الأول.',
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('تأكيد الحجز')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: PageFrame(
            child: Form(
              key: _form,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _bookingMovieHeader(context, p.movie!),
                  const SizedBox(height: AppSpacing.xl),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Column(
                        children: [
                          _summaryRow('السينما', p.cinema!.name),
                          _summaryRow(
                            'الميعاد',
                            DateFormat(
                              'EEEE d MMM، h:mm a',
                              'ar_EG',
                            ).format(p.showtime!.dateTime),
                          ),
                          _summaryRow(
                            'الكراسي',
                            (p.selected.toList()..sort()).join('، '),
                          ),
                          const Divider(),
                          _summaryRow(
                            'السعر',
                            '${p.subtotal.toStringAsFixed(0)} ج.م',
                          ),
                          _summaryRow(
                            'رسوم الحجز',
                            '${p.bookingFee.toStringAsFixed(0)} ج.م',
                          ),
                          if (p.promoApplied)
                            _summaryRow('خصم CUE10',
                                '-${p.discount.toStringAsFixed(0)} ج.م'),
                          _summaryRow(
                            'الإجمالي',
                            '${p.total.toStringAsFixed(0)} ج.م',
                            strong: true,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'كود الخصم',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _promo,
                          textCapitalization: TextCapitalization.characters,
                          decoration: const InputDecoration(
                            hintText: 'CUE10',
                          ),
                        ),
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      OutlinedButton(
                        onPressed: () {
                          final valid = p.applyPromo(_promo.text);
                          showMessage(
                            context,
                            valid
                                ? 'تم تطبيق خصم 10%.'
                                : 'الكود غير صحيح. جرّب CUE10.',
                          );
                        },
                        child: const Text('تطبيق'),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Text(
                    'بيانات الدفع التجريبي',
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    'لن يتم تحصيل أي مبلغ أو حفظ بيانات البطاقة.',
                    style: TextStyle(color: context.colors.secondaryText),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _label('رقم البطاقة'),
                  TextFormField(
                    controller: _card,
                    keyboardType: TextInputType.number,
                    textDirection: ui.TextDirection.ltr,
                    maxLength: 19,
                    decoration: const InputDecoration(
                      hintText: '1234 5678 9012 3456',
                      counterText: '',
                    ),
                    validator: (v) => RegExp(r'^\d{16}$')
                            .hasMatch((v ?? '').replaceAll(' ', ''))
                        ? null
                        : 'اكتب 16 رقم للبطاقة.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _label('الاسم على البطاقة'),
                  TextFormField(
                    controller: _name,
                    decoration: const InputDecoration(hintText: 'الاسم الكامل'),
                    validator: (v) => (v?.trim().length ?? 0) < 3
                        ? 'اكتب الاسم الموجود على البطاقة.'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('الانتهاء'),
                            TextFormField(
                              controller: _expiry,
                              keyboardType: TextInputType.datetime,
                              textDirection: ui.TextDirection.ltr,
                              maxLength: 5,
                              decoration: const InputDecoration(
                                hintText: 'MM/YY',
                                counterText: '',
                              ),
                              validator: _validateExpiry,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _label('CVV'),
                            TextFormField(
                              controller: _cvv,
                              obscureText: true,
                              keyboardType: TextInputType.number,
                              textDirection: ui.TextDirection.ltr,
                              maxLength: 3,
                              decoration: const InputDecoration(
                                hintText: '123',
                                counterText: '',
                              ),
                              validator: (v) =>
                                  RegExp(r'^\d{3}$').hasMatch(v ?? '')
                                      ? null
                                      : 'اكتب 3 أرقام.',
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                ],
              ),
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: PageFrame(
          child: PrimaryButton(
            'تأكيد الحجز · ${p.total.toStringAsFixed(0)} ج.م',
            onPressed: _confirm,
            loading: p.saving,
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.xs),
        child: Text(text),
      );
  /// يعرض بندًا من ملخص السعر مع إبراز الإجمالي.
  Widget _summaryRow(String label, String value, {bool strong = false}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
        child: Row(
          children: [
            Text(label),
            const Spacer(),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontWeight: strong ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      );
  String? _validateExpiry(String? value) {
    final match = RegExp(r'^(\d{2})/(\d{2})$').firstMatch(value ?? '');
    if (match == null) return 'اكتب التاريخ بالشكل MM/YY.';
    final month = int.parse(match.group(1)!);
    final year = 2000 + int.parse(match.group(2)!);
    final now = DateTime.now();
    if (month < 1 ||
        month > 12 ||
        year < now.year ||
        (year == now.year && month < now.month)) {
      return 'تاريخ الانتهاء غير صالح.';
    }
    return null;
  }
}

/// تؤكد نجاح الحجز وتعرض رابط التذكرة الجديدة.
class BookingSuccessScreen extends StatelessWidget {
  final String ticketId;
  const BookingSuccessScreen(this.ticketId, {super.key});
  @override
  Widget build(BuildContext context) {
    final ticket = context.watch<TicketsProvider>().find(ticketId);
    return Scaffold(
      body: SafeArea(
        child: Center(
            child: SingleChildScrollView(
                child: PageFrame(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const CircleAvatar(
                radius: 40,
                backgroundColor: AppColors.success,
                child: Icon(Icons.check, size: 42, color: Colors.white),
              ),
              const SizedBox(height: AppSpacing.xl),
              Text(
                'تم تأكيد الحجز',
                style: Theme.of(context).textTheme.displayMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'جاهز للمشهد الجاي؟ تذكرتك محفوظة في حسابك.',
                style: TextStyle(color: context.colors.secondaryText),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xxl),
              if (ticket != null) ...[
                TicketCard(ticket),
                const SizedBox(height: AppSpacing.md),
                Text('كود الحجز',
                    style: TextStyle(color: context.colors.secondaryText)),
                SelectableText(ticket.code,
                    textDirection: ui.TextDirection.ltr,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontFeatures: const [ui.FontFeature.tabularFigures()],
                    )),
              ],
              const SizedBox(height: AppSpacing.xxl),
              PrimaryButton(
                'عرض التذكرة',
                onPressed: () => Navigator.pushNamed(
                  context,
                  AppRoutes.ticketDetails,
                  arguments: ticketId,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: () => Navigator.popUntil(
                  context,
                  (route) => route.isFirst,
                ),
                child: const Text('الرجوع للرئيسية'),
              ),
            ],
          ),
        ))),
      ),
    );
  }
}
