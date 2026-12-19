import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moi/core/design_system/assistant_presence.dart';
import 'package:moi/core/localization/catalog.dart';
import '../helpers.dart';

void main() {
  testWidgets('service detail stays scannable and wraps long copy', (
    tester,
  ) async {
    final repo = await mountApp(tester, route: '/services/SRV-015');
    try {
      const description =
          'تطبیق پروانه تأسیس و فعالیت سازمان‌های مردم‌نهاد؛ مسیر قابل پیگیری .';
      expect(
        find.text('تطبیق پروانه تأسیس و فعالیت سازمان‌های مردم‌نهاد'),
        findsOneWidget,
      );
      expect(find.text(description), findsNothing);
      expect(find.text(L.message835), findsNothing);
      expect(find.text(L.message836), findsNothing);
      expect(find.text(L.message831), findsOneWidget);
      expect(find.text(L.message828), findsOneWidget);

      await reveal(tester, find.text(L.message843));
      final stepText = tester.widget<Text>(find.text(L.message843));
      expect(stepText.maxLines, isNull);
      expect(stepText.overflow ?? TextOverflow.visible, TextOverflow.visible);
      expect(find.text(L.message283), findsOneWidget);
      expect(find.text(L.message844), findsOneWidget);
      expect(find.text(L.message845), findsOneWidget);
      expect(find.byKey(const Key('start-service')), findsOneWidget);
      expect(find.text(L.message542), findsNothing);
      await reveal(tester, find.text(L.message002));
      expect(find.byType(AssistantPresence), findsWidgets);
    } finally {
      await unmountApp(tester, repo);
    }
  });

  testWidgets('service detail does not overflow with large text', (
    tester,
  ) async {
    final repo = await mountApp(tester, route: '/services/SRV-002', scale: 2);
    try {
      expect(tester.takeException(), isNull);
      await reveal(tester, find.byKey(const Key('start-service')));
      expect(tester.takeException(), isNull);
      await reveal(tester, find.text(L.message843));
      expect(tester.takeException(), isNull);
    } finally {
      await unmountApp(tester, repo);
    }
  });
}
