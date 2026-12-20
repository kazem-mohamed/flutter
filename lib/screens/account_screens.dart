import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../core/app_theme.dart';
import '../core/constants.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../widgets/common.dart';

/// تعرض تذاكر المستخدم وتفصل السارية عن الملغاة.
class TicketsScreen extends StatelessWidget {
  const TicketsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<TicketsProvider>();
    final userId = context.read<AuthProvider>().user?.id;
    final active = p.tickets
        .where(
          (t) =>
              t.status == TicketStatus.active &&
              t.showtime.isAfter(DateTime.now()),
        )
        .toList();
    final others = p.tickets.where((t) => !active.contains(t)).toList();
    return DefaultTabController(
      length: 2,
      child: Column(
        children: [
          PageFrame(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'تذاكري',
                    style: Theme.of(context).textTheme.headlineLarge,
                  ),
                ),
                IconButton(
                  tooltip: 'تحديث التذاكر',
                  onPressed: userId == null ? null : () => p.load(userId),
                  icon: const Icon(Icons.refresh),
                ),
              ],
            ),
          ),
          PageFrame(
            child: Container(
              height: 44,
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: context.colors.panel,
                border: Border.all(color: context.colors.outline),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: TabBar(
                dividerHeight: 0,
                indicatorSize: TabBarIndicatorSize.tab,
                indicator: BoxDecoration(
                  color: context.colors.raised,
                  border: Border.all(color: context.colors.outline),
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
                labelColor: context.colors.primaryText,
                unselectedLabelColor: context.colors.muted,
                tabs: const [
                  Tab(text: 'القادمة'),
                  Tab(text: 'السابقة والملغاة'),
                ],
              ),
            ),
          ),
          Expanded(
            child: p.loading && p.tickets.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : p.error != null && p.tickets.isEmpty
                    ? StatusView(
                        icon: Icons.error_outline,
                        title: 'مقدرناش نحمّل التذاكر',
                        message: p.error!,
                        action: 'حاول تاني',
                        onAction: userId == null ? null : () => p.load(userId),
                      )
                    : TabBarView(
                        children: [
                          _ticketList(context, active, userId),
                          _ticketList(context, others, userId),
                        ],
                      ),
          ),
        ],
      ),
    );
  }

  /// يبني قائمة التذاكر أو رسالة مناسبة عند خلوها.
  Widget _ticketList(BuildContext context, List<Ticket> list, String? userId) {
    if (list.isEmpty) {
      return StatusView(
        icon: Icons.confirmation_number_outlined,
        title: 'لسه مفيش تذاكر',
        message: 'تصفّح الأفلام واحجز مكانك.',
        action: 'تصفح الأفلام',
        primaryAction: true,
        onAction: () => Navigator.pushNamedAndRemoveUntil(
            context, AppRoutes.main, (_) => false),
      );
    }
    return RefreshIndicator(
      onRefresh: () => context.read<TicketsProvider>().load(userId!),
      child: ListView.builder(
        padding: const EdgeInsets.all(AppSpacing.lg),
        itemCount: list.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsetsDirectional.only(bottom: AppSpacing.sm),
          child: TicketCard(list[i]),
        ),
      ),
    );
  }
}

/// نسخة مستقلة من صفحة التذاكر يمكن فتحها من خارج التبويبات.
class TicketsPage extends StatelessWidget {
  const TicketsPage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(),
        body: SafeArea(child: const TicketsScreen()),
      );
}

