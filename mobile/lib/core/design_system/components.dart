import '../localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../app/app_providers.dart';
import '../../app/navigation.dart';
import '../../data/demo_repository.dart';
import '../../domain/entities/entity.dart';
import '../localization/formatters.dart';
import 'assistant_presence.dart';
import 'floating_app_bar.dart';
import 'floating_nav_bar.dart';
import 'page_background_texture.dart';
import 'theme.dart';

export 'page_background_texture.dart';

class NavChevron extends StatelessWidget {
  const NavChevron({super.key, this.size = 22, this.color});
  final double size;
  final Color? color;
  @override
  Widget build(BuildContext context) => Icon(
    // Symbols.chevron_right_rounded has matchTextDirection: true, so Flutter mirrors
    // it in RTL. Do not pick chevron_left manually — that double-flips.
    Symbols.chevron_right_rounded,
    size: size,
    color: color ?? Theme.of(context).colorScheme.onSurfaceVariant,
  );
}

class DemoLabel extends StatelessWidget {
  const DemoLabel({super.key, required this.text, this.danger = false});
  final String text;
  final bool danger;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(Brand.spaceMd),
    decoration: BoxDecoration(
      color: danger
          ? Theme.of(context).colorScheme.errorContainer
          : Theme.of(
              context,
            ).colorScheme.secondaryContainer.withValues(alpha: .45),
      borderRadius: BorderRadius.circular(Brand.radiusMd),
    ),
    child: Text(
      text,
      style: TextStyle(
        fontSize: 12,
        height: 1.6,
        color: danger
            ? Theme.of(context).colorScheme.onErrorContainer
            : Theme.of(context).colorScheme.onSurface,
      ),
    ),
  );
}

class PersonalizationHint extends StatelessWidget {
  const PersonalizationHint(this.regionName, {super.key});
  final String regionName;
  @override
  Widget build(BuildContext context) => Text(
    L.message687(regionName),
    style: Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
      height: 1.5,
    ),
  );
}

/// Detail-page assistant entry (page footer). Shell tabs use app-bar presence
/// instead — [PageFrame] omits this CTA on shell locations.
/// Tap opens the assistant — do not duplicate with mid-page promo cards.
class AssistantAskCta extends StatelessWidget {
  const AssistantAskCta({
    super.key,
    this.onPressed,
    this.intent = '',
    this.contextId = '',
    this.contextRoute = '',
  });
  final VoidCallback? onPressed;
  final String intent, contextId, contextRoute;

  @override
  Widget build(BuildContext context) {
    final routeState = maybeGoRouterState(context);
    final resolvedRoute = contextRoute.isNotEmpty
        ? contextRoute
        : routeState?.uri.toString() ?? '';
    final resolvedId = contextId.isNotEmpty
        ? contextId
        : assistantContextIdFromLocation(
            resolvedRoute.isNotEmpty
                ? resolvedRoute
                : routeState?.matchedLocation ?? '',
          );
    final open =
        onPressed ??
        () => context.openAssistant(
          intent: intent,
          contextId: resolvedId,
          contextRoute: resolvedRoute,
        );

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Divider(),
        const SizedBox(height: Brand.spaceLg),
        Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              GestureDetector(
                onTap: open,
                behavior: HitTestBehavior.opaque,
                child: const AssistantPresence(
                  size: 72,
                  state: AssistantPresenceState.idle,
                  excludeSemantics: true,
                ),
              ),
              TextButton(
                onPressed: open,
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.primary,
                ),
                child: Text(
                  L.message002,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontFamily: 'Vazirmatn',
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Marks a [PageFrame] child that should ignore horizontal page padding.
mixin EdgeToEdgeWidget on Widget {}

/// Wraps any child so [PageFrame] lays it out edge-to-edge.
class EdgeToEdge extends StatelessWidget with EdgeToEdgeWidget {
  const EdgeToEdge({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) => child;
}

class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    this.title,
    required this.children,
    this.subtitle,
    this.subtitleWidget,
    this.actions = const [],
    this.scrollKey,
    this.assistant = true,
    this.assistantIntent = '',
    this.assistantContextId = '',
    this.assistantContextRoute = '',
    this.padding,
    this.childSpacing = Brand.spaceLg,
    this.texture,
  });
  final String? title;
  final String? subtitle;
  final Widget? subtitleWidget;
  final List<Widget> children, actions;
  final String? scrollKey;

  /// When true, append [AssistantAskCta] on detail routes. Shell tabs already
  /// show همرات in [FloatingShellAppBar], so the footer is skipped there.
  final bool assistant;
  final String assistantIntent, assistantContextId, assistantContextRoute;
  final EdgeInsetsGeometry? padding;
  final double childSpacing;
  final PageTextureKind? texture;
  @override
  Widget build(BuildContext context) {
    final navClearance = FloatingNavInset.of(context);
    final appBarClearance = FloatingAppBarInset.of(context);
    final location = maybeGoRouterState(context)?.matchedLocation;
    final showAsk = assistant && location != null && !isShellLocation(location);
    final defaultPadding = EdgeInsetsDirectional.fromSTEB(
      Brand.spaceLg,
      20 + appBarClearance,
      Brand.spaceLg,
      Brand.spaceXl + navClearance,
    );
    final resolved = (padding ?? defaultPadding).resolve(
      Directionality.of(context),
    );
    final listPadding = EdgeInsets.only(
      top: resolved.top,
      bottom: resolved.bottom,
    );
    final horizontalPadding = EdgeInsets.only(
      left: resolved.left,
      right: resolved.right,
    );
    Widget inset(Widget child) =>
        Padding(padding: horizontalPadding, child: child);
    final subtitleStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final hasTitle = title != null && title!.isNotEmpty;
    final showHeader =
        hasTitle ||
        subtitle != null ||
        subtitleWidget != null ||
        actions.isNotEmpty;
    final content = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 840),
        child: SingleChildScrollView(
          key: PageStorageKey(scrollKey ?? title ?? 'page'),
          padding: listPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showHeader) ...[
                inset(
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (hasTitle)
                              Text(
                                title!,
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                      fontFamily: 'Cairo',
                                      fontWeight: FontWeight.w700,
                                    ),
                              ),
                            if (hasTitle &&
                                (subtitleWidget != null || subtitle != null))
                              const SizedBox(height: Brand.spaceSm),
                            if (subtitleWidget != null)
                              DefaultTextStyle.merge(
                                style: subtitleStyle,
                                child: subtitleWidget!,
                              )
                            else if (subtitle != null)
                              Text(subtitle!, style: subtitleStyle),
                          ],
                        ),
                      ),
                      ...actions,
                    ],
                  ),
                ),
                const SizedBox(height: 20),
              ],
              for (final child in children) ...[
                child is EdgeToEdgeWidget ? child : inset(child),
                SizedBox(height: childSpacing),
              ],
              if (showAsk)
                inset(
                  AssistantAskCta(
                    intent: assistantIntent,
                    contextId: assistantContextId,
                    contextRoute: assistantContextRoute,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
    return SafeArea(
      top: appBarClearance == 0,
      bottom: navClearance == 0,
      child: texture == null
          ? content
          : Stack(
              fit: StackFit.expand,
              children: [
                PageBackgroundTexture(kind: texture!),
                content,
              ],
            ),
    );
  }
}

