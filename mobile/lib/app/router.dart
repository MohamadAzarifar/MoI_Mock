import '../core/localization/catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../data/demo_repository.dart';
import '../core/design_system/components.dart';
import '../core/localization/formatters.dart';
import '../features/onboarding/presentation/welcome_screen.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/services/presentation/service_screens.dart';
import '../features/services/presentation/application_screen.dart';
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

GoRouter createRouter(DemoRepository repo, {String initialLocation = '/home'}) {
  GoRoute detail(String path, Widget Function(GoRouterState s) builder) =>
      GoRoute(
        path: path,
        pageBuilder: (context, state) {
          final page = DetailScaffold(child: builder(state));
          // state.pageKey is the route pattern (e.g. /services/:id). Using the
          // concrete URI keeps stacked pushes of the same pattern unique.
          final key = ValueKey<String>(state.uri.toString());
          return repo.settings.flag('reduceMotion')
              ? NoTransitionPage(key: key, child: page)
              : MaterialPage(key: key, child: page);
        },
      );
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
                path: '/services',
                builder: (context, state) => ServicesScreen(
                  initialQuery: state.uri.queryParameters['query'] ?? '',
                  initialCategory:
                      state.uri.queryParameters['category'] ?? 'all',
                ),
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
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/assistant',
                builder: (context, state) => AssistantScreen(
                  key: ValueKey('${state.uri}'),
                  intent: state.uri.queryParameters['intent'] ?? '',
                  contextId: state.uri.queryParameters['contextId'] ?? '',
                  contextRoute: state.uri.queryParameters['contextRoute'] ?? '',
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
        '/services/:id',
        (s) => ServiceDetailScreen(s.pathParameters['id']!),
      ),
      detail(
        '/services/:id/apply',
        (s) => ApplicationScreen(
          serviceId: s.pathParameters['id']!,
          draftId: s.uri.queryParameters['draftId'],
          prefillTitle: s.uri.queryParameters['title'] ?? '',
        ),
      ),
      detail(
        '/services/:id/review',
        (s) => ApplicationScreen(
          serviceId: s.pathParameters['id']!,
          draftId: s.uri.queryParameters['draftId'],
          review: true,
        ),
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
      detail('/payments', (s) => const PaymentsScreen()),
      detail('/payments/:id', (s) => PaymentScreen(s.pathParameters['id']!)),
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
        '/assistant/drafts/:id',
        (s) =>
            ApplicationScreen(draftId: s.pathParameters['id']!, review: true),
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
    final wide = MediaQuery.sizeOf(context).width >= 600;
    const labels = [
      L.message005,
      L.message038,
      L.message039,
      L.message040,
      L.message041,
    ];
    const icons = [
      Icons.home_outlined,
      Icons.grid_view,
      Icons.inbox_outlined,
      Icons.location_on_outlined,
      Icons.auto_awesome_outlined,
    ];
    final count = repo.profile?.flag('notifications', true) == true
        ? repo.unreadCount
        : 0;
    return PopScope(
      canPop: shell.currentIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) shell.goBranch(0);
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: L.message042,
            onPressed: () => context.push('/profile'),
            icon: const Icon(Icons.account_circle_outlined),
          ),
          title: TextButton(
            onPressed: () => shell.goBranch(0),
            child: const Text(
              L.message003,
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          actions: [
            IconButton(
              tooltip: L.message171,
              onPressed: () => context.push('/search'),
              icon: const Icon(Icons.search),
            ),
            IconButton(
              tooltip: L.message043,
              onPressed: () => context.push('/notifications'),
              icon: Badge(
                isLabelVisible: count > 0,
                label: Text(fa(count)),
                child: const Icon(Icons.notifications_none),
              ),
            ),
            IconButton(
              tooltip: L.message044,
              onPressed: () => context.push('/help'),
              icon: const Icon(Icons.help_outline),
            ),
          ],
        ),
        body: Column(
          children: [
            const DemoBanner(),
            Expanded(
              child: Row(
                children: [
                  if (wide)
                    NavigationRail(
                      selectedIndex: shell.currentIndex,
                      labelType: NavigationRailLabelType.all,
                      onDestinationSelected: (i) => shell.goBranch(i),
                      destinations: List.generate(
                        5,
                        (i) => NavigationRailDestination(
                          icon: Icon(icons[i]),
                          label: Text(labels[i]),
                        ),
                      ),
                    ),
                  Expanded(child: shell),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: wide
            ? null
            : NavigationBar(
                selectedIndex: shell.currentIndex,
                onDestinationSelected: (i) => shell.goBranch(i),
                destinations: List.generate(
                  5,
                  (i) => NavigationDestination(
                    key: Key('nav-$i'),
                    icon: Icon(icons[i]),
                    label: labels[i],
                  ),
                ),
              ),
      ),
    );
  }
}
