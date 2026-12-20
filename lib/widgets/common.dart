import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../core/app_theme.dart';
import '../core/constants.dart';
import '../models/models.dart';
import '../providers/app_providers.dart';
import '../services/tmdb_service.dart';

/// يوسّط محتوى الصفحة ويحد عرضه على الشاشات الكبيرة.
class PageFrame extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  const PageFrame({
    super.key,
    required this.child,
    this.padding = const EdgeInsetsDirectional.all(AppSpacing.lg),
  });
  @override
  Widget build(BuildContext context) => Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Padding(
            padding: MediaQuery.sizeOf(context).width < 360 &&
                    padding == const EdgeInsetsDirectional.all(AppSpacing.lg)
                ? const EdgeInsetsDirectional.all(AppSpacing.md)
                : padding,
            child: child,
          ),
        ),
      );
}

/// زر أساسي يعرض حالة التحميل وأيقونة اختيارية.
class PrimaryButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final IconData? icon;
  const PrimaryButton(
    this.label, {
    super.key,
    required this.onPressed,
    this.loading = false,
    this.icon,
  });

  @override
  State<PrimaryButton> createState() => _PrimaryButtonState();
}

/// يصغّر الزر قليلًا أثناء الضغط لإظهار تفاعل المستخدم.
class _PrimaryButtonState extends State<PrimaryButton> {
  bool pressed = false;

  @override
  Widget build(BuildContext context) => Listener(
      onPointerDown: (_) {
        if (widget.onPressed != null && !widget.loading) {
          setState(() => pressed = true);
        }
      },
      onPointerUp: (_) => setState(() => pressed = false),
      onPointerCancel: (_) => setState(() => pressed = false),
      child: AnimatedScale(
          scale: pressed ? .98 : 1,
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          child: SizedBox(
            width: double.infinity,
            height: 48,
            child: FilledButton(
              onPressed: widget.loading ? null : widget.onPressed,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (widget.loading)
                    const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                  if (!widget.loading && widget.icon != null)
                    Icon(widget.icon, size: 18),
                  if (widget.loading || widget.icon != null)
                    const SizedBox(width: AppSpacing.xs),
                  Text(widget.label),
                ],
              ),
            ),
          )));
}

/// رسالة موحدة لحالات الفراغ والخطأ مع زر اختياري للمحاولة مجددًا.
class StatusView extends StatelessWidget {
  final IconData icon;
  final String title, message;
  final String? action;
  final VoidCallback? onAction;
  final bool primaryAction;
  const StatusView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.action,
    this.onAction,
    this.primaryAction = false,
  });
  @override
  Widget build(BuildContext context) => Center(
        child: Container(
          margin: const EdgeInsets.all(AppSpacing.lg),
          constraints: const BoxConstraints(maxWidth: 460),
          child: CustomPaint(
            foregroundPainter: _DashedBorderPainter(context.colors.outline),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.xxl),
              decoration: BoxDecoration(
                color: context.colors.card,
                borderRadius: BorderRadius.circular(AppRadius.lg),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 44, color: context.colors.muted),
                  const SizedBox(height: AppSpacing.md),
                  Text(title,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: AppSpacing.xs),
                  Text(message,
                      textAlign: TextAlign.center,
                      style: TextStyle(color: context.colors.secondaryText)),
                  if (action != null) ...[
                    const SizedBox(height: AppSpacing.lg),
                    primaryAction
                        ? FilledButton(
                            onPressed: onAction, child: Text(action!))
                        : OutlinedButton(
                            onPressed: onAction, child: Text(action!)),
                  ],
                ],
              ),
            ),
          ),
        ),
      );
}

/// يرسم الإطار المتقطع حول رسالة الحالة.
class _DashedBorderPainter extends CustomPainter {
  final Color color;
  _DashedBorderPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(
          Offset.zero & size, const Radius.circular(AppRadius.lg)));
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1
      ..style = PaintingStyle.stroke;
    for (final metric in path.computeMetrics()) {
      for (double distance = 0; distance < metric.length; distance += 10) {
        canvas.drawPath(
            metric.extractPath(distance, math.min(distance + 6, metric.length)),
            paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// مساحة مؤقتة تظهر أثناء تحميل المحتوى.
class SkeletonBox extends StatefulWidget {
  final double? width, height;
  final double radius;
  const SkeletonBox({super.key, this.width, this.height, this.radius = 12});

  @override
  State<SkeletonBox> createState() => _SkeletonBoxState();
}

/// يحرّك لون مساحة التحميل ويوقف الحركة عند تعطيل الأنيميشن.
class _SkeletonBoxState extends State<SkeletonBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 700),
  )..repeat(reverse: true);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: controller,
        builder: (context, child) => Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            color: Color.lerp(
                context.colors.card,
                context.colors.raised,
                MediaQuery.of(context).disableAnimations
                    ? .5
                    : controller.value),
            borderRadius: BorderRadius.circular(widget.radius),
          ),
        ),
      );
}