/// Optional leave interceptor for detail routes (wizard back/home/system back).
class DetailNavigationController extends ChangeNotifier {
  Future<bool> Function()? _willLeave;
  bool _notifyScheduled = false;
  bool _disposed = false;

  Future<bool> Function()? get willLeave => _willLeave;

  set willLeave(Future<bool> Function()? value) {
    final guardedChanged = (_willLeave == null) != (value == null);
    _willLeave = value;
    // Guards attach from didChangeDependencies/didUpdateWidget, which run
    // while ancestors are still building. Notify after this frame so the
    // ListenableBuilder that toggles PopScope.canPop can rebuild safely.
    if (!guardedChanged || _disposed) return;
    _scheduleNotify();
  }

  void _scheduleNotify() {
    if (_notifyScheduled) return;
    _notifyScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _notifyScheduled = false;
      if (_disposed) return;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class DetailNavigationScope
    extends InheritedNotifier<DetailNavigationController> {
  const DetailNavigationScope({
    super.key,
    required DetailNavigationController controller,
    required super.child,
  }) : super(notifier: controller);

  static DetailNavigationController? maybeOf(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<DetailNavigationScope>()
      ?.notifier;
}

/// Registers [onWillLeave] with the enclosing [DetailScaffold] while mounted.
/// Return `true` to allow leaving, `false` to stay.
class DetailLeaveGuard extends StatefulWidget {
  const DetailLeaveGuard({
    super.key,
    required this.onWillLeave,
    required this.child,
  });

  final Future<bool> Function() onWillLeave;
  final Widget child;

  @override
  State<DetailLeaveGuard> createState() => _DetailLeaveGuardState();
}

class _DetailLeaveGuardState extends State<DetailLeaveGuard> {
  DetailNavigationController? _controller;

  bool _owns(DetailNavigationController controller) =>
      controller.willLeave == widget.onWillLeave;

  void _attach(DetailNavigationController? next) {
    if (identical(_controller, next)) {
      _controller?.willLeave = widget.onWillLeave;
      return;
    }
    if (_controller != null && _owns(_controller!)) {
      _controller!.willLeave = null;
    }
    _controller = next;
    _controller?.willLeave = widget.onWillLeave;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _attach(DetailNavigationScope.maybeOf(context));
  }

  @override
  void didUpdateWidget(covariant DetailLeaveGuard oldWidget) {
    super.didUpdateWidget(oldWidget);
    _controller?.willLeave = widget.onWillLeave;
  }

  @override
  void dispose() {
    if (_controller != null && _owns(_controller!)) {
      _controller!.willLeave = null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

class DetailScaffold extends StatefulWidget {
  const DetailScaffold({super.key, required this.child});
  final Widget child;
  @override
  State<DetailScaffold> createState() => _DetailScaffoldState();
}

class _DetailScaffoldState extends State<DetailScaffold> {
  final _nav = DetailNavigationController();

  Future<void> _leave(void Function(BuildContext context) navigate) async {
    final guard = _nav.willLeave;
    if (guard != null) {
      final allow = await guard();
      if (!allow || !mounted) return;
    }
    if (!mounted) return;
    navigate(context);
  }

  @override
  void dispose() {
    _nav.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    return ListenableBuilder(
      listenable: _nav,
      builder: (context, _) {
        final guarded = _nav.willLeave != null;
        return PopScope(
          canPop: !guarded,
          onPopInvokedWithResult: (didPop, result) async {
            if (didPop || !guarded) return;
            final allow = await _nav.willLeave!.call();
            if (!allow || !mounted) return;
            final router = GoRouter.of(this.context);
            if (router.canPop()) {
              router.pop();
            } else {
              router.go('/home');
            }
          },
          child: DetailNavigationScope(
            controller: _nav,
            child: Scaffold(
              body: Stack(
                fit: StackFit.expand,
                children: [
                  MediaQuery(
                    data: media.copyWith(
                      padding: media.padding.copyWith(top: 0),
                    ),
                    child: FloatingAppBarInset(
                      clearance:
                          FloatingChromeMetrics.contentClearance +
                          media.padding.top,
                      child: widget.child,
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: FloatingEdgeScrim(
                      edge: FloatingEdge.top,
                      height: FloatingEdgeScrimMetrics.topHeight(context),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: FloatingDetailAppBar(
                      onBack: () => _leave((ctx) {
                        if (ctx.canPop()) {
                          ctx.pop();
                        } else {
                          ctx.go('/home');
                        }
                      }),
                      onHome: () => _leave((ctx) => ctx.go('/home')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(
    this.title, {
    super.key,
    this.action,
    this.onTap,
    this.chevron = false,
  });
  final String title;
  final String? action;
  final VoidCallback? onTap;
  final bool chevron;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      alignment: WrapAlignment.spaceBetween,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: Brand.spaceLg,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleSmall?.copyWith(
            fontFamily: 'Cairo',
            color: scheme.onSurfaceVariant,
            fontWeight: FontWeight.w700,
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onTap,
            child: chevron
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(action!),
                      const SizedBox(width: 2),
                      Icon(
                        // matchTextDirection: true — mirrors correctly in RTL.
                        Symbols.chevron_right_rounded,
                        size: 18,
                        color: scheme.primary,
                      ),
                    ],
                  )
                : Text(action!),
          ),
      ],
    );
  }
}

/// List duty: icon chip + title + short subtitle + chevron.
/// Tap opens a record detail. Do not use for status/action or hub navigation.
class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.title,
    this.subtitle,
    this.icon = Symbols.article_rounded,
    this.onTap,
    this.trailing,
    this.child,
    this.color,
    this.borderColor,
    this.semanticLabel,
    this.subtitleMaxLines = 1,
  });
  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback? onTap;
  final Widget? trailing, child;
  final Color? color, borderColor;
  final String? semanticLabel;

  /// List cards keep a one-line subtitle. Pass `null` on detail screens so the
  /// full copy can wrap.
  final int? subtitleMaxLines;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final card = Card(
      shape: borderColor == null
          ? null
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Brand.radiusLg),
              side: BorderSide(color: borderColor!, width: 1.2),
            ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Brand.radiusLg),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(Brand.spaceLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: (color ?? Brand.primary).withValues(alpha: .09),
                      borderRadius: BorderRadius.circular(Brand.radiusMd),
                    ),
                    child: Icon(icon, color: color ?? scheme.primary),
                  ),
                  const SizedBox(width: Brand.spaceMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: Brand.spaceXs),
                          Text(
                            subtitle!,
                            maxLines: subtitleMaxLines,
                            overflow: subtitleMaxLines == null
                                ? TextOverflow.visible
                                : TextOverflow.ellipsis,
                            style: Theme.of(
                              context,
                            ).textTheme.bodySmall?.copyWith(height: 1.4),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (trailing != null)
                    trailing!
                  else if (onTap != null)
                    const NavChevron(),
                ],
              ),
              if (child != null) ...[const SizedBox(height: 14), child!],
            ],
          ),
        ),
      ),
    );
    if (onTap == null && semanticLabel == null) return card;
    return Semantics(
      button: onTap != null,
      label: semanticLabel ?? title,
      child: card,
    );
  }
}

class ServiceTile extends StatelessWidget {
  const ServiceTile({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });
  final String title, subtitle;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) =>
      InfoCard(title: title, subtitle: subtitle, icon: icon, onTap: onTap);
}

/// Navigate duty: filled grid tile, icon-first, short label.
/// Tap opens a hub or starts a named flow. Prefer filled over [outlined] on tabs.
class DomainTile extends StatelessWidget {
  const DomainTile({
    super.key,
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
    this.color,
    this.tall = false,
    this.outlined = false,
    this.semanticLabel,
  });
  final String title;
  final String? subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final Color? color;
  final bool tall;