/// بطاقة مختصرة تعرض بيانات التذكرة وتفتح تفاصيلها.
class TicketCard extends StatelessWidget {
  final Ticket ticket;
  const TicketCard(this.ticket, {super.key});
  @override
  Widget build(BuildContext context) => Card(
        color: context.colors.raised,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => Navigator.pushNamed(
            context,
            AppRoutes.ticketDetails,
            arguments: ticket.id,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ticket.movieTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTheme.movieTitleStyle(
                            ticket.movieTitle,
                            Theme.of(context)
                                .textTheme
                                .headlineMedium
                                ?.copyWith(fontSize: 20, height: 1.1)),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        ticket.cinemaName,
                        style: TextStyle(color: context.colors.secondaryText),
                      ),
                      if (ticket.seats
                          .any((s) => s.startsWith('G') || s.startsWith('H')))
                        const Text('VIP',
                            style: TextStyle(
                                color: AppColors.brass,
                                fontSize: 12,
                                fontWeight: FontWeight.bold)),
                      Text(
                        DateFormat(
                          'd MMM yyyy، h:mm a',
                          'ar_EG',
                        ).format(ticket.showtime),
                        style: TextStyle(color: context.colors.secondaryText),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        ticket.status == TicketStatus.cancelled
                            ? 'ملغاة'
                            : ticket.showtime.isBefore(DateTime.now())
                                ? 'انتهت'
                                : 'مؤكدة',
                        style: TextStyle(
                          color: ticket.status == TicketStatus.cancelled
                              ? AppColors.error
                              : AppColors.success,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                QrImageView(
                  data: ticket.code,
                  size: 72,
                  padding: const EdgeInsets.all(6),
                  backgroundColor: Colors.white,
                ),
              ],
            ),
          ),
        ),
      );
}

