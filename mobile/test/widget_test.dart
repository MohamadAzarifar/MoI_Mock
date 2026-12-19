import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moi/app/app.dart';
import 'package:moi/app/app_providers.dart';
import 'package:moi/core/design_system/floating_nav_bar.dart';
import 'unit/repository_test.dart' as fixtures;

void main() {
  testWidgets(
    'home renders RTL identity and exactly five floating nav destinations',
    (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final repo = (await tester.runAsync(fixtures.createRepository))!;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [repositoryProvider.overrideWith((ref) => repo)],
          child: const CitizenApp(),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('اخبار و اطلاعیه‌ها'), findsWidgets);
      expect(find.text('نیازمند اقدام'), findsWidgets);
      expect(
        find.text(
          'تکمیل تمایز نام‌های پیشنهادی و توضیح دقیق‌تر شیوه اجرای فعالیت‌های فرهنگ شهروندی',
        ),
        findsOneWidget,
      );
      expect(find.text('تکمیل اطلاعات لازم است'), findsNothing);
      expect(find.text('ادامه'), findsWidgets);
      expect(find.byType(FloatingPillNavBar), findsOneWidget);
      for (var i = 0; i < 5; i++) {
        expect(find.byKey(Key('nav-$i')), findsOneWidget);
      }
      expect(
        Directionality.of(tester.element(find.byType(FloatingPillNavBar))),
        TextDirection.rtl,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(repo.close);
    },
  );
}
