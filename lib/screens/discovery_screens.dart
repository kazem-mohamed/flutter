import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/app_theme.dart';
import '../core/constants.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../widgets/common.dart';
import 'account_screens.dart';

/// الهيكل الرئيسي الذي يجمع التبويبات الأربعة وشريط التنقل السفلي.
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

/// يحتفظ بالتبويب المفتوح ويحمّل بيانات المستخدم بعد الدخول.
class _MainShellState extends State<MainShell> {
  int _tab = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final id = context.read<AuthProvider>().user?.id;
      if (id == null) return;
      context.read<FavoritesProvider>().load(id);
      context.read<TicketsProvider>().load(id);
      context.read<NotificationsProvider>().load(id);
      context.read<MoviesProvider>().loadHome();
      context.read<MoviesProvider>().search();
    });
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      const HomeScreen(),
      const SearchScreen(),
      const TicketsScreen(),
      const ProfileScreen(),
    ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _tab, children: pages),
      ),
      bottomNavigationBar: Material(
        color: context.colors.panel,
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: SizedBox(
                height: 64,
                child: Row(children: [
                  _navItem(
                      context, 0, 'الرئيسية', Icons.home_outlined, Icons.home),
                  _navItem(context, 1, 'بحث', Icons.search, Icons.search),
                  _navItem(
                      context,
                      2,
                      'تذاكري',
                      Icons.confirmation_number_outlined,
                      Icons.confirmation_number),
                  _navItem(
                      context, 3, 'حسابي', Icons.person_outline, Icons.person),
                ]),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// يرسم زر تبويب واحدًا مع تمييز التبويب النشط.
  Widget _navItem(BuildContext context, int index, String label,
      IconData inactiveIcon, IconData activeIcon) {
    final active = _tab == index;
    final color = active ? context.colors.primaryText : context.colors.muted;
    return Expanded(
        child: Semantics(
            selected: active,
            label: label,
            button: true,
            child: InkWell(
                hoverColor: AppColors.bone.withValues(alpha: .05),
                splashColor: AppColors.bone.withValues(alpha: .12),
                onTap: () => setState(() => _tab = index),
                child: Column(children: [
                  AnimatedContainer(
                      duration: const Duration(milliseconds: 160),
                      width: 28,
                      height: 3,
                      color: active ? AppColors.red : Colors.transparent),
                  const Spacer(),
                  Icon(active ? activeIcon : inactiveIcon,
                      color: color, size: 24),
                  const SizedBox(height: AppSpacing.xxs),
                  Text(label,
                      style: TextStyle(
                          color: color,
                          fontSize: 11,
                          fontWeight:
                              active ? FontWeight.w600 : FontWeight.normal)),
                  const Spacer(),
                ]))));
  }
}

/// تعرض الأفلام الحالية والشائعة والقادمة في الصفحة الرئيسية.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final movies = context.watch<MoviesProvider>();
    final name = context.select<AuthProvider, String>(
      (p) => p.user?.name ?? 'ضيف',
    );
    final unread = context.select<NotificationsProvider, int>(
      (p) => p.unreadCount,
    );
    return RefreshIndicator(
      onRefresh: movies.loadHome,
      child: CustomScrollView(
        key: const PageStorageKey('home'),
        slivers: [
          SliverToBoxAdapter(
            child: PageFrame(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'أهلًا، $name',
                          style: TextStyle(color: context.colors.secondaryText),
                        ),
                        Text(
                          'إيه الفيلم الليلة؟',
                          style: Theme.of(context).textTheme.headlineLarge,
                        ),
                      ],
                    ),
                  ),
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      IconButton.filledTonal(
                        tooltip: 'الإشعارات',
                        onPressed: () => Navigator.pushNamed(
                          context,
                          AppRoutes.notifications,
                        ),
                        icon: const Icon(Icons.notifications_none),
                      ),
                      if (unread > 0)
                        PositionedDirectional(
                          top: 0,
                          end: 0,
                          child: CircleAvatar(
                            radius: 9,
                            backgroundColor: AppColors.red,
                            child: Text(
                              unread > 9 ? '9+' : '$unread',
                              style: const TextStyle(
                                fontSize: 10,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if ((movies.nowError != null && movies.nowPlaying.isNotEmpty) ||
              (movies.popularError != null && movies.popular.isNotEmpty) ||
              (movies.upcomingError != null && movies.upcoming.isNotEmpty))
            SliverToBoxAdapter(
              child: PageFrame(
                child: Container(
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.wine,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.wifi_off_outlined, color: AppColors.bone),
                      SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text('الاتصال مقطوع. بنعرض الأفلام المحمّلة.',
                            style: TextStyle(color: AppColors.bone)),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          SliverToBoxAdapter(
            child: _sectionHeading(
              context,
              'يعرض الآن',
              'عيش المشهد على الشاشة الكبيرة',
            ),
          ),
          SliverToBoxAdapter(child: _featuredSection(context, movies)),
          SliverToBoxAdapter(
            child: _sectionHeading(
              context,
              'الأكثر شعبية',
              'أفلام الكل بيتكلم عنها',
            ),
          ),
          SliverToBoxAdapter(
            child: _horizontalSection(
              context,
              movies.popular,
              movies.popularLoading,
              movies.popularError,
              movies.loadHome,
            ),
          ),
          SliverToBoxAdapter(
            child: _sectionHeading(context, 'قريبًا', 'استعد للفصل الجاي'),
          ),
          SliverToBoxAdapter(
            child: _horizontalSection(
              context,
              movies.upcoming,
              movies.upcomingLoading,
              movies.upcomingError,
              movies.loadHome,
            ),
          ),
          const SliverToBoxAdapter(child: SizedBox(height: AppSpacing.xxl)),
        ],
      ),
    );
  }

  /// يحد عرض أقسام الرئيسية على الشاشات الكبيرة.
  Widget _bounded(Widget child) => Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: SizedBox(width: double.infinity, child: child)));

  /// يرسم عنوان قسم الأفلام والوصف القصير تحته.
  Widget _sectionHeading(BuildContext context, String title, String caption) =>
      _bounded(Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          AppSpacing.lg,
          AppSpacing.xxl,
          AppSpacing.lg,
          AppSpacing.md,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineLarge),
            Text(
              caption,
              style: TextStyle(color: context.colors.secondaryText),
            ),
          ],
        ),
      ));
  /// يعرض الأفلام المميزة في أعلى الصفحة.
  Widget _featuredSection(BuildContext context, MoviesProvider p) {
    if (p.nowLoading && p.nowPlaying.isEmpty) {
      return _bounded(const Padding(
        padding: EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.lg),
        child: AspectRatio(aspectRatio: 16 / 9, child: SkeletonBox()),
      ));
    }
    if (p.nowError != null && p.nowPlaying.isEmpty) {
      return StatusView(
        icon: Icons.wifi_off,
        title: 'مقدرناش نحمّل الأفلام',
        message: p.nowError!,
        action: 'حاول تاني',
        onAction: p.loadHome,
      );
    }
    if (p.nowPlaying.isEmpty) {
      return const StatusView(
        icon: Icons.movie_outlined,
        title: 'مفيش أفلام دلوقتي',
        message: 'ارجع بعد شوية.',
      );
    }
    return _bounded(Padding(
      padding: const EdgeInsetsDirectional.only(start: AppSpacing.lg),
      child: LayoutBuilder(builder: (context, constraints) {
        final cardWidth = constraints.maxWidth * .88 - AppSpacing.sm;
        return SizedBox(
          height: cardWidth * 9 / 16,
          child: PageView.builder(
            controller: PageController(viewportFraction: .88),
            itemCount: p.nowPlaying.take(7).length,
            itemBuilder: (context, index) {
              final movie = p.nowPlaying[index];
              return Padding(
                padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: InkWell(
                    onTap: () => Navigator.pushNamed(
                      context,
                      AppRoutes.movieDetails,
                      arguments: movie.id,
                    ),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        MovieImage(movie.backdropPath, size: 'w780'),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                AppColors.ink.withValues(alpha: .95),
                              ],
                              stops: const [.35, 1],
                            ),
                          ),
                        ),
                        PositionedDirectional(
                          start: AppSpacing.md,
                          end: AppSpacing.md,
                          bottom: AppSpacing.md,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              RatingBadge(movie.rating),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                movie.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTheme.movieTitleStyle(
                                    movie.title,
                                    Theme.of(context)
                                        .textTheme
                                        .headlineLarge
                                        ?.copyWith(color: AppColors.bone)),
                              ),
                              const Text(
                                'احجز مكانك دلوقتي',
                                style: TextStyle(color: AppColors.sand),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        );
      }),
    ));
  }

  /// يعرض قائمة بوسترات يمكن تمريرها أفقيًا.
  Widget _horizontalSection(
    BuildContext context,
    List<Movie> list,
    bool loading,
    String? error,
    VoidCallback retry,
  ) {
    if (loading && list.isEmpty) {
      return _bounded(SizedBox(
        height: 300,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          padding:
              const EdgeInsetsDirectional.symmetric(horizontal: AppSpacing.lg),
          itemCount: 3,
          separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.sm),
          itemBuilder: (_, __) => const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 152, height: 228),
              SizedBox(height: AppSpacing.xs),
              SkeletonBox(width: 120, height: 14, radius: 4),
              SizedBox(height: AppSpacing.xs),
              SkeletonBox(width: 75, height: 12, radius: 4),
            ],
          ),
        ),
      ));
    }
    if (error != null && list.isEmpty) {
      return StatusView(
        icon: Icons.wifi_off,
        title: 'مقدرناش نحمّل الأفلام',
        message: error,
        action: 'حاول تاني',
        onAction: retry,
      );
    }
    if (list.isEmpty) {
      return const StatusView(
        icon: Icons.movie_outlined,
        title: 'مفيش أفلام',
        message: 'ارجع بعد شوية.',
      );
    }
    return _bounded(SizedBox(
      height: 300,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.lg,
        ),
        itemCount: list.length,
        itemBuilder: (_, i) => Padding(
          padding: const EdgeInsetsDirectional.only(end: AppSpacing.sm),
          child: PosterCard(list[i], width: 152),
        ),
      ),
    ));
  }
}

