import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moi/core/design_system/components.dart';
import '../helpers.dart';

void main() {
  testWidgets('service detail authority and path copy wrap fully', (
    tester,
  ) async {
    final repo = await mountApp(tester, route: '/services/SRV-015');
    try {
      const description =
          'تطبیق پروانه تأسیس و فعالیت سازمان‌های مردم‌نهاد؛ مسیر قابل پیگیری .';
      expect(find.text(description), findsOneWidget);
      final descriptionText = tester.widget<Text>(find.text(description));
      expect(descriptionText.maxLines, isNull);
      expect(descriptionText.overflow, TextOverflow.visible);

      const steps =
          '۱. بررسی شرایط\n۲. تکمیل اطلاعات\n۳. بازبینی و تأیید\n۴. رسید و پیگیری';
      await reveal(tester, find.text(steps));
      expect(find.text(steps), findsOneWidget);
      final stepsText = tester.widget<Text>(find.text(steps));
      expect(stepsText.maxLines, isNull);
      expect(stepsText.overflow, TextOverflow.visible);

      final cards = tester.widgetList<InfoCard>(find.byType(InfoCard));
      expect(cards.where((card) => card.subtitleMaxLines == null).length, 2);
    } finally {
      await unmountApp(tester, repo);
    }
  });
}