/// يعرض صورة TMDB المحفوظة مؤقتًا أو شعار التطبيق عند غيابها.
class MovieImage extends StatelessWidget {
  final String path;
  final String size;
  final double? width, height;
  final BoxFit fit;
  const MovieImage(
    this.path, {
    super.key,
    this.size = 'w342',
    this.width,
    this.height,
    this.fit = BoxFit.cover,
  });
  @override
  Widget build(BuildContext context) {
    final url = TmdbService.image(path, size: size);
    Widget fallback() => Container(
          width: width,
          height: height,
          color: context.colors.card,
          alignment: Alignment.center,
          child: SvgPicture.asset(
            Theme.of(context).brightness == Brightness.dark
                ? 'desgine/cue-mark-dark.svg'
                : 'desgine/cue-mark-light.svg',
            width: 32,
            height: 32,
          ),
        );
    if (url == null) return fallback();
    return CachedNetworkImage(
      imageUrl: url,
      width: width,
      height: height,
      fit: fit,
      fadeInDuration: const Duration(milliseconds: 200),
      placeholder: (context, url) => fallback(),
      errorWidget: (context, url, error) => fallback(),
    );
  }
}

/// يبدّل حالة الفيلم في المفضلة ويعكسها في شكل الأيقونة.
class FavoriteButton extends StatelessWidget {
  final Movie movie;
  const FavoriteButton(this.movie, {super.key});
  @override
  Widget build(BuildContext context) {
    final active = context.select<FavoritesProvider, bool>(
      (p) => p.contains(movie.id),
    );
    return IconButton(
      tooltip: active ? 'شيل من المفضلة' : 'أضف للمفضلة',
      onPressed: () => context.read<FavoritesProvider>().toggle(movie),
      icon: Icon(
        active ? Icons.favorite : Icons.favorite_border,
        color: active ? AppColors.redText : context.colors.primaryText,
      ),
    );
  }
}

/// بطاقة الفيلم: البوستر والتقييم والمفضلة والعنوان وسنة الإصدار.
class PosterCard extends StatelessWidget {
  final Movie movie;
  final double? width;
  const PosterCard(this.movie, {super.key, this.width});
  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.md),
          onTap: () => Navigator.pushNamed(
            context,
            AppRoutes.movieDetails,
            arguments: movie.id,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AspectRatio(
                aspectRatio: 2 / 3,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      MovieImage(movie.posterPath),
                      PositionedDirectional(
                        top: AppSpacing.xs,
                        start: AppSpacing.xs,
                        child: RatingBadge(movie.rating),
                      ),
                      PositionedDirectional(
                        top: 0,
                        end: 0,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: AppColors.ink.withValues(alpha: .78),
                            borderRadius: BorderRadius.circular(AppRadius.full),
                          ),
                          child: FavoriteButton(movie),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                movie.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTheme.movieTitleStyle(
                    movie.title, Theme.of(context).textTheme.titleMedium),
              ),
              Text(
                movie.releaseDate.length >= 4
                    ? movie.releaseDate.substring(0, 4)
                    : 'فيلم',
                style: TextStyle(color: context.colors.muted, fontSize: 12),
              ),
            ],
          ),
        ),
      );
}

/// شارة صغيرة تعرض تقييم الفيلم من عشرة.
class RatingBadge extends StatelessWidget {
  final double rating;
  const RatingBadge(this.rating, {super.key});
  @override
  Widget build(BuildContext context) => Semantics(
        label: 'تقييم ${rating.toStringAsFixed(1)} من 10',
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.ink.withValues(alpha: .82),
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(AppRadius.sm),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.star_rounded, size: 14, color: AppColors.brass),
              const SizedBox(width: 3),
              Text(
                rating.toStringAsFixed(1),
                style: const TextStyle(
                  color: AppColors.bone,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
}

/// يعرض رسالة سريعة أسفل الشاشة للمستخدم.
void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message), duration: const Duration(seconds: 4)),
  );
}
