import '../core/localization/catalog.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../data/demo_repository.dart';
import '../core/design_system/components.dart';
import '../core/design_system/floating_app_bar.dart';
import '../core/design_system/floating_nav_bar.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/services/presentation/service_screens.dart';
import '../features/services/presentation/application_screen.dart';
import '../features/services/presentation/ngo_register_screen.dart';
import '../features/services/presentation/receipt_screen.dart';
import '../features/inbox/presentation/inbox_screens.dart';
import '../features/area/presentation/area_screens.dart';
import '../features/civic/presentation/civic_screens.dart';
import '../features/safety/presentation/safety_screens.dart';
import '../features/public_affairs/presentation/public_screens.dart';
import '../features/assistant/presentation/assistant_screen.dart';
import '../features/notifications/presentation/notifications_screen.dart';
import '../features/appointments/presentation/appointment_screens.dart';
import '../features/payments/presentation/payment_screen.dart';
import '../features/profile/presentation/profile_screens.dart';
import '../features/demo_control/presentation/demo_screen.dart';
import '../features/help/presentation/help_screen.dart';
import '../features/search/presentation/search_screen.dart';
import 'app_providers.dart';
import 'navigation.dart';

GoRouter createRouter(DemoRepository repo, {String initialLocation = '/home'}) {
  GoRoute detail(String path, Widget Function(GoRouterState s) builder) =>
      GoRoute(
        path: path,
        pageBuilder: (context, state) {
          final page = DetailScaffold(child: builder(state));
          // Prefer go_router's pageKey: imperative pushes get a unique key, so
          // stacking the same URI (or same pattern with different ids) is safe.
          // URI keys collide on a second push of the same location.
          return repo.settings.flag('reduceMotion')
              ? NoTransitionPage(key: state.pageKey, child: page)
              : MaterialPage(key: state.pageKey, child: page);
        },
      );
  Widget draftReview(String draftId) {
    final draft = repo.get('draft', draftId);
    if (draft?.text('caseType') == 'ngoRegister' ||
        draft?.text('serviceId') == 'SRV-002') {
      return NgoRegisterScreen(draftId: draftId, review: true);
    }
    return ApplicationScreen(draftId: draftId, review: true);
  }

  return GoRouter(
    initialLocation: initialLocation,
    refreshListenable: repo,
    redirect: (context, state) {
      if (!repo.signedIn && state.matchedLocation != '/welcome') {
        return '/welcome?from=${Uri.encodeComponent(state.uri.toString())}';
      }
      if (repo.signedIn && state.matchedLocation == '/welcome') {
        final from = state.uri.queryParameters['from'];
        return from != null && from.startsWith('/') && from != '/welcome'
            ? '/area/selector?next=${Uri.encodeComponent(from)}'
            : '/area/selector?next=/home';
      }
      return null;
    },
    errorBuilder: (context, state) => const DetailScaffold(
      child: PageFrame(
        title: L.message036,
        children: [EmptyState(action: L.message037, route: '/home')],
      ),
    ),
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const HomeScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/wallet',
                builder: (context, state) => const WalletScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/services',
                builder: (context, state) => const ServicesScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/inbox',
                builder: (context, state) => InboxScreen(
                  initialTab: state.uri.queryParameters['tab'] ?? 'all',
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/area',
                builder: (context, state) => AreaScreen(
                  section: state.uri.queryParameters['section'] ?? 'all',
                ),
              ),
            ],
          ),
        ],
      ),
      detail(
        '/search',
        (s) => SearchScreen(query: s.uri.queryParameters['query'] ?? ''),
      ),
      detail('/notifications', (s) => const NotificationsScreen()),
      detail(
        '/services/category/:domain',
        (s) => ServiceCategoryScreen(s.pathParameters['domain']!),
      ),
      detail('/services/moi', (s) => const MoiHelpDeskScreen()),
      detail(
        '/services/:id',
        (s) => ServiceDetailScreen(s.pathParameters['id']!),
      ),
      detail(
        '/services/:id/apply',
        (s) {
          final id = s.pathParameters['id']!;
          final draftId = s.uri.queryParameters['draftId'];
          if (id == 'SRV-002') {
            return NgoRegisterScreen(draftId: draftId);
          }
          return ApplicationScreen(
            serviceId: id,
            draftId: draftId,
            prefillTitle: s.uri.queryParameters['title'] ?? '',
          );
        },
      ),
      detail(
        '/services/:id/review',
        (s) {
          final id = s.pathParameters['id']!;
          final draftId = s.uri.queryParameters['draftId'];
          if (id == 'SRV-002') {
            return NgoRegisterScreen(draftId: draftId, review: true);
          }
          return ApplicationScreen(
            serviceId: id,
            draftId: draftId,
            review: true,
          );
        },
      ),
      detail(
        '/services/:id/receipt',
        (s) => ReceiptScreen(s.uri.queryParameters['caseId'] ?? ''),
      ),
      detail('/inbox/:id', (s) => CaseDetailScreen(s.pathParameters['id']!)),
      detail('/appointments', (s) => const AppointmentsScreen()),
      detail(
        '/appointments/new',
        (s) => BookAppointmentScreen(
          centerId: s.uri.queryParameters['centerId'] ?? '',
          serviceId: s.uri.queryParameters['serviceId'] ?? 'SRV-003',
          appointmentId: s.uri.queryParameters['appointmentId'],
        ),
      ),
      detail('/payments/:id', (s) => PaymentScreen(s.pathParameters['id']!)),
      detail('/wallet/top-up', (s) => const WalletTopUpScreen()),
      detail(
        '/wallet/tx/:id',
        (s) => WalletTxnScreen(s.pathParameters['id']!),
      ),
      detail(
        '/area/selector',
        (s) => RegionSelectorScreen(nextRoute: s.uri.queryParameters['next']),
      ),
      detail(
        '/area/map',
        (s) =>
            MapScreen(initialFilter: s.uri.queryParameters['filter'] ?? 'all'),
      ),
      detail('/area/centers/:id', (s) => CenterScreen(s.pathParameters['id']!)),
      detail(
        '/area/projects/:id',
        (s) => ProjectScreen(s.pathParameters['id']!),
      ),
      detail('/area/notices/:id', (s) => NoticeScreen(s.pathParameters['id']!)),
      detail('/civic', (s) => const CivicScreen()),
      detail(
        '/civic/reports/new',
        (s) => const ApplicationScreen(
          serviceId: 'SRV-001',
          caseType: 'localIssue',
        ),
      ),
      detail(
        '/civic/reports/:id',
        (s) => IssueDetailScreen(s.pathParameters['id']!),
      ),
      detail(
        '/civic/suggestions/new',
        (s) => const ApplicationScreen(
          serviceId: 'SRV-007',
          caseType: 'suggestion',
        ),
      ),
      detail('/civic/polls/:id', (s) => PollScreen(s.pathParameters['id']!)),
      detail(
        '/civic/volunteer/:id',
        (s) => VolunteerScreen(s.pathParameters['id']!),
      ),
      detail('/safety', (s) => const SafetyScreen()),
      detail('/safety/alerts/:id', (s) => AlertScreen(s.pathParameters['id']!)),
      detail(
        '/safety/shelters/:id',
        (s) => ShelterScreen(s.pathParameters['id']!),
      ),
      detail(
        '/safety/report',
        (s) => const ApplicationScreen(
          serviceId: 'SRV-010',
          caseType: 'incidentDemo',
        ),
      ),
      detail('/public', (s) => const PublicScreen()),
      detail('/public/divisions', (s) => const DivisionsScreen()),
      detail(
        '/public/:topic',
        (s) => GuideScreen(topic: s.pathParameters['topic']!),
      ),
      detail('/guides/:id', (s) => GuideScreen(id: s.pathParameters['id']!)),
      detail(
        '/assistant',
        (s) => AssistantScreen(
          key: ValueKey('${s.uri}'),
          intent: s.uri.queryParameters['intent'] ?? '',
          contextId: s.uri.queryParameters['contextId'] ?? '',
          contextRoute: s.uri.queryParameters['contextRoute'] ?? '',
        ),
      ),
      detail(
        '/assistant/drafts/:id',
        (s) => draftReview(s.pathParameters['id']!),
      ),
      detail('/profile', (s) => const ProfileScreen()),
      detail('/settings', (s) => const SettingsScreen()),
      detail('/demo', (s) => const DemoScreen()),
      detail('/help', (s) => const HelpScreen()),
    ],
  );
}

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final repo = ref.watch(repositoryProvider);
    // Web is mobile-browser only: always use phone chrome (bottom nav), even
    // when the window is wide. Native keeps the tablet NavigationRail path.
    final wide =
        !kIsWeb && MediaQuery.sizeOf(context).width >= 600;
    const labels = [
      L.message005,
      L.message776,
      L.message038,
      L.message039,
      L.message040,
    ];
    const icons = [
      Symbols.home_rounded,
      Symbols.account_balance_wallet_rounded,
      Symbols.grid_view_rounded,
      Symbols.inbox_rounded,
      Symbols.location_on_rounded,
    ];
    final count = repo.profile?.flag('notifications', true) == true
        ? repo.unreadCount
        : 0;
    final media = MediaQuery.of(context);
    // Content paints under floating top/bottom chrome; scrollables pad via insets.
    final shellChild = MediaQuery(
      data: media.copyWith(
        padding: media.padding.copyWith(
          top: 0,
          bottom: wide ? media.padding.bottom : 0,
        ),
      ),
      child: FloatingAppBarInset(
        clearance: FloatingChromeMetrics.contentClearance + media.padding.top,
        child: wide
            ? shell
            : FloatingNavInset(
                clearance:
                    FloatingNavMetrics.contentClearance + media.padding.bottom,
                child: shell,
              ),
      ),
    );
    final body = Row(
      children: [
        if (wide)
          NavigationRail(
            selectedIndex: shell.currentIndex,
            labelType: NavigationRailLabelType.all,
            onDestinationSelected: (i) => shell.goBranch(i),
            destinations: List.generate(
              labels.length,
              (i) => NavigationRailDestination(
                icon: Icon(icons[i]),
                selectedIcon: Icon(icons[i]),
                label: Text(labels[i]),
              ),
            ),
          ),
        Expanded(child: shellChild),
      ],
    );
    final floatingTop = FloatingShellAppBar(
      notificationCount: count,
      onProfile: () => context.push('/profile'),
      onSearch: () => context.push('/search'),
      onNotifications: () => context.push('/notifications'),
      onAssistant: () => context.openAssistant(),
    );
    return PopScope(
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) shell.goBranch(0);
      },
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            body,
            if (!wide)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: FloatingEdgeScrim(
                  edge: FloatingEdge.bottom,
                  height: FloatingEdgeScrimMetrics.bottomHeight(context),
                ),
              ),
            if (!wide)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: FloatingPillNavBar(
                  selectedIndex: shell.currentIndex,
                  onDestinationSelected: shell.goBranch,
                  icons: icons,
                  labels: labels,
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
            Positioned(left: 0, right: 0, top: 0, child: floatingTop),
          ],
        ),
      ),
    );
  }
}