/// شاشة البحث عن الأفلام مع فلتر النوع والتقييم.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});
  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

/// يدير نص البحث والتمرير وتحميل النتائج التالية.
class _SearchScreenState extends State<SearchScreen> {
  final _query = TextEditingController(), _scroll = ScrollController();
  Timer? _debounce;
  double? _ratingDraft;
  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 500) {
        context.read<MoviesProvider>().loadMore();
      }
    });
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  /// يؤخر طلب البحث قليلًا حتى ينتهي المستخدم من الكتابة.
  void _onQuery(String value) {
    _debounce?.cancel();
    setState(() {});
    _debounce = Timer(const Duration(milliseconds: 500), () {
      if (mounted) context.read<MoviesProvider>().setQuery(value);
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MoviesProvider>();
    return Column(
      children: [
        PageFrame(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'اكتشف فيلمك',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: _query,
                onChanged: _onQuery,
                decoration: InputDecoration(
                  hintText: 'ابحث عن فيلم…',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _query.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'مسح البحث',
                          onPressed: () {
                            _query.clear();
                            setState(() {});
                            p.setQuery('');
                          },
                          icon: const Icon(Icons.close),
                        ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Text('النوع', style: Theme.of(context).textTheme.titleMedium),
                  const Spacer(),
                  TextButton(
                    onPressed: () {
                      _query.clear();
                      setState(() {});
                      p.clearFilters();
                    },
                    child: const Text('مسح الفلاتر'),
                  ),
                ],
              ),
              SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: p.genres.length + 1,
                  itemBuilder: (_, i) {
                    final genre = i == 0 ? null : p.genres[i - 1];
                    return Padding(
                      padding: const EdgeInsetsDirectional.only(
                        end: AppSpacing.xs,
                      ),
                      child: ChoiceChip(
                        label: Text(genre?.name ?? 'الكل'),
                        selected: p.genreId == genre?.id,
                        onSelected: (_) => p.setGenre(genre?.id),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  const Text('أقل تقييم'),
                  Expanded(
                    child: Slider(
                      value: _ratingDraft ?? p.minRating,
                      min: 0,
                      max: 10,
                      divisions: 20,
                      label: (_ratingDraft ?? p.minRating).toStringAsFixed(1),
                      onChanged: (v) => setState(() => _ratingDraft = v),
                      onChangeEnd: (v) {
                        setState(() => _ratingDraft = null);
                        p.setMinRating(v);
                      },
                    ),
                  ),
                  Text((_ratingDraft ?? p.minRating).toStringAsFixed(1)),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: p.searchLoading && p.results.isEmpty
              ? const Center(child: CircularProgressIndicator())
              : p.searchError != null && p.results.isEmpty
                  ? StatusView(
                      icon: Icons.wifi_off,
                      title: 'البحث مش متاح دلوقتي',
                      message: p.searchError!,
                      action: 'حاول تاني',
                      onAction: p.search,
                    )
                  : p.results.isEmpty
                      ? const StatusView(
                          icon: Icons.search_off,
                          title: 'مفيش نتائج',
                          message: 'جرّب اسم تاني أو خفّف الفلاتر.',
                        )
                      : LayoutBuilder(
                          builder: (context, constraints) {
                            // يحافظ على نفس عرض الفلاتر حتى لا تكبر البوسترات على الويب.
                            final gridWidth = constraints.maxWidth > 560
                                ? 560.0
                                : constraints.maxWidth;
                            final columns = gridWidth >= 400 ? 3 : 2;
                            return Center(
                              child: SizedBox(
                                width: gridWidth,
                                child: GridView.builder(
                                  controller: _scroll,
                                  key: const PageStorageKey('searchResults'),
                                  padding: const EdgeInsets.all(AppSpacing.lg),
                                  gridDelegate:
                                      SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: columns,
                                    crossAxisSpacing: AppSpacing.sm,
                                    mainAxisSpacing: AppSpacing.md,
                                    childAspectRatio: .52,
                                  ),
                                  itemCount: p.results.length,
                                  itemBuilder: (_, i) => PosterCard(p.results[i]),
                                ),
                              ),
                            );
                          },
                        ),
        ),
        if (p.searchMoreLoading)
          const Padding(
            padding: EdgeInsets.all(AppSpacing.xs),
            child: CircularProgressIndicator(),
          ),
      ],
    );
  }
}

/// شاشة تفاصيل فيلم واحد قبل بدء الحجز.
class MovieDetailsScreen extends StatefulWidget {
  final int movieId;
  const MovieDetailsScreen(this.movieId, {super.key});
  @override
  State<MovieDetailsScreen> createState() => _MovieDetailsScreenState();
}

/// يحمّل تفاصيل الفيلم ويتيح إعادة المحاولة عند فشل الطلب.
class _MovieDetailsScreenState extends State<MovieDetailsScreen> {
  late Future<MovieDetails> _future;
  @override
  void initState() {
    super.initState();
    _future = context.read<MoviesProvider>().details(widget.movieId);
  }

  /// يعيد طلب التفاصيل بعد حدوث خطأ في الشبكة.
  void _retry() => setState(
        () => _future = context.read<MoviesProvider>().details(widget.movieId),
      );
  @override
  Widget build(BuildContext context) => FutureBuilder<MovieDetails>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
                body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Scaffold(
              appBar: AppBar(),
              body: StatusView(
                icon: Icons.wifi_off,
                title: 'مقدرناش نحمّل التفاصيل',
                message: readableError(snapshot.error ?? ''),
                action: 'حاول تاني',
                onAction: _retry,
              ),
            );
          }
          final details = snapshot.data!;
          final movie = details.movie;
          return Scaffold(
            body: CustomScrollView(
              slivers: [
                SliverAppBar(
                  expandedHeight: 250,
                  pinned: true,
                  actions: [FavoriteButton(movie)],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        MovieImage(movie.backdropPath, size: 'w780'),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                context.colors.background
                                    .withValues(alpha: .95),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: PageFrame(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(AppRadius.md),
                              child: SizedBox(
                                width: 104,
                                height: 156,
                                child:
                                    MovieImage(movie.posterPath, size: 'w500'),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    movie.title,
                                    style: AppTheme.movieTitleStyle(
                                        movie.title,
                                        Theme.of(context)
                                            .textTheme
                                            .headlineLarge),
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  RatingBadge(movie.rating),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    '${details.runtime} دقيقة · ${movie.releaseDate}',
                                    style: TextStyle(
                                      color: context.colors.secondaryText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Wrap(
                          spacing: AppSpacing.xs,
                          runSpacing: AppSpacing.xs,
                          children: details.genres
                              .map((g) => Chip(label: Text(g.name)))
                              .toList(),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          'القصة',
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          movie.overview.isEmpty
                              ? 'لا توجد نبذة متاحة للفيلم.'
                              : movie.overview,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                        if (details.cast.isNotEmpty) ...[
                          const SizedBox(height: AppSpacing.xxl),
                          Text(
                            'فريق التمثيل',
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          SizedBox(
                            height: 145,
                            child: ListView.builder(
                              scrollDirection: Axis.horizontal,
                              itemCount: details.cast.length,
                              itemBuilder: (_, i) {
                                final actor = details.cast[i];
                                return SizedBox(
                                  width: 96,
                                  child: Padding(
                                    padding: const EdgeInsetsDirectional.only(
                                      end: AppSpacing.sm,
                                    ),
                                    child: Column(
                                      children: [
                                        ClipOval(
                                          child: SizedBox(
                                            width: 72,
                                            height: 72,
                                            child: MovieImage(
                                              actor.profilePath,
                                              size: 'w185',
                                            ),
                                          ),
                                        ),
                                        const SizedBox(height: AppSpacing.xs),
                                        Text(
                                          actor.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        Text(
                                          actor.character,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: context.colors.muted,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                        const SizedBox(height: AppSpacing.xl),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            bottomNavigationBar: SafeArea(
              child: PageFrame(
                child: PrimaryButton(
                  'احجز الآن',
                  icon: Icons.confirmation_number_outlined,
                  onPressed: () {
                    context.read<BookingProvider>().start(movie);
                    Navigator.pushNamed(context, AppRoutes.showtimes);
                  },
                ),
              ),
            ),
          );
        },
      );
}