/// تعرض كود التذكرة وبيانات الفيلم والمقاعد وخيار الإلغاء.
class TicketDetailsScreen extends StatelessWidget {
  final String ticketId;
  const TicketDetailsScreen(this.ticketId, {super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<TicketsProvider>();
    final ticket = p.find(ticketId);
    if (ticket == null) {
      return Scaffold(
        appBar: AppBar(),
        body: p.loading
            ? const Center(child: CircularProgressIndicator())
            : const StatusView(
                icon: Icons.confirmation_number_outlined,
                title: 'التذكرة غير موجودة',
                message: 'يمكن تكون اتحذفت أو اتغير الحساب.',
              ),
      );
    }
    return Scaffold(
      appBar: AppBar(title: const Text('تفاصيل التذكرة')),
      body: SafeArea(
        child: SingleChildScrollView(
          child: PageFrame(
            child: Column(
              children: [
                Card(
                  color: context.colors.raised,
                  child: Padding(
                    padding: const EdgeInsets.all(AppSpacing.xl),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadius.sm),
                              child: SizedBox(
                                width: 72,
                                height: 108,
                                child: MovieImage(ticket.posterPath),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                ticket.movieTitle,
                                style: AppTheme.movieTitleStyle(
                                    ticket.movieTitle,
                                    Theme.of(context).textTheme.headlineMedium),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        _info(context, 'السينما', ticket.cinemaName),
                        _info(
                          context,
                          'الميعاد',
                          DateFormat(
                            'EEEE d MMMM yyyy، h:mm a',
                            'ar_EG',
                          ).format(ticket.showtime),
                        ),
                        _info(context, 'الكراسي', ticket.seats.join('، ')),
                        _info(
                          context,
                          'الإجمالي',
                          '${ticket.total.toStringAsFixed(0)} ${AppConstants.currency}',
                        ),
                        const Divider(height: AppSpacing.xxl),
                        Center(
                          child: Column(
                            children: [
                              QrImageView(
                                data: ticket.code,
                                size: 188,
                                padding: const EdgeInsets.all(12),
                                backgroundColor: Colors.white,
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                'كود الحجز',
                                style: TextStyle(
                                  color: context.colors.secondaryText,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.xs),
                              SelectableText(
                                ticket.code,
                                textDirection: ui.TextDirection.ltr,
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (ticket.status == TicketStatus.cancelled)
                  const Text(
                    'تم إلغاء هذه التذكرة.',
                    style: TextStyle(color: AppColors.error),
                  )
                else if (!ticket.canCancel)
                  Text(
                    'الإلغاء متاح قبل العرض بساعتين على الأقل.',
                    style: TextStyle(color: context.colors.secondaryText),
                  )
                else
                  OutlinedButton.icon(
                    onPressed: () => _cancel(context, ticket),
                    icon: const Icon(
                      Icons.cancel_outlined,
                      color: AppColors.error,
                    ),
                    label: const Text('إلغاء الحجز'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// يعرض صفًا واحدًا من تفاصيل التذكرة.
  Widget _info(BuildContext context, String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: AppSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 80,
              child: Text(
                label,
                style: TextStyle(color: context.colors.secondaryText),
              ),
            ),
            Expanded(child: Text(value, textAlign: TextAlign.end)),
          ],
        ),
      );
  /// يؤكد رغبة المستخدم ثم يلغي التذكرة إذا كانت مؤهلة.
  Future<void> _cancel(BuildContext context, Ticket ticket) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('إلغاء الحجز؟'),
        content: const Text('هتتلغي التذكرة وتبقى الكراسي متاحة للحجز تاني.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('رجوع'),
          ),
          FilledButton.icon(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFB3262B)),
            icon: const Icon(Icons.delete_outline),
            label: const Text('إلغاء الحجز'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final userId = context.read<AuthProvider>().user!.id;
    final tickets = context.read<TicketsProvider>();
    final success = await tickets.cancel(ticket.id, userId);
    if (!context.mounted) return;
    if (!success) {
      showMessage(context, tickets.error ?? 'تعذر إلغاء الحجز.');
      return;
    }
    await context.read<NotificationsProvider>().add(
          userId,
          'تم إلغاء الحجز',
          'اتلغت تذكرة ${ticket.movieTitle} والكراسي متاحة من جديد.',
          ticketId: ticket.id,
        );
    if (context.mounted) showMessage(context, 'تم إلغاء الحجز.');
  }
}

/// تعرض الأفلام التي أضافها المستخدم إلى المفضلة.
class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final movies = context.watch<FavoritesProvider>().movies;
    return Scaffold(
      appBar: AppBar(title: const Text('المفضلة')),
      body: movies.isEmpty
          ? const StatusView(
              icon: Icons.favorite_border,
              title: 'المفضلة فاضية',
              message: 'احفظ أفلامك هنا عشان ترجع لها بسهولة.',
            )
          : LayoutBuilder(
              builder: (context, constraints) => GridView.builder(
                padding: const EdgeInsets.all(AppSpacing.lg),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: constraints.maxWidth >= 400 ? 3 : 2,
                  crossAxisSpacing: AppSpacing.sm,
                  mainAxisSpacing: AppSpacing.md,
                  childAspectRatio: .52,
                ),
                itemCount: movies.length,
                itemBuilder: (_, i) => PosterCard(movies[i]),
              ),
            ),
    );
  }
}

/// تعرض الإشعارات وتتيح تعليمها كمقروءة.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<NotificationsProvider>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('الإشعارات'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'read') {
                p.markAllRead();
              } else {
                p.clearAll();
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'read', child: Text('تعليم الكل كمقروء')),
              PopupMenuItem(value: 'clear', child: Text('مسح الكل')),
            ],
          ),
        ],
      ),
      body: p.notices.isEmpty
          ? const StatusView(
              icon: Icons.notifications_none,
              title: 'مفيش إشعارات',
              message: 'هنقولك هنا أول ما يحصل جديد في حجوزاتك.',
            )
          : ListView.builder(
              itemCount: p.notices.length,
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemBuilder: (_, i) {
                final n = p.notices[i];
                return Card(
                  color: n.isRead ? context.colors.card : context.colors.raised,
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(AppSpacing.sm),
                    leading: CircleAvatar(
                      backgroundColor:
                          n.isRead ? context.colors.panel : AppColors.wine,
                      child: Icon(
                        Icons.notifications,
                        color:
                            n.isRead ? context.colors.muted : AppColors.redText,
                      ),
                    ),
                    title: Text(
                      n.title,
                      style: TextStyle(
                        fontWeight:
                            n.isRead ? FontWeight.normal : FontWeight.bold,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(n.body),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          DateFormat(
                            'd MMM، h:mm a',
                            'ar_EG',
                          ).format(n.createdAt),
                          style: TextStyle(
                            color: context.colors.muted,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    onTap: () async {
                      await p.markRead(n.id);
                      if (context.mounted && n.ticketId != null) {
                        Navigator.pushNamed(
                          context,
                          AppRoutes.ticketDetails,
                          arguments: n.ticketId,
                        );
                      }
                    },
                  ),
                );
              },
            ),
    );
  }
}

/// تعرض بيانات الحساب وروابط التذاكر والمفضلة والإعدادات.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    if (user == null) return const SizedBox();
    return ListView(
      key: const PageStorageKey('profile'),
      children: [
        PageFrame(
          child: Column(
            children: [
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  'حسابي',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              CircleAvatar(
                radius: 38,
                backgroundColor: AppColors.wine,
                child: Text(
                  user.name.isNotEmpty ? user.name[0].toUpperCase() : 'C',
                  style: const TextStyle(fontSize: 30, color: AppColors.bone),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(user.name, style: Theme.of(context).textTheme.titleLarge),
              Text(
                user.email,
                textDirection: ui.TextDirection.ltr,
                style: TextStyle(color: context.colors.secondaryText),
              ),
            ],
          ),
        ),
        _profileTile(
          context,
          Icons.edit_outlined,
          'تعديل الملف الشخصي',
          AppRoutes.editProfile,
        ),
        _profileTile(
          context,
          Icons.confirmation_number_outlined,
          'تذاكري',
          AppRoutes.tickets,
        ),
        _profileTile(
          context,
          Icons.favorite_border,
          'المفضلة',
          AppRoutes.favorites,
        ),
        _profileTile(
          context,
          Icons.notifications_none,
          'الإشعارات',
          AppRoutes.notifications,
        ),
        _profileTile(
          context,
          Icons.settings_outlined,
          'الإعدادات',
          AppRoutes.settings,
        ),
        const SizedBox(height: AppSpacing.lg),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: OutlinedButton.icon(
            onPressed: () => _logout(context),
            icon: const Icon(Icons.logout, color: AppColors.error),
            label: const Text('تسجيل الخروج'),
          ),
        ),
      ],
    );
  }

  /// يرسم صفًا قابلًا للضغط داخل قائمة الحساب.
  Widget _profileTile(
    BuildContext context,
    IconData icon,
    String title,
    String route,
  ) =>
      Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: AppSpacing.xxs,
        ),
        child: Card(
          child: ListTile(
            leading: Icon(icon),
            title: Text(title),
            trailing: const Icon(Icons.chevron_left),
            onTap: () => Navigator.pushNamed(context, route),
          ),
        ),
      );
  /// يؤكد الخروج ثم يمسح بيانات الجلسة من حالة التطبيق.
  Future<void> _logout(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('تسجيل الخروج؟'),
        content: const Text('تقدر ترجع لحسابك في أي وقت.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('رجوع'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('تسجيل الخروج'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    await context.read<AuthProvider>().logout();
    if (!context.mounted) return;
    context.read<FavoritesProvider>().clear();
    context.read<TicketsProvider>().clear();
    context.read<NotificationsProvider>().clear();
    context.read<BookingProvider>().clear();
    Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (_) => false);
  }
}

/// تعرض إعدادات المظهر والتحويل بين الوضعين الفاتح والداكن.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final p = context.watch<ThemeProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: PageFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('الوضع الفاتح'),
              subtitle: const Text('غيّر مظهر التطبيق'),
              value: p.mode == ThemeMode.light,
              onChanged: p.toggle,
            ),
            const Divider(),
            const SizedBox(height: AppSpacing.lg),
            Text('عن Cue', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: AppSpacing.xs),
            Text(
              'تطبيق تجريبي لحجز تذاكر السينما. الدفع والحجوزات محاكاة محلية.',
              style: TextStyle(color: context.colors.secondaryText),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'يستخدم هذا المنتج TMDB API، لكنه غير معتمد أو موصى به من TMDB.',
              style: TextStyle(color: context.colors.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

/// نموذج تعديل اسم المستخدم المعروض.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});
  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

/// يملأ الاسم الحالي ويحفظ الاسم الجديد بعد التحقق منه.
class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _name;
  final _form = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();
    _name = TextEditingController(
      text: context.read<AuthProvider>().user?.name ?? '',
    );
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<AuthProvider>();
    return Scaffold(
      appBar: AppBar(title: const Text('تعديل الملف الشخصي')),
      body: PageFrame(
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('الاسم'),
              const SizedBox(height: AppSpacing.xs),
              TextFormField(
                controller: _name,
                validator: (v) => (v?.trim().length ?? 0) < 3
                    ? 'اكتب اسم من ٣ أحرف على الأقل.'
                    : null,
              ),
              const SizedBox(height: AppSpacing.xl),
              PrimaryButton(
                'حفظ التغييرات',
                loading: p.loading,
                onPressed: () async {
                  if (!_form.currentState!.validate()) return;
                  final success = await context.read<AuthProvider>().updateName(
                        _name.text,
                      );
                  if (!context.mounted) return;
                  if (success) {
                    showMessage(context, 'تم حفظ الاسم.');
                    Navigator.pop(context);
                  } else {
                    showMessage(context, p.error ?? 'تعذر حفظ الاسم.');
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