  /// Transparent fill with a gradient stroke (page texture shows through).
  /// Prefer filled tiles on tab roots so Navigate stays one silhouette.
  final bool outlined;
  final String? semanticLabel;

  static const _endTeal = Brand.primary;
  static const _endInk = Brand.pageDark;
  static const _endDanger = Color(0xFF7F1D1D);
  static const _darkStart = Brand.primary;
  static const _darkEnd = Brand.teal;
  static const _darkDangerStart = Color(0xFF7F1D1D);
  static const _darkDangerEnd = Color(0xFF991B1B);
  static const _borderWidth = 1.5;

  (Color, Color) _gradientStops(bool dark) {
    final accent = color;
    if (dark) {
      if (accent == Brand.danger) return (_darkDangerStart, _darkDangerEnd);
      return (_darkStart, _darkEnd);
    }
    if (accent == null) return (Brand.teal, _endTeal);
    if (accent == Brand.teal) return (Brand.teal, _endTeal);
    if (accent == Brand.ink) return (Brand.ink, _endInk);
    if (accent == Brand.danger) return (Brand.danger, _endDanger);
    return (accent, Color.lerp(accent, Colors.black, 0.35)!);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (start, end) = _gradientStops(dark);
    final accent = color ?? scheme.primary;
    final radius = BorderRadius.circular(Brand.radiusLg);
    final chip = tall ? 48.0 : 40.0;
    final onGradient = !outlined;
    final titleColor = onGradient ? Colors.white : null;
    final subtitleColor = onGradient
        ? Colors.white.withValues(alpha: .9)
        : scheme.onSurfaceVariant;
    final iconColor = onGradient ? Colors.white : accent;
    final chipBg = onGradient
        ? Colors.white.withValues(alpha: .14)
        : accent.withValues(alpha: .1);
    final watermark = onGradient
        ? Colors.white.withValues(alpha: .14)
        : accent.withValues(alpha: .1);
    final textDirection = Directionality.of(context);
    final gradient = LinearGradient(
      begin: AlignmentDirectional.centerStart.resolve(textDirection),
      end: AlignmentDirectional.centerEnd.resolve(textDirection),
      colors: [start, end],
    );

    final body = Stack(
      children: [
        Positioned(
          left: -6,
          bottom: -10,
          child: IgnorePointer(
            child: Icon(icon, size: tall ? 88 : 72, color: watermark),
          ),
        ),
        Padding(
          padding: EdgeInsets.all(tall ? 18 : Brand.spaceLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: chip,
                height: chip,
                decoration: BoxDecoration(
                  color: chipBg,
                  borderRadius: BorderRadius.circular(Brand.radiusMd),
                ),
                child: Icon(icon, color: iconColor),
              ),
              SizedBox(height: tall ? Brand.spaceMd : Brand.spaceSm),
              Text(
                title,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: titleColor,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: subtitleColor,
                    height: 1.45,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );

    final Widget tile;
    if (outlined) {
      // Stroke-only border so the page texture shows through the tile.
      tile = CustomPaint(
        painter: _GradientBorderPainter(
          gradient: gradient,
          radius: Brand.radiusLg,
          strokeWidth: _borderWidth,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: radius,
          clipBehavior: Clip.antiAlias,
          child: InkWell(onTap: onTap, borderRadius: radius, child: body),
        ),
      );
    } else {
      tile = Material(
        color: Colors.transparent,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Ink(
            decoration: BoxDecoration(borderRadius: radius, gradient: gradient),
            child: body,
          ),
        ),
      );
    }
    return Semantics(button: true, label: semanticLabel ?? title, child: tile);
  }
}

class _GradientBorderPainter extends CustomPainter {
  const _GradientBorderPainter({
    required this.gradient,
    required this.radius,
    required this.strokeWidth,
  });

  final Gradient gradient;
  final double radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty ||
        size.width <= strokeWidth ||
        size.height <= strokeWidth) {
      return;
    }
    final inset = strokeWidth / 2;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(radius > inset ? radius - inset : 0),
    );
    final paint = Paint()
      ..shader = gradient.createShader(Offset.zero & size)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(covariant _GradientBorderPainter oldDelegate) =>
      oldDelegate.gradient != gradient ||
      oldDelegate.radius != radius ||
      oldDelegate.strokeWidth != strokeWidth;
}

class AlertBanner extends StatelessWidget {
  const AlertBanner({
    super.key,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.expired = false,
  });
  final String title, subtitle;
  final VoidCallback onTap;
  final bool expired;
  @override
  Widget build(BuildContext context) {
    final tokens =
        Theme.of(context).extension<BrandTokens>() ?? BrandTokens.light;
    return InfoCard(
      title: title,
      subtitle: subtitle,
      icon: Symbols.shield_rounded,
      color: expired ? tokens.warningText : tokens.danger,
      borderColor: (expired ? tokens.warningText : tokens.danger).withValues(
        alpha: .45,
      ),
      onTap: onTap,
    );
  }
}

IconData statusIcon(String status) => switch (status) {
  'draft' => Symbols.edit_note_rounded,
  'submitted' => Symbols.task_alt_rounded,
  'routed' => Symbols.alt_route_rounded,
  'underReview' => Symbols.hourglass_top_rounded,
  'actionRequired' => Symbols.error_rounded,
  'resolved' ||
  'completed' ||
  'success' ||
  'confirmed' => Symbols.check_circle_rounded,
  'closed' => Symbols.lock_rounded,
  'cancelled' => Symbols.cancel_rounded,
  'rescheduled' => Symbols.event_repeat_rounded,
  'failed' => Symbols.error_rounded,
  'pending' => Symbols.schedule_rounded,
  'active' => Symbols.check_circle_rounded,
  'full' => Symbols.block_rounded,
  'frozen' => Symbols.ac_unit_rounded,
  'refunded' => Symbols.undo_rounded,
  _ => Symbols.info_rounded,
};

({Color foreground, Color background}) statusTone(
  BrandTokens tokens,
  String status,
) => switch (status) {
  'actionRequired' => (
    foreground: tokens.onWarningContainer,
    background: tokens.warningContainer,
  ),
  'resolved' || 'completed' || 'success' || 'confirmed' || 'active' => (
    foreground: tokens.onSuccessContainer,
    background: tokens.successContainer,
  ),
  'failed' || 'cancelled' => (
    foreground: tokens.onDangerContainer,
    background: tokens.dangerContainer,
  ),
  _ => (
    foreground: tokens.onNeutralContainer,
    background: tokens.neutralContainer,
  ),
};

IconData caseLeadingIcon(DemoRepository repo, Entity entity) {
  return switch (entity.text('caseType')) {
    'localIssue' => Symbols.report_rounded,
    'suggestion' => Symbols.lightbulb_rounded,
    'ngoRegister' => Symbols.groups_rounded,
    'incidentDemo' => Symbols.warning_rounded,
    _ => switch (repo
        .get('service', entity.text('serviceId'))
        ?.text('domain')) {
      'civic' || 'ngo' => Symbols.groups_rounded,
      'area' => Symbols.location_on_rounded,
      'news' => Symbols.newspaper_rounded,
      'public' => Symbols.account_balance_rounded,
      'elections' => Symbols.how_to_vote_rounded,
      'councils' => Symbols.account_balance_rounded,
      _ => Symbols.assignment_rounded,
    },
  };
}

/// Read-only status badge. Material chips stay reserved for filters and actions.
class StatusChip extends StatelessWidget {
  const StatusChip(this.status, {super.key});
  final String status;
  @override
  Widget build(BuildContext context) {
    final tokens =
        Theme.of(context).extension<BrandTokens>() ?? BrandTokens.light;
    final tone = statusTone(tokens, status);
    final label = statusLabel(status);
    return Semantics(
      label: label,
      child: ExcludeSemantics(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: tone.background,
            borderRadius: BorderRadius.circular(Brand.radiusSm),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(statusIcon(status), size: 14, color: tone.foreground),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: tone.foreground,
                    fontWeight: FontWeight.w700,
                    height: 1.2,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ActCardShell extends StatelessWidget {
  const _ActCardShell({
    required this.semanticLabel,
    required this.onTap,
    required this.icon,
    required this.iconColor,
    required this.child,
    this.urgent = false,
    this.trailing,
  });

  final String semanticLabel;
  final VoidCallback onTap;
  final IconData icon;
  final Color iconColor;
  final Widget child;
  final bool urgent;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens =
        Theme.of(context).extension<BrandTokens>() ?? BrandTokens.light;
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: Card(
          clipBehavior: Clip.antiAlias,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(Brand.radiusLg),
            side: BorderSide(
              color: scheme.outlineVariant.withValues(alpha: .5),
            ),
          ),
          child: InkWell(
            onTap: onTap,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: urgent
                    ? BorderDirectional(
                        start: BorderSide(color: tokens.warningText, width: 3),
                      )
                    : null,
              ),
              child: Padding(
                padding: const EdgeInsets.all(Brand.spaceMd),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: iconColor.withValues(alpha: .12),
                        borderRadius: BorderRadius.circular(Brand.radiusMd),
                      ),
                      child: Icon(icon, color: iconColor),
                    ),
                    const SizedBox(width: Brand.spaceMd),
                    Expanded(child: child),
                    if (trailing != null) ...[
                      const SizedBox(width: Brand.spaceSm),
                      trailing!,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Act duty: title-first case row. Tap opens the case in inbox.
class CaseCard extends ConsumerWidget {
  const CaseCard(this.entity, {super.key});
  final Entity entity;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(repositoryProvider);
    final tokens =
        Theme.of(context).extension<BrandTokens>() ?? BrandTokens.light;
    final urgent = entity.status == 'actionRequired';
    final action = entity.text('actionDescription');
    final nextAction = urgent ? (action.isEmpty ? L.message006 : action) : '';
    final authority = repo.name('authority', entity.text('authorityId'));
    final meta =
        '$authority · ${displayDate(entity.text('updatedAt'))} · ${fa(entity.id)}';
    final iconColor = urgent
        ? tokens.warningText
        : Theme.of(context).colorScheme.primary;
    final semantic = [
      entity.title,
      statusLabel(entity.status),
      if (nextAction.isNotEmpty) nextAction,
      meta,
    ].join('، ');
    return _ActCardShell(
      semanticLabel: semantic,
      onTap: () => context.push('/inbox/${entity.id}'),
      icon: caseLeadingIcon(repo, entity),
      iconColor: iconColor,
      urgent: urgent,
      trailing: const NavChevron(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            entity.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: Brand.spaceXs),
          StatusChip(entity.status),
          if (nextAction.isNotEmpty) ...[
            const SizedBox(height: Brand.spaceXs),
            Text(
              nextAction,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: tokens.warningText,
                fontWeight: FontWeight.w600,
                height: 1.35,
              ),
            ),
          ],
          const SizedBox(height: Brand.spaceXs),
          Text(
            meta,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

/// Act duty: compact resume row for unfinished drafts and pending payments.
/// Tap resumes the application (or payment) flow.
class DraftCard extends StatelessWidget {
  const DraftCard({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.status = 'draft',
    this.icon = Symbols.edit_note_rounded,
    this.semanticLabel,
    this.accent,
    this.showStatus = true,
    this.actionLabel,
  });

  final String title;
  final String? subtitle;
  final String status;
  final IconData icon;
  final VoidCallback onTap;
  final String? semanticLabel;
  final Color? accent;
  final bool showStatus;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = accent ?? scheme.primary;
    final action = actionLabel ?? L.message579;
    final semantic =
        semanticLabel ??
        [
          title,
          if (showStatus) statusLabel(status),
          ?subtitle,
          action,
        ].join('، ');
    return _ActCardShell(
      semanticLabel: semantic,
      onTap: onTap,
      icon: icon,
      iconColor: color,
      trailing: Text(
        action,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
          color: color,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          if (showStatus) ...[
            const SizedBox(height: Brand.spaceXs),
            StatusChip(status),
          ],
          if (subtitle != null) ...[
            const SizedBox(height: Brand.spaceXs),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ],
        ],
      ),
    );
  }
}

/// Browse duty: media thumb + title + meta. Tap opens content to read.
class BrowseCompactCard extends StatelessWidget {
  const BrowseCompactCard({
    super.key,
    required this.title,
    required this.onTap,
    this.meta,
    this.icon = Symbols.campaign_rounded,
    this.tone,
    this.semanticLabel,
  });

  static const _tones = <(Color, Color)>[
    (Color(0xFF5B21B6), Color(0xFF2E1065)),
    (Color(0xFF0D9488), Color(0xFF115E59)),
    (Color(0xFF166534), Color(0xFF14532D)),
    (Color(0xFF1D4ED8), Color(0xFF1E3A8A)),
    (Color(0xFF86198F), Color(0xFF701A75)),
    (Color(0xFF9A3412), Color(0xFF7C2D12)),
  ];

  final String title;
  final String? meta;
  final IconData icon;
  final (Color, Color)? tone;
  final VoidCallback onTap;
  final String? semanticLabel;

  (Color, Color) _toneFor(String seed) {
    if (tone != null) return tone!;
    return _tones[seed.hashCode.abs() % _tones.length];
  }

  @override
  Widget build(BuildContext context) {
    final colors = _toneFor(title);
    return Semantics(
      button: true,
      label: semanticLabel ?? title,
      child: Material(
        color: Theme.of(context).colorScheme.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Brand.radiusLg),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(Brand.radiusLg),
          child: Padding(
            padding: const EdgeInsets.all(Brand.spaceMd),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (meta != null) ...[
                        Text(
                          meta!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(
                                color: Theme.of(
                                  context,
                                ).colorScheme.onSurfaceVariant,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                        const SizedBox(height: Brand.spaceXs),
                      ],
                      Text(
                        title,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: Brand.spaceMd),
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(Brand.radiusMd),
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [colors.$1, colors.$2],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Icon(
                    icon,
                    size: 28,
                    color: Colors.white.withValues(alpha: .95),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class TimelineEventCard extends StatelessWidget {
  const TimelineEventCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.isFirst,
    required this.isLast,
    this.accent,
  });
  final String title, subtitle;
  final bool isFirst, isLast;
  final Color? accent;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = accent ?? scheme.primary;
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 28,
            child: Column(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  margin: const EdgeInsets.only(top: 4),
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                if (!isLast)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: scheme.outlineVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: Brand.spaceSm),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : Brand.spaceLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      height: 1.55,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Empty list placeholder on the List silhouette; CTA is an explicit button (commit).
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    this.message = L.message007,
    this.action = L.message008,
    this.route = '/services',
    this.onAction,
  });
  final String message, action, route;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => InfoCard(
    title: message,
    icon: Symbols.inbox_rounded,
    child: OutlinedButton(
      onPressed: onAction ?? () => context.go(route),
      child: Text(action),
    ),
  );
}

class SearchBox extends StatelessWidget {
  const SearchBox({
    super.key,
    required this.onChanged,
    this.hint = L.message009,
    this.controller,
  });
  final ValueChanged<String> onChanged;
  final String hint;
  final TextEditingController? controller;
  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    onChanged: onChanged,
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      hintText: hint,
      prefixIcon: const Icon(Symbols.search_rounded),
      suffixIcon: controller == null
          ? null
          : IconButton(
              tooltip: L.message010,
              onPressed: () {
                controller!.clear();
                onChanged('');
              },
              icon: const Icon(Symbols.close_rounded),
            ),
    ),
  );
}

/// Search field paired with a compact filter control — one find/refine toolbar.
class SearchFilterBar extends StatelessWidget {
  const SearchFilterBar({
    super.key,
    required this.onSearchChanged,
    required this.onFilterPressed,
    this.searchController,
    this.searchHint = L.message009,
    this.filterCount = 0,
  });
  final ValueChanged<String> onSearchChanged;
  final VoidCallback onFilterPressed;
  final TextEditingController? searchController;
  final String searchHint;
  final int filterCount;
  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.center,
    children: [
      Expanded(
        child: SearchBox(
          controller: searchController,
          onChanged: onSearchChanged,
          hint: searchHint,
        ),
      ),
      const SizedBox(width: Brand.spaceSm),
      FilterButton(
        compact: true,
        activeCount: filterCount,
        onPressed: onFilterPressed,
      ),
    ],
  );
}

/// Labeled primary facet (domain, status, …) — distinct from sheet filters.
class FacetSection extends StatelessWidget {
  const FacetSection({
    super.key,
    required this.label,
    required this.values,
    required this.selected,
    required this.onSelect,
  });
  final String label;
  final Map<String, String> values;
  final String selected;
  final ValueChanged<String> onSelect;
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Text(
        label,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: Theme.of(context).colorScheme.onSurfaceVariant,
          fontWeight: FontWeight.w700,
        ),
      ),
      const SizedBox(height: Brand.spaceSm),
      ChoiceStrip(values: values, selected: selected, onSelect: onSelect),
    ],
  );
}

/// Sort control kept out of the filter sheet so order ≠ refine.
class SortButton extends StatelessWidget {
  const SortButton({
    super.key,
    required this.values,
    required this.selected,
    required this.onSelected,
  });
  final Map<String, String> values;
  final String selected;
  final ValueChanged<String> onSelected;
  @override
  Widget build(BuildContext context) {
    final label = values[selected] ?? L.message519;
    return PopupMenuButton<String>(
      tooltip: L.message519,
      initialValue: selected,
      onSelected: onSelected,
      itemBuilder: (context) => [
        for (final e in values.entries)
          CheckedPopupMenuItem<String>(
            value: e.key,
            checked: e.key == selected,
            child: Text(e.value),
          ),
      ],
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: Brand.spaceSm,
          vertical: Brand.spaceXs,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Symbols.sort_rounded,
              size: 20,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(width: Brand.spaceXs),
            Flexible(
              child: Text(
                label,
                style: Theme.of(context).textTheme.labelLarge,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Icon(
              Symbols.arrow_drop_down_rounded,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class HomeSearchField extends StatelessWidget {
  const HomeSearchField({super.key, this.onTap});
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Brand.radiusMd),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(Brand.radiusMd),
        onTap: onTap ?? () => context.push('/search'),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Brand.spaceLg,
            vertical: 14,
          ),
          child: Row(
            children: [
              Icon(Symbols.search_rounded, color: scheme.onSurfaceVariant),
              const SizedBox(width: Brand.spaceMd),
              Expanded(
                child: Text(
                  L.message171,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ChoiceStrip extends StatelessWidget {
  const ChoiceStrip({
    super.key,
    required this.values,
    required this.selected,
    required this.onSelect,
  });
  final Map<String, String> values;
  final String selected;
  final ValueChanged<String> onSelect;
  @override
  Widget build(BuildContext context) => Wrap(
    spacing: Brand.spaceSm,
    runSpacing: Brand.spaceXs,
    children: values.entries
        .map(
          (e) => ChoiceChip(
            label: Text(e.value),
            selected: selected == e.key,
            onSelected: (_) => onSelect(e.key),
          ),
        )
        .toList(),
  );
}

class FilterButton extends StatelessWidget {
  const FilterButton({
    super.key,
    required this.onPressed,
    this.activeCount = 0,
    this.compact = false,
  });
  final VoidCallback onPressed;
  final int activeCount;
  final bool compact;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final icon = Badge(
      isLabelVisible: activeCount > 0,
      label: Text(fa(activeCount)),
      child: Icon(
        Symbols.tune_rounded,
        size: 20,
        color: scheme.onSurfaceVariant,
      ),
    );
    if (compact) {
      return IconButton.outlined(
        tooltip: L.message682,
        onPressed: onPressed,
        style: IconButton.styleFrom(foregroundColor: scheme.onSurfaceVariant),
        icon: icon,
      );
    }
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(foregroundColor: scheme.onSurfaceVariant),
      icon: icon,
      label: const Text(L.message682),
    );
  }
}

class ActiveFilterChips extends StatelessWidget {
  const ActiveFilterChips({super.key, required this.chips});
  final List<(String, VoidCallback)> chips;
  @override
  Widget build(BuildContext context) {
    if (chips.isEmpty) return const SizedBox.shrink();
    return Wrap(
      spacing: Brand.spaceSm,
      runSpacing: Brand.spaceXs,
      children: [
        for (final chip in chips)
          InputChip(
            label: Text(chip.$1),
            onDeleted: chip.$2,
            deleteIconColor: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
      ],
    );
  }
}

Future<void> showFilterSheet({
  required BuildContext context,
  required String title,
  required List<Widget> children,
  VoidCallback? onReset,
  VoidCallback? onApply,
}) {
  final scheme = Theme.of(context).colorScheme;
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: scheme.surface.withValues(alpha: .97),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(Brand.radiusXl)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          left: Brand.spaceLg,
          right: Brand.spaceLg,
          top: Brand.spaceLg,
          bottom: MediaQuery.viewInsetsOf(context).bottom + Brand.spaceLg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: Brand.spaceMd),
                decoration: BoxDecoration(
                  color: scheme.outlineVariant,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
            ),
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: Brand.spaceLg),
            ...[
              for (final child in children) ...[
                child,
                const SizedBox(height: Brand.spaceLg),
              ],
            ],
            Row(
              children: [
                if (onReset != null)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        onReset();
                        Navigator.pop(context);
                      },
                      child: const Text(L.message684),
                    ),
                  ),
                if (onReset != null && onApply != null)
                  const SizedBox(width: Brand.spaceSm),
                if (onApply != null)
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        onApply();
                        Navigator.pop(context);
                      },
                      child: const Text(L.message683),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

class StickyCtaBar extends StatelessWidget {
  const StickyCtaBar({
    super.key,
    required this.primary,
    this.secondary,
    this.helper,
  });
  final Widget primary;
  final Widget? secondary;
  final Widget? helper;
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      elevation: 0,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        padding: const EdgeInsets.fromLTRB(
          Brand.spaceLg,
          Brand.spaceMd,
          Brand.spaceLg,
          Brand.spaceLg,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (helper != null) ...[
                helper!,
                const SizedBox(height: Brand.spaceSm),
              ],
              primary,
              if (secondary != null) ...[
                const SizedBox(height: Brand.spaceSm),
                secondary!,
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class SkeletonList extends StatefulWidget {
  const SkeletonList({super.key, this.count = 4});
  final int count;
  @override
  State<SkeletonList> createState() => _SkeletonListState();
}

class _SkeletonListState extends State<SkeletonList>
    with SingleTickerProviderStateMixin {
  AnimationController? controller;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce =
        MediaQuery.disableAnimationsOf(context) ||
        !TickerMode.valuesOf(context).enabled;
    if (reduce) {
      controller?.dispose();
      controller = null;
      return;
    }
    controller ??= AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final base = scheme.surfaceContainerHighest.withValues(alpha: .7);
    Widget box({double height = 16, double width = double.infinity}) =>
        Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            color: base,
            borderRadius: BorderRadius.circular(Brand.radiusSm),
          ),
        );
    final list = ListView.separated(
      padding: const EdgeInsets.all(Brand.spaceLg),
      itemCount: widget.count,
      separatorBuilder: (_, _) => const SizedBox(height: Brand.spaceLg),
      itemBuilder: (_, _) => Card(
        child: Padding(
          padding: const EdgeInsets.all(Brand.spaceLg),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: base,
                  borderRadius: BorderRadius.circular(Brand.radiusMd),
                ),
              ),
              const SizedBox(width: Brand.spaceMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    box(width: 180),
                    const SizedBox(height: Brand.spaceSm),
                    box(height: 12, width: 120),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (controller == null) return list;
    return FadeTransition(
      opacity: Tween(begin: .45, end: 1.0).animate(controller!),
      child: list,
    );
  }
}

class RepositoryGate extends ConsumerStatefulWidget {
  const RepositoryGate({super.key, required this.kind, required this.builder});
  final String kind;
  final Widget Function(DemoRepository repo) builder;
  @override
  ConsumerState<RepositoryGate> createState() => _RepositoryGateState();
}

class _RepositoryGateState extends ConsumerState<RepositoryGate> {
  Future<void>? future;
  String config = '';
  @override
  Widget build(BuildContext context) {
    final repo = ref.watch(repositoryProvider);
    final next =
        '${repo.settings.text('forcedError')}/${repo.settings.number('latency')}/${widget.kind}';
    if (future == null || config != next) {
      config = next;
      future = repo.checkRead(widget.kind);
    }
    return FutureBuilder<void>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SkeletonList();
        }
        if (snapshot.hasError) {
          return PageFrame(
            title: L.message011,
            assistant: false,
            children: [
              DemoLabel(text: errorMessage(snapshot.error!)),
              FilledButton(
                onPressed: () => setState(() {
                  future = null;
                }),
                child: const Text(L.message012),
              ),
              OutlinedButton(
                onPressed: () async {
                  await repo.configure({'forcedError': ''});
                  if (!mounted) return;
                  setState(() => future = null);
                },
                child: const Text(L.message013),
              ),
              TextButton(
                onPressed: () => context.push('/demo'),
                child: const Text(L.message014),
              ),
            ],
          );
        }
        return widget.builder(repo);
      },
    );
  }
}

Future<bool> confirmAction(
  BuildContext context,
  String title,
  String message,
) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text(L.message015),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(L.message016),
          ),
        ],
      ),
    ) ??
    false;

Future<T?> runAction<T>(
  BuildContext context,
  Future<T> Function() action, {
  String? success,
}) async {
  try {
    final result = await action();
    if (context.mounted && success != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(success)));
    }
    return result;
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage(e))));
    }
    return null;
  }
}

Future<void> copyId(BuildContext context, String id) async {
  await Clipboard.setData(ClipboardData(text: id));
  if (context.mounted) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text(L.message017)));
  }
}

class KeyValue extends StatelessWidget {
  const KeyValue(this.label, this.value, {super.key});
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.labelMedium),
        SelectableText(value, style: Theme.of(context).textTheme.bodyLarge),
      ],
    ),
  );
}
