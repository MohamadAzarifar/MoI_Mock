import 'package:flutter_test/flutter_test.dart';
import 'package:moi/core/design_system/assistant_presence.dart';
import 'package:moi/core/localization/catalog.dart';
import '../helpers.dart';

Future<void> openFooterHamrat(WidgetTester tester) async {
  await reveal(tester, find.text(L.message002));
  await tester.tap(find.text(L.message002).last);
  await settle(tester);
  await tester.pump(const Duration(milliseconds: 1200));
  await settle(tester);
}

void main() {
  testWidgets('apply service detail opens Hamrat for the current form', (
    tester,
  ) async {
    final repo = await mountApp(tester, route: '/services/SRV-015');
    try {
      expect(find.text(L.message542), findsNothing);
      await reveal(tester, find.byType(AssistantPresence));
      expect(find.byType(AssistantPresence), findsWidgets);

      await openFooterHamrat(tester);
      expect(repo.all('conversation').last.text('contextId'), 'SRV-015');
      expect(
        repo.all('conversation').last.text('state'),
        'awaiting_fill_approach',
      );
      expect(find.textContaining(L.message854), findsOneWidget);
      expect(find.text(L.message855), findsOneWidget);
      expect(find.text(L.message136), findsNothing);
    } finally {
      await unmountApp(tester, repo);
    }
  });

  testWidgets('case detail tracks the current case from Hamrat presence', (
    tester,
  ) async {
    final repo = await mountApp(tester, route: '/inbox/CASE-DEMO-000218');
    try {
      expect(find.text(L.message302), findsNothing);
      await reveal(tester, find.byType(AssistantPresence));
      expect(find.byType(AssistantPresence), findsWidgets);

      await openFooterHamrat(tester);
      expect(
        repo.all('conversation').last.text('contextId'),
        'CASE-DEMO-000218',
      );
      expect(find.text(L.message075), findsOneWidget);
    } finally {
      await unmountApp(tester, repo);
    }
  });

  testWidgets('apply form shows Hamrat presence for the current service', (
    tester,
  ) async {
    final repo = await mountApp(tester, route: '/services/SRV-016/apply');
    try {
      await reveal(tester, find.byType(AssistantPresence));
      expect(find.byType(AssistantPresence), findsWidgets);
      expect(find.text(L.message002), findsOneWidget);

      await openFooterHamrat(tester);
      expect(repo.all('conversation').last.text('contextId'), 'SRV-016');
      expect(
        repo.all('conversation').last.text('state'),
        'awaiting_fill_approach',
      );
      expect(find.textContaining(L.message854), findsOneWidget);
      expect(find.text(L.message855), findsOneWidget);
    } finally {
      await unmountApp(tester, repo);
    }
  });

  testWidgets('NGO apply form shows Hamrat presence for SRV-002', (
    tester,
  ) async {
    final repo = await mountApp(tester, route: '/services/SRV-002/apply');
    try {
      await reveal(tester, find.byType(AssistantPresence));
      expect(find.byType(AssistantPresence), findsWidgets);

      await openFooterHamrat(tester);
      expect(repo.all('conversation').last.text('contextId'), 'SRV-002');
      expect(repo.all('conversation').last.text('fillKind'), 'ngo');
      expect(find.textContaining(L.message854), findsOneWidget);
      expect(find.text(L.message855), findsOneWidget);
      expect(find.textContaining(L.message745), findsWidgets);
    } finally {
      await unmountApp(tester, repo);
    }
  });
}
