import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moi/core/design_system/components.dart';
import 'package:moi/core/localization/catalog.dart';
import 'package:moi/features/services/presentation/ngo_register_screen.dart';
import '../helpers.dart';

void main() {
  final routes = [
    '/home',
    '/services',
    '/services/SRV-002',
    '/services/SRV-002/apply',
    '/inbox',
    '/inbox/CASE-DEMO-000218',
    '/area',
    '/area/selector',
    '/area/map',
    '/area/centers/CTR-001',
    '/area/projects/PRJ-001',
    '/area/notices/NOTICE-001',
    '/civic',
    '/civic/reports/new',
    '/civic/reports/ISS-DEMO-000218',
    '/civic/suggestions/new',
    '/civic/polls/POLL-001',
    '/civic/volunteer/VOL-001',
    '/news',
    '/news/NEWS-001',
    '/safety/shelters/SHELTER-001',
    '/public',
    '/public/elections',
    '/public/organizations',
    '/public/immigration',
    '/public/divisions',
    '/assistant',
    '/notifications',
    '/appointments',
    '/appointments/new',
    '/wallet',
    '/wallet/top-up',
    '/wallet/tx/PAY-DEMO-000201',
    '/profile',
    '/settings',
    '/demo',
    '/help',
    '/search',
  ];
  for (final variant in [
    ('narrow', const Size(320, 740), 1.0),
    ('large_text', const Size(390, 844), 2.0),
    ('tablet', const Size(1024, 768), 1.0),
  ]) {
    testWidgets('all routes render without overflow: ${variant.$1}', (
      tester,
    ) async {
      final repo = await mountApp(tester, size: variant.$2, scale: variant.$3);
      for (final route in routes) {
        await go(tester, route);
        expect(tester.takeException(), isNull, reason: route);
        expect(find.byType(Scaffold), findsWidgets);
        final pages = find.byType(SingleChildScrollView);
        if (pages.evaluate().isNotEmpty) {
          final scrollable = find
              .descendant(of: pages.first, matching: find.byType(Scrollable))
              .first;
          final position = tester.state<ScrollableState>(scrollable).position;
          for (
            var n = 0;
            n < 35 && position.pixels < position.maxScrollExtent;
            n++
          ) {
            position.jumpTo(
              (position.pixels + 500).clamp(0, position.maxScrollExtent),
            );
            await tester.pump();
            expect(
              tester.takeException(),
              isNull,
              reason: '$route lower content',
            );
          }
        }
      }
      await unmountApp(tester, repo);
    });
  }
  testWidgets('home exposes six domains and tab state is retained', (
    tester,
  ) async {
    final repo = await mountApp(tester);
    for (final title in [
      'میز خدمت وزارت کشور',
      'خدمات من',
      'منطقه من',
      'مشارکت شهروندی',
      'اخبار و اطلاعیه‌ها',
      'امور عمومی کشور',
    ]) {
      await reveal(tester, find.text(title));
      expect(find.text(title), findsWidgets);
    }
    await go(tester, '/services');
    expect(find.byKey(const ValueKey('moi')), findsOneWidget);
    await tapKey(tester, 'nav-3');
    await tapKey(tester, 'nav-2');
    expect(find.byKey(const ValueKey('moi')), findsOneWidget);
    await unmountApp(tester, repo);
  });
  testWidgets('missing and unauthorized entities show safe empty state', (
    tester,
  ) async {
    final repo = await mountApp(tester, route: '/inbox/CASE-DEMO-000084');
    expect(find.byType(EmptyState), findsOneWidget);
    await tester.runAsync(() => repo.login('USR-DEMO-002'));
    await go(tester, '/inbox/CASE-DEMO-000218');
    expect(find.byType(EmptyState), findsOneWidget);
    await unmountApp(tester, repo);
  });
  testWidgets('forced repository failure recovers without losing data', (
    tester,
  ) async {
    final repo = await mountApp(tester);
    final count = repo.myCases.length;
    await tester.runAsync(() => repo.configure({'forcedError': 'case'}));
    await settle(tester);
    expect(find.text('تلاش دوباره'), findsOneWidget);
    await tapText(tester, 'رفع خطا');
    expect(repo.myCases.length, count);
    expect(find.text('تلاش دوباره'), findsNothing);
    expect(find.text('اخبار و اطلاعیه‌ها'), findsWidgets);
    await unmountApp(tester, repo);
  });
  testWidgets('application validates input and blocks unchecked confirmation', (
    tester,
  ) async {
    final repo = await mountApp(tester, route: '/services/SRV-016/apply');
    await tapText(tester, 'شرایط خدمت را خوانده‌ام.');
    await tapKey(tester, 'next-step');
    expect(find.text('این فیلد را تکمیل کنید.'), findsOneWidget);
    await tester.enterText(find.byKey(const Key('field-title')), 'عنوان درخواست');
    await tapKey(tester, 'next-step');
    await tester.enterText(
      find.byKey(const Key('field-description')),
      'شرح کامل درخواست اطلاعات محلی',
    );
    await tapKey(tester, 'next-step');
    await tapKey(tester, 'next-step');
    final button = tester.widget<FilledButton>(
      find.byKey(const Key('submit-draft')),
    );
    expect(button.onPressed, isNull);
    await unmountApp(tester, repo);
  });
  testWidgets('submitting an application reaches the receipt', (tester) async {
    final repo = await mountApp(tester, route: '/services/SRV-016/apply');
    await tapText(tester, 'شرایط خدمت را خوانده‌ام.');
    await tester.enterText(find.byKey(const Key('field-title')), 'عنوان درخواست');
    await tapKey(tester, 'next-step');
    await tester.enterText(
      find.byKey(const Key('field-description')),
      'شرح کامل درخواست اطلاعات محلی',
    );
    await tapKey(tester, 'next-step');
    await tapKey(tester, 'next-step');
    await tester.tap(find.byKey(const Key('confirm-draft')));
    await settle(tester);
    await tapKey(tester, 'submit-draft');
    expect(tester.takeException(), isNull);
    expect(find.text('درخواست ثبت شد'), findsOneWidget);
    await unmountApp(tester, repo);
  });
  testWidgets('NGO apply leave guard attaches without a build exception', (
    tester,
  ) async {
    final repo = await mountApp(tester, route: '/services/SRV-002/apply');
    expect(tester.takeException(), isNull);
    await tester.pump();
    expect(tester.takeException(), isNull);
    expect(find.byType(NgoRegisterScreen), findsOneWidget);

    await tester.tap(find.byTooltip(L.message004));
    await settle(tester);
    expect(tester.takeException(), isNull);
    expect(find.text(L.message772), findsOneWidget);

    await tester.tap(find.text(L.message774));
    await settle(tester);
    expect(find.byType(NgoRegisterScreen), findsOneWidget);
    await unmountApp(tester, repo);
  });
}
